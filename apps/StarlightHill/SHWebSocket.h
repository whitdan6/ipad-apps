#import <Foundation/Foundation.h>

typedef NS_ENUM(uint8_t, SHWSOpcode) {
    SHWSOpcodeContinuation = 0x0,
    SHWSOpcodeText         = 0x1,
    SHWSOpcodeBinary       = 0x2,
    SHWSOpcodeClose        = 0x8,
    SHWSOpcodePing         = 0x9,
    SHWSOpcodePong         = 0xA
};

typedef struct {
    BOOL complete;
    BOOL fin;
    uint8_t opcode;
    BOOL masked;
    NSUInteger headerLength;
    NSUInteger payloadLength;
    NSUInteger totalLength;
} SHWSFrameInfo;

/* Pure RFC 6455 framing helpers (unit-tested on host + used on device) */
NSData *SHWebSocketEncodeFrame(SHWSOpcode opcode, NSData *payload, BOOL mask);
BOOL SHWebSocketDecodeFrame(const uint8_t *bytes, NSUInteger length, SHWSFrameInfo *outInfo, NSData **outPayload);
NSString *SHWebSocketComputeAcceptKey(NSString *secWebSocketKey);

@class SHWebSocket;

@protocol SHWebSocketDelegate <NSObject>
@optional
- (void)webSocketDidOpen:(SHWebSocket *)ws;
- (void)webSocket:(SHWebSocket *)ws didReceiveText:(NSString *)text;
- (void)webSocket:(SHWebSocket *)ws didCloseWithCode:(NSInteger)code reason:(NSString *)reason;
- (void)webSocket:(SHWebSocket *)ws didFailWithError:(NSError *)error;
@end

@interface SHWebSocket : NSObject

@property (nonatomic, weak) id<SHWebSocketDelegate> delegate;
@property (nonatomic, readonly) BOOL isOpen;

- (instancetype)initWithURL:(NSURL *)url pinnedAnchors:(NSArray *)anchors;
- (void)connect;
- (void)sendText:(NSString *)text;
- (void)sendPing:(NSData *)payload;
- (void)close;

@end
