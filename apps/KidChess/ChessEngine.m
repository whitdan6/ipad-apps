#import "ChessEngine.h"

static const int kPieceValues[7] = {0, 100, 320, 330, 500, 900, 20000};

static const int kPawnPST[64] = {
     0,  0,  0,  0,  0,  0,  0,  0,
    50, 50, 50, 50, 50, 50, 50, 50,
    10, 10, 20, 30, 30, 20, 10, 10,
     5,  5, 10, 25, 25, 10,  5,  5,
     0,  0,  0, 20, 20,  0,  0,  0,
     5, -5,-10,  0,  0,-10, -5,  5,
     5, 10, 10,-20,-20, 10, 10,  5,
     0,  0,  0,  0,  0,  0,  0,  0
};

static const int kKnightPST[64] = {
    -50,-40,-30,-30,-30,-30,-40,-50,
    -40,-20,  0,  0,  0,  0,-20,-40,
    -30,  0, 10, 15, 15, 10,  0,-30,
    -30,  5, 15, 20, 20, 15,  5,-30,
    -30,  0, 15, 20, 20, 15,  0,-30,
    -30,  5, 10, 15, 15, 10,  5,-30,
    -40,-20,  0,  5,  5,  0,-20,-40,
    -50,-40,-30,-30,-30,-30,-40,-50
};

static const int kBishopPST[64] = {
    -20,-10,-10,-10,-10,-10,-10,-20,
    -10,  0,  0,  0,  0,  0,  0,-10,
    -10,  0,  5, 10, 10,  5,  0,-10,
    -10,  5,  5, 10, 10,  5,  5,-10,
    -10,  0, 10, 10, 10, 10,  0,-10,
    -10, 10, 10, 10, 10, 10, 10,-10,
    -10,  5,  0,  0,  0,  0,  5,-10,
    -20,-10,-10,-10,-10,-10,-10,-20
};

static const int kRookPST[64] = {
     0,  0,  0,  0,  0,  0,  0,  0,
     5, 10, 10, 10, 10, 10, 10,  5,
    -5,  0,  0,  0,  0,  0,  0, -5,
    -5,  0,  0,  0,  0,  0,  0, -5,
    -5,  0,  0,  0,  0,  0,  0, -5,
    -5,  0,  0,  0,  0,  0,  0, -5,
    -5,  0,  0,  0,  0,  0,  0, -5,
     0,  0,  0,  5,  5,  0,  0,  0
};

static const int kQueenPST[64] = {
    -20,-10,-10, -5, -5,-10,-10,-20,
    -10,  0,  0,  0,  0,  0,  0,-10,
    -10,  0,  5,  5,  5,  5,  0,-10,
     -5,  0,  5,  5,  5,  5,  0, -5,
      0,  0,  5,  5,  5,  5,  0, -5,
    -10,  5,  5,  5,  5,  5,  0,-10,
    -10,  0,  5,  0,  0,  0,  0,-10,
    -20,-10,-10, -5, -5,-10,-10,-20
};

static const int kKingPST[64] = {
    -30,-40,-40,-50,-50,-40,-40,-30,
    -30,-40,-40,-50,-50,-40,-40,-30,
    -30,-40,-40,-50,-50,-40,-40,-30,
    -30,-40,-40,-50,-50,-40,-40,-30,
    -20,-30,-30,-40,-40,-30,-30,-20,
    -10,-20,-20,-20,-20,-20,-20,-10,
     20, 20,  0,  0,  0,  0, 20, 20,
     20, 30, 10,  0,  0, 10, 30, 20
};

typedef struct {
    int from;
    int to;
    int promo;
} RawMove;

@interface ChessEngine () {
    int _board[64];
}
@end

@implementation ChessEngine

