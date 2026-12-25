#import "WGHttpServer.h"
#import <JavaScriptCore/JavaScriptCore.h>
#import <AudioToolbox/AudioToolbox.h>
#import <UIKit/UIKit.h>
#import <CoreImage/CoreImage.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <ifaddrs.h>
#include <unistd.h>

@implementation WGHttpServer {
    int _listenFd;
    int _udpFd;
    BOOL _running;
    dispatch_queue_t _acceptQueue;
    dispatch_queue_t _jsQueue;
    dispatch_queue_t _discQueue;
    JSContext *_js;
    NSMutableDictionary *_discoveredHosts;
}

+ (NSString *)localWiFiIPAddress {
    NSString *address = @"127.0.0.1";
    struct ifaddrs *interfaces = NULL;
    if (getifaddrs(&interfaces) == 0) {
        struct ifaddrs *addr = interfaces;
        while (addr != NULL) {
            if (addr->ifa_addr && addr->ifa_addr->sa_family == AF_INET) {
                NSString *name = [NSString stringWithUTF8String:addr->ifa_name];
                if ([name isEqualToString:@"en0"]) {
                    char buf[INET_ADDRSTRLEN];
                    struct sockaddr_in *sin = (struct sockaddr_in *)addr->ifa_addr;
                    if (inet_ntop(AF_INET, &sin->sin_addr, buf, sizeof(buf))) {
                        address = [NSString stringWithUTF8String:buf];
                        break;
                    }
                }
            }
            addr = addr->ifa_next;
        }
        freeifaddrs(interfaces);
    }
    return address;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _listenFd = -1;
        _udpFd = -1;
        _acceptQueue = dispatch_queue_create("com.dwhiting.whitinggames.accept", DISPATCH_QUEUE_CONCURRENT);
        _jsQueue = dispatch_queue_create("com.dwhiting.whitinggames.js", DISPATCH_QUEUE_SERIAL);
        _discQueue = dispatch_queue_create("com.dwhiting.whitinggames.disc", DISPATCH_QUEUE_SERIAL);
        _discoveredHosts = [NSMutableDictionary dictionary];
        [self initJS];
    }
    return self;
}

- (void)initJS {
    dispatch_sync(_jsQueue, ^{
        _js = [[JSContext alloc] init];
        NSString *enginePath = [[NSBundle mainBundle] pathForResource:@"engine" ofType:@"js"];
        if (enginePath) {
            NSString *script = [NSString stringWithContentsOfFile:enginePath encoding:NSUTF8StringEncoding error:nil];
            if (script) {
                [_js evaluateScript:script];
            }
        }
    });
}

- (BOOL)startOnPort:(uint16_t)port {
    if (_running) return YES;
    _port = port;

    _listenFd = socket(AF_INET, SOCK_STREAM, 0);
    if (_listenFd < 0) return NO;

    int yes = 1;
    setsockopt(_listenFd, SOL_SOCKET, SO_REUSEADDR, &yes, sizeof(yes));

    struct sockaddr_in addr;
    memset(&addr, 0, sizeof(addr));
    addr.sin_family = AF_INET;
    addr.sin_addr.s_addr = htonl(INADDR_ANY);
    addr.sin_port = htons(port);

    if (bind(_listenFd, (struct sockaddr *)&addr, sizeof(addr)) < 0) {
        close(_listenFd);
        _listenFd = -1;
        return NO;
    }
    if (listen(_listenFd, 16) < 0) {
        close(_listenFd);
        _listenFd = -1;
        return NO;
    }

    _running = YES;
    dispatch_async(_acceptQueue, ^{
        while (_running && _listenFd >= 0) {
            struct sockaddr_in cli;
            socklen_t cliLen = sizeof(cli);
            int clientFd = accept(_listenFd, (struct sockaddr *)&cli, &cliLen);
            if (clientFd < 0) continue;
            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                [self handleClient:clientFd];
            });
        }
    });

    [self startDiscovery];
    return YES;
}

