#ifndef ASSETS_HPP
#define ASSETS_HPP

#include <stdlib.h>

class ACAssets {
    private:
        char basePath[1024];
    public:
        ACAssets(const char* assetRoot);
        unsigned char* getFile(const char* fileName, int* size);
        unsigned int getFileSize(const char* fileName);
};

extern ACAssets* acAssets;

#endif
