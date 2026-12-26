#import "CBData.h"
#import "CBPhotos.h"

static NSArray<NSString *> *CBSharedDinos(void) {
    return @[@"dino_trex", @"dino_trike", @"dino_stego", @"dino_bronto", @"dino_ptero"];
}

static NSArray<NSString *> *CBSharedUnicorns(void) {
    return @[@"unicorn", @"unicorn_rainbow", @"unicorn_star", @"unicorn_heart", @"unicorn_moon"];
}

static NSArray<NSString *> *CBChristmasDinos(void) {
    return @[@"santa_trex", @"lights_stego", @"scarf_tricera", @"antler_dino", @"bronto_santa",
             @"dino_trex", @"dino_trike", @"dino_stego", @"dino_bronto", @"dino_ptero"];
}

static NSArray<NSString *> *CBChristmasUnicorns(void) {
    return @[@"santa_unicorn", @"candy_unicorn", @"gift_unicorn", @"wreath_unicorn", @"cocoa_unicorn",
             @"unicorn", @"unicorn_rainbow", @"unicorn_star", @"unicorn_heart", @"unicorn_moon"];
}

static NSArray<NSString *> *CBChristmasThemeSlugs(void) {
    return @[
        @"baby_jesus", @"santa_claus", @"gift_elf", @"reindeer", @"snowman", @"gingerbread",
        @"christmas_tree", @"present", @"sleigh", @"cane_elf", @"stocking", @"candy_cane",
        @"snowflake", @"snow_globe", @"hot_cocoa", @"penguin", @"wreath", @"polar_bear",
        @"gingerbread_house", @"ornament", @"toy_train", @"nutcracker", @"elf_hat", @"mittens",
        @"fireplace", @"milk_cookies", @"star_bethlehem", @"mary", @"joseph", @"angel",
        @"stable", @"wise_men", @"shepherd", @"lamb", @"donkey", @"camel", @"gold_gift",
        @"frankincense", @"myrrh", @"dove", @"holy_bible", @"church", @"advent_candle",
        @"cross", @"royal_crown", @"angel_harp", @"bethlehem", @"ox", @"inn_door", @"swaddling"
    ];
}

static NSArray<NSString *> *CBBirthdayThemeSlugs(void) {
    return @[
        @"bday_cake", @"bday_balloons", @"bday_present", @"bday_hat", @"bday_confetti",
        @"bday_cupcake", @"bday_icecream", @"bday_pinata", @"bday_horn", @"bday_bag",
        @"bday_streamer", @"bday_candy", @"bday_juice", @"bday_teddy", @"bday_music",
        @"bday_banner", @"bday_sparkler", @"bday_popcorn", @"bday_game", @"bday_candle",
        @"bday_favor"
    ];
}

static NSArray<NSString *> *CBHalloweenThemeSlugs(void) {
    return @[
        @"hall_pumpkin", @"hall_jack", @"hall_ghost", @"hall_bat", @"hall_candycorn",
        @"hall_cat", @"hall_witchhat", @"hall_spider", @"hall_moon", @"hall_house",
        @"hall_broom", @"hall_owl", @"hall_cauldron", @"hall_bucket", @"hall_cobweb",
        @"hall_apple", @"hall_lollipop", @"hall_costume", @"hall_crow"
    ];
}

static NSArray<NSString *> *CBPartyThemeSlugs(void) {
    return @[
        @"party_pizza", @"party_soda", @"party_disco", @"party_glasses", @"party_trophy",
        @"party_ticket", @"party_fireworks", @"party_die", @"party_balloons", @"party_cake",
        @"party_hat", @"party_confetti", @"party_music", @"party_popcorn", @"party_game",
        @"party_banner", @"party_sparkler", @"party_horn", @"party_candy", @"party_present",
        @"party_cupcake"
    ];
}

