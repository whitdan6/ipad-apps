#import "ELM327Client.h"

/*
  Wi-Fi ELM327 TCP (typically 192.168.0.10:35000) on jailbroken iOS 9.3.5.
  Polls SAE Mode 01 + GM Mode 22 DIDs on hybrid node 7E4 (response 7EC).
  Read-only — no remote start / SW-CAN writes.
 */

typedef NS_ENUM(NSInteger, ELMPhase) {
    ELMPhaseIdle = 0,
    ELMPhaseConnecting,
    ELMPhaseInit,
    ELMPhaseReady,
};

@interface ELM327Client () <NSStreamDelegate>
@property (nonatomic, strong) NSInputStream *inputStream;
@property (nonatomic, strong) NSOutputStream *outputStream;
@property (nonatomic, strong) NSMutableString *rxBuffer;
@property (nonatomic, strong) NSMutableArray *pendingCommands;
@property (nonatomic, copy) NSString *awaitingCommand;
@property (nonatomic, assign) ELMPhase phase;
@property (nonatomic, assign) BOOL connected;
@property (nonatomic, strong) NSTimer *pollTimer;
@property (nonatomic, assign) NSInteger pollIndex;
@property (nonatomic, strong) NSMutableDictionary *metrics;
@property (nonatomic, strong) NSArray *pidCycle;
@property (nonatomic, assign) NSInteger initStep;
@end

@implementation ELM327Client

- (instancetype)init {
    self = [super init];
    if (self) {
        _host = @"192.168.0.10";
        _port = 35000;
        _rxBuffer = [NSMutableString string];
        _pendingCommands = [NSMutableArray array];
        _metrics = [NSMutableDictionary dictionary];
        /*
          Cycle mixes functional Mode 01 (default header) with Volt Mode 22 on 7E4.
          ATSH… commands are not PIDs — they just retarget the next request.
          Sources: OVMS vehicle_voltampera, Pelican/OBDb, gm-volt Torque CSVs.
         */
        _pidCycle = @[
            @"ATSH7DF",   // functional broadcast for SAE Mode 01
            @"010C",      // RPM
            @"010D",      // speed
            @"0105",      // coolant
            @"012F",      // fuel %
            @"0142",      // 12V module V
            @"015B",      // hybrid remaining (if ECU implements)
            @"019A",      // enhanced HEV mode / batt (Gen2 / late; may NO DATA)
            @"ATSH7E4",   // Volt hybrid / BECM-facing node
            @"228334",    // displayed HV SOC (dash scale)
            @"2243AF",    // raw HV SOC 16-bit (Gen2-strong; Gen1 may NO DATA)
            @"22005B",    // Mode 22 alias of pack remaining
            @"22432D",    // HV pack voltage
            @"22434F",    // HV pack temperature
            @"2241A6",    // EV range remaining
            @"ATSH7E7",   // HV battery ECU
            @"2240D4",    // HV pack current
        ];
        _phase = ELMPhaseIdle;
    }
    return self;
}

- (void)dealloc {
    [self disconnect];
}

- (void)notifyStatus:(NSString *)status {
    id<ELM327ClientDelegate> d = self.delegate;
    if ([d respondsToSelector:@selector(elmClient:didChangeStatus:connected:)]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [d elmClient:self didChangeStatus:status connected:self.connected];
        });
    }
}

- (void)notifyError:(NSString *)message {
    id<ELM327ClientDelegate> d = self.delegate;
    if ([d respondsToSelector:@selector(elmClient:didFailWithError:)]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [d elmClient:self didFailWithError:message];
        });
    }
}

- (void)notifyMetrics {
    NSDictionary *snap = [self.metrics copy];
    id<ELM327ClientDelegate> d = self.delegate;
    if ([d respondsToSelector:@selector(elmClient:didUpdateMetrics:)]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [d elmClient:self didUpdateMetrics:snap];
        });
    }
}

