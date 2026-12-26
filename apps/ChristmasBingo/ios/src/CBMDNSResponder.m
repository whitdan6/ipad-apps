#import "CBMDNSResponder.h"
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <unistd.h>
#include <string.h>

@interface CBMDNSResponder ()
@property (nonatomic, assign) int sockFD;
@property (nonatomic, assign) BOOL running;
@property (nonatomic, copy) NSString *ipAddress;
@property (nonatomic, strong) dispatch_queue_t queue;
@end

@implementation CBMDNSResponder

- (instancetype)initWithHostname:(NSString *)hostname ipAddress:(NSString *)ipAddress {
    self = [super init];
    if (self) {
        _hostname = [[hostname lowercaseString] copy];
        _ipAddress = [ipAddress copy];
        _sockFD = -1;
        _queue = dispatch_queue_create("com.whiting.christmasbingo.mdns", DISPATCH_QUEUE_SERIAL);
    }
    return self;
}

- (BOOL)isRunning {
    return _running;
}

- (void)dealloc {
    [self stop];
}

- (BOOL)start {
    if (_running || !_ipAddress.length || !_hostname.length) return NO;

    struct in_addr targetIP;
    if (inet_pton(AF_INET, _ipAddress.UTF8String, &targetIP) != 1) return NO;

    int fd = socket(AF_INET, SOCK_DGRAM, 0);
    if (fd < 0) return NO;

    int yes = 1;
    setsockopt(fd, SOL_SOCKET, SO_REUSEADDR, &yes, sizeof(yes));
#ifdef SO_REUSEPORT
    setsockopt(fd, SOL_SOCKET, SO_REUSEPORT, &yes, sizeof(yes));
#endif

    struct sockaddr_in addr;
    memset(&addr, 0, sizeof(addr));
    addr.sin_len = sizeof(addr);
    addr.sin_family = AF_INET;
    addr.sin_port = htons(5353);
    addr.sin_addr.s_addr = htonl(INADDR_ANY);

    if (bind(fd, (struct sockaddr *)&addr, sizeof(addr)) < 0) {
        close(fd);
        return NO;
    }

    struct ip_mreq mreq;
    memset(&mreq, 0, sizeof(mreq));
    inet_pton(AF_INET, "224.0.0.251", &mreq.imr_multiaddr);
    mreq.imr_interface.s_addr = htonl(INADDR_ANY);
    setsockopt(fd, IPPROTO_IP, IP_ADD_MEMBERSHIP, &mreq, sizeof(mreq));

    _sockFD = fd;
    _running = YES;

    // Send a gratuitous announcement packet immediately
    [self sendResponseForIP:targetIP queryID:0];

    __weak typeof(self) weakSelf = self;
    dispatch_async(_queue, ^{
        uint8_t buf[1500];
        NSString *want = [NSString stringWithFormat:@"%@.local", weakSelf.hostname];
        while (weakSelf && weakSelf.running) {
            struct sockaddr_in from;
            socklen_t fromLen = sizeof(from);
            ssize_t n = recvfrom(fd, buf, sizeof(buf), 0, (struct sockaddr *)&from, &fromLen);
            if (n < 12) {
                if (!weakSelf || !weakSelf.running) break;
                continue;
            }
            // Only respond to queries (QR == 0)
            if ((buf[2] & 0x80) != 0) continue;
            uint16_t qdcount = (uint16_t)((buf[4] << 8) | buf[5]);
            if (qdcount == 0) continue;

            // Parse first QNAME
            int pos = 12;
            NSMutableArray *labels = [NSMutableArray array];
            while (pos < n) {
                uint8_t len = buf[pos++];
                if (len == 0) break;
                if (len >= 64 || pos + len > n) { labels = nil; break; }
                NSString *lbl = [[NSString alloc] initWithBytes:buf + pos length:len encoding:NSUTF8StringEncoding];
                if (lbl) [labels addObject:[lbl lowercaseString]];
                pos += len;
            }
            if (!labels || labels.count == 0 || pos + 4 > n) continue;
            NSString *qname = [labels componentsJoinedByString:@"."];
            uint16_t qtype = (uint16_t)((buf[pos] << 8) | buf[pos + 1]);
            // Respond to A (1) or ANY (255) queries for "<hostname>.local"
            if ([qname isEqualToString:want] && (qtype == 1 || qtype == 255)) {
                uint16_t qid = (uint16_t)((buf[0] << 8) | buf[1]);
                [weakSelf sendResponseForIP:targetIP queryID:qid];
            }
        }
    });
    return YES;
}

- (void)sendResponseForIP:(struct in_addr)ip queryID:(uint16_t)qid {
    if (_sockFD < 0) return;

    NSMutableData *pkt = [NSMutableData dataWithCapacity:128];
    // DNS Header (12 bytes): Response + Authoritative, 1 Answer
    uint8_t hdr[12] = {
        (uint8_t)(qid >> 8), (uint8_t)(qid & 0xFF),
        0x84, 0x00,
        0x00, 0x00,
        0x00, 0x01,
        0x00, 0x00,
        0x00, 0x00
    };
    [pkt appendBytes:hdr length:12];

    // QNAME: <hostname>.local\0
    NSData *hostData = [_hostname dataUsingEncoding:NSUTF8StringEncoding];
    uint8_t hlen = (uint8_t)hostData.length;
    [pkt appendBytes:&hlen length:1];
    [pkt appendData:hostData];

    uint8_t localPart[] = {5, 'l', 'o', 'c', 'a', 'l', 0};
    [pkt appendBytes:localPart length:sizeof(localPart)];

    // TYPE A (1), CLASS IN + cache-flush (0x8001), TTL 120s, RDLENGTH 4
    uint8_t meta[] = {
        0x00, 0x01,
        0x80, 0x01,
        0x00, 0x00, 0x00, 0x78,
        0x00, 0x04
    };
    [pkt appendBytes:meta length:sizeof(meta)];
    [pkt appendBytes:&ip.s_addr length:4];

    struct sockaddr_in mcast;
    memset(&mcast, 0, sizeof(mcast));
    mcast.sin_len = sizeof(mcast);
    mcast.sin_family = AF_INET;
    mcast.sin_port = htons(5353);
    inet_pton(AF_INET, "224.0.0.251", &mcast.sin_addr);

    sendto(_sockFD, pkt.bytes, pkt.length, 0, (struct sockaddr *)&mcast, sizeof(mcast));
}

- (void)stop {
    _running = NO;
    if (_sockFD >= 0) {
        shutdown(_sockFD, SHUT_RDWR);
        close(_sockFD);
        _sockFD = -1;
    }
}

@end
