#ifndef IOS_SHIM_VECTORS_H
#define IOS_SHIM_VECTORS_H

#include_next "vectors.h"

inline TVector2<float> operator*(double f, const TVector2<float>& v) {
    float ff = (float)f;
    return TVector2<float>(v.x * ff, v.y * ff);
}
inline TVector3<float> operator*(double f, const TVector3<float>& v) {
    float ff = (float)f;
    return TVector3<float>(v.x * ff, v.y * ff, v.z * ff);
}
inline TVector4<float> operator*(double f, const TVector4<float>& v) {
    float ff = (float)f;
    return TVector4<float>(v.x * ff, v.y * ff, v.z * ff, v.w * ff);
}
inline TVector2<float> operator*(int f, const TVector2<float>& v) {
    return (float)f * v;
}
inline TVector3<float> operator*(int f, const TVector3<float>& v) {
    return (float)f * v;
}
inline TVector4<float> operator*(int f, const TVector4<float>& v) {
    return (float)f * v;
}

#endif