- (void)startDiscovery {
    _udpFd = socket(AF_INET, SOCK_DGRAM, 0);
    if (_udpFd < 0) return;

    int yes = 1;
    setsockopt(_udpFd, SOL_SOCKET, SO_REUSEADDR, &yes, sizeof(yes));
#ifdef SO_REUSEPORT
    setsockopt(_udpFd, SOL_SOCKET, SO_REUSEPORT, &yes, sizeof(yes));
#endif
    setsockopt(_udpFd, SOL_SOCKET, SO_BROADCAST, &yes, sizeof(yes));

    struct sockaddr_in uaddr;
    memset(&uaddr, 0, sizeof(uaddr));
    uaddr.sin_family = AF_INET;
    uaddr.sin_addr.s_addr = htonl(INADDR_ANY);
    uaddr.sin_port = htons(8086);
    if (bind(_udpFd, (struct sockaddr *)&uaddr, sizeof(uaddr)) < 0) {
        close(_udpFd);
        _udpFd = -1;
        return;
    }

    // UDP listener
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        char buf[4096];
        while (_running && _udpFd >= 0) {
            struct sockaddr_in from;
            socklen_t fromLen = sizeof(from);
            ssize_t n = recvfrom(_udpFd, buf, sizeof(buf) - 1, 0, (struct sockaddr *)&from, &fromLen);
            if (n <= 0) continue;
            buf[n] = '\0';
            NSData *data = [NSData dataWithBytes:buf length:(NSUInteger)n];
            NSDictionary *obj = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
            if ([obj isKindOfClass:[NSDictionary class]] && [obj[@"app"] isEqualToString:@"WhitingGames"] && obj[@"ip"]) {
                NSMutableDictionary *entry = [obj mutableCopy];
                entry[@"lastSeen"] = @([[NSDate date] timeIntervalSince1970]);
                dispatch_async(_discQueue, ^{
                    _discoveredHosts[obj[@"ip"]] = entry;
                });
            }
        }
    });

    // UDP broadcaster every 1.5s when hosting at least 1 room
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        while (_running && _udpFd >= 0) {
            NSString *roomsJson = [self callEngine:@"rpcListRooms" arg:nil];
            NSData *rData = [roomsJson dataUsingEncoding:NSUTF8StringEncoding];
            NSDictionary *rObj = rData ? [NSJSONSerialization JSONObjectWithData:rData options:0 error:nil] : nil;
            NSArray *rooms = rObj[@"rooms"];
            if ([rooms isKindOfClass:[NSArray class]] && rooms.count > 0) {
                NSString *myIp = [WGHttpServer localWiFiIPAddress];
                if (![myIp isEqualToString:@"127.0.0.1"]) {
                    NSDictionary *pkt = @{
                        @"app": @"WhitingGames",
                        @"ip": myIp,
                        @"port": @(_port),
                        @"rooms": rooms
                    };
                    NSData *pktData = [NSJSONSerialization dataWithJSONObject:pkt options:0 error:nil];
                    if (pktData) {
                        struct sockaddr_in baddr;
                        memset(&baddr, 0, sizeof(baddr));
                        baddr.sin_family = AF_INET;
                        baddr.sin_port = htons(8086);
                        baddr.sin_addr.s_addr = inet_addr("255.255.255.255");
                        sendto(_udpFd, pktData.bytes, pktData.length, 0, (struct sockaddr *)&baddr, sizeof(baddr));
                    }
                }
            }
            [NSThread sleepForTimeInterval:1.5];
        }
    });
}

- (void)stop {
    _running = NO;
    if (_listenFd >= 0) {
        close(_listenFd);
        _listenFd = -1;
    }
    if (_udpFd >= 0) {
        close(_udpFd);
        _udpFd = -1;
    }
}

