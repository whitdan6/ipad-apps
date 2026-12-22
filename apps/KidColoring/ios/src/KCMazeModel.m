#import "KCMazeModel.h"

@implementation KCMazeModel

- (BOOL)isCorridorAtCol:(NSInteger)c row:(NSInteger)r {
    if (c < 0 || r < 0 || c >= self.cols || r >= self.rows) return NO;
    const uint8_t *bytes = self.cells.bytes;
    return bytes[r * self.cols + c] != 0;
}

- (BOOL)canMoveFromCol:(NSInteger)c row:(NSInteger)r toCol:(NSInteger)nc row:(NSInteger)nr {
    if (![self isCorridorAtCol:nc row:nr]) return NO;
    NSInteger dc = labs(nc - c), dr = labs(nr - r);
    if (dc + dr == 1) return YES;
    if (!(dc == 0 || dr == 0)) return NO;
    NSInteger stepC = (nc > c) ? 1 : (nc < c ? -1 : 0);
    NSInteger stepR = (nr > r) ? 1 : (nr < r ? -1 : 0);
    NSInteger cc = c, rr = r;
    while (cc != nc || rr != nr) {
        cc += stepC; rr += stepR;
        if (![self isCorridorAtCol:cc row:rr]) return NO;
    }
    return YES;
}

#pragma mark - Generators (codebox/maze.js family)

typedef struct { NSInteger c, r; } KCCell;
typedef NS_ENUM(NSInteger, KCMazeAlgo) {
    KCMazeAlgoBinaryTree = 0,   // easy / predictable rivers
    KCMazeAlgoSidewinder = 1,   // horizontal runs + some branches
    KCMazeAlgoPrims = 2,        // bushy — many short dead ends (simplified Prim's)
    KCMazeAlgoKruskal = 3,      // random spanning tree — lots of traps
    KCMazeAlgoBacktracker = 4   // long winding corridors / long wrong turns
};

static uint32_t kc_rand(uint32_t *state) {
    uint32_t x = *state;
    x ^= x << 13; x ^= x >> 17; x ^= x << 5;
    *state = x ? x : 0xA5A5A5A5u;
    return *state;
}

static void kc_shuffle4(KCCell *dirs, uint32_t *state) {
    for (int i = 3; i > 0; i--) {
        int j = (int)(kc_rand(state) % (uint32_t)(i + 1));
        KCCell tmp = dirs[i]; dirs[i] = dirs[j]; dirs[j] = tmp;
    }
}

static void kc_odd_dims(NSInteger *cols, NSInteger *rows) {
    if ((*cols % 2) == 0) (*cols)++;
    if ((*rows % 2) == 0) (*rows)++;
    if (*cols < 5) *cols = 5;
    if (*rows < 5) *rows = 5;
}

static void kc_init_cells(uint8_t *bytes, NSInteger cols, NSInteger rows) {
    memset(bytes, 0, (size_t)(cols * rows));
    for (NSInteger r = 1; r < rows; r += 2)
        for (NSInteger c = 1; c < cols; c += 2)
            bytes[r * cols + c] = 1;
}

static void kc_link(uint8_t *bytes, NSInteger cols, NSInteger c1, NSInteger r1, NSInteger c2, NSInteger r2) {
    bytes[r1 * cols + c1] = 1;
    bytes[r2 * cols + c2] = 1;
    bytes[((r1 + r2) / 2) * cols + ((c1 + c2) / 2)] = 1;
}

static NSInteger kc_degree(uint8_t *bytes, NSInteger cols, NSInteger rows, NSInteger c, NSInteger r) {
    NSInteger d = 0;
    static const NSInteger dC[4] = {1,-1,0,0}, dR[4] = {0,0,1,-1};
    for (int i = 0; i < 4; i++) {
        NSInteger nc = c + dC[i], nr = r + dR[i];
        if (nc < 0 || nr < 0 || nc >= cols || nr >= rows) continue;
        if (bytes[nr * cols + nc]) d++;
    }
    return d;
}