static NSDictionary<NSString *, NSString *> *CBAllLabels(void) {
    return @{
        @"baby_jesus": @"Baby Jesus",
        @"santa_unicorn": @"Santa Unicorn",
        @"santa_trex": @"Santa T-Rex",
        @"santa_claus": @"Santa Claus",
        @"gift_elf": @"Elf with Gift",
        @"reindeer": @"Reindeer",
        @"snowman": @"Snowman",
        @"lights_stego": @"Dino Lights",
        @"candy_unicorn": @"Candy Unicorn",
        @"gingerbread": @"Gingerbread",
        @"christmas_tree": @"Christmas Tree",
        @"present": @"Gift Box",
        @"sleigh": @"Santa's Sleigh",
        @"scarf_tricera": @"Scarf Dino",
        @"gift_unicorn": @"Gift Unicorn",
        @"cane_elf": @"Candy Cane Elf",
        @"stocking": @"Toy Stocking",
        @"candy_cane": @"Candy Cane",
        @"snowflake": @"Snowflake",
        @"antler_dino": @"Reindeer Dino",
        @"wreath_unicorn": @"Wreath Unicorn",
        @"snow_globe": @"Snow Globe",
        @"hot_cocoa": @"Hot Cocoa",
        @"penguin": @"Santa Penguin",
        @"wreath": @"Wreath",
        @"polar_bear": @"Polar Bear",
        @"gingerbread_house": @"Candy House",
        @"ornament": @"Ornament",
        @"toy_train": @"Toy Train",
        @"nutcracker": @"Nutcracker",
        @"elf_hat": @"Elf Hat",
        @"mittens": @"Mittens",
        @"fireplace": @"Fireplace",
        @"bronto_santa": @"Santa Bronto",
        @"cocoa_unicorn": @"Cocoa Unicorn",
        @"milk_cookies": @"Milk & Cookies",
        @"star_bethlehem": @"Bethlehem Star",
        @"mary": @"Mary",
        @"joseph": @"Joseph",
        @"angel": @"Angel",
        @"stable": @"Stable",
        @"wise_men": @"Three Wise Men",
        @"shepherd": @"Shepherd",
        @"lamb": @"Little Lamb",
        @"donkey": @"Donkey",
        @"camel": @"Camel",
        @"gold_gift": @"Gold",
        @"frankincense": @"Frankincense",
        @"myrrh": @"Myrrh",
        @"dove": @"Peace Dove",
        @"holy_bible": @"Holy Bible",
        @"church": @"Church",
        @"advent_candle": @"Advent Candle",
        @"cross": @"Cross",
        @"royal_crown": @"Royal Crown",
        @"angel_harp": @"Angel Harp",
        @"bethlehem": @"Bethlehem",
        @"ox": @"Stable Ox",
        @"inn_door": @"Inn Door",
        @"swaddling": @"Swaddling",
        @"dino_trex": @"T-Rex",
        @"dino_trike": @"Triceratops",
        @"dino_stego": @"Stegosaurus",
        @"dino_bronto": @"Brontosaurus",
        @"dino_ptero": @"Pterodactyl",
        @"unicorn": @"Unicorn",
        @"unicorn_rainbow": @"Rainbow Unicorn",
        @"unicorn_star": @"Star Unicorn",
        @"unicorn_heart": @"Heart Unicorn",
        @"unicorn_moon": @"Moon Unicorn",
        @"bday_cake": @"Birthday Cake",
        @"bday_balloons": @"Balloons",
        @"bday_present": @"Present",
        @"bday_hat": @"Party Hat",
        @"bday_confetti": @"Confetti",
        @"bday_cupcake": @"Cupcake",
        @"bday_icecream": @"Ice Cream",
        @"bday_pinata": @"Piñata",
        @"bday_horn": @"Party Horn",
        @"bday_bag": @"Gift Bag",
        @"bday_streamer": @"Streamer",
        @"bday_candy": @"Candy",
        @"bday_juice": @"Juice Box",
        @"bday_teddy": @"Teddy Bear",
        @"bday_music": @"Music",
        @"bday_banner": @"Banner",
        @"bday_sparkler": @"Sparkler",
        @"bday_popcorn": @"Popcorn",
        @"bday_game": @"Party Game",
        @"bday_candle": @"Candle",
        @"bday_favor": @"Party Favor",
        @"hall_pumpkin": @"Pumpkin",
        @"hall_jack": @"Jack-o'-Lantern",
        @"hall_ghost": @"Ghost",
        @"hall_bat": @"Bat",
        @"hall_candycorn": @"Candy Corn",
        @"hall_cat": @"Black Cat",
        @"hall_witchhat": @"Witch Hat",
        @"hall_spider": @"Spider",
        @"hall_moon": @"Full Moon",
        @"hall_house": @"Haunted House",
        @"hall_broom": @"Broomstick",
        @"hall_owl": @"Owl",
        @"hall_cauldron": @"Cauldron",
        @"hall_bucket": @"Candy Bucket",
        @"hall_cobweb": @"Cobweb",
        @"hall_apple": @"Candy Apple",
        @"hall_lollipop": @"Lollipop",
        @"hall_costume": @"Costume",
        @"hall_crow": @"Crow",
        @"party_pizza": @"Pizza",
        @"party_soda": @"Soda",
        @"party_disco": @"Disco Ball",
        @"party_glasses": @"Sunglasses",
        @"party_trophy": @"Trophy",
        @"party_ticket": @"Ticket",
        @"party_fireworks": @"Fireworks",
        @"party_die": @"Game Die",
        @"party_balloons": @"Balloons",
        @"party_cake": @"Party Cake",
        @"party_hat": @"Party Hat",
        @"party_confetti": @"Confetti",
        @"party_music": @"Music",
        @"party_popcorn": @"Popcorn",
        @"party_game": @"Party Game",
        @"party_banner": @"Banner",
        @"party_sparkler": @"Sparkler",
        @"party_horn": @"Party Horn",
        @"party_candy": @"Candy",
        @"party_present": @"Present",
        @"party_cupcake": @"Cupcake",
    };
}

