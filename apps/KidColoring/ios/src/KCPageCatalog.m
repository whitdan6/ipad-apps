#import "KCPageCatalog.h"

@implementation KCPageInfo
@end

@implementation KCPageCatalog

+ (KCPageInfo *)pageLetter:(NSString *)letter
                     title:(NSString *)title
                  creature:(NSString *)creature
                     asset:(NSString *)asset {
    KCPageInfo *p = [[KCPageInfo alloc] init];
    p.letter = letter;
    p.letterIndex = (NSInteger)([letter characterAtIndex:0] - 'A');
    p.pageId = [NSString stringWithFormat:@"%@-%@", letter, asset];
    p.title = [NSString stringWithFormat:@"%@ · %@", letter, title];
    p.creatureName = creature;
    p.assetName = asset;
    p.reward = YES;
    return p;
}

+ (NSArray<KCPageInfo *> *)dinoPages {
    static NSArray *pages;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        pages = @[
            [self pageLetter:@"A" title:@"Ankylosaurus" creature:@"Ankylosaurus" asset:@"dino-a"],
            [self pageLetter:@"B" title:@"Brachiosaurus" creature:@"Brachiosaurus" asset:@"dino-b"],
            [self pageLetter:@"C" title:@"Carnotaurus" creature:@"Carnotaurus" asset:@"dino-c"],
            [self pageLetter:@"D" title:@"Diplodocus" creature:@"Diplodocus" asset:@"dino-d"],
            [self pageLetter:@"E" title:@"Egg" creature:@"Egg" asset:@"dino-e"],
            [self pageLetter:@"F" title:@"Fossil" creature:@"Fossil" asset:@"dino-f"],
            [self pageLetter:@"G" title:@"Gallimimus" creature:@"Gallimimus" asset:@"dino-g"],
            [self pageLetter:@"H" title:@"Hadrosaurus" creature:@"Hadrosaurus" asset:@"dino-h"],
            [self pageLetter:@"I" title:@"Iguanodon" creature:@"Iguanodon" asset:@"dino-i"],
            [self pageLetter:@"J" title:@"Juravenator" creature:@"Juravenator" asset:@"dino-j"],
            [self pageLetter:@"K" title:@"Kentrosaurus" creature:@"Kentrosaurus" asset:@"dino-k"],
            [self pageLetter:@"L" title:@"Lambeosaurus" creature:@"Lambeosaurus" asset:@"dino-l"],
            [self pageLetter:@"M" title:@"Mosasaurus" creature:@"Mosasaurus" asset:@"dino-m"],
            [self pageLetter:@"N" title:@"Nodosaurus" creature:@"Nodosaurus" asset:@"dino-n"],
            [self pageLetter:@"O" title:@"Oviraptor" creature:@"Oviraptor" asset:@"dino-o"],
            [self pageLetter:@"P" title:@"Pteranodon" creature:@"Pteranodon" asset:@"dino-p"],
            [self pageLetter:@"Q" title:@"Quetzalcoatlus" creature:@"Quetzalcoatlus" asset:@"dino-q"],
            [self pageLetter:@"R" title:@"Raptor" creature:@"Raptor" asset:@"dino-r"],
            [self pageLetter:@"S" title:@"Stegosaurus" creature:@"Stegosaurus" asset:@"dino-s"],
            [self pageLetter:@"T" title:@"T-Rex" creature:@"T-Rex" asset:@"dino-t"],
            [self pageLetter:@"U" title:@"Utahraptor" creature:@"Utahraptor" asset:@"dino-u"],
            [self pageLetter:@"V" title:@"Vulcanodon" creature:@"Vulcanodon" asset:@"dino-v"],
            [self pageLetter:@"W" title:@"Wuerhosaurus" creature:@"Wuerhosaurus" asset:@"dino-w"],
            [self pageLetter:@"X" title:@"Xenoceratops" creature:@"Xenoceratops" asset:@"dino-x"],
            [self pageLetter:@"Y" title:@"Yangchuanosaurus" creature:@"Yangchuanosaurus" asset:@"dino-y"],
            [self pageLetter:@"Z" title:@"Zuniceratops" creature:@"Zuniceratops" asset:@"dino-z"],
        ];
    });
    return pages;
}