+ (void)carveBinaryTree:(uint8_t *)bytes cols:(NSInteger)cols rows:(NSInteger)rows rng:(uint32_t *)rng {
    for (NSInteger r = 1; r < rows; r += 2) {
        for (NSInteger c = 1; c < cols; c += 2) {
            BOOL canE = (c + 2 < cols - 1);
            BOOL canS = (r + 2 < rows - 1);
            if (!canE && !canS) continue;
            BOOL goE = (canE && canS) ? ((kc_rand(rng) & 1) != 0) : canE;
            if (goE) kc_link(bytes, cols, c, r, c + 2, r);
            else kc_link(bytes, cols, c, r, c, r + 2);
        }
    }
}

+ (void)carveSidewinder:(uint8_t *)bytes cols:(NSInteger)cols rows:(NSInteger)rows rng:(uint32_t *)rng {
    for (NSInteger r = 1; r < rows; r += 2) {
        NSInteger runStart = 1;
        for (NSInteger c = 1; c < cols; c += 2) {
            BOOL atEastEdge = (c + 2 >= cols - 1);
            BOOL atNorthRow = (r == 1);
            BOOL carveEast = !atEastEdge && (atNorthRow || (kc_rand(rng) % 3) != 0);
            if (carveEast) {
                kc_link(bytes, cols, c, r, c + 2, r);
            } else {
                NSInteger cells = ((c - runStart) / 2) + 1;
                NSInteger pick = runStart + 2 * (NSInteger)(kc_rand(rng) % (uint32_t)MAX(1, cells));
                if (!atNorthRow) kc_link(bytes, cols, pick, r, pick, r - 2);
                else if (!atEastEdge) kc_link(bytes, cols, c, r, c + 2, r);
                runStart = c + 2;
            }
        }
    }
}

+ (void)carveBacktracker:(uint8_t *)bytes cols:(NSInteger)cols rows:(NSInteger)rows rng:(uint32_t *)rng {
    memset(bytes, 0, (size_t)(cols * rows));
    NSInteger stackCap = ((cols / 2) * (rows / 2)) + 8;
    KCCell *stack = malloc(sizeof(KCCell) * (size_t)stackCap);
    NSInteger sp = 0;
    stack[sp++] = (KCCell){1, 1};
    bytes[1 * cols + 1] = 1;
    KCCell deltas[4] = {{2,0},{-2,0},{0,2},{0,-2}};
    while (sp > 0) {
        KCCell cur = stack[sp - 1];
        KCCell order[4] = {deltas[0], deltas[1], deltas[2], deltas[3]};
        kc_shuffle4(order, rng);
        BOOL carved = NO;
        for (int i = 0; i < 4; i++) {
            NSInteger nc = cur.c + order[i].c, nr = cur.r + order[i].r;
            if (nc < 1 || nr < 1 || nc >= cols - 1 || nr >= rows - 1) continue;
            if (bytes[nr * cols + nc]) continue;
            bytes[(cur.r + order[i].r / 2) * cols + (cur.c + order[i].c / 2)] = 1;
            bytes[nr * cols + nc] = 1;
            stack[sp++] = (KCCell){nc, nr};
            carved = YES;
            break;
        }
        if (!carved) sp--;
    }
    free(stack);
}

