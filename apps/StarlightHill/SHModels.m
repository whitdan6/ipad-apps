#import "SHModels.h"
#import <zlib.h>
#import <fcntl.h>
#import <unistd.h>
#import "SHCourse.h"
#if TARGET_OS_IPHONE
#define SHImage UIImage
#define SHColor UIColor
#else
#define SHImage NSImage
#define SHColor NSColor
#endif

// Mountain.idx and Features.bin are little endian, shared with tools/bake.cjs.
typedef struct {
    uint32_t offset, length, vertices, indices, kind, joint, texture, flags;
    float west, east, top, bottom, near, far;
} SHBatch;
typedef struct {
    uint32_t type;
    float x, d, y, size;
} SHFeature;
typedef struct {
    float x, y, z;
    uint8_t color[4];
    float u, v;
} SHPacked;
typedef struct {
    float x, y, z, r, g, b, a, u, v;
} SHVertex;
_Static_assert(sizeof(SHBatch) == 56 && sizeof(SHPacked) == 24, "Unexpected archive layout");
enum { MaxRig = 206, MaxJoint = 64, PoolSize = 640, TrailSize = 72, PuffCount = 42 };
static SHColor *rgb(unsigned color) {
    return [SHColor colorWithRed:((color >> 16) & 255) / 255.0
                           green:((color >> 8) & 255) / 255.0
                            blue:(color & 255) / 255.0
                           alpha:1];
}
static SCNGeometry *geometry(NSData *vertices, NSData *indices, SCNMaterial *material) {
    NSUInteger stride = sizeof(SHVertex), count = vertices.length / stride;
    SCNGeometrySource * (^source)(NSString *, int, int) = ^(NSString *semantic, int n, int offset) {
        return [SCNGeometrySource geometrySourceWithData:vertices
                                                semantic:semantic
                                             vectorCount:count
                                         floatComponents:YES
                                     componentsPerVector:n
                                       bytesPerComponent:4
                                              dataOffset:offset
                                              dataStride:stride];
    };
    SCNGeometryElement *element =
        [SCNGeometryElement geometryElementWithData:indices
                                      primitiveType:SCNGeometryPrimitiveTypeTriangles
                                     primitiveCount:indices.length / 6
                                      bytesPerIndex:2];
    SCNGeometry *g = [SCNGeometry geometryWithSources:@[
        source(SCNGeometrySourceSemanticVertex, 3, 0), source(SCNGeometrySourceSemanticColor, 4, 12),
        source(SCNGeometrySourceSemanticTexcoord, 2, 28)
    ]
                                             elements:@[ element ]];
    g.materials = @[ material ];
    return g;
}
static SCNMaterial *paint(id image, BOOL translucent, BOOL additive) {
    SCNMaterial *m = [SCNMaterial material];
    m.lightingModelName = SCNLightingModelConstant;
    m.diffuse.contents = image ?: SHColor.whiteColor;
    m.doubleSided = YES;
    if (translucent || additive) {
        m.writesToDepthBuffer = NO;
        m.blendMode = additive ? SCNBlendModeAdd : SCNBlendModeAlpha;
        m.transparency = .999;
    }
    return m;
}
static SCNMatrix4 placed(float x, float y, float z, float size) {
    SCNMatrix4 m = SCNMatrix4MakeScale(size, size, size);
    m.m41 = x;
    m.m42 = y;
    m.m43 = z;
    return m;
}
static uint32_t randomSeed = 231;
static float unit(void) {
    randomSeed = 1664525 * randomSeed + 1013904223;
    return (randomSeed >> 8) / 16777216.f;
}
static void quad(uint16_t *out, int i) {
    uint16_t v = i * 4;
    uint16_t idx[] = {v, v + 1, v + 2, v, v + 2, v + 3};
    memcpy(out + 6 * i, idx, sizeof idx);
}

