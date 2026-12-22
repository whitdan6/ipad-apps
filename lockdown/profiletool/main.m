// Installs, lists and removes configuration profiles from the command line on
// jailbroken iOS 9, through the private ManagedConfiguration framework.
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <dlfcn.h>

@interface MCProfileConnection : NSObject
+ (instancetype)sharedConnection;
- (NSArray *)installedProfileIdentifiers;
- (NSString *)installProfileData:(NSData *)data options:(NSDictionary *)options outError:(NSError **)error;
- (void)removeProfileWithIdentifier:(NSString *)identifier;
@end

static int usage(void) {
    fprintf(stderr, "usage: profiletool list | methods | install <file> | remove <identifier>\n");
    return 2;
}

int main(int argc, char **argv) {
    @autoreleasepool {
        if (argc < 2) return usage();
        if (!dlopen("/System/Library/PrivateFrameworks/ManagedConfiguration.framework/ManagedConfiguration", RTLD_NOW)) {
            fprintf(stderr, "dlopen: %s\n", dlerror());
            return 1;
        }
        Class cls = NSClassFromString(@"MCProfileConnection");
        MCProfileConnection *c = [cls sharedConnection];
        if (!c) { fprintf(stderr, "no MCProfileConnection\n"); return 1; }
        NSString *cmd = @(argv[1]);

        if ([cmd isEqualToString:@"methods"]) {
            unsigned n = 0;
            Method *m = class_copyMethodList(cls, &n);
            for (unsigned i = 0; i < n; i++) {
                NSString *s = NSStringFromSelector(method_getName(m[i]));
                if ([s rangeOfString:@"rofile"].location != NSNotFound &&
                    ([s rangeOfString:@"nstall"].location != NSNotFound || [s hasPrefix:@"remove"]))
                    printf("%s  %s\n", s.UTF8String, method_getTypeEncoding(m[i]));
            }
            free(m);
            return 0;
        }
        if ([cmd isEqualToString:@"list"]) {
            for (NSString *s in [c installedProfileIdentifiers]) printf("%s\n", s.UTF8String);
            return 0;
        }
        if (argc < 3) return usage();
        NSString *arg = @(argv[2]);
        if ([cmd isEqualToString:@"install"]) {
            NSData *d = [NSData dataWithContentsOfFile:arg];
            if (!d) { fprintf(stderr, "cannot read %s\n", argv[2]); return 1; }
            NSError *e = nil;
            NSString *ident = [c installProfileData:d options:nil outError:&e];
            if (!ident || e) { fprintf(stderr, "install failed: %s\n", e.description.UTF8String); return 1; }
            printf("installed %s\n", ident.UTF8String);
            return 0;
        }
        if ([cmd isEqualToString:@"remove"]) {
            [c removeProfileWithIdentifier:arg];
            BOOL still = [[c installedProfileIdentifiers] containsObject:arg];
            printf("%s %s\n", still ? "STILL INSTALLED" : "not installed", argv[2]);
            return still;
        }
        return usage();
    }
}