- (instancetype)init {
    self = [super init];
    if (self) {
        [self resetToStartingPosition];
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    ChessEngine *copy = [[[self class] allocWithZone:zone] init];
    memcpy(copy->_board, _board, sizeof(_board));
    copy.sideToMove = self.sideToMove;
    copy.castlingRights = self.castlingRights;
    copy.enPassantSquare = self.enPassantSquare;
    copy.halfmoveClock = self.halfmoveClock;
    copy.fullmoveNumber = self.fullmoveNumber;
    copy.lastMoveFrom = self.lastMoveFrom;
    copy.lastMoveTo = self.lastMoveTo;
    return copy;
}

- (void)resetToStartingPosition {
    [self loadFEN:@"rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"];
    self.lastMoveFrom = -1;
    self.lastMoveTo = -1;
}

- (int)pieceAtSquare:(int)sq {
    if (sq < 0 || sq >= 64) return 0;
    return _board[sq];
}

- (void)setPiece:(int)piece atSquare:(int)sq {
    if (sq >= 0 && sq < 64) {
        _board[sq] = piece;
    }
}

+ (int)squareFromAlgebraic:(NSString *)alg {
    if (alg.length < 2) return -1;
    unichar fileCh = [alg characterAtIndex:0];
    unichar rankCh = [alg characterAtIndex:1];
    int col = fileCh - 'a';
    int rank = rankCh - '1';
    if (col < 0 || col > 7 || rank < 0 || rank > 7) return -1;
    int row = 7 - rank;
    return row * 8 + col;
}

+ (NSString *)algebraicFromSquare:(int)sq {
    if (sq < 0 || sq >= 64) return @"-";
    int row = sq / 8;
    int col = sq % 8;
    char buf[3];
    buf[0] = (char)('a' + col);
    buf[1] = (char)('1' + (7 - row));
    buf[2] = '\0';
    return [NSString stringWithUTF8String:buf];
}

- (BOOL)loadFEN:(NSString *)fen {
    NSArray *parts = [fen componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceCharacterSet]];
    NSMutableArray *tokens = [NSMutableArray array];
    for (NSString *p in parts) {
        if (p.length > 0) [tokens addObject:p];
    }
    if (tokens.count < 4) return NO;

    memset(_board, 0, sizeof(_board));
    NSArray *ranks = [tokens[0] componentsSeparatedByString:@"/"];
    if (ranks.count != 8) return NO;

    for (int r = 0; r < 8; r++) {
        NSString *rankStr = ranks[r];
        int c = 0;
        for (NSUInteger i = 0; i < rankStr.length; i++) {
            unichar ch = [rankStr characterAtIndex:i];
            if (ch >= '1' && ch <= '8') {
                c += (ch - '0');
            } else {
                if (c >= 8) return NO;
                int color = (ch >= 'A' && ch <= 'Z') ? ChessColorWhite : ChessColorBlack;
                unichar lower = (ch >= 'A' && ch <= 'Z') ? (ch + 32) : ch;
                int p = PieceNone;
                if (lower == 'p') p = PiecePawn;
                else if (lower == 'n') p = PieceKnight;
                else if (lower == 'b') p = PieceBishop;
                else if (lower == 'r') p = PieceRook;
                else if (lower == 'q') p = PieceQueen;
                else if (lower == 'k') p = PieceKing;
                else return NO;
                _board[r * 8 + c] = color * p;
                c++;
            }
        }
        if (c != 8) return NO;
    }

    self.sideToMove = [tokens[1] isEqualToString:@"b"] ? ChessColorBlack : ChessColorWhite;

    int cr = 0;
    NSString *castling = tokens[2];
    if ([castling rangeOfString:@"K"].location != NSNotFound) cr |= 1;
    if ([castling rangeOfString:@"Q"].location != NSNotFound) cr |= 2;
    if ([castling rangeOfString:@"k"].location != NSNotFound) cr |= 4;
    if ([castling rangeOfString:@"q"].location != NSNotFound) cr |= 8;
    self.castlingRights = cr;

    NSString *ep = tokens[3];
    if ([ep isEqualToString:@"-"]) {
        self.enPassantSquare = -1;
    } else {
        self.enPassantSquare = [ChessEngine squareFromAlgebraic:ep];
    }

    self.halfmoveClock = (tokens.count > 4) ? [tokens[4] intValue] : 0;
    self.fullmoveNumber = (tokens.count > 5) ? MAX(1, [tokens[5] intValue]) : 1;
    self.lastMoveFrom = -1;
    self.lastMoveTo = -1;
    return YES;
}