+ (void)carvePrims:(uint8_t *)bytes cols:(NSInteger)cols rows:(NSInteger)rows rng:(uint32_t *)rng {
    // maze.js Simplified Prim's — random active frontier → bushy dead ends
    memset(bytes, 0, (size_t)(cols * rows));
    NSInteger cellN = ((cols / 2) * (rows / 2)) + 4;
    KCCell *active = malloc(sizeof(KCCell) * (size_t)cellN);
    uint8_t *vis = calloc(1, (size_t)(cols * rows));
    NSInteger an = 0;
    active[an++] = (KCCell){1, 1};
    bytes[1 * cols + 1] = 1;
    vis[1 * cols + 1] = 1;
    KCCell deltas[4] = {{2,0},{-2,0},{0,2},{0,-2}};
    while (an > 0) {
        NSInteger idx = (NSInteger)(kc_rand(rng) % (uint32_t)an);
        KCCell cur = active[idx];
        KCCell opts[4]; NSInteger on = 0;
        for (int i = 0; i < 4; i++) {
            NSInteger nc = cur.c + deltas[i].c, nr = cur.r + deltas[i].r;
            if (nc < 1 || nr < 1 || nc >= cols - 1 || nr >= rows - 1) continue;
            if (vis[nr * cols + nc]) continue;
            opts[on++] = (KCCell){nc, nr};
        }
        if (on == 0) {
            active[idx] = active[--an];
            continue;
        }
        KCCell nxt = opts[kc_rand(rng) % (uint32_t)on];
        bytes[((cur.r + nxt.r) / 2) * cols + ((cur.c + nxt.c) / 2)] = 1;
        bytes[nxt.r * cols + nxt.c] = 1;
        vis[nxt.r * cols + nxt.c] = 1;
        active[an++] = nxt;
    }
    free(active); free(vis);
}

+ (void)carveKruskal:(uint8_t *)bytes cols:(NSInteger)cols rows:(NSInteger)rows rng:(uint32_t *)rng {
    // maze.js Kruskal — shuffled wall list → many short misleading branches
    kc_init_cells(bytes, cols, rows);
    NSInteger cw = cols / 2, ch = rows / 2;
    NSInteger cellCount = cw * ch;
    NSInteger *parent = malloc(sizeof(NSInteger) * (size_t)cellCount);
    for (NSInteger i = 0; i < cellCount; i++) parent[i] = i;
    NSInteger (^find)(NSInteger) = ^NSInteger(NSInteger a) {
        while (parent[a] != a) { parent[a] = parent[parent[a]]; a = parent[a]; }
        return a;
    };
    NSInteger maxEdges = cellCount * 2;
    NSInteger *eC1 = malloc(sizeof(NSInteger) * (size_t)maxEdges);
    NSInteger *eR1 = malloc(sizeof(NSInteger) * (size_t)maxEdges);
    NSInteger *eC2 = malloc(sizeof(NSInteger) * (size_t)maxEdges);
    NSInteger *eR2 = malloc(sizeof(NSInteger) * (size_t)maxEdges);
    NSInteger en = 0;
    for (NSInteger r = 1; r < rows; r += 2) {
        for (NSInteger c = 1; c < cols; c += 2) {
            if (c + 2 < cols - 1) { eC1[en]=c; eR1[en]=r; eC2[en]=c+2; eR2[en]=r; en++; }
            if (r + 2 < rows - 1) { eC1[en]=c; eR1[en]=r; eC2[en]=c; eR2[en]=r+2; en++; }
        }
    }
    for (NSInteger i = en - 1; i > 0; i--) {
        NSInteger j = (NSInteger)(kc_rand(rng) % (uint32_t)(i + 1));
        NSInteger t;
        t=eC1[i]; eC1[i]=eC1[j]; eC1[j]=t;
        t=eR1[i]; eR1[i]=eR1[j]; eR1[j]=t;
        t=eC2[i]; eC2[i]=eC2[j]; eC2[j]=t;
        t=eR2[i]; eR2[i]=eR2[j]; eR2[j]=t;
    }
    for (NSInteger i = 0; i < en; i++) {
        NSInteger c1=eC1[i], r1=eR1[i], c2=eC2[i], r2=eR2[i];
        NSInteger id1 = ((r1/2) * cw + (c1/2));
        NSInteger id2 = ((r2/2) * cw + (c2/2));
        NSInteger a = find(id1), b = find(id2);
        if (a == b) continue;
        parent[b] = a;
        kc_link(bytes, cols, c1, r1, c2, r2);
    }
    free(parent); free(eC1); free(eR1); free(eC2); free(eR2);
}

