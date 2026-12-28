#import <Foundation/Foundation.h>

@interface LPServerSettings : NSObject

// Current Plex server as host:port. Falls back to the built-in default.
+ (NSString *)address;

// Returns a normalized host:port, or nil with an explanation in message.
+ (NSString *)normalizedAddress:(NSString *)input message:(NSString **)message;

// Normalizes and saves the address. Returns the saved value, or nil if invalid.
+ (NSString *)saveAddress:(NSString *)input message:(NSString **)message;

@end
