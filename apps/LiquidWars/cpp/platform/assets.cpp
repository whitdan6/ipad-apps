#include "assets.hpp"
#include "log.hpp"
#include <stdio.h>
#include <string.h>

ACAssets* acAssets;

ACAssets::ACAssets(const char* assetRoot) {
    basePath[0] = '\0';
    if (assetRoot) {
        strncpy(basePath, assetRoot, sizeof(basePath) - 1);
        basePath[sizeof(basePath) - 1] = '\0';
    }
}

unsigned char* ACAssets::getFile(const char* fileName, int* size) {
    char path[1200];
    snprintf(path, sizeof(path), "%s/%s", basePath, fileName);

    FILE* f = fopen(path, "rb");
    if (!f) {
        logInfo("asset missing: %s", path);
        return NULL;
    }

    if (fseek(f, 0, SEEK_END) != 0) {
        fclose(f);
        return NULL;
    }
    long len = ftell(f);
    if (len < 0) {
        fclose(f);
        return NULL;
    }
    rewind(f);

    unsigned char* buffer = (unsigned char*)malloc((size_t)len);
    if (!buffer) {
        fclose(f);
        return NULL;
    }

    size_t n = fread(buffer, 1, (size_t)len, f);
    fclose(f);
    if (n != (size_t)len) {
        free(buffer);
        return NULL;
    }

    *size = (int)len;
    return buffer;
}

unsigned int ACAssets::getFileSize(const char* fileName) {
    char path[1200];
    snprintf(path, sizeof(path), "%s/%s", basePath, fileName);

    FILE* f = fopen(path, "rb");
    if (!f)
        return (unsigned int)-1;

    if (fseek(f, 0, SEEK_END) != 0) {
        fclose(f);
        return (unsigned int)-1;
    }
    long len = ftell(f);
    fclose(f);
    if (len < 0)
        return (unsigned int)-1;
    return (unsigned int)len;
}
