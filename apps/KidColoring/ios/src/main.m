#import <UIKit/UIKit.h>
#import <stdio.h>
#import "AppDelegate.h"

static void kidcoloring_trace(const char *msg) {
    FILE *file = fopen("/var/mobile/Library/KidColoring/main.log", "a");
    if (!file) {
        return;
    }
    fprintf(file, "%s\n", msg);
    fclose(file);
}

int main(int argc, char *argv[]) {
    kidcoloring_trace("main");
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass([AppDelegate class]));
    }
}