- (void)connect {
    if (self.phase == ELMPhaseConnecting || self.phase == ELMPhaseInit || self.phase == ELMPhaseReady) {
        return;
    }
    [self disconnect];
    self.phase = ELMPhaseConnecting;
    self.connected = NO;
    [self.rxBuffer setString:@""];
    [self.pendingCommands removeAllObjects];
    self.awaitingCommand = nil;
    [self notifyStatus:[NSString stringWithFormat:@"Connecting %@:%ld…", self.host, (long)self.port]];

    CFReadStreamRef readStream = NULL;
    CFWriteStreamRef writeStream = NULL;
    CFStreamCreatePairWithSocketToHost(NULL, (__bridge CFStringRef)self.host, (UInt32)self.port, &readStream, &writeStream);
    if (!readStream || !writeStream) {
        self.phase = ELMPhaseIdle;
        [self notifyError:@"Could not open TCP streams to adapter"];
        [self notifyStatus:@"Disconnected"];
        return;
    }

    self.inputStream = (__bridge_transfer NSInputStream *)readStream;
    self.outputStream = (__bridge_transfer NSOutputStream *)writeStream;
    self.inputStream.delegate = self;
    self.outputStream.delegate = self;
    [self.inputStream scheduleInRunLoop:[NSRunLoop mainRunLoop] forMode:NSDefaultRunLoopMode];
    [self.outputStream scheduleInRunLoop:[NSRunLoop mainRunLoop] forMode:NSDefaultRunLoopMode];
    [self.inputStream open];
    [self.outputStream open];
}

- (void)disconnect {
    [self stopPolling];
    self.phase = ELMPhaseIdle;
    self.connected = NO;
    self.awaitingCommand = nil;
    [self.pendingCommands removeAllObjects];

    if (self.inputStream) {
        [self.inputStream close];
        [self.inputStream removeFromRunLoop:[NSRunLoop mainRunLoop] forMode:NSDefaultRunLoopMode];
        self.inputStream.delegate = nil;
        self.inputStream = nil;
    }
    if (self.outputStream) {
        [self.outputStream close];
        [self.outputStream removeFromRunLoop:[NSRunLoop mainRunLoop] forMode:NSDefaultRunLoopMode];
        self.outputStream.delegate = nil;
        self.outputStream = nil;
    }
    [self notifyStatus:@"Disconnected"];
}

- (void)beginInit {
    self.phase = ELMPhaseInit;
    self.initStep = 0;
    self.connected = YES;
    [self notifyStatus:@"Initializing ELM327 (CAN)…"];
    // Quiet ASCII; ISO 15765-4 CAN 11-bit 500 kbps (GM HS-CAN at OBD)
    NSArray *initCmds = @[ @"ATZ", @"ATE0", @"ATL0", @"ATS0", @"ATH0", @"ATSP6", @"ATCAF1", @"ATSH7DF" ];
    for (NSString *cmd in initCmds) {
        [self.pendingCommands addObject:cmd];
    }
    [self sendNextIfIdle];
}

- (void)sendNextIfIdle {
    if (self.awaitingCommand.length > 0) return;
    if (self.pendingCommands.count == 0) {
        if (self.phase == ELMPhaseInit) {
            self.phase = ELMPhaseReady;
            [self notifyStatus:@"Connected — polling Volt PIDs"];
            [self startPolling];
        }
        return;
    }
    NSString *cmd = self.pendingCommands.firstObject;
    [self.pendingCommands removeObjectAtIndex:0];
    [self sendCommand:cmd];
}

- (void)sendCommand:(NSString *)cmd {
    if (!self.outputStream || self.outputStream.streamStatus != NSStreamStatusOpen) {
        [self notifyError:@"Adapter stream not open"];
        return;
    }
    self.awaitingCommand = cmd;
    NSString *line = [cmd stringByAppendingString:@"\r"];
    NSData *data = [line dataUsingEncoding:NSASCIIStringEncoding];
    NSInteger written = [self.outputStream write:data.bytes maxLength:data.length];
    if (written < 0) {
        self.awaitingCommand = nil;
        [self notifyError:@"Write to adapter failed"];
        [self disconnect];
    }
}

- (void)startPolling {
    [self.pollTimer invalidate];
    self.pollIndex = 0;
    self.pollTimer = [NSTimer scheduledTimerWithTimeInterval:0.28
                                                      target:self
                                                    selector:@selector(pollTick)
                                                    userInfo:nil
                                                     repeats:YES];
}

- (void)stopPolling {
    [self.pollTimer invalidate];
    self.pollTimer = nil;
}

- (void)pollTick {
    if (self.phase != ELMPhaseReady) return;
    if (self.awaitingCommand.length > 0 || self.pendingCommands.count > 0) return;
    if (self.pidCycle.count == 0) return;
    NSString *pid = self.pidCycle[self.pollIndex % self.pidCycle.count];
    self.pollIndex++;
    [self.pendingCommands addObject:pid];
    [self sendNextIfIdle];
}

#pragma mark - Stream