static uint32_t CBRand(uint32_t *state) {
    *state = (*state * 1103515245u) + 12345u;
    return *state;
}

static void CBShuffleMutable(NSMutableArray *arr, uint32_t *state) {
    for (NSInteger i = (NSInteger)arr.count - 1; i > 0; i--) {
        NSInteger j;
        if (state) {
            j = (NSInteger)(CBRand(state) % (uint32_t)(i + 1));
        } else {
            j = (NSInteger)arc4random_uniform((uint32_t)(i + 1));
        }
        [arr exchangeObjectAtIndex:i withObjectAtIndex:j];
    }
}

static NSString *CBPickOne(NSArray<NSString *> *items, uint32_t *state) {
    if (items.count == 0) return nil;
    NSUInteger idx;
    if (state) idx = CBRand(state) % items.count;
    else idx = arc4random_uniform((uint32_t)items.count);
    return items[idx];
}

@implementation CBData

+ (NSInteger)deckCount {
    return 4;
}

+ (NSArray<NSString *> *)themeSlugsForDeck:(CBDeckType)deck {
    if (deck == CBDeckBirthday) return CBBirthdayThemeSlugs();
    if (deck == CBDeckHalloween) return CBHalloweenThemeSlugs();
    if (deck == CBDeckParty) return CBPartyThemeSlugs();
    return CBChristmasThemeSlugs();
}

+ (NSArray<NSString *> *)dinosaurSlugsForDeck:(CBDeckType)deck {
    return (deck == CBDeckChristmas) ? CBChristmasDinos() : CBSharedDinos();
}

+ (NSArray<NSString *> *)unicornSlugsForDeck:(CBDeckType)deck {
    return (deck == CBDeckChristmas) ? CBChristmasUnicorns() : CBSharedUnicorns();
}

+ (NSArray<NSString *> *)slugsForDeck:(CBDeckType)deck {
    NSMutableArray *arr = [NSMutableArray array];
    NSMutableSet *seen = [NSMutableSet set];
    void (^addAll)(NSArray *) = ^(NSArray *items) {
        for (NSString *slug in items) {
            if (![seen containsObject:slug]) {
                [seen addObject:slug];
                [arr addObject:slug];
            }
        }
    };
    addAll([self themeSlugsForDeck:deck]);
    addAll([self dinosaurSlugsForDeck:deck]);
    addAll([self unicornSlugsForDeck:deck]);
    if (deck == CBDeckBirthday) {
        addAll([CBPhotos activePhotoSlugs]);
    }
    return arr;
}

+ (BOOL)slugIsDinosaur:(NSString *)slug {
    if (!slug.length) return NO;
    if ([CBChristmasDinos() containsObject:slug]) return YES;
    return [slug hasPrefix:@"dino_"];
}

+ (BOOL)slugIsUnicorn:(NSString *)slug {
    if (!slug.length) return NO;
    if ([CBChristmasUnicorns() containsObject:slug]) return YES;
    return [slug hasPrefix:@"unicorn"];
}