+ (NSArray<KCPageInfo *> *)fairyPages {
    static NSArray *pages;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        pages = @[
            [self pageLetter:@"A" title:@"Aurora Unicorn" creature:@"Aurora Unicorn" asset:@"fairy-a"],
            [self pageLetter:@"B" title:@"Butterfly Fairy" creature:@"Butterfly Fairy" asset:@"fairy-b"],
            [self pageLetter:@"C" title:@"Crystal Unicorn" creature:@"Crystal Unicorn" asset:@"fairy-c"],
            [self pageLetter:@"D" title:@"Dream Fairy" creature:@"Dream Fairy" asset:@"fairy-d"],
            [self pageLetter:@"E" title:@"Elf" creature:@"Elf" asset:@"fairy-e"],
            [self pageLetter:@"F" title:@"Flower Fairy" creature:@"Flower Fairy" asset:@"fairy-f"],
            [self pageLetter:@"G" title:@"Garden Fairy" creature:@"Garden Fairy" asset:@"fairy-g"],
            [self pageLetter:@"H" title:@"Heart Unicorn" creature:@"Heart Unicorn" asset:@"fairy-h"],
            [self pageLetter:@"I" title:@"Ice Unicorn" creature:@"Ice Unicorn" asset:@"fairy-i"],
            [self pageLetter:@"J" title:@"Jewel Fairy" creature:@"Jewel Fairy" asset:@"fairy-j"],
            [self pageLetter:@"K" title:@"Kind Fairy" creature:@"Kind Fairy" asset:@"fairy-k"],
            [self pageLetter:@"L" title:@"Luna Unicorn" creature:@"Luna Unicorn" asset:@"fairy-l"],
            [self pageLetter:@"M" title:@"Magic Fairy" creature:@"Magic Fairy" asset:@"fairy-m"],
            [self pageLetter:@"N" title:@"Night Fairy" creature:@"Night Fairy" asset:@"fairy-n"],
            [self pageLetter:@"O" title:@"Ocean Unicorn" creature:@"Ocean Unicorn" asset:@"fairy-o"],
            [self pageLetter:@"P" title:@"Pegasus" creature:@"Pegasus" asset:@"fairy-p"],
            [self pageLetter:@"Q" title:@"Queen Fairy" creature:@"Queen Fairy" asset:@"fairy-q"],
            [self pageLetter:@"R" title:@"Rainbow Unicorn" creature:@"Rainbow Unicorn" asset:@"fairy-r"],
            [self pageLetter:@"S" title:@"Star Unicorn" creature:@"Star Unicorn" asset:@"fairy-s"],
            [self pageLetter:@"T" title:@"Twinkle Fairy" creature:@"Twinkle Fairy" asset:@"fairy-t"],
            [self pageLetter:@"U" title:@"Unicorn" creature:@"Unicorn" asset:@"fairy-u"],
            [self pageLetter:@"V" title:@"Violet Fairy" creature:@"Violet Fairy" asset:@"fairy-v"],
            [self pageLetter:@"W" title:@"Wish Fairy" creature:@"Wish Fairy" asset:@"fairy-w"],
            [self pageLetter:@"X" title:@"X-Fairy" creature:@"X Fairy" asset:@"fairy-x"],
            [self pageLetter:@"Y" title:@"Yellow Fairy" creature:@"Yellow Fairy" asset:@"fairy-y"],
            [self pageLetter:@"Z" title:@"Zodiac Unicorn" creature:@"Zodiac Unicorn" asset:@"fairy-z"],
        ];
    });
    return pages;
}