- (void)stream:(NSStream *)aStream handleEvent:(NSStreamEvent)eventCode {
    switch (eventCode) {
        case NSStreamEventOpenCompleted:
            if (aStream == self.outputStream && self.phase == ELMPhaseConnecting) {
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    if (self.phase == ELMPhaseConnecting) {
                        [self beginInit];
                    }
                });
            }
            break;
        case NSStreamEventHasBytesAvailable:
            if (aStream == self.inputStream) {
                [self readAvailable];
            }
            break;
        case NSStreamEventErrorOccurred: {
            NSError *err = aStream.streamError;
            NSString *msg = err.localizedDescription ?: @"Stream error";
            [self notifyError:msg];
            [self disconnect];
            break;
        }
        case NSStreamEventEndEncountered:
            [self notifyError:@"Adapter closed connection"];
            [self disconnect];
            break;
        default:
            break;
    }
}

- (void)readAvailable {
    uint8_t buf[512];
    while (self.inputStream.hasBytesAvailable) {
        NSInteger n = [self.inputStream read:buf maxLength:sizeof(buf)];
        if (n <= 0) break;
        NSString *chunk = [[NSString alloc] initWithBytes:buf length:(NSUInteger)n encoding:NSASCIIStringEncoding];
        if (!chunk) continue;
        [self.rxBuffer appendString:chunk];
    }
    [self consumeResponses];
}

- (void)consumeResponses {
    while (YES) {
        NSRange gt = [self.rxBuffer rangeOfString:@">"];
        if (gt.location == NSNotFound) break;
        NSString *resp = [self.rxBuffer substringToIndex:gt.location];
        [self.rxBuffer deleteCharactersInRange:NSMakeRange(0, gt.location + 1)];
        [self handleResponse:resp forCommand:self.awaitingCommand];
        self.awaitingCommand = nil;
        [self sendNextIfIdle];
    }
}

- (NSString *)normalizeHex:(NSString *)raw {
    NSMutableString *out = [NSMutableString string];
    for (NSUInteger i = 0; i < raw.length; i++) {
        unichar c = [raw characterAtIndex:i];
        if ((c >= '0' && c <= '9') || (c >= 'A' && c <= 'F') || (c >= 'a' && c <= 'f')) {
            [out appendFormat:@"%C", (unichar)toupper(c)];
        }
    }
    return out;
}

- (unsigned int)byteAt:(NSString *)hex offset:(NSUInteger)off {
    if (hex.length < off + 2) return 0;
    unsigned int v = 0;
    [[NSScanner scannerWithString:[hex substringWithRange:NSMakeRange(off, 2)]] scanHexInt:&v];
    return v;
}

- (void)updateDriveHint {
    NSNumber *rpmN = self.metrics[@"rpm"];
    NSNumber *spdN = self.metrics[@"speed_kph"];
    NSString *mode = self.metrics[@"hev_mode"];
    if (mode.length > 0) {
        self.metrics[@"drive_hint"] = mode;
        return;
    }
    if (rpmN && spdN) {
        if (rpmN.doubleValue < 50.0 && spdN.doubleValue > 1.0) {
            self.metrics[@"drive_hint"] = @"Likely EV / engine off";
        } else if (rpmN.doubleValue >= 50.0) {
            self.metrics[@"drive_hint"] = @"Engine spinning";
        } else {
            self.metrics[@"drive_hint"] = @"Idle / stopped";
        }
    }
}