- (NSString *)exportFEN {
    NSMutableString *fen = [NSMutableString string];
    for (int r = 0; r < 8; r++) {
        int empty = 0;
        for (int c = 0; c < 8; c++) {
            int p = _board[r * 8 + c];
            if (p == 0) {
                empty++;
            } else {
                if (empty > 0) {
                    [fen appendFormat:@"%d", empty];
                    empty = 0;
                }
                int absP = abs(p);
                const char *chars = " PNBRQK";
                char ch = chars[absP];
                if (p < 0) ch = (char)(ch + 32);
                [fen appendFormat:@"%c", ch];
            }
        }
        if (empty > 0) [fen appendFormat:@"%d", empty];
        if (r < 7) [fen appendString:@"/"];
    }
    [fen appendString:(self.sideToMove == ChessColorWhite) ? @" w " : @" b "];

    NSMutableString *cr = [NSMutableString string];
    if (self.castlingRights & 1) [cr appendString:@"K"];
    if (self.castlingRights & 2) [cr appendString:@"Q"];
    if (self.castlingRights & 4) [cr appendString:@"k"];
    if (self.castlingRights & 8) [cr appendString:@"q"];
    if (cr.length == 0) [cr appendString:@"-"];
    [fen appendString:cr];

    [fen appendFormat:@" %@ %d %d",
     (self.enPassantSquare >= 0) ? [ChessEngine algebraicFromSquare:self.enPassantSquare] : @"-",
     self.halfmoveClock,
     self.fullmoveNumber];
    return fen;
}

- (int)kingSquareForColor:(ChessColor)color {
    int target = color * PieceKing;
    for (int i = 0; i < 64; i++) {
        if (_board[i] == target) return i;
    }
    return -1;
}

- (BOOL)isSquare:(int)sq attackedBy:(ChessColor)attacker {
    int r = sq / 8;
    int c = sq % 8;

    // Pawns
    int pawnDir = (attacker == ChessColorWhite) ? 1 : -1; // attacker pawn sits at r + pawnDir
    int pr = r + pawnDir;
    if (pr >= 0 && pr < 8) {
        if (c - 1 >= 0 && _board[pr * 8 + (c - 1)] == attacker * PiecePawn) return YES;
        if (c + 1 < 8 && _board[pr * 8 + (c + 1)] == attacker * PiecePawn) return YES;
    }

    // Knights
    static const int kDr[8] = {-2,-2,-1,-1, 1, 1, 2, 2};
    static const int kDc[8] = {-1, 1,-2, 2,-2, 2,-1, 1};
    for (int i = 0; i < 8; i++) {
        int nr = r + kDr[i], nc = c + kDc[i];
        if (nr >= 0 && nr < 8 && nc >= 0 && nc < 8) {
            if (_board[nr * 8 + nc] == attacker * PieceKnight) return YES;
        }
    }

    // King
    for (int dr = -1; dr <= 1; dr++) {
        for (int dc = -1; dc <= 1; dc++) {
            if (dr == 0 && dc == 0) continue;
            int kr = r + dr, kc = c + dc;
            if (kr >= 0 && kr < 8 && kc >= 0 && kc < 8) {
                if (_board[kr * 8 + kc] == attacker * PieceKing) return YES;
            }
        }
    }

    // Orthogonal (Rook / Queen)
    static const int oDr[4] = {-1, 1, 0, 0};
    static const int oDc[4] = { 0, 0,-1, 1};
    for (int d = 0; d < 4; d++) {
        int cr = r + oDr[d], cc = c + oDc[d];
        while (cr >= 0 && cr < 8 && cc >= 0 && cc < 8) {
            int p = _board[cr * 8 + cc];
            if (p != 0) {
                if (p == attacker * PieceRook || p == attacker * PieceQueen) return YES;
                break;
            }
            cr += oDr[d];
            cc += oDc[d];
        }
    }

    // Diagonal (Bishop / Queen)
    static const int dDr[4] = {-1,-1, 1, 1};
    static const int dDc[4] = {-1, 1,-1, 1};
    for (int d = 0; d < 4; d++) {
        int cr = r + dDr[d], cc = c + dDc[d];
        while (cr >= 0 && cr < 8 && cc >= 0 && cc < 8) {
            int p = _board[cr * 8 + cc];
            if (p != 0) {
                if (p == attacker * PieceBishop || p == attacker * PieceQueen) return YES;
                break;
            }
            cr += dDr[d];
            cc += dDc[d];
        }
    }

    return NO;
}

- (BOOL)isInCheck:(ChessColor)color {
    int kSq = [self kingSquareForColor:color];
    if (kSq < 0) return NO;
    ChessColor opp = (color == ChessColorWhite) ? ChessColorBlack : ChessColorWhite;
    return [self isSquare:kSq attackedBy:opp];
}