- (void)handleClient:(int)fd {
    struct timeval tv;
    tv.tv_sec = 5;
    tv.tv_usec = 0;
    setsockopt(fd, SOL_SOCKET, SO_RCVTIMEO, &tv, sizeof(tv));

    NSMutableData *buf = [NSMutableData data];
    char tmp[2048];
    NSRange headerEnd = NSMakeRange(NSNotFound, 0);
    while (buf.length < 65536) {
        ssize_t n = recv(fd, tmp, sizeof(tmp), 0);
        if (n <= 0) break;
        [buf appendBytes:tmp length:(NSUInteger)n];
        NSData *sep = [@"\r\n\r\n" dataUsingEncoding:NSUTF8StringEncoding];
        headerEnd = [buf rangeOfData:sep options:0 range:NSMakeRange(0, buf.length)];
        if (headerEnd.location != NSNotFound) break;
    }
    if (headerEnd.location == NSNotFound) {
        close(fd);
        return;
    }

    NSData *headerData = [buf subdataWithRange:NSMakeRange(0, headerEnd.location)];
    NSString *headerStr = [[NSString alloc] initWithData:headerData encoding:NSUTF8StringEncoding];
    NSArray *lines = [headerStr componentsSeparatedByString:@"\r\n"];
    if (lines.count == 0) { close(fd); return; }

    NSArray *reqParts = [lines[0] componentsSeparatedByString:@" "];
    if (reqParts.count < 2) { close(fd); return; }
    NSString *method = reqParts[0];
    NSString *fullPath = reqParts[1];

    NSUInteger contentLength = 0;
    for (NSString *line in lines) {
        if ([line.lowercaseString hasPrefix:@"content-length:"]) {
            contentLength = (NSUInteger)[[line substringFromIndex:15] integerValue];
        }
    }

    NSUInteger bodyStart = headerEnd.location + 4;
    while (buf.length - bodyStart < contentLength && buf.length < 131072) {
        ssize_t n = recv(fd, tmp, sizeof(tmp), 0);
        if (n <= 0) break;
        [buf appendBytes:tmp length:(NSUInteger)n];
    }

    NSData *bodyData = (buf.length > bodyStart) ? [buf subdataWithRange:NSMakeRange(bodyStart, MIN(contentLength, buf.length - bodyStart))] : [NSData data];
    NSString *bodyStr = [[NSString alloc] initWithData:bodyData encoding:NSUTF8StringEncoding] ?: @"{}";

    if ([method isEqualToString:@"OPTIONS"]) {
        [self sendResponse:fd status:@"204 No Content" contentType:@"text/plain" body:[NSData data]];
        close(fd);
        return;
    }

    NSArray *pathQuery = [fullPath componentsSeparatedByString:@"?"];
    NSString *path = pathQuery[0];
    NSString *query = pathQuery.count > 1 ? pathQuery[1] : @"";

    if ([method isEqualToString:@"GET"] && [path isEqualToString:@"/api/info"]) {
        NSString *ip = [WGHttpServer localWiFiIPAddress];
        NSString *json = [NSString stringWithFormat:@"{\"hostIp\":\"%@\",\"port\":%u,\"joinUrl\":\"http://%@:%u/\"}", ip, _port, ip, _port];
        [self sendJson:fd status:@"200 OK" json:json];
    } else if ([method isEqualToString:@"GET"] && [path isEqualToString:@"/api/qr.png"]) {
        NSString *code = @"";
        for (NSString *kv in [query componentsSeparatedByString:@"&"]) {
            if ([kv hasPrefix:@"code="]) {
                code = [[kv substringFromIndex:5] uppercaseString];
            }
        }
        NSString *joinUrl = [NSString stringWithFormat:@"http://%@:%u/", [WGHttpServer localWiFiIPAddress], _port];
        if (code.length == 4) {
            joinUrl = [joinUrl stringByAppendingFormat:@"?code=%@", code];
        }
        __block NSData *png = nil;
        dispatch_sync(dispatch_get_main_queue(), ^{
            png = [self qrPngForString:joinUrl size:240.0];
        });
        if (png.length) {
            [self sendResponse:fd status:@"200 OK" contentType:@"image/png" body:png];
        } else {
            [self sendResponse:fd status:@"500 Internal Server Error" contentType:@"text/plain" body:[@"QR unavailable" dataUsingEncoding:NSUTF8StringEncoding]];
        }
    } else if ([method isEqualToString:@"GET"] && [path isEqualToString:@"/api/notifyTurn"]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            AudioServicesPlaySystemSound(kSystemSoundID_Vibrate);
            AudioServicesPlaySystemSound(1057);
        });
        [self sendJson:fd status:@"200 OK" json:@"{\"ok\":true}"];
    } else if ([method isEqualToString:@"GET"] && [path isEqualToString:@"/api/discover"]) {
        __block NSArray *hosts = @[];
        NSTimeInterval now = [[NSDate date] timeIntervalSince1970];
        dispatch_sync(_discQueue, ^{
            NSMutableArray *active = [NSMutableArray array];
            NSArray *keys = [_discoveredHosts allKeys];
            for (NSString *k in keys) {
                NSDictionary *h = _discoveredHosts[k];
                if (now - [h[@"lastSeen"] doubleValue] < 6.0) {
                    [active addObject:h];
                } else {
                    [_discoveredHosts removeObjectForKey:k];
                }
            }
            hosts = active;
        });
        NSData *jData = [NSJSONSerialization dataWithJSONObject:@{@"ok": @YES, @"hosts": hosts} options:0 error:nil];
        NSString *jStr = jData ? [[NSString alloc] initWithData:jData encoding:NSUTF8StringEncoding] : @"{\"ok\":true,\"hosts\":[]}";
        [self sendJson:fd status:@"200 OK" json:jStr];
    } else if ([method isEqualToString:@"GET"] && [path isEqualToString:@"/api/rooms"]) {
        NSString *res = [self callEngine:@"rpcListRooms" arg:nil];
        [self sendJson:fd status:@"200 OK" json:res];
    } else if ([method isEqualToString:@"GET"] && [path isEqualToString:@"/api/room"]) {
        NSString *code = @"";
        for (NSString *kv in [query componentsSeparatedByString:@"&"]) {
            if ([kv hasPrefix:@"code="]) code = [[kv substringFromIndex:5] uppercaseString];
        }
        NSString *res = [self callEngine:@"rpcGetRoom" arg:code];
        [self sendJson:fd status:@"200 OK" json:res];
    } else if ([method isEqualToString:@"POST"] && [path hasPrefix:@"/api/room/"]) {
        NSString *fn = nil;
        if ([path isEqualToString:@"/api/room/create"]) fn = @"rpcCreateRoom";
        else if ([path isEqualToString:@"/api/room/join"]) fn = @"rpcJoinRoom";
        else if ([path isEqualToString:@"/api/room/start"]) fn = @"rpcStartRoom";
        else if ([path isEqualToString:@"/api/room/event"]) fn = @"rpcApplyEvent";
        else if ([path isEqualToString:@"/api/room/nextRound"]) fn = @"rpcNextRound";
        if (fn) {
            NSString *res = [self callEngine:fn arg:bodyStr];
            [self sendJson:fd status:@"200 OK" json:res];
        } else {
            [self sendJson:fd status:@"404 Not Found" json:@"{\"ok\":false,\"error\":\"Not found\"}"];
        }
    } else if ([method isEqualToString:@"GET"]) {
        NSString *fileName = [path isEqualToString:@"/"] ? @"index.html" : [path stringByReplacingOccurrencesOfString:@"/" withString:@""];
        NSString *ext = [fileName pathExtension];
        NSString *base = [fileName stringByDeletingPathExtension];
        NSString *bundlePath = [[NSBundle mainBundle] pathForResource:base ofType:ext];
        if (bundlePath) {
            NSData *data = [NSData dataWithContentsOfFile:bundlePath];
            NSString *mime = @"application/octet-stream";
            if ([ext isEqualToString:@"html"]) mime = @"text/html; charset=utf-8";
            else if ([ext isEqualToString:@"js"]) mime = @"application/javascript; charset=utf-8";
            else if ([ext isEqualToString:@"css"]) mime = @"text/css; charset=utf-8";
            [self sendResponse:fd status:@"200 OK" contentType:mime body:data];
        } else {
            [self sendResponse:fd status:@"404 Not Found" contentType:@"text/plain" body:[@"Not found" dataUsingEncoding:NSUTF8StringEncoding]];
        }
    } else {
        [self sendResponse:fd status:@"404 Not Found" contentType:@"text/plain" body:[@"Not found" dataUsingEncoding:NSUTF8StringEncoding]];
    }

    close(fd);
}