#pragma mark - Structural difficulty (not just path length)

// feel = path + 4*decisions + 0.45*trapLen + 1.25*maxTrap
// decisions = junctions (deg≥3) on the solution
// trapLen   = total cells in wrong branches off the solution
// maxTrap   = longest single wrong branch

+ (CGFloat)scoreFeelForBytes:(uint8_t *)bytes cols:(NSInteger)cols rows:(NSInteger)rows
                     startC:(NSInteger)sc startR:(NSInteger)sr
                       endC:(NSInteger)ec endR:(NSInteger)er
                   outPath:(NSInteger *)outPath
              outDecisions:(NSInteger *)outDec
                outTrapLen:(NSInteger *)outTrap
                outMaxTrap:(NSInteger *)outMaxTrap {
    NSInteger n = cols * rows;
    NSInteger *dist = malloc(sizeof(NSInteger) * (size_t)n);
    NSInteger *parC = malloc(sizeof(NSInteger) * (size_t)n);
    NSInteger *parR = malloc(sizeof(NSInteger) * (size_t)n);
    for (NSInteger i = 0; i < n; i++) { dist[i] = -1; parC[i] = -1; parR[i] = -1; }
    NSInteger *qx = malloc(sizeof(NSInteger) * (size_t)n);
    NSInteger *qy = malloc(sizeof(NSInteger) * (size_t)n);
    NSInteger qh = 0, qt = 0;
    qx[qt] = sc; qy[qt] = sr; qt++;
    dist[sr * cols + sc] = 0;
    NSInteger dC[4] = {1,-1,0,0}, dR[4] = {0,0,1,-1};
    while (qh < qt) {
        NSInteger c = qx[qh], r = qy[qh]; qh++;
        for (int i = 0; i < 4; i++) {
            NSInteger nc = c + dC[i], nr = r + dR[i];
            if (nc < 0 || nr < 0 || nc >= cols || nr >= rows) continue;
            if (!bytes[nr * cols + nc]) continue;
            if (dist[nr * cols + nc] >= 0) continue;
            dist[nr * cols + nc] = dist[r * cols + c] + 1;
            parC[nr * cols + nc] = c; parR[nr * cols + nc] = r;
            qx[qt] = nc; qy[qt] = nr; qt++;
        }
    }
    if (dist[er * cols + ec] < 0) {
        free(dist); free(parC); free(parR); free(qx); free(qy);
        return -1;
    }
    uint8_t *onSol = calloc(1, (size_t)n);
    NSInteger path = dist[er * cols + ec];
    NSInteger c = ec, r = er;
    while (!(c == sc && r == sr)) {
        onSol[r * cols + c] = 1;
        NSInteger pc = parC[r * cols + c], pr = parR[r * cols + c];
        c = pc; r = pr;
    }
    onSol[sr * cols + sc] = 1;

    NSInteger decisions = 0;
    for (NSInteger rr = 1; rr < rows; rr += 2) {
        for (NSInteger cc = 1; cc < cols; cc += 2) {
            if (!onSol[rr * cols + cc]) continue;
            if (kc_degree(bytes, cols, rows, cc, rr) >= 3) decisions++;
        }
    }

    uint8_t *seenTrap = calloc(1, (size_t)n);
    NSInteger trapLen = 0, maxTrap = 0;
    NSInteger *sx = malloc(sizeof(NSInteger) * (size_t)n);
    NSInteger *sy = malloc(sizeof(NSInteger) * (size_t)n);
    NSInteger *px = malloc(sizeof(NSInteger) * (size_t)n);
    NSInteger *py = malloc(sizeof(NSInteger) * (size_t)n);
    for (NSInteger rr = 1; rr < rows; rr += 2) {
        for (NSInteger cc = 1; cc < cols; cc += 2) {
            if (!onSol[rr * cols + cc]) continue;
            if (kc_degree(bytes, cols, rows, cc, rr) < 3) continue;
            for (int i = 0; i < 4; i++) {
                NSInteger nc = cc + dC[i], nr = rr + dR[i];
                if (nc < 0 || nr < 0 || nc >= cols || nr >= rows) continue;
                if (!bytes[nr * cols + nc]) continue;
                if (onSol[nr * cols + nc]) continue;
                NSInteger sp = 0;
                sx[sp]=nc; sy[sp]=nr; px[sp]=cc; py[sp]=rr; sp++;
                NSInteger branch = 0;
                while (sp > 0) {
                    sp--;
                    NSInteger x = sx[sp], y = sy[sp], ppx = px[sp], ppy = py[sp];
                    if (seenTrap[y * cols + x]) continue;
                    seenTrap[y * cols + x] = 1;
                    branch++;
                    for (int j = 0; j < 4; j++) {
                        NSInteger nx = x + dC[j], ny = y + dR[j];
                        if (nx < 0 || ny < 0 || nx >= cols || ny >= rows) continue;
                        if (!bytes[ny * cols + nx]) continue;
                        if (nx == ppx && ny == ppy) continue;
                        if (onSol[ny * cols + nx]) continue;
                        if (seenTrap[ny * cols + nx]) continue;
                        sx[sp]=nx; sy[sp]=ny; px[sp]=x; py[sp]=y; sp++;
                    }
                }
                trapLen += branch;
                if (branch > maxTrap) maxTrap = branch;
            }
        }
    }

    // Structural hard score (maze.js-inspired): decisions + misleading traps dominate path length.
    // hard = 8*decisions + 0.6*trapLen + 1.5*maxTrap + 0.35*path
    CGFloat feel = 8.0f * (CGFloat)decisions + 0.6f * (CGFloat)trapLen + 1.5f * (CGFloat)maxTrap + 0.35f * (CGFloat)path;
    if (outPath) *outPath = path;
    if (outDec) *outDec = decisions;
    if (outTrap) *outTrap = trapLen;
    if (outMaxTrap) *outMaxTrap = maxTrap;

    free(dist); free(parC); free(parR); free(qx); free(qy);
    free(onSol); free(seenTrap); free(sx); free(sy); free(px); free(py);
    return feel;
}