- (int)generatePseudoMoves:(RawMove *)outMoves max:(int)maxMoves {
    int count = 0;
    ChessColor us = self.sideToMove;
    ChessColor them = (us == ChessColorWhite) ? ChessColorBlack : ChessColorWhite;

    for (int sq = 0; sq < 64 && count < maxMoves; sq++) {
        int p = _board[sq];
        if (p == 0 || (p > 0 ? ChessColorWhite : ChessColorBlack) != us) continue;
        int type = abs(p);
        int r = sq / 8;
        int c = sq % 8;

        if (type == PiecePawn) {
            int dir = (us == ChessColorWhite) ? -1 : 1;
            int startRow = (us == ChessColorWhite) ? 6 : 1;
            int promoRow = (us == ChessColorWhite) ? 0 : 7;

            int fwdR = r + dir;
            if (fwdR >= 0 && fwdR < 8 && _board[fwdR * 8 + c] == 0) {
                int to = fwdR * 8 + c;
                if (fwdR == promoRow) {
                    int promos[4] = {PieceQueen, PieceRook, PieceBishop, PieceKnight};
                    for (int i = 0; i < 4 && count < maxMoves; i++) {
                        outMoves[count++] = (RawMove){sq, to, promos[i]};
                    }
                } else {
                    outMoves[count++] = (RawMove){sq, to, PieceNone};
                    if (r == startRow) {
                        int fwd2R = r + 2 * dir;
                        if (_board[fwd2R * 8 + c] == 0 && count < maxMoves) {
                            outMoves[count++] = (RawMove){sq, fwd2R * 8 + c, PieceNone};
                        }
                    }
                }
            }
            // Captures
            for (int dc = -1; dc <= 1; dc += 2) {
                int nc = c + dc;
                if (fwdR >= 0 && fwdR < 8 && nc >= 0 && nc < 8) {
                    int to = fwdR * 8 + nc;
                    int target = _board[to];
                    BOOL isEnemy = (target != 0 && ((target > 0 ? ChessColorWhite : ChessColorBlack) == them));
                    BOOL isEP = (to == self.enPassantSquare);
                    if ((isEnemy || isEP) && count < maxMoves) {
                        if (fwdR == promoRow) {
                            int promos[4] = {PieceQueen, PieceRook, PieceBishop, PieceKnight};
                            for (int i = 0; i < 4 && count < maxMoves; i++) {
                                outMoves[count++] = (RawMove){sq, to, promos[i]};
                            }
                        } else {
                            outMoves[count++] = (RawMove){sq, to, PieceNone};
                        }
                    }
                }
            }
        } else if (type == PieceKnight) {
            static const int kDr[8] = {-2,-2,-1,-1, 1, 1, 2, 2};
            static const int kDc[8] = {-1, 1,-2, 2,-2, 2,-1, 1};
            for (int i = 0; i < 8 && count < maxMoves; i++) {
                int nr = r + kDr[i], nc = c + kDc[i];
                if (nr >= 0 && nr < 8 && nc >= 0 && nc < 8) {
                    int to = nr * 8 + nc;
                    int target = _board[to];
                    if (target == 0 || (target > 0 ? ChessColorWhite : ChessColorBlack) == them) {
                        outMoves[count++] = (RawMove){sq, to, PieceNone};
                    }
                }
            }
        } else if (type == PieceBishop || type == PieceRook || type == PieceQueen) {
            static const int dirs[8][2] = {{-1,0},{1,0},{0,-1},{0,1},{-1,-1},{-1,1},{1,-1},{1,1}};
            int startD = (type == PieceBishop) ? 4 : 0;
            int endD = (type == PieceRook) ? 4 : 8;
            for (int d = startD; d < endD; d++) {
                int nr = r + dirs[d][0], nc = c + dirs[d][1];
                while (nr >= 0 && nr < 8 && nc >= 0 && nc < 8 && count < maxMoves) {
                    int to = nr * 8 + nc;
                    int target = _board[to];
                    if (target == 0) {
                        outMoves[count++] = (RawMove){sq, to, PieceNone};
                    } else {
                        if ((target > 0 ? ChessColorWhite : ChessColorBlack) == them) {
                            outMoves[count++] = (RawMove){sq, to, PieceNone};
                        }
                        break;
                    }
                    nr += dirs[d][0];
                    nc += dirs[d][1];
                }
            }
        } else if (type == PieceKing) {
            for (int dr = -1; dr <= 1; dr++) {
                for (int dc = -1; dc <= 1; dc++) {
                    if (dr == 0 && dc == 0) continue;
                    int nr = r + dr, nc = c + dc;
                    if (nr >= 0 && nr < 8 && nc >= 0 && nc < 8 && count < maxMoves) {
                        int to = nr * 8 + nc;
                        int target = _board[to];
                        if (target == 0 || (target > 0 ? ChessColorWhite : ChessColorBlack) == them) {
                            outMoves[count++] = (RawMove){sq, to, PieceNone};
                        }
                    }
                }
            }
            // Castling
            if (us == ChessColorWhite && sq == 60) {
                if ((self.castlingRights & 1) && _board[61] == 0 && _board[62] == 0 && _board[63] == PieceRook) {
                    if (![self isSquare:60 attackedBy:them] && ![self isSquare:61 attackedBy:them] && ![self isSquare:62 attackedBy:them]) {
                        if (count < maxMoves) outMoves[count++] = (RawMove){60, 62, PieceNone};
                    }
                }
                if ((self.castlingRights & 2) && _board[59] == 0 && _board[58] == 0 && _board[57] == 0 && _board[56] == PieceRook) {
                    if (![self isSquare:60 attackedBy:them] && ![self isSquare:59 attackedBy:them] && ![self isSquare:58 attackedBy:them]) {
                        if (count < maxMoves) outMoves[count++] = (RawMove){60, 58, PieceNone};
                    }
                }
            } else if (us == ChessColorBlack && sq == 4) {
                if ((self.castlingRights & 4) && _board[5] == 0 && _board[6] == 0 && _board[7] == -PieceRook) {
                    if (![self isSquare:4 attackedBy:them] && ![self isSquare:5 attackedBy:them] && ![self isSquare:6 attackedBy:them]) {
                        if (count < maxMoves) outMoves[count++] = (RawMove){4, 6, PieceNone};
                    }
                }
                if ((self.castlingRights & 8) && _board[3] == 0 && _board[2] == 0 && _board[1] == 0 && _board[0] == -PieceRook) {
                    if (![self isSquare:4 attackedBy:them] && ![self isSquare:3 attackedBy:them] && ![self isSquare:2 attackedBy:them]) {
                        if (count < maxMoves) outMoves[count++] = (RawMove){4, 2, PieceNone};
                    }
                }
            }
        }
    }
    return count;
}

