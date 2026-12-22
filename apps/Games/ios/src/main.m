#import <UIKit/UIKit.h>
#import <stdio.h>
#import "AppDelegate.h"

static void games_trace(const char *msg) {
    FILE *file = fopen("/var/mobile/Library/Games/main.log", "a");
    if (!file) {
        return;
    }
    fprintf(file, "%s\n", msg);
    fclose(file);
}

int main(int argc, char *argv[]) {
    games_trace("main");
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([AppDelegate class]));
    }
}
