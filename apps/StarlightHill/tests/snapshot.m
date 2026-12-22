// Drives the real renderer off screen. With a folder it also writes pictures.
// usage: snapshot <part> [folder], where part is hill, race, summit or cup.
#import "SHModels.h"
#import <AppKit/AppKit.h>
#import <Metal/Metal.h>
int main(int argc, const char **argv) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        NSString *part = argc > 1 ? @(argv[1]) : @"hill";
        const char *folder = argc > 2 ? argv[2] : NULL;
        SHModels *model = [[SHModels alloc] initWithArt:@"Resources/Art" name:@"Snowflake"];
        SCNRenderer *r = [SCNRenderer rendererWithDevice:MTLCreateSystemDefaultDevice() options:nil];
        r.scene = model.scene;
        r.pointOfView = model.camera;
        __block double now = 0;
        __block NSUInteger peak = 0;
        NSDictionary * (^step)(void) = ^NSDictionary * {
            NSDictionary *frame = [model step:(now += 1000. / 30)];
            if (model.failure) {
                NSLog(@"%@", model.failure);
                exit(1);
            }
            peak = MAX(peak, model.residentBytes);
            return frame;
        };
        void (^snap)(NSString *, int) = ^(NSString *name, int frames) {
            @autoreleasepool {
                NSDictionary *frame = nil;
                for (int i = 0; i < frames; i++)
                    @autoreleasepool {
                        frame = step() ?: frame;
                    }
                NSLog(@"%@ %@ x=%@ d=%@ mesh data %.2f MB", name, frame[@"phase"], frame[@"x"], frame[@"d"],
                      model.residentBytes / 1e6);
                if (folder) {
                    NSImage *img = [r snapshotAtTime:now * .001
                                            withSize:CGSizeMake(1024, 768)
                                    antialiasingMode:SCNAntialiasingModeNone];
                    NSBitmapImageRep *rep = [NSBitmapImageRep imageRepWithData:img.TIFFRepresentation];
                    NSData *png = [rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}];
                    if (![png writeToFile:[NSString stringWithFormat:@"%s/%@.png", folder, name] atomically:YES])
                        exit(2);
                }
            }
        };
        void (^until)(NSString *, BOOL (^)(NSDictionary *)) = ^(NSString *target, BOOL (^there)(NSDictionary *)) {
            for (int i = 0; i < 9000; i++)
                @autoreleasepool {
                    NSDictionary *h = step();
                    if (there(h))
                        return;
                }
            NSLog(@"Failed to reach %@", target);
            exit(3);
        };
        void (^depth)(double) = ^(double d) {
            until([NSString stringWithFormat:@"%g m", d], ^BOOL(NSDictionary *h) {
                return h && [h[@"d"] doubleValue] >= d;
            });
        };
        void (^podium)(void) = ^{
            until(@"the podium", ^BOOL(NSDictionary *h) {
                return h[@"race"][@"results"] != nil;
            });
        };
        if ([part isEqual:@"hill"]) {
            snap(@"picker", 10);
            [model action:@"start" arguments:@[ @"summit", @0, @YES ]];
            snap(@"drop", 6);
            snap(@"run", 100);
            if (folder) {
                [model action:@"reset" arguments:@[ @YES ]];
                depth(2220);
                snap(@"lake", 4);
                depth(2550);
                snap(@"village", 6);
                [model action:@"travel" arguments:@[ @"lift" ]];
                snap(@"lift", 80);
                [model action:@"skipTravel" arguments:@[]];
                [model action:@"start" arguments:@[ @"aurora", @0, @YES ]];
                [model action:@"skipTravel" arguments:@[]];
                snap(@"aurora", 77);
                [model purge];
            }
            [model action:@"reset" arguments:@[ @NO ]];
            [model action:@"choose" arguments:@[ @"penguin" ]];
            [model action:@"setCostume" arguments:@[ @"santa" ]];
            snap(@"penguin", 27);
            [model action:@"visit" arguments:@[ @"lodge" ]];
            snap(@"lodge", 20);
            [model action:@"stepOutside" arguments:@[]];
            [model action:@"visit" arguments:@[ @"fishing" ]];
            snap(@"fishing", 45);
        } else if ([part isEqual:@"race"]) {
            [model action:@"enterRace" arguments:@[ @"classic", @YES ]];
            snap(@"race", 22);
            [model action:@"readyRace" arguments:@[]];
            snap(@"grid", 60);
            podium();
            snap(@"podium", 74);
        } else {
            BOOL cup = [part isEqual:@"cup"];
            [model action:@"enterRace" arguments:@[ part, @(cup) ]];
            snap([part stringByAppendingString:@"-gate"], 22);
            [model action:@"readyRace" arguments:@[]];
            if (cup) {
                podium();
                snap(@"cup-race1", 74);
                [model action:@"nextRace" arguments:@[]];
                until(@"race 2", ^BOOL(NSDictionary *h) {
                    return [h[@"prix"][@"track"] isEqual:@"summit"];
                });
                snap(@"cup-race2", 30);
            } else {
                const int stops[] = {60,   130,  262,  350,  470,  600,  745,  850,  930,  1000, 1050, 1160, 1215,
                                     1290, 1380, 1480, 1600, 1700, 1860, 1960, 2045, 2110, 2200, 2300, 2400, 2480};
                for (unsigned i = 0; i < sizeof stops / sizeof *stops; i++) {
                    int at = stops[i];
                    until([NSString stringWithFormat:@"station %d", at], ^BOOL(NSDictionary *h) {
                        return [h[@"prix"][@"progress"] doubleValue] >= at;
                    });
                    snap([NSString stringWithFormat:@"summit-%04d", at], 1);
                }
                for (NSString *phase in @[ @"yeti", @"plane" ]) {
                    until(phase, ^BOOL(NSDictionary *h) {
                        return [h[@"prix"][@"phase"] isEqual:phase];
                    });
                    snap([phase stringByAppendingString:@"-1"], 12);
                    snap([phase stringByAppendingString:@"-2"], 60);
                    snap([phase stringByAppendingString:@"-3"], 90);
                }
                until(@"the last straight", ^BOOL(NSDictionary *h) {
                    return [h[@"prix"][@"lap"] intValue] == 3 && [h[@"prix"][@"progress"] doubleValue] > 2440;
                });
                snap(@"finish", 1);
                podium();
                snap(@"summit-podium", 40);
            }
        }
        NSLog(@"%@ peak mesh data %.2f MB", part, peak / 1e6);
    }
}