+ (NSArray<KCPageInfo *> *)equipPages {
    // Tractor / heavy equipment / construction — unique A–Z
    static NSArray *pages;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        pages = @[
            [self pageLetter:@"A" title:@"Articulated Hauler" creature:@"Articulated Hauler" asset:@"equip-a"],
            [self pageLetter:@"B" title:@"Bulldozer" creature:@"Bulldozer" asset:@"equip-b"],
            [self pageLetter:@"C" title:@"Crane" creature:@"Crane" asset:@"equip-c"],
            [self pageLetter:@"D" title:@"Dump Truck" creature:@"Dump Truck" asset:@"equip-d"],
            [self pageLetter:@"E" title:@"Excavator" creature:@"Excavator" asset:@"equip-e"],
            [self pageLetter:@"F" title:@"Forklift" creature:@"Forklift" asset:@"equip-f"],
            [self pageLetter:@"G" title:@"Grader" creature:@"Grader" asset:@"equip-g"],
            [self pageLetter:@"H" title:@"Hauler" creature:@"Hauler" asset:@"equip-h"],
            [self pageLetter:@"I" title:@"Impact Roller" creature:@"Impact Roller" asset:@"equip-i"],
            [self pageLetter:@"J" title:@"Jackhammer" creature:@"Jackhammer" asset:@"equip-j"],
            [self pageLetter:@"K" title:@"Knuckleboom" creature:@"Knuckleboom" asset:@"equip-k"],
            [self pageLetter:@"L" title:@"Loader" creature:@"Loader" asset:@"equip-l"],
            [self pageLetter:@"M" title:@"Mixer Truck" creature:@"Mixer Truck" asset:@"equip-m"],
            [self pageLetter:@"N" title:@"Night Lights" creature:@"Night Lights" asset:@"equip-n"],
            [self pageLetter:@"O" title:@"Outrigger Crane" creature:@"Outrigger Crane" asset:@"equip-o"],
            [self pageLetter:@"P" title:@"Paver" creature:@"Paver" asset:@"equip-p"],
            [self pageLetter:@"Q" title:@"Quarry Truck" creature:@"Quarry Truck" asset:@"equip-q"],
            [self pageLetter:@"R" title:@"Roller" creature:@"Roller" asset:@"equip-r"],
            [self pageLetter:@"S" title:@"Scraper" creature:@"Scraper" asset:@"equip-s"],
            [self pageLetter:@"T" title:@"Tractor" creature:@"Tractor" asset:@"equip-t"],
            [self pageLetter:@"U" title:@"Utility Truck" creature:@"Utility Truck" asset:@"equip-u"],
            [self pageLetter:@"V" title:@"Vibratory Roller" creature:@"Vibratory Roller" asset:@"equip-v"],
            [self pageLetter:@"W" title:@"Wheel Loader" creature:@"Wheel Loader" asset:@"equip-w"],
            [self pageLetter:@"X" title:@"Xtra Digger" creature:@"Xtra Digger" asset:@"equip-x"],
            [self pageLetter:@"Y" title:@"Yard Truck" creature:@"Yard Truck" asset:@"equip-y"],
            [self pageLetter:@"Z" title:@"Zoom Boom" creature:@"Zoom Boom" asset:@"equip-z"],
        ];
    });
    return pages;
}

+ (NSArray<KCPageInfo *> *)rewardPagesForTheme:(NSString *)theme {
    if ([theme isEqualToString:@"fairy"]) return [self fairyPages];
    if ([theme isEqualToString:@"equip"] || [theme isEqualToString:@"construction"]) return [self equipPages];
    return [self dinoPages];
}

+ (KCPageInfo *)pageForTheme:(NSString *)theme letterIndex:(NSInteger)idx {
    NSArray *pages = [self rewardPagesForTheme:theme];
    if (idx < 0 || idx >= (NSInteger)pages.count) return nil;
    return pages[idx];
}

+ (NSString *)creatureNameForTheme:(NSString *)theme letterIndex:(NSInteger)idx {
    KCPageInfo *p = [self pageForTheme:theme letterIndex:idx];
    return p.creatureName ?: @"";
}

+ (NSInteger)sheetCount {
    return (NSInteger)[self dinoPages].count + (NSInteger)[self fairyPages].count + (NSInteger)[self equipPages].count; // 78
}

@end