- (void)applyUncheckedMove:(RawMove)m {
    int p = _board[m.from];
    int type = abs(p);
    ChessColor us = (p > 0) ? ChessColorWhite : ChessColorBlack;
    int target = _board[m.to];

    // Halfmove clock
    if (type == PiecePawn || target != 0) self.halfmoveClock = 0;
    else self.halfmoveClock++;

    // En passant capture
    if (type == PiecePawn && m.to == self.enPassantSquare) {
        int capRow = (us == ChessColorWhite) ? (m.to / 8 + 1) : (m.to / 8 - 1);
        _board[capRow * 8 + (m.to % 8)] = 0;
    }

    // Move piece
    _board[m.to] = (m.promo != PieceNone) ? (us * m.promo) : p;
    _board[m.from] = 0;

    // Castling rook move
    if (type == PieceKing && abs(m.to - m.from) == 2) {
        if (m.to == 62) { _board[61] = _board[63]; _board[63] = 0; }
        else if (m.to == 58) { _board[59] = _board[56]; _board[56] = 0; }
        else if (m.to == 6) { _board[5] = _board[7]; _board[7] = 0; }
        else if (m.to == 2) { _board[3] = _board[0]; _board[0] = 0; }
    }

    // Update castling rights
    if (m.from == 60 || m.to == 60) self.castlingRights &= ~3;
    if (m.from == 63 || m.to == 63) self.castlingRights &= ~1;
    if (m.from == 56 || m.to == 56) self.castlingRights &= ~2;
    if (m.from == 4 || m.to == 4) self.castlingRights &= ~12;
    if (m.from == 7 || m.to == 7) self.castlingRights &= ~4;
    if (m.from == 0 || m.to == 0) self.castlingRights &= ~8;

    // Update en passant square
    if (type == PiecePawn && abs(m.to / 8 - m.from / 8) == 2) {
        int epRow = (m.from / 8 + m.to / 8) / 2;
        self.enPassantSquare = epRow * 8 + (m.from % 8);
    } else {
        self.enPassantSquare = -1;
    }

    if (us == ChessColorBlack) self.fullmoveNumber++;
    self.sideToMove = (us == ChessColorWhite) ? ChessColorBlack : ChessColorWhite;
    self.lastMoveFrom = m.from;
    self.lastMoveTo = m.to;
}