@implementation SHModels {
    NSString *_folder;
    NSData *_directory, *_features;
    const SHBatch *_batches;
    const SHFeature *_items;
    int _file, _count, _featureCount, _world, _lastWorld, _drawCount, _previousCount;
    BOOL *_picked;
    // Star features (type & 7 == 4) per world, sorted by d, as feature indices.
    int *_stars2[2], _starCount[2];
    int _address[MaxRig][MaxJoint];
    SCNNode *__strong *_loaded;
    SCNGeometry *_meshes[MaxRig][MaxJoint];
    SCNNode *_pool[PoolSize];
    NSMapTable *_materials;
    unsigned _frameNumber, _lastUsed[MaxRig];
    BOOL _glacierSky;
    JSContext *_context;
    JSValue *_simulation;
    SCNMatrix4 _eye;
    SCNNode *_sky, *_stars[3], *_snow[4], *_veil[3], *_trail[TrailSize], *_spray[PuffCount];
    float _x, _d, _forwardX, _forwardD, _snowOpacity, _strength;
    BOOL _fish, _preview, _newFrame, _tracking;
    double _time, _trailBirth[TrailSize];
    SCNVector3 _lastMark;
    int _trailIndex, _sprayed;
    unsigned _fog;
    NSUInteger _bytes;
    // The Hollow Summit (world 4) streams by station, lap and scenery group.
    int *_trailBatches, _trailCount, _lap, _groups, _lastLap, _lastGroups;
    int _backdrop;
    float _station, _lastStation, _reach, _skyOpacity;
    BOOL _aloft, _lastAloft, _pending;
    __weak SCNMaterial *_magma, *_dome;
}
- (void)dealloc {
    if (_file >= 0)
        close(_file);
    for (int i = 0; i < _count; i++)
        _loaded[i] = nil;
    free(_loaded);
    free(_picked);
    free(_stars2[0]);
    free(_stars2[1]);
    free(_trailBatches);
}
- (instancetype)initWithArt:(NSString *)directory name:(NSString *)name {
    if (!(self = [super init]))
        return nil;
    _folder = directory;
    _lastWorld = -1;
    _file =
        open([[directory stringByAppendingPathComponent:@"Mountain.bin"] fileSystemRepresentation], O_RDONLY);
    _directory = [NSData dataWithContentsOfFile:[directory stringByAppendingPathComponent:@"Mountain.idx"]];
    _features = [NSData dataWithContentsOfFile:[directory stringByAppendingPathComponent:@"Features.bin"]];
    _count = (int)(_directory.length / sizeof(SHBatch));
    _batches = _directory.bytes;
    _featureCount = (int)(_features.length / sizeof(SHFeature));
    _items = _features.bytes;
    _loaded = (SCNNode * __strong *)calloc(_count, sizeof(id));
    _picked = calloc(_featureCount, sizeof(BOOL));
    if (_file < 0 || !_count || !_featureCount || !_loaded || !_picked) {
        _failure = @"The mountain archive could not be opened.";
        _count = 0;
        return self;
    }
    for (int i = 0; i < _count; i++) {
        const SHBatch *b = _batches + i;
        if (b->kind && b->kind < MaxRig && b->joint < MaxJoint)
            _address[b->kind][b->joint] = i + 1;
    }
    _trailBatches = malloc(sizeof(int) * (size_t)_count);
    for (int i = 0; i < _count; i++)
        if (!_batches[i].kind && (_batches[i].flags & 7) == 4)
            _trailBatches[_trailCount++] = i;
    for (int w = 0; w < 2; w++) {
        _stars2[w] = malloc(sizeof(int) * (size_t)MAX(_featureCount, 1));
        _starCount[w] = 0;
        for (int i = 0; i < _featureCount; i++)
            if (_items[i].type == (unsigned)(4 + 8 * w))
                _stars2[w][_starCount[w]++] = i;
        // Insertion sort by d (a few thousand items, once at load).
        for (int a = 1; a < _starCount[w]; a++) {
            int v = _stars2[w][a], b = a - 1;
            while (b >= 0 && _items[_stars2[w][b]].d > _items[v].d) {
                _stars2[w][b + 1] = _stars2[w][b];
                b--;
            }
            _stars2[w][b + 1] = v;
        }
    }
    _materials = [NSMapTable strongToWeakObjectsMapTable];
    _scene = [SCNScene scene];
    _scene.fogDensityExponent = 1.22;
    _camera = [SCNNode node];
    _camera.camera = [SCNCamera camera];
    _camera.camera.zNear = .16;
    _camera.camera.zFar = 340;
    [_scene.rootNode addChildNode:_camera];
    [self buildSky];
    [self installSimulation:name];
    return self;
}
- (NSUInteger)residentBytes {
    return _bytes;
}
- (SHImage *)image:(NSString *)file {
    return [[SHImage alloc] initWithContentsOfFile:[_folder stringByAppendingPathComponent:file]];
}
- (SHImage *)sheet:(unsigned)number {
    return [self image:[NSString stringWithFormat:@"t%u.png", number]]
               ?: [self image:[NSString stringWithFormat:@"t%u.jpg", number]];
}
// Drawn behind everything else, back to front: sky, three ranges, cloud.
static int backdrop(int kind, int joint) {
    return kind == 98 ? -88 : kind == 92 ? -85 - joint : kind == 97 ? -84 : 0;
}
- (SCNGeometry *)readBatch:(int)i {
    const SHBatch *b = _batches + i;
    if (!b->vertices || b->vertices > 65535 || b->indices > 1500000 || b->length > 8000000)
        return nil;
    uLongf size = b->vertices * sizeof(SHPacked) + b->indices * 2;
    NSMutableData *packed = [NSMutableData dataWithLength:b->length],
                  *raw = [NSMutableData dataWithLength:size];
    if (pread(_file, packed.mutableBytes, b->length, b->offset) != (ssize_t)b->length ||
        uncompress(raw.mutableBytes, &size, packed.bytes, b->length) != Z_OK || size != raw.length)
        return nil;
    const SHPacked *p = raw.bytes;
    NSMutableData *verts = [NSMutableData dataWithLength:b->vertices * sizeof(SHVertex)];
    SHVertex *dst = verts.mutableBytes;
    static float linear[256];
    if (!linear[255])
        for (int j = 0; j < 256; j++) {
            float t = j / 255.f;
#if TARGET_OS_IPHONE
            // Legacy iOS 9 OpenGL ES writes display values directly.
            linear[j] = t;
#else
            linear[j] = t < .04045 ? t / 12.92 : powf((t + .055) / 1.055, 2.4);
#endif
        }
    for (unsigned j = 0; j < b->vertices; j++, p++) {
        const uint8_t *c = p->color;
        dst[j] =
            (SHVertex){p->x, p->y, p->z, linear[c[0]], linear[c[1]], linear[c[2]], c[3] / 255.f, p->u, p->v};
    }
    NSData *indices = [NSData dataWithBytes:p length:b->indices * 2];
    int behind = backdrop(b->kind, b->joint);
    NSNumber *key = @(b->texture * 64 + (b->flags & 56) + (b->kind == 4 || b->kind == 5 ? 1 << 20 : 0) +
                      (behind ? b->kind << 21 : 0));
    SCNMaterial *material = [_materials objectForKey:key];
    if (!material) {
        SHImage *image = b->texture ? [self sheet:b->texture] : nil;
        material = paint(image, b->flags & 16 || b->kind == 98, b->flags & 8);
        if (behind) {
            material.writesToDepthBuffer = NO;
            material.readsFromDepthBuffer = NO;
        }
        if (b->kind == 98) {
            _dome = material;
            material.transparency = MIN(.999, _skyOpacity);
        }
        if (!b->kind && (b->flags & 7) == 4) {
            // The trail is seen at a slant all the way to the haze.
            material.diffuse.mipFilter = SCNFilterModeLinear;
            material.diffuse.maxAnisotropy = 4;
            if (b->flags & 32)
                _magma = material;
        }
        if (b->flags & 32) {
            material.diffuse.wrapS = material.diffuse.wrapT = SCNWrapModeRepeat;
            material.diffuse.mipFilter = SCNFilterModeLinear;
        }
        [_materials setObject:material forKey:key];
    }
    return geometry(verts, indices, material);
}
- (void)purge {
    for (int i = 0; i < _count; i++)
        if (_loaded[i]) {
            [_loaded[i] removeFromParentNode];
            _loaded[i] = nil;
        }
    for (int i = 0; i < PoolSize; i++)
        _pool[i].geometry = nil;
    for (int i = 0; i < MaxRig; i++)
        for (int j = 0; j < MaxJoint; j++)
            _meshes[i][j] = nil;
    [_materials removeAllObjects];
    _lastWorld = -1;
    _pending = NO;
    _bytes = 0;
}
- (void)load:(int)i {
    if (_loaded[i])
        return;
    @autoreleasepool {
        const SHBatch *b = _batches + i;
        SCNGeometry *g = [self readBatch:i];
        if (!g)
            return;
        SCNNode *node = [SCNNode nodeWithGeometry:g];
        if (b->flags & 8)
            node.renderingOrder = 3;
        _loaded[i] = node;
        [_scene.rootNode addChildNode:node];
        _bytes += sizeof(SHVertex) * b->vertices + 2 * b->indices;
    }
}
- (void)unload:(int)i {
    if (!_loaded[i])
        return;
    const SHBatch *b = _batches + i;
    [_loaded[i] removeFromParentNode];
    _loaded[i] = nil;
    _bytes -= sizeof(SHVertex) * b->vertices + 2 * b->indices;
}
- (BOOL)onTrail:(const SHBatch *)b {
    int lap = (b->flags >> 6) & 3, group = (b->flags >> 8) & 15;
    if (!((_groups >> group) & 1) || (lap && lap != _lap))
        return NO;
    if (group > 1)
        return YES;
    // These pieces carry their first and last stations.
    if (_aloft)
        return b->near < 244 || b->near >= 2060;
    float ahead = MIN(_station >= 1960 || _station < 250 ? 320 : 230, _reach + 8);
    return b->far >= _station - 60 && b->near <= _station + ahead;
}
- (void)streamTrail {
    BOOL entering = _lastWorld != _world;
    if (!entering && !_pending && _lap == _lastLap && _groups == _lastGroups && _aloft == _lastAloft &&
        fabsf(_station - _lastStation) < 3)
        return;
    if (entering)
        for (int i = 0; i < _count; i++)
            if (!_batches[i].kind && (_batches[i].flags & 7) != 4)
                [self unload:i];
    // A few pieces a frame keeps the ride smooth. Fill the view at once after
    // a cut, when nothing would be there to stand on.
    int budget = entering || (!_aloft && fabsf(_station - _lastStation) > 90) ? INT_MAX : 3;
    _lastWorld = _world;
    _lastLap = _lap;
    _lastGroups = _groups;
    _lastAloft = _aloft;
    _lastStation = _station;
    for (int k = 0; k < _trailCount; k++)
        if (_loaded[_trailBatches[k]] && ![self onTrail:_batches + _trailBatches[k]])
            [self unload:_trailBatches[k]];
    _pending = NO;
    while (YES) {
        int best = -1;
        float nearest = 0;
        for (int k = 0; k < _trailCount; k++) {
            int i = _trailBatches[k];
            const SHBatch *b = _batches + i;
            if (_loaded[i] || ![self onTrail:b])
                continue;
            int group = (b->flags >> 8) & 15;
            float gap = group > 1 ? 60 : fmaxf(0, fmaxf(b->near - _station, _station - b->far)) + 20 * group;
            if (best < 0 || gap < nearest) {
                best = i;
                nearest = gap;
            }
        }
        if (best < 0)
            break;
        if (budget-- <= 0) {
            _pending = YES;
            break;
        }
        [self load:best];
        if (!_loaded[best])
            break;
    }
}
- (void)stream {
    if (_world == 4) {
        [self streamTrail];
        return;
    }
    float x = _eye.m41, d = -_eye.m43, fx = -_eye.m31, fd = _eye.m33;
    if (_lastWorld == _world && fabsf(x - _x) < 3 && fabsf(d - _d) < 3 && fabsf(fx - _forwardX) < .085 &&
        fabsf(fd - _forwardD) < .085)
        return;
    _x = x;
    _d = d;
    _forwardX = fx;
    _forwardD = fd;
    _lastWorld = _world;
    for (int i = 0; i < _count; i++) {
        const SHBatch *b = _batches + i;
        if (b->kind)
            continue;
        BOOL wanted = (b->flags & 7) == _world;
        if (wanted && _world != 3) {
            float dx = fmaxf(0, fmaxf(b->west - x, x - b->east)),
                  dd = fmaxf(0, fmaxf(b->top - d, d - b->bottom));
            float r = dx * dx + dd * dd;
            float along = ((fx > 0 ? b->east : b->west) - x) * fx + ((fd > 0 ? b->bottom : b->top) - d) * fd;
            // Skip whole cells outside a widened 4:3 frustum. Include
            // the off-axis picker view and margin for the next few steps.
            float cross = (.5f * (b->east + b->west) - x) * fd - (.5f * (b->top + b->bottom) - d) * fx;
            float halfWidth = .5f * ((b->east - b->west) * fabsf(fd) + (b->bottom - b->top) * fabsf(fx));
            float far = _world == 2 ? MIN(b->far, 174) : b->far;
            wanted = along >= -16 && fabsf(cross) < halfWidth + 25 + 1.32f * fmaxf(0, along) &&
                     r >= b->near * b->near && r < far * far;
        }
        if (wanted)
            [self load:i];
        else
            [self unload:i];
    }
}
- (void)pose:(int)kind joint:(int)joint matrix:(SCNMatrix4)m {
    if (!kind) {
        _eye = m;
        _camera.transform = m;
        [self stream];
        return;
    }
    if ((unsigned)kind >= MaxRig || (unsigned)joint >= MaxJoint || _drawCount >= PoolSize)
        return;
    BOOL ghost = kind >= 200;
    int i = _address[ghost ? 100 + (kind - 200) * 10 : kind][joint] - 1;
    if (i < 0)
        return;
    _lastUsed[kind] = _frameNumber;
    SCNGeometry *g = _meshes[kind][joint];
    if (!g) {
        g = [self readBatch:i];
        if (ghost) {
            SCNMaterial *mist = paint(rgb(0xa9fdff), YES, NO);
            mist.transparency = .23;
            g.materials = @[ mist ];
        }
        _meshes[kind][joint] = g;
    }
    SCNNode *node = _pool[_drawCount];
    if (!node) {
        node = [SCNNode node];
        _pool[_drawCount] = node;
        [_scene.rootNode addChildNode:node];
    }
    _drawCount++;
    if (node.geometry != g) {
        node.geometry = g;
        node.renderingOrder = (_batches[i].flags & 8) ? 4 : backdrop(kind, joint);
    }
    if (node.hidden)
        node.hidden = NO;
    node.transform = m;
}
- (void)starX:(float)x y:(float)y z:(float)z size:(float)size {
    [self pose:_fish ? 2 : 1 joint:0 matrix:placed(x, y, z, size)];
}
- (void)finishFrame {
    if (_world < 2) {
        // Only stars within +-123 m of _d can pass the distance test; they are
        // pre-sorted by d, so binary search the first candidate.
        const int *stars = _stars2[_world];
        int lo = 0, hi = _starCount[_world];
        while (lo < hi) {
            int mid = (lo + hi) / 2;
            if (_items[stars[mid]].d < _d - 123)
                lo = mid + 1;
            else
                hi = mid;
        }
        for (int k = lo; k < _starCount[_world]; k++) {
            int i = stars[k];
            const SHFeature *v = _items + i;
            if (v->d - _d > 123)
                break;
            if (_picked[i])
                continue;
            float dx = v->x - _x, dd = v->d - _d;
            if (dx * dx + dd * dd > 15129 || dx * _forwardX + dd * _forwardD < -3)
                continue;
            if (fabsf(dx * _forwardD - dd * _forwardX) > 12 + .94f * (dx * _forwardX + dd * _forwardD))
                continue;
            [self starX:v->x y:v->y z:-v->d size:v->size];
        }
    }
    [self skyFrame];
    // Hide unused pool nodes but keep their geometry: detaching and reattaching
    // geometry every frame makes SceneKit rebuild render state. purge clears it.
    for (int i = _drawCount; i < _previousCount; i++)
        if (!_pool[i].hidden)
            _pool[i].hidden = YES;
    // A picker swipe, room change, or departing guest should release an
    // unused costume. Give brief animation occlusions a one-second grace.
    if (++_frameNumber % 30 == 0)
        for (int i = 1; i < MaxRig; i++) {
            if (_frameNumber - _lastUsed[i] <= 30)
                continue;
            for (int j = 0; j < MaxJoint; j++)
                if (_meshes[i][j])
                    _meshes[i][j] = nil;
        }
    _previousCount = _drawCount;
    for (int i = _sprayed; i < PuffCount; i++)
        if (!_spray[i].hidden)
            _spray[i].hidden = YES;
    for (int i = 0; i < TrailSize; i++)
        if (_trail[i] && !_trail[i].hidden) {
            double life = 1 - (_time - _trailBirth[i]) / 2.8;
            if (life <= 0 || _world == 3)
                _trail[i].hidden = YES;
            else
                _trail[i].opacity = .23 * life;
        }
}
- (SCNNode *)node:(SCNGeometry *)g {
    SCNNode *o = [SCNNode nodeWithGeometry:g];
    [_scene.rootNode addChildNode:o];
    return o;
}
- (void)buildSky {
    // Project the web panorama by azimuth. The dome is drawn first with depth
    // writes off, inside the fog start so it stays at optical infinity.
    enum { Cols = 144, Rows = 40 };
    NSMutableData *verts = [NSMutableData dataWithLength:(Cols + 1) * (Rows + 1) * sizeof(SHVertex)];
    NSMutableData *inds = [NSMutableData dataWithLength:Cols * Rows * 12];
    SHVertex *p = verts.mutableBytes;
    uint16_t *idx = inds.mutableBytes;
    for (int j = 0; j <= Rows; j++)
        for (int i = 0; i <= Cols; i++) {
            float a = (i / (float)Cols - .5) * 2 * M_PI, h = j * 2.f / Rows - 1,
                  r = sqrtf(fmaxf(0, 1 - h * h));
            float u = .39 + a * .57, v = (h + .295) * 1.53;
            *p++ = (SHVertex){14 * r * sinf(a), 14 * h, -14 * r * cosf(a), 1, 1, 1, 1, u, 1 - v};
            if (j < Rows && i < Cols) {
                int k = j * (Cols + 1) + i;
                *idx++ = k;
                *idx++ = k + 1;
                *idx++ = k + Cols + 1;
                *idx++ = k + 1;
                *idx++ = k + Cols + 2;
                *idx++ = k + Cols + 1;
            }
        }
    SCNMaterial *m = paint([self image:@"Alpenglow.jpg"], NO, NO);
    m.writesToDepthBuffer = NO;
    m.readsFromDepthBuffer = NO;
    m.diffuse.wrapS = SCNWrapModeMirror;
    _sky = [self node:geometry(verts, inds, m)];
    _sky.renderingOrder = -100;
    for (int k = 0; k < 3; k++) {
        const int count = k == 2 ? 418 : 416;
        SCNNode *stars = [self node:[self specks:count stars:YES]];
        _stars[k] = stars;
        stars.renderingOrder = -90;
        SCNPlane *plane = [SCNPlane planeWithWidth:25 height:4];
        plane.firstMaterial = paint([self image:[NSString stringWithFormat:@"veil%d.png", k]], YES, YES);
        _veil[k] = [self node:plane];
        _veil[k].renderingOrder = -91;
    }
    for (int k = 0; k < 4; k++)
        _snow[k] = [self node:[self specks:k < 2 ? 88 : 87 stars:NO]];
    SCNPlane *spray = [SCNPlane planeWithWidth:1 height:1];
    spray.firstMaterial = paint([self image:@"flake.png"], YES, NO);
    for (int j = 0; j < PuffCount; j++) {
        _spray[j] = [self node:spray];
        _spray[j].hidden = YES;
    }
    SCNPlane *trail = [SCNPlane planeWithWidth:.52 height:1];
    trail.firstMaterial = paint(rgb(0x687ba5), YES, NO);
    for (int j = 0; j < TrailSize; j++) {
        _trail[j] = [self node:trail];
        _trail[j].hidden = YES;
    }
}
- (SCNGeometry *)specks:(int)count stars:(BOOL)stars {
    NSMutableData *verts = [NSMutableData dataWithLength:4 * count * sizeof(SHVertex)],
                  *inds = [NSMutableData dataWithLength:count * 12];
    SHVertex *v = verts.mutableBytes;
    for (int i = 0; i < count; i++) {
        float s = stars ? .017f : .04f;
        float x = stars ? (unit() - .5) * 27 : unit() * 44 - 22,
              y = stars ? (unit() * 220 + 27) * .035 : unit() * 29 - 14.5, z = stars ? -12 : -unit() * 42 - 1;
        for (int j = 0; j < 4; j++) {
            float u = j == 1 || j == 2, w = j >= 2;
            *v++ =
                (SHVertex){x + s * (2 * u - 1), y + s * (2 * w - 1), z, 1, 1, stars ? .82f : 1, 1, u, 1 - w};
        }
        quad(inds.mutableBytes, i);
    }
    return geometry(verts, inds, paint([self image:@"flake.png"], YES, stars));
}
- (void)skyFrame {
    SCNVector3 eye = _camera.position;
    if (_glacierSky != (_world == 1)) {
        _glacierSky = _world == 1;
        _sky.geometry.firstMaterial.diffuse.contents =
            [self image:_glacierSky ? @"Aurora.jpg" : @"Alpenglow.jpg"];
    }
    _sky.position = eye;
    _sky.hidden = _world >= 3;
    for (int k = 0; k < 3; k++) {
        _stars[k].position = eye;
        _stars[k].opacity = _world >= 3 ? 0 : .68 + .24 * sin(_time * 2.2 + k * 2.1);
        _veil[k].position = SCNVector3Make(eye.x + .53 * sin(_time * .4 + k),
                                           eye.y + 2.70 + .34 * k + .16 * sin(_time * .32 + k), eye.z - 11);
        _veil[k].opacity = _world >= 3 ? 0 : MIN(1, _strength * .68);
    }
    for (int k = 0; k < 4; k++) {
        SCNMatrix4 m = _eye;
        m.m42 += fmod(k * 7.25 + _time * 1.3, 29) * -1 + 14.5;
        m.m41 += sinf(_time * .32 + k) * 1.6;
        _snow[k].transform = m;
        _snow[k].opacity = _world == 3 ? 0 : _snowOpacity;
    }
    if (_world >= 3)
        return;
    float s = .055;
    SCNMatrix4 m =
        placed(eye.x + s * (_preview ? 34 : 0), eye.y + s * (_preview ? 45 : 15), eye.z - s * 190, s * 5);
    m.m22 = 8 * s;
    // These two nodes follow the sky, behind every opaque draw.
    for (int k = 0; k < 2; k++) {
        if (k)
            m.m11 = m.m22 = m.m33 = s * (43 + 5 * sin(_time * 1.8));
        int before = _drawCount;
        [self pose:4 + k joint:0 matrix:m];
        if (_drawCount > before) {
            SCNNode *n = _pool[before];
            n.renderingOrder = -85 + k;
            n.geometry.firstMaterial.writesToDepthBuffer = NO;
        }
    }
}
- (void)mark:(SCNVector3)at drift:(int)drift {
    if (drift == -2) {
        _tracking = NO;
        return;
    }
    if (drift < 0) {
        _tracking = NO;
        for (int i = 0; i < TrailSize; i++)
            _trail[i].hidden = YES;
        return;
    }
    float dx = at.x - _lastMark.x, dy = at.y - _lastMark.y, dz = at.z - _lastMark.z,
          len = sqrtf(dx * dx + dy * dy + dz * dz);
    if (_tracking && len < .65)
        return;
    if (_tracking && len < 3) {
        int i = _trailIndex++ % TrailSize;
        SCNNode *mark = _trail[i];
        mark.hidden = NO;
        _trailBirth[i] = _time;
        SCNMatrix4 m = SCNMatrix4MakeScale(drift ? 1.5 : 1, len + .15, 1);
        m = SCNMatrix4Rotate(m, atan2f(-dz, dy), -1, 0, 0);
        float flat = hypotf(dx, dz);
        if (flat > .01) {
            float width = drift ? 1.5 : .65;
            m.m11 = -dz / flat * width;
            m.m12 = 0;
            m.m13 = dx / flat * width;
            m.m21 = dx;
            m.m22 = dy;
            m.m23 = dz;
            m.m31 = 0;
            m.m32 = 1;
            m.m33 = 0;
        }
        m.m41 = at.x - dx * .5;
        m.m42 = at.y - dy * .5 + .052;
        m.m43 = at.z - dz * .5;
        mark.transform = m;
    }
    _lastMark = at;
    _tracking = YES;
}
// Terrain height in C instead of the JavaScript port: same math (ground parity test),
// no JS call overhead per sample. Two-argument ground(x, d) calls only.
static JSValueRef groundCallback(JSContextRef ctx, JSObjectRef fn, JSObjectRef receiver, size_t count,
                                 const JSValueRef args[], JSValueRef *error) {
    if (count < 2)
        return JSValueMakeNumber(ctx, 0);
    return JSValueMakeNumber(ctx, sh_ground(JSValueToNumber(ctx, args[0], NULL), JSValueToNumber(ctx, args[1], NULL)));
}
static JSValueRef poseCallback(JSContextRef ctx, JSObjectRef fn, JSObjectRef receiver, size_t count,
                               const JSValueRef args[], JSValueRef *error) {
    if (count == 14) {
        SHModels *target = (__bridge SHModels *)JSObjectGetPrivate(fn);
        SCNMatrix4 m = SCNMatrix4Identity;
        __typeof__(m.m11) *values = (void *)&m;
        for (int j = 0; j < 12; j++)
            values[4 * (j / 3) + j % 3] = (float)JSValueToNumber(ctx, args[j + 2], NULL);
        [target pose:(int)JSValueToNumber(ctx, args[0], NULL)
               joint:(int)JSValueToNumber(ctx, args[1], NULL)
              matrix:m];
    }
    return JSValueMakeUndefined(ctx);
}
- (void)installSimulation:(NSString *)name {
    __weak SHModels *weak = self;
    _context = [JSContext new];
    _context.exceptionHandler = ^(JSContext *context, JSValue *exception) {
        SHModels *s = weak;
        if (!s)
            return;
        s->_failure = [NSString stringWithFormat:@"%@ (line %@)", exception, exception[@"line"]];
        NSLog(@"Simulation error %@ %@", s->_failure, exception[@"stack"]);
    };
    _context[@"nativeRead"] = ^NSString *(NSString *key) {
        return [NSUserDefaults.standardUserDefaults stringForKey:key];
    };
    _context[@"nativeWrite"] = ^(NSString *key, NSString *value) {
        [NSUserDefaults.standardUserDefaults setObject:value forKey:key];
    };
    _context[@"nativeSound"] = ^(NSString *effect, double n) {
        SHModels *s = weak;
        if (s.sound)
            s.sound(effect, n);
    };
    _context[@"nativeLabel"] = ^(NSString *name, double x, double y, double z) {
        SHModels *s = weak;
        if (s.nameplate)
            s.nameplate(name, SCNVector3Make(x, y, z));
    };
    _context[@"nativeStar"] = ^(double x, double y, double z, double size) {
        [weak starX:x y:y z:z size:size];
    };
    _context[@"nativeTrack"] = ^(double x, double y, double z, int drift) {
        [weak mark:SCNVector3Make(x, y, z) drift:drift];
    };
    _context[@"nativeReset"] = ^(double seed) {
        SHModels *s = weak;
        if (s)
            memset(s->_picked, 0, s->_featureCount * sizeof(BOOL));
    };
    _context[@"nativeCollect"] = ^(int i) {
        SHModels *s = weak;
        if (s && i >= 0 && i < s->_featureCount)
            s->_picked[i] = YES;
    };
    _context[@"nativeFeatures"] = ^NSArray *(double x, double d, int wild) {
        SHModels *s = weak;
        if (!s)
            return @[];
        NSMutableArray *a = [NSMutableArray array];
        for (int i = 0; i < s->_featureCount; i++) {
            const SHFeature *v = s->_items + i;
            if ((v->type >> 3) != wild || fabs(v->x - x) > 50 || fabs(v->d - d) > 42)
                continue;
            [a addObjectsFromArray:@[ @(i), @(v->type & 7), @(v->x), @(v->d), @(v->y), @(v->size) ]];
        }
        return a;
    };
    _context[@"nativeWeather"] = ^(double dusk, double strength, int preview, int fish, double opacity) {
        SHModels *s = weak;
        if (!s)
            return;
        s->_preview = preview;
        s->_fish = fish;
        s->_snowOpacity = opacity;
        s->_strength = strength;
    };
    _context[@"nativeFrame"] = ^(int world, double t, double a, double b, double sx, double sy, unsigned fog,
                                 double near, double far) {
        SHModels *s = weak;
        if (!s)
            return;
        s->_world = world;
        s->_time = t;
        s->_drawCount = s->_sprayed = 0;
        s->_newFrame = YES;

        SCNMatrix4 m = SCNMatrix4Identity;
        m.m11 = a;
        m.m22 = b;
        m.m31 = sx;
        m.m32 = sy;
        m.m33 = -1.000942;
        m.m34 = -1;
        m.m43 = -.32015;
        m.m44 = 0;
        s->_camera.camera.projectionTransform = m;
        if (s->_fog != fog) {
            s->_fog = fog;
            s.scene.fogColor = rgb(fog);
            if (world == 4)
                s.scene.background.contents = rgb(fog);
        }
        if ((world == 4) != (s->_backdrop == 4)) {
            s->_backdrop = world;
            // Every other world has a panorama of its own.
            s.scene.background.contents = world == 4 ? rgb(fog) : nil;
        }
        s->_reach = far;
        s.scene.fogStartDistance = near;
        s.scene.fogEndDistance = MIN(far, world == 4 ? 330 : world == 2 ? 174 : 216);
    };
    _context[@"nativeSummit"] = ^(double station, int lap, int aloft, int groups, double sky) {
        SHModels *s = weak;
        if (!s)
            return;
        s->_station = station;
        s->_lap = lap;
        s->_aloft = aloft;
        s->_groups = groups;
        if (s->_skyOpacity != (float)sky) {
            s->_skyOpacity = sky;
            s->_dome.transparency = MIN(.999, sky);
        }
        // The river slides downstream. Its sheet repeats every 80 m.
        if (groups & 8)
            s->_magma.diffuse.contentsTransform =
                SCNMatrix4MakeTranslation(-fmod(s->_time * 2.6 / 80, 1), 0, 0);
    };
    // Avoid NSInvocation and NSNumber boxing in the joint hot path.
    JSClassDefinition def = kJSClassDefinitionEmpty;
    def.callAsFunction = poseCallback;
    JSClassRef cls = JSClassCreate(&def);
    JSGlobalContextRef ctx = _context.JSGlobalContextRef;
    JSObjectRef function = JSObjectMake(ctx, cls, (__bridge void *)self);
    JSClassRelease(cls);
    _context[@"nativePose"] = [JSValue valueWithJSValueRef:function inContext:_context];
    JSClassDefinition groundDef = kJSClassDefinitionEmpty;
    groundDef.callAsFunction = groundCallback;
    JSClassRef groundClass = JSClassCreate(&groundDef);
    _context[@"nativeGround"] = [JSValue valueWithJSValueRef:JSObjectMake(ctx, groundClass, NULL) inContext:_context];
    JSClassRelease(groundClass);
    _context[@"nativePuff"] = ^(double x, double y, double z, double size, double alpha, double blue) {
        SHModels *s = weak;
        if (!s || s->_sprayed >= PuffCount)
            return;
        SCNNode *node = s->_spray[s->_sprayed++];
        SCNMatrix4 m = SCNMatrix4Scale(s->_eye, size, size, size);
        m.m41 = x;
        m.m42 = y;
        m.m43 = z;
        node.transform = m;
        node.opacity = alpha;
        node.hidden = NO;
    };
    NSString *source =
        [NSString stringWithContentsOfFile:[_folder stringByAppendingPathComponent:@"Simulation.js"]
                                  encoding:NSUTF8StringEncoding
                                     error:nil];
    if (!source) {
        _failure = @"Missing simulation";
        return;
    }
    [_context evaluateScript:source];
    if (_failure)
        return;
    _simulation = _context[@"simulation"];
    [_simulation invokeMethod:@"init" withArguments:@[ name ]];
}
- (void)action:(NSString *)method arguments:(NSArray *)args {
    if (!_failure)
        [_simulation invokeMethod:@"action" withArguments:[@[ method ] arrayByAddingObjectsFromArray:args]];
}
- (void)receive:(NSDictionary *)room {
    [_simulation invokeMethod:@"receive" withArguments:@[ room ]];
}
static NSDictionary *decode(JSValue *v) {
    if (!v.isString)
        return nil;
    NSData *json = [v.toString dataUsingEncoding:NSUTF8StringEncoding];
    return json ? [NSJSONSerialization JSONObjectWithData:json options:0 error:nil] : nil;
}
- (NSDictionary *)ghostPath {
    return decode([_simulation invokeMethod:@"path" withArguments:@[]]);
}
- (NSDictionary *)message {
    return decode([_simulation invokeMethod:@"send" withArguments:@[]]);
}
- (NSDictionary *)leave {
    return decode([_simulation invokeMethod:@"leave" withArguments:@[]]);
}
- (NSDictionary *)step:(double)milliseconds {
    if (_failure)
        return nil;
    _newFrame = NO;
    [SCNTransaction begin];
    [SCNTransaction setDisableActions:YES];
    JSValue *result = [_simulation invokeMethod:@"step" withArguments:@[ @(milliseconds) ]];
    if (_newFrame)
        [self finishFrame];
    [SCNTransaction commit];
    return decode(result);
}
@end
