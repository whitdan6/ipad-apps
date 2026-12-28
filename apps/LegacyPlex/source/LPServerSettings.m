#import "LPServerSettings.h"

static NSString * const LPServerAddressKey = @"LegacyPlexServerAddress";
static NSString * const LPDefaultServerAddress = @"192.168.1.10:32400";
static NSString * const LPDefaultServerPort = @"32400";

static NSString *LPInvalid(NSString **message, NSString *text) {
    if (message) *message = text;
    return nil;
}

@implementation LPServerSettings

+ (NSString *)address {
    id saved = [[NSUserDefaults standardUserDefaults] objectForKey:LPServerAddressKey];
    if ([saved isKindOfClass:[NSString class]]) {
        NSString *normalized = [self normalizedAddress:saved message:NULL];
        if (normalized.length > 0) return normalized;
    }
    return LPDefaultServerAddress;
}

+ (NSString *)normalizedAddress:(NSString *)input message:(NSString **)message {
    if (message) *message = nil;
    if (![input isKindOfClass:[NSString class]]) {
        return LPInvalid(message, @"Enter the Plex server address.");
    }

    NSString *text = [input stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (text.length == 0) {
        return LPInvalid(message, @"Enter the Plex server address.");
    }

    NSRange schemeRange = [text rangeOfString:@"://"];
    if (schemeRange.location != NSNotFound) {
        NSString *scheme = [[text substringToIndex:schemeRange.location] lowercaseString];
        if ([scheme isEqualToString:@"https"]) {
            return LPInvalid(message, @"Legacy Plex connects over http. Enter the server's IP address or hostname.");
        }
        if (![scheme isEqualToString:@"http"]) {
            return LPInvalid(message, @"Use an http address, an IP address, or a hostname.");
        }
        text = [text substringFromIndex:NSMaxRange(schemeRange)];
    }

    // A pasted Plex Web link may include a path such as /web/index.html.
    NSRange endRange = [text rangeOfCharacterFromSet:[NSCharacterSet characterSetWithCharactersInString:@"/?#"]];
    if (endRange.location != NSNotFound) {
        text = [text substringToIndex:endRange.location];
    }

    NSArray *parts = [text componentsSeparatedByString:@":"];
    if (parts.count > 2) {
        return LPInvalid(message, @"Enter the address as host:port.");
    }

    NSString *host = [parts[0] lowercaseString];
    NSCharacterSet *hostAllowed = [NSCharacterSet characterSetWithCharactersInString:@"abcdefghijklmnopqrstuvwxyz0123456789.-_"];
    if (host.length == 0 || host.length > 253 ||
        [host rangeOfCharacterFromSet:[hostAllowed invertedSet]].location != NSNotFound ||
        [host hasPrefix:@"."] || [host hasSuffix:@"."] ||
        [host hasPrefix:@"-"] || [host hasSuffix:@"-"] ||
        [host rangeOfString:@".."].location != NSNotFound) {
        return LPInvalid(message, @"That server address is not valid. Use an IP address or hostname.");
    }

    NSString *port = LPDefaultServerPort;
    if (parts.count == 2) {
        port = parts[1];
        NSCharacterSet *digits = [NSCharacterSet characterSetWithCharactersInString:@"0123456789"];
        NSInteger portNumber = [port integerValue];
        if (port.length == 0 || port.length > 5 ||
            [port rangeOfCharacterFromSet:[digits invertedSet]].location != NSNotFound ||
            portNumber < 1 || portNumber > 65535) {
            return LPInvalid(message, @"The port must be a number from 1 to 65535.");
        }
        port = [NSString stringWithFormat:@"%ld", (long)portNumber];
    }

    NSString *result = [NSString stringWithFormat:@"%@:%@", host, port];
    if ([NSURL URLWithString:[@"http://" stringByAppendingString:result]].host.length == 0) {
        return LPInvalid(message, @"That server address is not valid. Use an IP address or hostname.");
    }
    return result;
}

+ (NSString *)saveAddress:(NSString *)input message:(NSString **)message {
    NSString *normalized = [self normalizedAddress:input message:message];
    if (normalized.length == 0) return nil;

    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setObject:normalized forKey:LPServerAddressKey];
    [defaults synchronize];
    return normalized;
}

@end
