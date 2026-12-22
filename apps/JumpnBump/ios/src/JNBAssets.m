#import "JNBAssets.h"
#include <string.h>

@interface JNBGob ()
@property (nonatomic, strong) NSMutableArray *pixelData;
@property (nonatomic, strong) NSMutableArray *widths;
@property (nonatomic, strong) NSMutableArray *heights;
@property (nonatomic, strong) NSMutableArray *hsXs;
@property (nonatomic, strong) NSMutableArray *hsYs;
@end

@implementation JNBGob
- (instancetype)init {
    self = [super init];
    if (self) {
        _pixelData = [NSMutableArray array];
        _widths = [NSMutableArray array];
        _heights = [NSMutableArray array];
        _hsXs = [NSMutableArray array];
        _hsYs = [NSMutableArray array];
    }
    return self;
}
- (int)count { return (int)self.pixelData.count; }
- (const uint8_t *)pixelsAt:(int)index {
    if (index < 0 || index >= (int)self.pixelData.count) return NULL;
    return (const uint8_t *)[self.pixelData[index] bytes];
}
- (int)widthAt:(int)index {
    if (index < 0 || index >= (int)self.widths.count) return 0;
    return [self.widths[index] intValue];
}
- (int)heightAt:(int)index {
    if (index < 0 || index >= (int)self.heights.count) return 0;
    return [self.heights[index] intValue];
}
- (int)hsXAt:(int)index {
    if (index < 0 || index >= (int)self.hsXs.count) return 0;
    return [self.hsXs[index] intValue];
}
- (int)hsYAt:(int)index {
    if (index < 0 || index >= (int)self.hsYs.count) return 0;
    return [self.hsYs[index] intValue];
}
@end

@implementation JNBAssets {
    NSData *_dat;
    NSDictionary *_index;
    unsigned char _ban[JNBMapH * JNBMapW];
    uint8_t _palette[768];     /* 6-bit stored as original pal[] after >>2, then we keep 8-bit <<2 for RGB */
    uint8_t _level[JNBScreenW * JNBScreenH];
    uint8_t _mask[JNBScreenW * JNBScreenH];
    NSString *_mapId;
}

+ (instancetype)shared {
    static JNBAssets *a;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ a = [[JNBAssets alloc] init]; });
    return a;
}

- (const unsigned char *)banMap { return _ban; }
- (const uint8_t *)levelPixels { return _level; }
- (const uint8_t *)maskPixels { return _mask; }
- (const uint8_t *)paletteRGB { return _palette; }
- (NSString *)mapId { return _mapId ?: @"classic"; }

+ (NSArray *)availableMaps {
    return @[
        @{ @"id": @"classic", @"title": @"Classic" },
        @{ @"id": @"jumpbump2", @"title": @"Classic II" },
        @{ @"id": @"forest1", @"title": @"Forest" },
        @{ @"id": @"caves", @"title": @"Caves" },
        @{ @"id": @"castle", @"title": @"Castle" },
        @{ @"id": @"beach", @"title": @"Beach" },
        @{ @"id": @"iceburg", @"title": @"Iceberg" },
        @{ @"id": @"snowland", @"title": @"Snowland" },
        @{ @"id": @"moon", @"title": @"Moon" },
        @{ @"id": @"spring", @"title": @"Spring" },
        @{ @"id": @"duel", @"title": @"Duel" },
        @{ @"id": @"lake", @"title": @"Lake" },
        @{ @"id": @"jungle", @"title": @"Jungle" },
        @{ @"id": @"tunnels", @"title": @"Tunnels" },
        @{ @"id": @"hill", @"title": @"Hill" },
        @{ @"id": @"park", @"title": @"Park" },
        @{ @"id": @"waterfal", @"title": @"Waterfall" },
        @{ @"id": @"grove", @"title": @"Grove" },
        @{ @"id": @"void", @"title": @"Void" }
    ];
}

+ (NSString *)titleForMapId:(NSString *)mapId {
    for (NSDictionary *m in [self availableMaps]) {
        if ([m[@"id"] isEqualToString:mapId]) return m[@"title"];
    }
    return @"Classic";
}

+ (NSString *)selectedMapId {
    NSString *saved = [[NSUserDefaults standardUserDefaults] stringForKey:@"jnb.map"];
    if (saved.length && [self titleForMapId:saved]) {
        for (NSDictionary *m in [self availableMaps]) {
            if ([m[@"id"] isEqualToString:saved]) return saved;
        }
    }
    return @"classic";
}

