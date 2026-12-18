#ifndef DarnerBridge_h
#define DarnerBridge_h

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface DarnerBridge : NSObject

/// Returns YES if iOS JIT / CS_DEBUGGED flag is currently active (via SideJITServer / StikJIT / TrollStore).
+ (BOOL)isJITEnabled;

/// Returns total physical RAM in GB reported by iOS.
+ (double)physicalMemoryGB;

/// Checks if a native ARM64 Darner/Metal translation dylib is placed in the game folder and attempts to probe it.
+ (NSString *)probeNativeRuntimeAtFolder:(NSString *)folderPath;

@end

NS_ASSUME_NONNULL_END

#endif