+ (BOOL)slugIsKidPhoto:(NSString *)slug {
    return [slug hasPrefix:@"kid_photo_"];
}

+ (NSArray<NSString *> *)requiredSlugsForDeck:(CBDeckType)deck {
    if (deck == CBDeckChristmas) return @[@"baby_jesus"];
    return @[];
}

+ (NSString *)labelForSlug:(NSString *)slug {
    if ([self slugIsKidPhoto:slug]) {
        NSString *num = [slug substringFromIndex:[@"kid_photo_" length]];
        return [NSString stringWithFormat:@"Photo %@", num];
    }
    static NSDictionary<NSString *, NSString *> *labels = nil;
    if (!labels) labels = CBAllLabels();
    NSString *val = labels[slug];
    return val ? val : slug;
}

+ (NSString *)titleForDeck:(CBDeckType)deck {
    if (deck == CBDeckBirthday) return @"BIRTHDAY BINGO";
    if (deck == CBDeckHalloween) return @"HALLOWEEN BINGO";
    if (deck == CBDeckParty) return @"PARTY BINGO";
    return @"CHRISTMAS BINGO";
}

+ (NSString *)shortNameForDeck:(CBDeckType)deck {
    if (deck == CBDeckBirthday) return @"Birthday";
    if (deck == CBDeckHalloween) return @"Halloween";
    if (deck == CBDeckParty) return @"Party";
    return @"Christmas";
}

+ (NSString *)deckKey:(CBDeckType)deck {
    if (deck == CBDeckBirthday) return @"birthday";
    if (deck == CBDeckHalloween) return @"halloween";
    if (deck == CBDeckParty) return @"party";
    return @"christmas";
}

+ (CBDeckType)deckFromKey:(NSString *)key {
    if ([key isEqualToString:@"birthday"]) return CBDeckBirthday;
    if ([key isEqualToString:@"halloween"]) return CBDeckHalloween;
    if ([key isEqualToString:@"party"]) return CBDeckParty;
    if ([key isEqualToString:@"nativity"] || [key isEqualToString:@"fun"]) return CBDeckChristmas;
    return CBDeckChristmas;
}

+ (CBDeckType)nextDeck:(CBDeckType)deck {
    return (CBDeckType)(((NSInteger)deck + 1) % [self deckCount]);
}

+ (UIColor *)accentColorForDeck:(CBDeckType)deck {
    if (deck == CBDeckBirthday) return [UIColor colorWithRed:0.86 green:0.28 blue:0.55 alpha:1.0];
    if (deck == CBDeckHalloween) return [UIColor colorWithRed:0.90 green:0.45 blue:0.10 alpha:1.0];
    if (deck == CBDeckParty) return [UIColor colorWithRed:0.20 green:0.42 blue:0.82 alpha:1.0];
    return [UIColor colorWithRed:0.72 green:0.13 blue:0.17 alpha:1.0];
}

+ (NSInteger)presetCardCount {
    return 10;
}

+ (NSArray<NSString *> *)buildCardForDeck:(CBDeckType)deck state:(uint32_t *)state {
    NSArray *dinos = [self dinosaurSlugsForDeck:deck];
    NSArray *unis = [self unicornSlugsForDeck:deck];
    NSMutableArray *card = [NSMutableArray array];
    NSMutableSet *used = [NSMutableSet set];

    void (^addSlug)(NSString *) = ^(NSString *slug) {
        if (!slug.length || [used containsObject:slug]) return;
        [used addObject:slug];
        [card addObject:slug];
    };

    for (NSString *req in [self requiredSlugsForDeck:deck]) {
        addSlug(req);
    }
    addSlug(CBPickOne(dinos, state));
    addSlug(CBPickOne(unis, state));

    if (deck == CBDeckBirthday) {
        NSMutableArray *photos = [[CBPhotos activePhotoSlugs] mutableCopy];
        CBShuffleMutable(photos, state);
        NSInteger want = MIN((NSInteger)photos.count, 4);
        for (NSInteger i = 0; i < want; i++) {
            addSlug(photos[i]);
        }
    }

    NSMutableArray *pool = [[self slugsForDeck:deck] mutableCopy];
    CBShuffleMutable(pool, state);
    for (NSString *slug in pool) {
        if (card.count >= 24) break;
        addSlug(slug);
    }

    while (card.count < 24 && pool.count > 0) {
        addSlug(pool[card.count % pool.count]);
        if (used.count >= pool.count) break;
    }

    CBShuffleMutable(card, state);
    if (card.count > 24) {
        return [card subarrayWithRange:NSMakeRange(0, 24)];
    }
    return card;
}