+ (void)placeStructuralEnd:(KCMazeModel *)m pathLo:(NSInteger)pathLo pathHi:(NSInteger)pathHi {
    // Among reachable ends in the path band, pick the one with highest structural feel
    // (decision junctions + misleading wrong-branch length) — maze.js distance map + hardness.
    uint8_t *bytes = m.cells.mutableBytes;
    NSInteger cols = m.cols, rows = m.rows;
    NSInteger sc = 1, sr = 1;
    NSInteger n = cols * rows;
    NSInteger *dist = malloc(sizeof(NSInteger) * (size_t)n);
    for (NSInteger i = 0; i < n; i++) dist[i] = -1;
    NSInteger *qx = malloc(sizeof(NSInteger) * (size_t)n);
    NSInteger *qy = malloc(sizeof(NSInteger) * (size_t)n);
    NSInteger qh = 0, qt = 0;
    qx[qt]=sc; qy[qt]=sr; qt++;
    dist[sr * cols + sc] = 0;
    NSInteger dC[4]={1,-1,0,0}, dR[4]={0,0,1,-1};
    NSInteger maxD = 0;
    while (qh < qt) {
        NSInteger c=qx[qh], r=qy[qh]; qh++;
        if (dist[r*cols+c] > maxD) maxD = dist[r*cols+c];
        for (int i=0;i<4;i++) {
            NSInteger nc=c+dC[i], nr=r+dR[i];
            if (nc<0||nr<0||nc>=cols||nr>=rows) continue;
            if (!bytes[nr*cols+nc] || dist[nr*cols+nc]>=0) continue;
            dist[nr*cols+nc]=dist[r*cols+c]+1;
            qx[qt]=nc; qy[qt]=nr; qt++;
        }
    }
    if (pathHi > maxD) pathHi = maxD;
    if (pathLo > pathHi) pathLo = MAX(2, pathHi / 2);

    CGFloat bestFeel = -1;
    NSInteger bestC = cols - 2, bestR = rows - 2;
    for (NSInteger r = 1; r < rows; r += 2) {
        for (NSInteger c = 1; c < cols; c += 2) {
            NSInteger d = dist[r * cols + c];
            if (d < pathLo || d > pathHi) continue;
            CGFloat feel = [self scoreFeelForBytes:bytes cols:cols rows:rows
                                           startC:sc startR:sr endC:c endR:r
                                          outPath:NULL outDecisions:NULL outTrapLen:NULL outMaxTrap:NULL];
            if (feel > bestFeel) { bestFeel = feel; bestC = c; bestR = r; }
        }
    }
    free(dist); free(qx); free(qy);
    m.startCol = sc; m.startRow = sr;
    m.endCol = bestC; m.endRow = bestR;
    bytes[sr * cols + sc] = 1;
    bytes[bestR * cols + bestC] = 1;
}

