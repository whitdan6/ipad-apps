#import <Foundation/Foundation.h>
#import <math.h>
#import <stdio.h>
#import "SHCourse.h"
#import "SHPhysics.h"
#import "SHWebSocket.h"
#import "SHMultiplayer.h"

static int g_pass = 0;
static int g_fail = 0;

#define CHECK(cond, msg, ...) do { \
    if (cond) { g_pass++; } \
    else { g_fail++; fprintf(stderr, "FAIL: " msg "\n", ##__VA_ARGS__); } \
} while (0)

static void test_physics(void) {
    SHPlayerState p;
    sh_player_init(&p);
    double startD = p.d;
    SHInput neutral = {0};
    for (int i = 0; i < 120; i++) sh_player_step(&p, &neutral, 1.0 / 60.0);
    CHECK(p.d > startD + 15.0, "Player should descend downhill (d=%.2f)", p.d);
    CHECK(p.speed > 10.0, "Player should gain speed on slope (speed=%.2f)", p.speed);

    double xBefore = p.x;
    SHInput right = { .steer = 0.9 };
    for (int i = 0; i < 60; i++) sh_player_step(&p, &right, 1.0 / 60.0);
    CHECK(p.x > xBefore + 1.5, "Steering right should move +x (before=%.2f after=%.2f)", xBefore, p.x);

    SHInput jump = { .jumpPressed = true };
    sh_player_step(&p, &jump, 1.0 / 60.0);
    CHECK(p.air && p.evtJumped && p.vy > 5.0, "Jump should launch rider airborne");
    BOOL landed = NO;
    for (int i = 0; i < 180; i++) {
        sh_player_step(&p, &neutral, 1.0 / 60.0);
        if (p.evtLanded) { landed = YES; break; }
    }
    CHECK(landed && !p.air, "Rider should land back on snow");

    SHPlayerState peng, tob;
    sh_player_init(&peng); sh_player_set_ride(&peng, SHRidePenguin);
    sh_player_init(&tob);  sh_player_set_ride(&tob, SHRideToboggan);
    peng.x = 0.0; peng.d = 2260.0; peng.y = sh_ground(0, 2260.0); peng.vz = -20.0;
    tob.x  = 0.0; tob.d  = 2260.0; tob.y  = sh_ground(0, 2260.0); tob.vz  = -20.0;
    SHInput tuck = { .tuck = true };
    for (int i = 0; i < 120; i++) {
        sh_player_step(&peng, &tuck, 1.0 / 60.0);
        sh_player_step(&tob, &tuck, 1.0 / 60.0);
    }
    CHECK(peng.speed > tob.speed + 2.0, "Penguin should glide faster on ice (peng=%.2f tob=%.2f)", peng.speed, tob.speed);

    sh_player_start_lift(&p);
    CHECK(p.onLift, "Player should enter chairlift");
    sh_player_step(&p, &neutral, 1.0);
    CHECK(p.onLift && p.liftProgress > 0.0, "Chairlift should advance");
    sh_player_skip_lift(&p);
    CHECK(!p.onLift && p.d < 20.0, "Skip lift should return to summit");
}

static void test_websocket_rfc6455(void) {
    NSString *acc = SHWebSocketComputeAcceptKey(@"dGhlIHNhbXBsZSBub25jZQ==");
    CHECK([acc isEqualToString:@"s3pPLMBiTxaQ9kYGzzhZRbK+xOo="], "RFC 6455 Accept Key mismatch: %s", acc.UTF8String);

    NSData *hello = [@"Hello Starlight Hill!" dataUsingEncoding:NSUTF8StringEncoding];
    NSData *frame = SHWebSocketEncodeFrame(SHWSOpcodeText, hello, YES);
    SHWSFrameInfo info;
    NSData *decoded = nil;
    CHECK(SHWebSocketDecodeFrame(frame.bytes, frame.length, &info, &decoded), "Decode masked short frame");
    CHECK(info.fin && info.opcode == SHWSOpcodeText && info.masked && [decoded isEqualToData:hello], "Masked short frame payload mismatch");
    CHECK(!SHWebSocketDecodeFrame(frame.bytes, frame.length - 3, &info, &decoded), "Incomplete frame must return NO");

    NSMutableData *big = [NSMutableData dataWithLength:1200];
    uint8_t *b = big.mutableBytes;
    for (int i = 0; i < 1200; i++) b[i] = (uint8_t)('A' + (i % 26));
    NSData *bigFrame = SHWebSocketEncodeFrame(SHWSOpcodeText, big, NO);
    CHECK(SHWebSocketDecodeFrame(bigFrame.bytes, bigFrame.length, &info, &decoded), "Decode 16-bit extended frame");
    CHECK(!info.masked && info.payloadLength == 1200 && [decoded isEqualToData:big], "Extended frame payload mismatch");

    NSData *pingPayload = [@"ping" dataUsingEncoding:NSUTF8StringEncoding];
    NSData *pingFrame = SHWebSocketEncodeFrame(SHWSOpcodePing, pingPayload, YES);
    CHECK(SHWebSocketDecodeFrame(pingFrame.bytes, pingFrame.length, &info, &decoded), "Decode ping frame");
    CHECK(info.opcode == SHWSOpcodePing && [decoded isEqualToData:pingPayload], "Ping payload mismatch");
}

static void test_peer_roundtrip(void) {
    SHPlayerState p;
    sh_player_init(&p);
    sh_player_set_ride(&p, SHRidePenguin);
    sh_player_set_costume(&p, SHCostumeSanta);
    sh_player_set_outfit(&p, 3);
    p.x = -24.5; p.d = 612.0; p.y = sh_ground(p.x, p.d);
    p.vx = 3.2; p.vz = -18.5; p.speed = 18.8; p.yaw = 0.25;

    NSDictionary *pkt = SHBuildPlayerPacketDict(&p, @"ipad_test_01", @"Ethan", 1766280000000LL);
    SHRemotePeer *peer = [[SHRemotePeer alloc] init];
    CHECK(SHUpdatePeerFromPacketDict(peer, pkt, 100.0), "Peer update from packet");
    CHECK(peer.ride == SHRidePenguin && peer.costume == SHCostumeSanta && peer.outfit == 3, "Peer ride/costume/outfit roundtrip");
    CHECK(fabs(peer.targetX - (-24.5)) < 0.01 && fabs(peer.targetD - 612.0) < 0.01, "Peer coords roundtrip");
}

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        sh_course_init();
        if (argc >= 2 && strcmp(argv[1], "--dump-ground") == 0) {
            static const double ds[] = {
                0, 30, 78, 150, 300, 380, 464, 525, 655, 728, 865, 950,
                1084, 1295, 1390, 1530, 1666, 1790, 1900, 2100, 2260, 2350, 2510, 2580
            };
            static const double xs[] = { -195, -80, 0, 55, 190 };
            printf("[");
            int first = 1;
            for (size_t i = 0; i < sizeof(ds)/sizeof(ds[0]); i++) {
                for (size_t j = 0; j < sizeof(xs)/sizeof(xs[0]); j++) {
                    double x = xs[j], d = ds[i];
                    if (!first) printf(",");
                    first = 0;
                    printf("{\"x\":%.6f,\"d\":%.6f,\"y\":%.8f,\"surface\":%d}", x, d, sh_ground(x, d), (int)sh_surface_at(x, d));
                }
            }
            printf("]\n");
            return 0;
        }
        if (argc >= 2 && strcmp(argv[1], "--dump-packets") == 0) {
            NSMutableArray *arr = [NSMutableArray array];
            SHPlayerState p;
            sh_player_init(&p);
            sh_player_set_ride(&p, SHRideToboggan);
            p.x = -12.3; p.d = 420.5; p.y = sh_ground(p.x, p.d); p.speed = 19.4; p.vz = -19.4;
            [arr addObject:SHBuildPlayerPacketDict(&p, @"ipad_test_1", @"Brian", 1766280000000LL)];

            sh_player_set_ride(&p, SHRidePenguin);
            sh_player_set_costume(&p, SHCostumeDino);
            p.air = true; p.activeTrickName = sh_ride_spec(SHRidePenguin)->grabName; p.trickSpin = 1.0;
            [arr addObject:SHBuildPlayerPacketDict(&p, @"ipad_test_2", @"Ethan", 1766280000100LL)];

            sh_player_set_ride(&p, SHRideSnowboard);
            sh_player_set_costume(&p, SHCostumePrincess);
            sh_player_start_lift(&p);
            p.liftProgress = 0.42;
            [arr addObject:SHBuildPlayerPacketDict(&p, @"ipad_test_3", @"Holly", 1766280000200LL)];

            NSData *json = [NSJSONSerialization dataWithJSONObject:arr options:0 error:nil];
            fwrite(json.bytes, 1, json.length, stdout);
            printf("\n");
            return 0;
        }
        test_physics();
        test_websocket_rfc6455();
        test_peer_roundtrip();
        printf("HOST_TESTS: %d passed, %d failed\n", g_pass, g_fail);
        return g_fail == 0 ? 0 : 1;
    }
}