+ (void)setSelectedMapId:(NSString *)mapId {
    NSString *use = mapId.length ? mapId : @"classic";
    [[NSUserDefaults standardUserDefaults] setObject:use forKey:@"jnb.map"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (BOOL)loadFromBundle {
    return [self loadMapId:[JNBAssets selectedMapId]];
}

- (BOOL)loadMapId:(NSString *)mapId {
    NSString *want = mapId.length ? mapId : @"classic";
    if (_rabbit.count >= 72 && [_mapId isEqualToString:want]) return YES;

    NSString *path = nil;
    if ([want isEqualToString:@"classic"]) {
        path = [[NSBundle mainBundle] pathForResource:@"jumpbump" ofType:@"dat"];
    } else {
        path = [[NSBundle mainBundle] pathForResource:want ofType:@"dat" inDirectory:@"levels"];
        if (!path) path = [[NSBundle mainBundle] pathForResource:want ofType:@"dat"];
    }
    if (!path) {
        if (![want isEqualToString:@"classic"]) return [self loadMapId:@"classic"];
        return NO;
    }
    _dat = [NSData dataWithContentsOfFile:path];
    if (_dat.length < 4) return NO;
    const uint8_t *bytes = _dat.bytes;
    uint32_t n = bytes[0] | (bytes[1] << 8) | (bytes[2] << 16) | (bytes[3] << 24);
    NSMutableDictionary *idx = [NSMutableDictionary dictionary];
    NSUInteger off = 4;
    for (uint32_t i = 0; i < n && off + 20 <= _dat.length; i++) {
        char name[13];
        memset(name, 0, sizeof(name));
        memcpy(name, bytes + off, 12);
        for (int k = 0; k < 12; k++) {
            if ((unsigned char)name[k] < 0x20) { name[k] = 0; break; }
        }
        uint32_t fo = bytes[off + 12] | (bytes[off + 13] << 8) | (bytes[off + 14] << 16) | (bytes[off + 15] << 24);
        uint32_t fl = bytes[off + 16] | (bytes[off + 17] << 8) | (bytes[off + 18] << 16) | (bytes[off + 19] << 24);
        NSString *key = [[NSString stringWithUTF8String:name] uppercaseString];
        idx[key] = @[ @(fo), @(fl) ];
        off += 20;
    }
    _index = idx;

    /* Original read_pcx: pal[c] = byte >> 2 (VGA 6-bit). Display uses << 2. */
    NSData *levelPCX = [self fileNamed:@"LEVEL.PCX"];
    if (!levelPCX) return NO;
    uint8_t pal6[768];
    if (![self decodePCX:levelPCX into:_level palette6:pal6]) return NO;
    for (int i = 0; i < 768; i++) {
        _palette[i] = (uint8_t)(pal6[i] << 2);
    }

    memset(_mask, 0, sizeof(_mask));
    NSData *maskPCX = [self fileNamed:@"MASK.PCX"];
    if (maskPCX) {
        uint8_t ignore[768];
        [self decodePCX:maskPCX into:_mask palette6:ignore];
    }

    NSData *menuPCX = [self fileNamed:@"MENU.PCX"];
    if (menuPCX) {
        uint8_t menuPix[JNBScreenW * JNBScreenH];
        uint8_t menuPal6[768];
        if ([self decodePCX:menuPCX into:menuPix palette6:menuPal6]) {
            uint8_t menuPal8[768];
            for (int i = 0; i < 768; i++) menuPal8[i] = (uint8_t)(menuPal6[i] << 2);
            _menuBackground = [self imageFromIndexed:menuPix width:JNBScreenW height:JNBScreenH palette:menuPal8];
        }
    }

    JNBGob *rabbit = [self readGob:@"RABBIT.GOB"];
    JNBGob *numbers = [self readGob:@"NUMBERS.GOB"];
    JNBGob *objects = [self readGob:@"OBJECTS.GOB"];
    if (rabbit.count > 0) _rabbit = rabbit;
    if (numbers.count > 0) _numbers = numbers;
    if (objects.count > 0) _objects = objects;
    [self readLevelMap];
    if (_rabbit.count > 0) {
        _mapId = [want copy];
        return YES;
    }
    return NO;
}

- (NSData *)fileNamed:(NSString *)name {
    NSArray *pair = _index[[name uppercaseString]];
    if (!pair) return nil;
    NSUInteger fo = [pair[0] unsignedIntegerValue];
    NSUInteger fl = [pair[1] unsignedIntegerValue];
    if (fo + fl > _dat.length) return nil;
    return [_dat subdataWithRange:NSMakeRange(fo, fl)];
}

- (BOOL)decodePCX:(NSData *)pcx into:(uint8_t *)out palette6:(uint8_t *)pal6 {
    if (pcx.length < 128 + 769) return NO;
    const uint8_t *b = pcx.bytes;
    NSUInteger handle = 128;
    NSUInteger ofs = 0;
    NSUInteger bufLen = JNBScreenW * JNBScreenH;
    while (ofs < bufLen && handle < pcx.length) {
        uint8_t a = b[handle++];
        if ((a & 0xc0) == 0xc0) {
            if (handle >= pcx.length) break;
            uint8_t v = b[handle++];
            a &= 0x3f;
            for (uint8_t c = 0; c < a && ofs < bufLen; c++) out[ofs++] = v;
        } else {
            out[ofs++] = a;
        }
    }
    if (handle < pcx.length) handle++; /* 0x0C VGA palette marker */
    for (int i = 0; i < 768; i++) {
        pal6[i] = (handle < pcx.length) ? (uint8_t)(b[handle++] >> 2) : 0;
    }
    return YES;
}

- (UIImage *)imageFromIndexed:(const uint8_t *)cmap width:(int)w height:(int)h palette:(const uint8_t *)pal {
    NSUInteger n = (NSUInteger)w * (NSUInteger)h;
    uint8_t *rgba = calloc(n, 4);
    if (!rgba) return nil;
    for (NSUInteger i = 0; i < n; i++) {
        uint8_t pix = cmap[i];
        rgba[i * 4 + 0] = pal[pix * 3 + 0];
        rgba[i * 4 + 1] = pal[pix * 3 + 1];
        rgba[i * 4 + 2] = pal[pix * 3 + 2];
        rgba[i * 4 + 3] = 255;
    }
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGContextRef ctx = CGBitmapContextCreate(rgba, w, h, 8, w * 4, cs,
                                             kCGImageAlphaNoneSkipLast | kCGBitmapByteOrder32Big);
    CGImageRef cg = CGBitmapContextCreateImage(ctx);
    UIImage *img = [UIImage imageWithCGImage:cg scale:1.0 orientation:UIImageOrientationUp];
    CGImageRelease(cg);
    CGContextRelease(ctx);
    CGColorSpaceRelease(cs);
    free(rgba);
    return img;
}

- (int16_t)readI16:(const uint8_t *)p {
    return (int16_t)(p[0] | (p[1] << 8));
}

- (JNBGob *)readGob:(NSString *)name {
    NSData *data = [self fileNamed:name];
    JNBGob *gob = [[JNBGob alloc] init];
    if (!data || data.length < 2) return gob;
    const uint8_t *b = data.bytes;
    int num = b[0] | (b[1] << 8);
    for (int i = 0; i < num; i++) {
        uint32_t o = b[i * 4 + 2] | (b[i * 4 + 3] << 8) | (b[i * 4 + 4] << 16) | (b[i * 4 + 5] << 24);
        if (o + 8 > data.length) continue;
        int16_t w = [self readI16:b + o];
        int16_t h = [self readI16:b + o + 2];
        int16_t hx = [self readI16:b + o + 4];
        int16_t hy = [self readI16:b + o + 6];
        o += 8;
        if (w <= 0 || h <= 0 || o + (uint32_t)(w * h) > data.length) continue;
        NSData *pix = [NSData dataWithBytes:b + o length:(NSUInteger)(w * h)];
        [gob.pixelData addObject:pix];
        [gob.widths addObject:@(w)];
        [gob.heights addObject:@(h)];
        [gob.hsXs addObject:@(hx)];
        [gob.hsYs addObject:@(hy)];
    }
    return gob;
}

- (void)readLevelMap {
    memset(_ban, JNBBanSolid, sizeof(_ban));
    NSData *txt = [self fileNamed:@"LEVELMAP.TXT"];
    if (!txt) return;
    const uint8_t *b = txt.bytes;
    NSUInteger len = txt.length;
    NSUInteger handle = 0;
    for (int row = 0; row < 16; row++) {
        for (int col = 0; col < 22; col++) {
            int chr = 1;
            while (handle < len) {
                chr = (int)b[handle++] - (int)'0';
                if (chr >= 0 && chr <= 4) break;
            }
            _ban[row * JNBMapW + col] = (unsigned char)chr;
        }
    }
    for (int col = 0; col < 22; col++) {
        _ban[16 * JNBMapW + col] = JNBBanSolid;
    }
}

- (int)banAtTileX:(int)tx y:(int)ty {
    if (ty < 0) ty = 0;
    if (ty >= JNBMapH || tx < 0 || tx >= JNBMapW) return JNBBanSolid;
    return _ban[ty * JNBMapW + tx];
}

- (int)banAtWorldX:(int)x y:(int)y {
    if (y < 0) y = 0;
    return [self banAtTileX:(x >> 4) y:(y >> 4)];
}

@end