- (int)generateLegalMoves:(RawMove *)outMoves max:(int)maxMoves {
    RawMove pseudo[256];
    int pCount = [self generatePseudoMoves:pseudo max:256];
    int lCount = 0;
    ChessColor us = self.sideToMove;

    for (int i = 0; i < pCount && lCount < maxMoves; i++) {
        ChessEngine *sim = [self copy];
        [sim applyUncheckedMove:pseudo[i]];
        if (![sim isInCheck:us]) {
            outMoves[lCount++] = pseudo[i];
        }
    }
    return lCount;
}

- (NSArray<NSNumber *> *)legalDestinationsFromSquare:(int)sq {
    RawMove legal[256];
    int count = [self generateLegalMoves:legal max:256];
    NSMutableSet *seen = [NSMutableSet set];
    NSMutableArray *dests = [NSMutableArray array];
    for (int i = 0; i < count; i++) {
        if (legal[i].from == sq) {
            NSNumber *n = @(legal[i].to);
            if (![seen containsObject:n]) {
                [seen addObject:n];
                [dests addObject:n];
            }
        }
    }
    return dests;
}

- (NSArray<NSString *> *)allLegalUCIMoves {
    RawMove legal[256];
    int count = [self generateLegalMoves:legal max:256];
    NSMutableArray *arr = [NSMutableArray arrayWithCapacity:count];
    for (int i = 0; i < count; i++) {
        NSString *f = [ChessEngine algebraicFromSquare:legal[i].from];
        NSString *t = [ChessEngine algebraicFromSquare:legal[i].to];
        NSString *p = @"";
        if (legal[i].promo == PieceQueen) p = @"q";
        else if (legal[i].promo == PieceRook) p = @"r";
        else if (legal[i].promo == PieceBishop) p = @"b";
        else if (legal[i].promo == PieceKnight) p = @"n";
        [arr addObject:[NSString stringWithFormat:@"%@%@%@", f, t, p]];
    }
    return arr;
}

- (BOOL)isMoveLegalFrom:(int)fromSq to:(int)toSq promotion:(ChessPieceType)promo {
    RawMove legal[256];
    int count = [self generateLegalMoves:legal max:256];
    for (int i = 0; i < count; i++) {
        if (legal[i].from == fromSq && legal[i].to == toSq) {
            if (legal[i].promo == PieceNone || legal[i].promo == promo || promo == PieceNone) {
                return YES;
            }
        }
    }
    return NO;
}

- (BOOL)makeMoveFrom:(int)fromSq to:(int)toSq promotion:(ChessPieceType)promo {
    RawMove legal[256];
    int count = [self generateLegalMoves:legal max:256];
    for (int i = 0; i < count; i++) {
        if (legal[i].from == fromSq && legal[i].to == toSq) {
            if (legal[i].promo == PieceNone || legal[i].promo == promo || (promo == PieceNone && legal[i].promo == PieceQueen)) {
                [self applyUncheckedMove:legal[i]];
                return YES;
            }
        }
    }
    return NO;
}

- (BOOL)makeUCIMove:(NSString *)uci {
    if (uci.length < 4) return NO;
    int fromSq = [ChessEngine squareFromAlgebraic:[uci substringWithRange:NSMakeRange(0, 2)]];
    int toSq = [ChessEngine squareFromAlgebraic:[uci substringWithRange:NSMakeRange(2, 2)]];
    ChessPieceType promo = PieceNone;
    if (uci.length >= 5) {
        unichar ch = [[uci lowercaseString] characterAtIndex:4];
        if (ch == 'q') promo = PieceQueen;
        else if (ch == 'r') promo = PieceRook;
        else if (ch == 'b') promo = PieceBishop;
        else if (ch == 'n') promo = PieceKnight;
    }
    return [self makeMoveFrom:fromSq to:toSq promotion:promo];
}