- (void)handleResponse:(NSString *)resp forCommand:(NSString *)cmd {
    if (cmd.length == 0) return;

    if ([cmd hasPrefix:@"AT"]) {
        self.initStep++;
        return;
    }

    NSString *upper = [resp uppercaseString];
    if ([upper rangeOfString:@"NO DATA"].location != NSNotFound ||
        [upper rangeOfString:@"UNABLE"].location != NSNotFound ||
        [upper rangeOfString:@"ERROR"].location != NSNotFound ||
        [upper rangeOfString:@"STOPPED"].location != NSNotFound ||
        [upper rangeOfString:@"?"].location != NSNotFound) {
        return;
    }

    NSString *hex = [self normalizeHex:resp];
    if (hex.length < 4) return;

    // Mode 01 → 41 XX …
    if ([hex hasPrefix:@"41"] && hex.length >= 6) {
        NSString *pid = [hex substringWithRange:NSMakeRange(2, 2)];
        NSString *dataHex = [hex substringFromIndex:4];
        unsigned int b0 = [self byteAt:dataHex offset:0];
        unsigned int b1 = [self byteAt:dataHex offset:2];

        if ([pid isEqualToString:@"0C"] && dataHex.length >= 4) {
            self.metrics[@"rpm"] = @(((b0 * 256.0) + b1) / 4.0);
        } else if ([pid isEqualToString:@"0D"]) {
            self.metrics[@"speed_kph"] = @(b0);
            self.metrics[@"speed_mph"] = @(b0 * 0.621371);
        } else if ([pid isEqualToString:@"05"]) {
            self.metrics[@"coolant_c"] = @((NSInteger)b0 - 40);
            self.metrics[@"coolant_f"] = @(((NSInteger)b0 - 40) * 9 / 5 + 32);
        } else if ([pid isEqualToString:@"2F"]) {
            self.metrics[@"fuel_pct"] = @(b0 * 100.0 / 255.0);
        } else if ([pid isEqualToString:@"42"] && dataHex.length >= 4) {
            self.metrics[@"module_v"] = @(((b0 * 256.0) + b1) / 1000.0);
        } else if ([pid isEqualToString:@"5B"]) {
            self.metrics[@"soc_pct"] = @(b0 * 100.0 / 255.0);
            self.metrics[@"soc_source"] = @"01 5B";
        } else if ([pid isEqualToString:@"9A"] && dataHex.length >= 4) {
            // SAE J1979 enhanced HEV vehicle charging state lives in bits of this PID on late models.
            // Prefer Mode 22 SOC; only stash a coarse mode nibble when present.
            unsigned int word = (b0 << 8) | b1;
            unsigned int bits = (word >> 2) & 0x3; // bits 13-14 of first 16 bits (Pelican layout varies by year)
            NSString *name = nil;
            if (bits == 0) name = @"Charge sustaining";
            else if (bits == 1) name = @"Charge depleting (EV)";
            else if (bits == 2) name = @"Charge increasing";
            if (name) self.metrics[@"hev_mode"] = name;
        }
        [self updateDriveHint];
        [self notifyMetrics];
        return;
    }

    // Mode 22 → 62 AABB data…
    if ([hex hasPrefix:@"62"] && hex.length >= 6) {
        NSString *did = [hex substringWithRange:NSMakeRange(2, 4)];
        NSString *dataHex = [hex substringFromIndex:6];
        unsigned int b0 = [self byteAt:dataHex offset:0];
        unsigned int b1 = [self byteAt:dataHex offset:2];
        unsigned int u16 = (b0 << 8) | b1;
        int16_t s16 = (int16_t)u16;

        if ([did isEqualToString:@"8334"] && dataHex.length >= 2) {
            // Displayed dash SOC (OVMS / Pelican): A * 100 / 255
            double pct = b0 * 100.0 / 255.0;
            self.metrics[@"soc_pct"] = @(pct);
            self.metrics[@"soc_display_pct"] = @(pct);
            self.metrics[@"soc_source"] = @"22 8334";
        } else if ([did isEqualToString:@"43AF"] && dataHex.length >= 4) {
            double pct = u16 * 100.0 / 65535.0;
            self.metrics[@"soc_raw_pct"] = @(pct);
            // Prefer displayed for big SOC tile if we already have it; else use raw
            if (!self.metrics[@"soc_display_pct"]) {
                self.metrics[@"soc_pct"] = @(pct);
                self.metrics[@"soc_source"] = @"22 43AF";
            }
        } else if ([did isEqualToString:@"005B"] && dataHex.length >= 2) {
            if (!self.metrics[@"soc_display_pct"] && !self.metrics[@"soc_raw_pct"]) {
                self.metrics[@"soc_pct"] = @(b0 * 100.0 / 255.0);
                self.metrics[@"soc_source"] = @"22 005B";
            }
        } else if ([did isEqualToString:@"432D"] && dataHex.length >= 4) {
            // Pack V = raw * 0.52 (OVMS / Pelican)
            self.metrics[@"hv_pack_v"] = @(u16 * 0.52);
        } else if ([did isEqualToString:@"40D4"] && dataHex.length >= 4) {
            // BECM charge-positive; show signed A with OVMS /20 scale
            self.metrics[@"hv_pack_a"] = @(-(double)s16 / 20.0);
        } else if ([did isEqualToString:@"434F"] && dataHex.length >= 2) {
            NSInteger c = (NSInteger)b0 - 40;
            self.metrics[@"hv_temp_c"] = @(c);
            self.metrics[@"hv_temp_f"] = @(c * 9 / 5 + 32);
        } else if ([did isEqualToString:@"41A6"] && dataHex.length >= 4) {
            double km = u16 / 64.0;
            self.metrics[@"ev_range_km"] = @(km);
            self.metrics[@"ev_range_mi"] = @(km * 0.621371);
        }

        [self updateDriveHint];
        [self notifyMetrics];
    }
}

@end