+ (NSArray<NSString *> *)presetCard:(NSInteger)index forDeck:(CBDeckType)deck {
    if (index < 0 || index >= [self presetCardCount]) index = 0;
    uint32_t state = (uint32_t)(1000 + ((NSInteger)deck + 1) * 97 + (index + 1) * 13);
    if (deck == CBDeckBirthday) {
        state ^= (uint32_t)([CBPhotos photoRevision] * 31 + [CBPhotos activePhotoSlugs].count * 17);
    }
    return [self buildCardForDeck:deck state:&state];
}

+ (NSArray<NSString *> *)shuffledCardForDeck:(CBDeckType)deck {
    return [self buildCardForDeck:deck state:NULL];
}

+ (NSArray<NSString *> *)cardByApplyingRules:(NSArray<NSString *> *)picked forDeck:(CBDeckType)deck {
    NSMutableArray *card = [picked mutableCopy] ?: [NSMutableArray array];
    NSMutableSet *used = [NSMutableSet setWithArray:card];
    NSArray *pool = [self slugsForDeck:deck];

    void (^ensure)(BOOL (^pred)(NSString *), NSArray *) = ^(BOOL (^pred)(NSString *), NSArray *choices) {
        for (NSString *slug in card) {
            if (pred(slug)) return;
        }
        for (NSString *choice in choices) {
            if (![used containsObject:choice]) {
                if (card.count >= 24) {
                    for (NSInteger i = (NSInteger)card.count - 1; i >= 0; i--) {
                        NSString *cur = card[i];
                        if (!pred(cur) && ![self slugIsDinosaur:cur] && ![self slugIsUnicorn:cur]
                            && ![[self requiredSlugsForDeck:deck] containsObject:cur]
                            && ![self slugIsKidPhoto:cur]) {
                            [used removeObject:cur];
                            card[i] = choice;
                            [used addObject:choice];
                            return;
                        }
                    }
                } else {
                    [card addObject:choice];
                    [used addObject:choice];
                    return;
                }
            }
        }
    };

    for (NSString *req in [self requiredSlugsForDeck:deck]) {
        BOOL has = [card containsObject:req];
        if (!has) {
            if (card.count >= 24) {
                card[0] = req;
            } else {
                [card addObject:req];
            }
            [used addObject:req];
        }
    }
    ensure(^BOOL(NSString *s) { return [self slugIsDinosaur:s]; }, [self dinosaurSlugsForDeck:deck]);
    ensure(^BOOL(NSString *s) { return [self slugIsUnicorn:s]; }, [self unicornSlugsForDeck:deck]);

    while (card.count < 24) {
        BOOL added = NO;
        for (NSString *slug in pool) {
            if (![card containsObject:slug]) {
                [card addObject:slug];
                added = YES;
                break;
            }
        }
        if (!added) break;
    }
    if (card.count > 24) {
        return [card subarrayWithRange:NSMakeRange(0, 24)];
    }
    return card;
}

+ (NSArray<NSString *> *)shuffledDrawPileForDeck:(CBDeckType)deck {
    NSMutableArray *arr = [[self slugsForDeck:deck] mutableCopy];
    CBShuffleMutable(arr, NULL);
    return [arr copy];
}

+ (UIImage *)imageForSlug:(NSString *)slug {
    if ([self slugIsKidPhoto:slug]) {
        UIImage *photo = [CBPhotos imageForSlug:slug];
        if (photo) return photo;
    }
    UIImage *bundled = [UIImage imageNamed:[slug stringByAppendingString:@".png"]];
    if (bundled) return bundled;
    return [UIImage imageNamed:slug];
}

+ (NSString *)filePathForSlug:(NSString *)slug {
    if ([self slugIsKidPhoto:slug]) {
        return [CBPhotos pathForSlug:slug];
    }
    return [[NSBundle mainBundle] pathForResource:slug ofType:@"png"];
}