+ (KCMazeModel *)mazeNamed:(NSString *)name
                      cols:(NSInteger)cols
                      rows:(NSInteger)rows
                      seed:(uint32_t)seed
                     algo:(KCMazeAlgo)algo
                   pathLo:(NSInteger)pathLo
                   pathHi:(NSInteger)pathHi {
    kc_odd_dims(&cols, &rows);
    KCMazeModel *m = [[KCMazeModel alloc] init];
    m.name = name;
    m.cols = cols;
    m.rows = rows;
    m.cells = [NSMutableData dataWithLength:(NSUInteger)(cols * rows)];
    uint8_t *bytes = m.cells.mutableBytes;
    uint32_t rng = seed ? seed : 1;

    switch (algo) {
        case KCMazeAlgoBacktracker:
            [self carveBacktracker:bytes cols:cols rows:rows rng:&rng];
            break;
        case KCMazeAlgoPrims:
            [self carvePrims:bytes cols:cols rows:rows rng:&rng];
            break;
        case KCMazeAlgoKruskal:
            [self carveKruskal:bytes cols:cols rows:rows rng:&rng];
            break;
        case KCMazeAlgoSidewinder:
            kc_init_cells(bytes, cols, rows);
            [self carveSidewinder:bytes cols:cols rows:rows rng:&rng];
            break;
        case KCMazeAlgoBinaryTree:
        default:
            kc_init_cells(bytes, cols, rows);
            [self carveBinaryTree:bytes cols:cols rows:rows rng:&rng];
            break;
    }
    [self placeStructuralEnd:m pathLo:pathLo pathHi:pathHi];
    return m;
}

+ (BOOL)mazeIsSolvable:(KCMazeModel *)m {
    if (!m) return NO;
    NSInteger n = m.cols * m.rows;
    uint8_t *seen = calloc(1, (size_t)n);
    NSInteger *qx = malloc(sizeof(NSInteger) * (size_t)n);
    NSInteger *qy = malloc(sizeof(NSInteger) * (size_t)n);
    NSInteger qh = 0, qt = 0;
    qx[qt]=m.startCol; qy[qt]=m.startRow; qt++;
    seen[m.startRow * m.cols + m.startCol] = 1;
    NSInteger dC[4]={1,-1,0,0}, dR[4]={0,0,1,-1};
    BOOL ok = NO;
    while (qh < qt) {
        NSInteger c=qx[qh], r=qy[qh]; qh++;
        if (c == m.endCol && r == m.endRow) { ok = YES; break; }
        for (int i=0;i<4;i++) {
            NSInteger nc=c+dC[i], nr=r+dR[i];
            if (![m isCorridorAtCol:nc row:nr]) continue;
            NSInteger key = nr * m.cols + nc;
            if (seen[key]) continue;
            seen[key]=1; qx[qt]=nc; qy[qt]=nr; qt++;
        }
    }
    free(seen); free(qx); free(qy);
    return ok;
}

