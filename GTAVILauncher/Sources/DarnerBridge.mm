#import "DarnerBridge.h"
#import <dlfcn.h>
#import <sys/types.h>
#import <unistd.h>

#define CS_OPS_STATUS 0
#define CS_DEBUGGED 0x10000000

extern "C" int csops(pid_t pid, unsigned int ops, void *useraddr, size_t usersize);

@implementation DarnerBridge

+ (BOOL)isJITEnabled {
    int flags = 0;
    if (csops(getpid(), CS_OPS_STATUS, &flags, sizeof(flags)) == 0) {
        return (flags & CS_DEBUGGED) != 0;
    }
    return NO;
}

+ (double)physicalMemoryGB {
    unsigned long long bytes = [NSProcessInfo processInfo].physicalMemory;
    return (double)bytes / (1024.0 * 1024.0 * 1024.0);
}

+ (NSString *)probeNativeRuntimeAtFolder:(NSString *)folderPath {
    NSString *dylibPath = [folderPath stringByAppendingPathComponent:@"D3D12/libdarner_ios_arm64.dylib"];
    if (![[NSFileManager defaultManager] fileExistsAtPath:dylibPath]) {
        return @"Not Found: D3D12/libdarner_ios_arm64.dylib (Windows x86-64 darner.exe requires an ARM64 iOS translation dylib or Moonlight PC Host stream).";
    }
    if (![self isJITEnabled]) {
        return @"Blocked: iOS JIT is not enabled yet. Enable JIT via StikJIT / SideJITServer before booting.";
    }
    void *handle = dlopen([dylibPath UTF8String], RTLD_NOW);
    if (!handle) {
        const char *err = dlerror();
        return [NSString stringWithFormat:@"dlopen failed: %s", err ? err : "unknown error"];
    }
    dlclose(handle);
    return @"Native ARM64 Darner Bridge loaded successfully.";
}

@end