- (NSData *)qrPngForString:(NSString *)text size:(CGFloat)size {
    NSData *data = [text dataUsingEncoding:NSUTF8StringEncoding];
    CIFilter *filter = [CIFilter filterWithName:@"CIQRCodeGenerator"];
    if (!filter) return nil;
    [filter setValue:data forKey:@"inputMessage"];
    [filter setValue:@"M" forKey:@"inputCorrectionLevel"];
    CIImage *output = filter.outputImage;
    if (!output) return nil;

    CGRect extent = CGRectIntegral(output.extent);
    CGFloat scale = MIN(size / CGRectGetWidth(extent), size / CGRectGetHeight(extent));
    size_t width = (size_t)(CGRectGetWidth(extent) * scale);
    size_t height = (size_t)(CGRectGetHeight(extent) * scale);
    if (width < 1 || height < 1) return nil;

    CGColorSpaceRef cs = CGColorSpaceCreateDeviceGray();
    CGContextRef bitmapRef = CGBitmapContextCreate(NULL, width, height, 8, 0, cs, (CGBitmapInfo)kCGImageAlphaNone);
    CIContext *context = [CIContext contextWithOptions:nil];
    CGImageRef bitmapImage = [context createCGImage:output fromRect:extent];
    CGContextSetInterpolationQuality(bitmapRef, kCGInterpolationNone);
    CGContextScaleCTM(bitmapRef, scale, scale);
    CGContextDrawImage(bitmapRef, extent, bitmapImage);

    CGImageRef scaledImage = CGBitmapContextCreateImage(bitmapRef);
    UIImage *image = [UIImage imageWithCGImage:scaledImage];
    NSData *png = UIImagePNGRepresentation(image);
    CGImageRelease(scaledImage);
    CGImageRelease(bitmapImage);
    CGContextRelease(bitmapRef);
    CGColorSpaceRelease(cs);
    return png;
}