+ (NSArray<KCMazeModel *> *)allMazes {
    // 20 mazes. Algorithm ramp (maze.js): BinaryTree → Sidewinder → Prim's → Kruskal.
    // hard = 8*decisions + 0.6*trapLen + 1.5*maxTrap + 0.35*path
    // Early ~1.75× hard steps; late maximize junctions + misleading traps.
    struct {
        const char *name;
        NSInteger cols, rows;
        uint32_t seed;
        KCMazeAlgo algo;
        NSInteger pathLo, pathHi;
    } specs[] = {
        { "Egg Hunt",         7,  5,  1001, KCMazeAlgoBinaryTree,   3,  10 },
        { "Bone Path",        7,  7,  2000, KCMazeAlgoBinaryTree,   4,  12 },
        { "Nest Run",         9,  9,  3003, KCMazeAlgoSidewinder,   6,  16 },
        { "Pebble Trail",    11, 11,  4161, KCMazeAlgoSidewinder,   8,  20 },
        { "Volcano",         15, 13,  5041, KCMazeAlgoSidewinder,  10,  28 },
        { "Lava Creek",      17, 17,  6033, KCMazeAlgoPrims,       12,  30 },
        { "Swamp",           19, 19,  7074, KCMazeAlgoPrims,       12,  32 },
        { "Reed Maze",       21, 19,  8446, KCMazeAlgoKruskal,     10,  30 },
        { "Canyon",          23, 21,  9370, KCMazeAlgoPrims,       14,  40 },
        { "Cliff Walk",      23, 23, 10454, KCMazeAlgoKruskal,     16,  44 },
        { "Fossil",          25, 23, 11496, KCMazeAlgoPrims,       24,  64 },
        { "Tar Pit",         25, 25, 12678, KCMazeAlgoKruskal,     36,  90 },
        { "Boss Nest",       27, 25, 13602, KCMazeAlgoKruskal,     30,  80 },
        { "Twin Horns",      29, 27, 14447, KCMazeAlgoPrims,       28,  70 },
        { "Amber Cave",      29, 29, 15297, KCMazeAlgoKruskal,     36,  90 },
        { "Crystal Shaft",   31, 31, 16579, KCMazeAlgoPrims,       28,  70 },
        { "Thunder Pass",    33, 31, 17660, KCMazeAlgoKruskal,     40, 100 },
        { "Shadow Grove",    33, 33, 18688, KCMazeAlgoPrims,       30,  80 },
        { "Apex Run",        35, 35, 19144, KCMazeAlgoKruskal,     40, 100 },
        { "Dino Labyrinth",  39, 35, 20420, KCMazeAlgoKruskal,     50, 120 },
    };
    NSMutableArray *out = [NSMutableArray arrayWithCapacity:20];
    for (size_t i = 0; i < sizeof(specs)/sizeof(specs[0]); i++) {
        KCMazeModel *m = [self mazeNamed:[NSString stringWithUTF8String:specs[i].name]
                                   cols:specs[i].cols rows:specs[i].rows
                                   seed:specs[i].seed algo:specs[i].algo
                                 pathLo:specs[i].pathLo pathHi:specs[i].pathHi];
        if (![self mazeIsSolvable:m]) {
            m = [self mazeNamed:[NSString stringWithUTF8String:specs[i].name]
                          cols:specs[i].cols rows:specs[i].rows
                          seed:specs[i].seed + 99 algo:KCMazeAlgoPrims
                        pathLo:4 pathHi:999];
        }
        [out addObject:m];
    }
    return out;
}

@end
