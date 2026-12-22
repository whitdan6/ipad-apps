#import "SHWebSocket.h"
#import <CFNetwork/CFNetwork.h>
#import <Security/Security.h>
#import <CommonCrypto/CommonDigest.h>

NSString *SHWebSocketComputeAcceptKey(NSString *secWebSocketKey) {
    NSString *combined = [secWebSocketKey stringByAppendingString:@"258EAFA5-E914-47DA-95CA-C5AB0DC85B11"];
    NSData *data = [combined dataUsingEncoding:NSUTF8StringEncoding];
    unsigned char digest[CC_SHA1_DIGEST_LENGTH];
    CC_SHA1(data.bytes, (CC_LONG)data.length, digest);
    NSData *hash = [NSData dataWithBytes:digest length:CC_SHA1_DIGEST_LENGTH];
    return [hash base64EncodedStringWithOptions:0];
}

NSData *SHWebSocketEncodeFrame(SHWSOpcode opcode, NSData *payload, BOOL mask) {
    NSUInteger len = payload ? payload.length : 0;
    NSMutableData *out = [NSMutableData dataWithCapacity:len + 14];
    uint8_t b0 = (uint8_t)(0x80 | (opcode & 0x0F));
    [out appendBytes:&b0 length:1];

    uint8_t maskBit = mask ? 0x80 : 0x00;
    if (len < 126) {
        uint8_t b1 = (uint8_t)(maskBit | len);
        [out appendBytes:&b1 length:1];
    } else if (len <= 0xFFFF) {
        uint8_t b1 = (uint8_t)(maskBit | 126);
        uint8_t ext[2] = { (uint8_t)((len >> 8) & 0xFF), (uint8_t)(len & 0xFF) };
        [out appendBytes:&b1 length:1];
        [out appendBytes:ext length:2];
    } else {
        uint8_t b1 = (uint8_t)(maskBit | 127);
        uint64_t l64 = (uint64_t)len;
        uint8_t ext[8];
        for (int i = 7; i >= 0; i--) {
            ext[i] = (uint8_t)(l64 & 0xFF);
            l64 >>= 8;
        }
        [out appendBytes:&b1 length:1];
        [out appendBytes:ext length:8];
    }

    if (mask) {
        uint8_t maskKey[4];
        for (int i = 0; i < 4; i++) {
            maskKey[i] = (uint8_t)(arc4random() & 0xFF);
        }
        [out appendBytes:maskKey length:4];
        if (len > 0) {
            const uint8_t *src = (const uint8_t *)payload.bytes;
            NSMutableData *masked = [NSMutableData dataWithLength:len];
            uint8_t *dst = (uint8_t *)masked.mutableBytes;
            for (NSUInteger i = 0; i < len; i++) {
                dst[i] = src[i] ^ maskKey[i & 3];
            }
            [out appendData:masked];
        }
    } else if (len > 0) {
        [out appendData:payload];
    }
    return out;
}

BOOL SHWebSocketDecodeFrame(const uint8_t *bytes, NSUInteger length, SHWSFrameInfo *outInfo, NSData **outPayload) {
    if (outInfo) memset(outInfo, 0, sizeof(*outInfo));
    if (outPayload) *outPayload = nil;
    if (!bytes || length < 2) return NO;

    BOOL fin = (bytes[0] & 0x80) != 0;
    uint8_t opcode = bytes[0] & 0x0F;
    BOOL masked = (bytes[1] & 0x80) != 0;
    uint64_t plen = bytes[1] & 0x7F;
    NSUInteger offset = 2;

    if (plen == 126) {
        if (length < offset + 2) return NO;
        plen = ((uint64_t)bytes[offset] << 8) | (uint64_t)bytes[offset + 1];
        offset += 2;
    } else if (plen == 127) {
        if (length < offset + 8) return NO;
        plen = 0;
        for (int i = 0; i < 8; i++) {
            plen = (plen << 8) | (uint64_t)bytes[offset + i];
        }
        offset += 8;
    }

    uint8_t maskKey[4] = {0, 0, 0, 0};
    if (masked) {
        if (length < offset + 4) return NO;
        memcpy(maskKey, bytes + offset, 4);
        offset += 4;
    }

    if (plen > (uint64_t)(length - offset)) return NO;

    if (outInfo) {
        outInfo->complete = YES;
        outInfo->fin = fin;
        outInfo->opcode = opcode;
        outInfo->masked = masked;
        outInfo->headerLength = offset;
        outInfo->payloadLength = (NSUInteger)plen;
        outInfo->totalLength = offset + (NSUInteger)plen;
    }

    if (outPayload) {
        if (plen == 0) {
            *outPayload = [NSData data];
        } else if (!masked) {
            *outPayload = [NSData dataWithBytes:bytes + offset length:(NSUInteger)plen];
        } else {
            NSMutableData *unmasked = [NSMutableData dataWithLength:(NSUInteger)plen];
            uint8_t *dst = (uint8_t *)unmasked.mutableBytes;
            const uint8_t *src = bytes + offset;
            for (NSUInteger i = 0; i < (NSUInteger)plen; i++) {
                dst[i] = src[i] ^ maskKey[i & 3];
            }
            *outPayload = unmasked;
        }
    }
    return YES;
}