- (BOOL)hasInsufficientMaterial {
    int whiteMinors = 0, blackMinors = 0;
    for (int i = 0; i < 64; i++) {
        int p = _board[i];
        if (p == 0) continue;
        int t = abs(p);
        if (t == PiecePawn || t == PieceRook || t == PieceQueen) return NO;
        if (t == PieceBishop || t == PieceKnight) {
            if (p > 0) whiteMinors++;
            else blackMinors++;
        }
    }
    return (whiteMinors <= 1 && blackMinors <= 1);
}

- (ChessGameResult)gameResult {
    RawMove legal[256];
    int count = [self generateLegalMoves:legal max:256];
    if (count == 0) {
        if ([self isInCheck:self.sideToMove]) {
            return (self.sideToMove == ChessColorWhite) ? ChessGameResultCheckmateBlackWins : ChessGameResultCheckmateWhiteWins;
        }
        return ChessGameResultStalemate;
    }
    if (self.halfmoveClock >= 100) return ChessGameResultDrawFiftyMove;
    if ([self hasInsufficientMaterial]) return ChessGameResultDrawInsufficientMaterial;
    return ChessGameResultOngoing;
}

#pragma mark - Offline Alpha-Beta AI

- (int)evaluateForSideToMove {
    int score = 0;
    for (int sq = 0; sq < 64; sq++) {
        int p = _board[sq];
        if (p == 0) continue;
        int t = abs(p);
        int val = kPieceValues[t];
        int pstIdx = (p > 0) ? sq : ((7 - (sq / 8)) * 8 + (sq % 8));
        int pst = 0;
        if (t == PiecePawn) pst = kPawnPST[pstIdx];
        else if (t == PieceKnight) pst = kKnightPST[pstIdx];
        else if (t == PieceBishop) pst = kBishopPST[pstIdx];
        else if (t == PieceRook) pst = kRookPST[pstIdx];
        else if (t == PieceQueen) pst = kQueenPST[pstIdx];
        else if (t == PieceKing) pst = kKingPST[pstIdx];
        int total = val + pst;
        score += (p > 0) ? total : -total;
    }
    return (self.sideToMove == ChessColorWhite) ? score : -score;
}

- (int)alphaBetaDepth:(int)depth alpha:(int)alpha beta:(int)beta {
    RawMove legal[256];
    int count = [self generateLegalMoves:legal max:256];
    if (count == 0) {
        if ([self isInCheck:self.sideToMove]) return -50000 - depth;
        return 0;
    }
    if (depth <= 0) {
        return [self evaluateForSideToMove];
    }

    // Simple capture-first ordering
    for (int i = 0; i < count; i++) {
        if (_board[legal[i].to] != 0) {
            RawMove tmp = legal[i];
            legal[i] = legal[0];
            legal[0] = tmp;
        }
    }

    int best = -1000000;
    for (int i = 0; i < count; i++) {
        ChessEngine *next = [self copy];
        [next applyUncheckedMove:legal[i]];
        int score = -[next alphaBetaDepth:(depth - 1) alpha:-beta beta:-alpha];
        if (score > best) best = score;
        if (score > alpha) alpha = score;
        if (alpha >= beta) break;
    }
    return best;
}

- (NSString *)bestMoveWithDepth:(int)depth {
    RawMove legal[256];
    int count = [self generateLegalMoves:legal max:256];
    if (count == 0) return nil;

    // Shuffle slightly for variety at equal scores
    int bestScore = -1000000;
    NSMutableArray *bestIndices = [NSMutableArray array];

    for (int i = 0; i < count; i++) {
        ChessEngine *next = [self copy];
        [next applyUncheckedMove:legal[i]];
        int score = -[next alphaBetaDepth:(depth - 1) alpha:-1000000 beta:1000000];
        if (score > bestScore) {
            bestScore = score;
            [bestIndices removeAllObjects];
            [bestIndices addObject:@(i)];
        } else if (score == bestScore) {
            [bestIndices addObject:@(i)];
        }
    }

    int pick = [bestIndices[arc4random_uniform((uint32_t)bestIndices.count)] intValue];
    RawMove m = legal[pick];
    NSString *f = [ChessEngine algebraicFromSquare:m.from];
    NSString *t = [ChessEngine algebraicFromSquare:m.to];
    NSString *p = @"";
    if (m.promo == PieceQueen) p = @"q";
    else if (m.promo == PieceRook) p = @"r";
    else if (m.promo == PieceBishop) p = @"b";
    else if (m.promo == PieceKnight) p = @"n";
    return [NSString stringWithFormat:@"%@%@%@", f, t, p];
}

@end
