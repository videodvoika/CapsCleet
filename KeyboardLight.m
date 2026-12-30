#import <Foundation/Foundation.h>
#import "KeyboardLight.h"
@interface NSObject (KB)
-(NSArray*)copyKeyboardBacklightIDs;
-(BOOL)isKeyboardBuiltIn:(uint64_t)k;
-(float)brightnessForKeyboard:(uint64_t)k;
-(BOOL)isBacklightSuppressedOnKeyboard:(uint64_t)k;
-(BOOL)isAutoBrightnessEnabledForKeyboard:(uint64_t)k;
-(BOOL)setBrightness:(float)v fadeSpeed:(int)s commit:(BOOL)c forKeyboard:(uint64_t)k;
@end
static id client;
static uint64_t keyboard;
static float initial;
static BOOL active;
bool ccKeyboardBegin(float *original) {
    if (active || !original) return false;
    [[NSBundle bundleWithPath:@"/System/Library/PrivateFrameworks/CoreBrightness.framework"] load];
    id c = [NSClassFromString(@"KeyboardBrightnessClient") new];
    if (!c) return false;
    for (NSString *s in @[@"copyKeyboardBacklightIDs",@"isKeyboardBuiltIn:",@"brightnessForKeyboard:",@"isBacklightSuppressedOnKeyboard:",@"setBrightness:fadeSpeed:commit:forKeyboard:"]) {
        if (![c respondsToSelector:NSSelectorFromString(s)]) return false;
    }
    for (NSNumber *n in [c copyKeyboardBacklightIDs]) {
        uint64_t k = n.unsignedLongLongValue;
        if (![c isKeyboardBuiltIn:k] || [c isBacklightSuppressedOnKeyboard:k]) continue;
        float v = [c brightnessForKeyboard:k];
        if (!(v >= 0 && v <= 1)) continue;
        client=c; keyboard=k; initial=v; *original=v; active=YES; return true;
    }
    return false;
}
bool ccKeyboardSet(float v) {
    if (!active || !(v>=0 && v<=1) || [client isBacklightSuppressedOnKeyboard:keyboard]) return false;
    // Temporary manual level, not a persistent brightness preference.
    return [client setBrightness:v fadeSpeed:0 commit:NO forKeyboard:keyboard];
}
bool ccKeyboardRestore(void) {
    if (!active) return true;
    BOOL success=[client setBrightness:initial fadeSpeed:0 commit:NO forKeyboard:keyboard];
    active=NO; client=nil; keyboard=0; return success;
}