+ (NSArray<NSNumber *> *)winningLineForStampedSet:(NSSet<NSNumber *> *)stamped {
    NSMutableSet *s = [stamped mutableCopy];
    [s addObject:@12];

    static const int lines[12][5] = {
        {0, 1, 2, 3, 4},
        {5, 6, 7, 8, 9},
        {10, 11, 12, 13, 14},
        {15, 16, 17, 18, 19},
        {20, 21, 22, 23, 24},
        {0, 5, 10, 15, 20},
        {1, 6, 11, 16, 21},
        {2, 7, 12, 17, 22},
        {3, 8, 13, 18, 23},
        {4, 9, 14, 19, 24},
        {0, 6, 12, 18, 24},
        {4, 8, 12, 16, 20}
    };

    for (int l = 0; l < 12; l++) {
        BOOL ok = YES;
        for (int k = 0; k < 5; k++) {
            if (![s containsObject:@(lines[l][k])]) {
                ok = NO;
                break;
            }
        }
        if (ok) {
            return @[@(lines[l][0]), @(lines[l][1]), @(lines[l][2]), @(lines[l][3]), @(lines[l][4])];
        }
    }
    return nil;
}

+ (NSString *)slugOnCard:(NSArray<NSString *> *)boardSlugs position:(NSInteger)pos {
    if (pos == 12 || pos < 0 || pos > 24) return nil;
    NSInteger bIdx = (pos < 12) ? pos : (pos - 1);
    if (bIdx < 0 || bIdx >= (NSInteger)boardSlugs.count) return nil;
    return boardSlugs[bIdx];
}

+ (BOOL)cardHasBingo:(NSArray<NSString *> *)boardSlugs calledSlugs:(NSSet<NSString *> *)calledSlugs {
    static const int lines[12][5] = {
        {0, 1, 2, 3, 4},
        {5, 6, 7, 8, 9},
        {10, 11, 12, 13, 14},
        {15, 16, 17, 18, 19},
        {20, 21, 22, 23, 24},
        {0, 5, 10, 15, 20},
        {1, 6, 11, 16, 21},
        {2, 7, 12, 17, 22},
        {3, 8, 13, 18, 23},
        {4, 9, 14, 19, 24},
        {0, 6, 12, 18, 24},
        {4, 8, 12, 16, 20}
    };
    for (int l = 0; l < 12; l++) {
        BOOL ok = YES;
        for (int k = 0; k < 5; k++) {
            int pos = lines[l][k];
            if (pos == 12) continue;
            NSString *slug = [self slugOnCard:boardSlugs position:pos];
            if (!slug.length || ![calledSlugs containsObject:slug]) {
                ok = NO;
                break;
            }
        }
        if (ok) return YES;
    }
    return NO;
}

+ (NSDictionary *)deckPayloadForWeb:(CBDeckType)deck {
    NSArray *slugs = [self slugsForDeck:deck];
    NSMutableDictionary *labels = [NSMutableDictionary dictionary];
    for (NSString *slug in slugs) {
        labels[slug] = [self labelForSlug:slug];
    }
    NSMutableArray *cards = [NSMutableArray array];
    for (NSInteger i = 0; i < [self presetCardCount]; i++) {
        [cards addObject:[self presetCard:i forDeck:deck]];
    }
    return @{
        @"deck": [self deckKey:deck],
        @"title": [self titleForDeck:deck],
        @"slugs": slugs,
        @"labels": labels,
        @"cards": cards,
        @"dinos": [self dinosaurSlugsForDeck:deck],
        @"unicorns": [self unicornSlugsForDeck:deck],
        @"required": [self requiredSlugsForDeck:deck],
        @"photos": (deck == CBDeckBirthday) ? [CBPhotos activePhotoSlugs] : @[],
        @"photoWanted": @4
    };
}

+ (NSDictionary *)allDeckPayloadsForWeb {
    return @{
        @"christmas": [self deckPayloadForWeb:CBDeckChristmas],
        @"birthday": [self deckPayloadForWeb:CBDeckBirthday],
        @"halloween": [self deckPayloadForWeb:CBDeckHalloween],
        @"party": [self deckPayloadForWeb:CBDeckParty]
    };
}

@end