- (NSString *)callEngine:(NSString *)fnName arg:(NSString *)arg {
    __block NSString *result = @"{\"ok\":false,\"error\":\"Engine error\"}";
    dispatch_sync(_jsQueue, ^{
        JSValue *engine = _js[@"WhitingEngine"];
        JSValue *fn = engine[fnName];
        if (fn && ![fn isUndefined]) {
            JSValue *ret = arg ? [fn callWithArguments:@[arg]] : [fn callWithArguments:@[]];
            if (ret && ![ret isUndefined]) {
                result = [ret toString];
            }
        }
    });
    return result;
}

- (void)sendJson:(int)fd status:(NSString *)status json:(NSString *)json {
    NSData *data = [json dataUsingEncoding:NSUTF8StringEncoding];
    [self sendResponse:fd status:status contentType:@"application/json; charset=utf-8" body:data];
}

- (void)sendResponse:(int)fd status:(NSString *)status contentType:(NSString *)ctype body:(NSData *)body {
    NSString *hdr = [NSString stringWithFormat:
        @"HTTP/1.1 %@\r\n"
        @"Content-Type: %@\r\n"
        @"Content-Length: %lu\r\n"
        @"Access-Control-Allow-Origin: *\r\n"
        @"Access-Control-Allow-Headers: Content-Type\r\n"
        @"Cache-Control: no-cache\r\n"
        @"Connection: close\r\n\r\n",
        status, ctype, (unsigned long)body.length];
    NSData *hdrData = [hdr dataUsingEncoding:NSUTF8StringEncoding];
    send(fd, hdrData.bytes, hdrData.length, 0);
    if (body.length > 0) {
        send(fd, body.bytes, body.length, 0);
    }
}

@end