@interface SHWebSocket () <NSStreamDelegate>
@property (nonatomic, strong) NSURL *url;
@property (nonatomic, strong) NSArray *pinnedAnchors;
@property (nonatomic, strong) NSInputStream *inputStream;
@property (nonatomic, strong) NSOutputStream *outputStream;
@property (nonatomic, strong) NSMutableData *readBuffer;
@property (nonatomic, strong) NSMutableData *writeBuffer;
@property (nonatomic, copy) NSString *expectedAccept;
@property (nonatomic, assign) BOOL tlsVerified;
@property (nonatomic, assign) BOOL handshakeSent;
@property (nonatomic, assign) BOOL handshakeDone;
@property (nonatomic, assign) BOOL closed;
@end

@implementation SHWebSocket

- (instancetype)initWithURL:(NSURL *)url pinnedAnchors:(NSArray *)anchors {
    self = [super init];
    if (self) {
        _url = url;
        _pinnedAnchors = [anchors copy];
        _readBuffer = [NSMutableData data];
        _writeBuffer = [NSMutableData data];
    }
    return self;
}

- (BOOL)isOpen {
    return self.handshakeDone && !self.closed;
}

- (void)connect {
    if (self.inputStream || self.closed) return;
    NSString *host = self.url.host;
    BOOL useTLS = [self.url.scheme.lowercaseString isEqualToString:@"wss"] ||
                  [self.url.scheme.lowercaseString isEqualToString:@"https"];
    UInt32 port = self.url.port ? [self.url.port unsignedIntValue] : (useTLS ? 443 : 80);

    CFReadStreamRef readRef = NULL;
    CFWriteStreamRef writeRef = NULL;
    CFStreamCreatePairWithSocketToHost(kCFAllocatorDefault, (__bridge CFStringRef)host, port, &readRef, &writeRef);
    if (!readRef || !writeRef) {
        if (readRef) CFRelease(readRef);
        if (writeRef) CFRelease(writeRef);
        [self failWithMessage:@"Could not create socket streams"];
        return;
    }

    self.inputStream = (__bridge_transfer NSInputStream *)readRef;
    self.outputStream = (__bridge_transfer NSOutputStream *)writeRef;
    self.inputStream.delegate = self;
    self.outputStream.delegate = self;

    if (useTLS) {
        NSDictionary *sslSettings = @{
            (__bridge NSString *)kCFStreamSSLLevel: (__bridge NSString *)kCFStreamSocketSecurityLevelNegotiatedSSL,
            (__bridge NSString *)kCFStreamSSLValidatesCertificateChain: @NO,
            (__bridge NSString *)kCFStreamSSLPeerName: host
        };
        [self.inputStream setProperty:sslSettings forKey:(__bridge NSString *)kCFStreamPropertySSLSettings];
        [self.outputStream setProperty:sslSettings forKey:(__bridge NSString *)kCFStreamPropertySSLSettings];
        self.tlsVerified = NO;
    } else {
        self.tlsVerified = YES;
    }

    [self.inputStream scheduleInRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
    [self.outputStream scheduleInRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
    [self.inputStream open];
    [self.outputStream open];
}

- (BOOL)verifyTLSForStream:(NSStream *)stream {
    if (self.tlsVerified) return YES;
    SecTrustRef trust = (__bridge SecTrustRef)[stream propertyForKey:(__bridge NSString *)kCFStreamPropertySSLPeerTrust];
    if (!trust) return NO;

    if (self.pinnedAnchors.count > 0) {
        SecTrustSetAnchorCertificates(trust, (__bridge CFArrayRef)self.pinnedAnchors);
        SecTrustSetAnchorCertificatesOnly(trust, false);
    }
#if TARGET_OS_IPHONE
    SecTrustResultType result = kSecTrustResultInvalid;
    OSStatus status = SecTrustEvaluate(trust, &result);
    if (status == errSecSuccess && (result == kSecTrustResultUnspecified || result == kSecTrustResultProceed)) {
#else
    if (SecTrustEvaluateWithError(trust, NULL)) {
#endif
        self.tlsVerified = YES;
        return YES;
    }
    [self failWithMessage:@"TLS certificate verification failed"];
    return NO;
}

- (void)sendHandshakeIfNeeded {
    if (self.handshakeSent) return;
    self.handshakeSent = YES;

    uint8_t nonce[16];
    for (int i = 0; i < 16; i++) nonce[i] = (uint8_t)(arc4random() & 0xFF);
    NSString *wsKey = [[NSData dataWithBytes:nonce length:16] base64EncodedStringWithOptions:0];
    self.expectedAccept = SHWebSocketComputeAcceptKey(wsKey);

    NSString *path = self.url.path.length > 0 ? self.url.path : @"/";
    if (self.url.query.length > 0) {
        path = [NSString stringWithFormat:@"%@?%@", path, self.url.query];
    }
    NSString *hostHeader = self.url.port ?
        [NSString stringWithFormat:@"%@:%@", self.url.host, self.url.port] : self.url.host;

    NSString *req = [NSString stringWithFormat:
        @"GET %@ HTTP/1.1\r\n"
         "Host: %@\r\n"
         "Upgrade: websocket\r\n"
         "Connection: Upgrade\r\n"
         "Sec-WebSocket-Key: %@\r\n"
         "Sec-WebSocket-Version: 13\r\n"
         "Origin: https://christmascanvas.spleckt.com\r\n"
         "User-Agent: StarlightHill-iPad/1.0\r\n\r\n",
        path, hostHeader, wsKey];
    [self queueWriteData:[req dataUsingEncoding:NSUTF8StringEncoding]];
}

- (void)queueWriteData:(NSData *)data {
    if (self.closed || data.length == 0) return;
    [self.writeBuffer appendData:data];
    [self flushWriteBuffer];
}

- (void)flushWriteBuffer {
    if (self.closed || self.writeBuffer.length == 0 || !self.outputStream.hasSpaceAvailable) return;
    NSInteger written = [self.outputStream write:self.writeBuffer.bytes maxLength:self.writeBuffer.length];
    if (written > 0) {
        [self.writeBuffer replaceBytesInRange:NSMakeRange(0, (NSUInteger)written) withBytes:NULL length:0];
    } else if (written < 0) {
        [self failWithMessage:@"Socket write failed"];
    }
}

- (void)sendText:(NSString *)text {
    if (!self.isOpen || !text) return;
    NSData *payload = [text dataUsingEncoding:NSUTF8StringEncoding];
    [self queueWriteData:SHWebSocketEncodeFrame(SHWSOpcodeText, payload, YES)];
}

- (void)sendPing:(NSData *)payload {
    if (!self.isOpen) return;
    [self queueWriteData:SHWebSocketEncodeFrame(SHWSOpcodePing, payload ?: [NSData data], YES)];
}

- (void)close {
    if (self.closed) return;
    if (self.isOpen) {
        uint8_t code[2] = { 0x03, 0xE8 }; /* 1000 normal closure */
        [self queueWriteData:SHWebSocketEncodeFrame(SHWSOpcodeClose, [NSData dataWithBytes:code length:2], YES)];
    }
    [self teardown];
}

- (void)teardown {
    self.closed = YES;
    self.handshakeDone = NO;
    if (self.inputStream) {
        self.inputStream.delegate = nil;
        [self.inputStream removeFromRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
        [self.inputStream close];
        self.inputStream = nil;
    }
    if (self.outputStream) {
        self.outputStream.delegate = nil;
        [self.outputStream removeFromRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
        [self.outputStream close];
        self.outputStream = nil;
    }
}

- (void)failWithMessage:(NSString *)msg {
    if (self.closed) return;
    [self teardown];
    NSError *err = [NSError errorWithDomain:@"SHWebSocket" code:-1 userInfo:@{NSLocalizedDescriptionKey: msg ?: @"WebSocket error"}];
    if ([self.delegate respondsToSelector:@selector(webSocket:didFailWithError:)]) {
        [self.delegate webSocket:self didFailWithError:err];
    }
}

- (void)processIncomingBytes {
    if (!self.handshakeDone) {
        NSData *sep = [@"\r\n\r\n" dataUsingEncoding:NSUTF8StringEncoding];
        NSRange rng = [self.readBuffer rangeOfData:sep options:0 range:NSMakeRange(0, self.readBuffer.length)];
        if (rng.location == NSNotFound) return;

        NSData *hdrData = [self.readBuffer subdataWithRange:NSMakeRange(0, rng.location)];
        NSString *hdr = [[NSString alloc] initWithData:hdrData encoding:NSUTF8StringEncoding] ?: @"";
        [self.readBuffer replaceBytesInRange:NSMakeRange(0, rng.location + rng.length) withBytes:NULL length:0];

        if (![hdr containsString:@" 101 "] || ![hdr.lowercaseString containsString:@"upgrade"]) {
            [self failWithMessage:@"WebSocket upgrade rejected"];
            return;
        }
        if (self.expectedAccept.length > 0 && ![hdr containsString:self.expectedAccept]) {
            [self failWithMessage:@"Invalid Sec-WebSocket-Accept header"];
            return;
        }
        self.handshakeDone = YES;
        if ([self.delegate respondsToSelector:@selector(webSocketDidOpen:)]) {
            [self.delegate webSocketDidOpen:self];
        }
    }

    while (self.readBuffer.length >= 2 && !self.closed) {
        SHWSFrameInfo info;
        NSData *payload = nil;
        if (!SHWebSocketDecodeFrame(self.readBuffer.bytes, self.readBuffer.length, &info, &payload)) {
            break;
        }
        [self.readBuffer replaceBytesInRange:NSMakeRange(0, info.totalLength) withBytes:NULL length:0];

        if (info.opcode == SHWSOpcodeText) {
            NSString *text = [[NSString alloc] initWithData:payload encoding:NSUTF8StringEncoding];
            if (text && [self.delegate respondsToSelector:@selector(webSocket:didReceiveText:)]) {
                [self.delegate webSocket:self didReceiveText:text];
            }
        } else if (info.opcode == SHWSOpcodePing) {
            [self queueWriteData:SHWebSocketEncodeFrame(SHWSOpcodePong, payload, YES)];
        } else if (info.opcode == SHWSOpcodeClose) {
            NSInteger code = 1000;
            if (payload.length >= 2) {
                const uint8_t *p = payload.bytes;
                code = ((NSInteger)p[0] << 8) | p[1];
            }
            [self teardown];
            if ([self.delegate respondsToSelector:@selector(webSocket:didCloseWithCode:reason:)]) {
                [self.delegate webSocket:self didCloseWithCode:code reason:@"Server closed"];
            }
            break;
        }
    }
}

- (void)stream:(NSStream *)aStream handleEvent:(NSStreamEvent)eventCode {
    if (self.closed) return;
    switch (eventCode) {
        case NSStreamEventHasSpaceAvailable:
            if (aStream == self.outputStream) {
                if (![self verifyTLSForStream:aStream]) return;
                [self sendHandshakeIfNeeded];
                [self flushWriteBuffer];
            }
            break;
        case NSStreamEventHasBytesAvailable:
            if (aStream == self.inputStream) {
                if (![self verifyTLSForStream:aStream]) return;
                uint8_t buf[4096];
                NSInteger n = [self.inputStream read:buf maxLength:sizeof(buf)];
                if (n > 0) {
                    [self.readBuffer appendBytes:buf length:(NSUInteger)n];
                    [self processIncomingBytes];
                } else if (n < 0) {
                    [self failWithMessage:@"Socket read error"];
                }
            }
            break;
        case NSStreamEventErrorOccurred:
            [self failWithMessage:aStream.streamError.localizedDescription ?: @"Stream error"];
            break;
        case NSStreamEventEndEncountered:
            [self teardown];
            if ([self.delegate respondsToSelector:@selector(webSocket:didCloseWithCode:reason:)]) {
                [self.delegate webSocket:self didCloseWithCode:1006 reason:@"Connection closed"];
            }
            break;
        default:
            break;
    }
}

@end
