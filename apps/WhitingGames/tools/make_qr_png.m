#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
#import <CoreImage/CoreImage.h>

int main(int argc, const char **argv) {
    @autoreleasepool {
        if (argc < 2) return 1;
        NSString *text = [NSString stringWithUTF8String:argv[1]];
        CIFilter *filter = [CIFilter filterWithName:@"CIQRCodeGenerator"];
        if (!filter) return 1;
        [filter setValue:[text dataUsingEncoding:NSUTF8StringEncoding] forKey:@"inputMessage"];
        [filter setValue:@"M" forKey:@"inputCorrectionLevel"];
        CIImage *output = filter.outputImage;
        if (!output) return 1;

        CGRect extent = CGRectIntegral(output.extent);
        CGFloat scale = MIN(240.0 / CGRectGetWidth(extent), 240.0 / CGRectGetHeight(extent));
        size_t width = (size_t)(CGRectGetWidth(extent) * scale);
        size_t height = (size_t)(CGRectGetHeight(extent) * scale);
        CGColorSpaceRef cs = CGColorSpaceCreateDeviceGray();
        CGContextRef bitmapRef = CGBitmapContextCreate(NULL, width, height, 8, 0, cs, (CGBitmapInfo)kCGImageAlphaNone);
        CIContext *context = [CIContext contextWithOptions:nil];
        CGImageRef bitmapImage = [context createCGImage:output fromRect:extent];
        CGContextSetInterpolationQuality(bitmapRef, kCGInterpolationNone);
        CGContextScaleCTM(bitmapRef, scale, scale);
        CGContextDrawImage(bitmapRef, extent, bitmapImage);
        CGImageRef scaledImage = CGBitmapContextCreateImage(bitmapRef);
        NSBitmapImageRep *rep = [[NSBitmapImageRep alloc] initWithCGImage:scaledImage];
        NSData *png = [rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}];
        CGImageRelease(scaledImage);
        CGImageRelease(bitmapImage);
        CGContextRelease(bitmapRef);
        CGColorSpaceRelease(cs);
        if (!png.length) return 1;
        fwrite(png.bytes, 1, png.length, stdout);
    }
    return 0;
}
