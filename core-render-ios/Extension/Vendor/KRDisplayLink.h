/*
 * Tencent is pleased to support the open source community by making KuiklyUI
 * available.
 * Copyright (C) 2025 Tencent. All rights reserved.
 * Licensed under the License of KuiklyUI;
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 * https://github.com/Tencent-TDS/KuiklyUI/blob/main/LICENSE
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

// KRDisplayLink.h
#import "KRUIKit.h" // [macOS]
#import <QuartzCore/QuartzCore.h>

// Only opt in on a high-refresh display. Core Animation remains free to
// reduce the actual cadence for system policy, power and thermal conditions.
#if TARGET_OS_IOS
API_AVAILABLE(ios(15.0))
NS_INLINE CAFrameRateRange KRInteractiveFrameRateRange(UIScreen *screen) {
    NSInteger peak = screen.maximumFramesPerSecond;
    if (peak <= 60 || (UIDevice.currentDevice.userInterfaceIdiom == UIUserInterfaceIdiomPhone &&
        ![NSBundle.mainBundle.infoDictionary[@"CADisableMinimumFrameDurationOnPhone"] boolValue])) {
        return CAFrameRateRangeDefault;
    }
    return CAFrameRateRangeMake(60, peak, peak);
}
#endif

NS_INLINE void KRPreferInteractiveFrames(CAAnimation *animation) {
#if TARGET_OS_IOS
    if (@available(iOS 15.0, *)) {
        animation.preferredFrameRateRange = KRInteractiveFrameRateRange(UIScreen.mainScreen);
    }
#endif
}

typedef void (^DisplayLinkCallback)(CFTimeInterval timestamp);

@interface KRDisplayLink : NSObject

- (void)startWithCallback:(DisplayLinkCallback)callback;
/// Serial delivery, coalescing missed frames instead of replaying stale ticks.
- (void)startOnQueue:(dispatch_queue_t)queue callback:(dispatch_block_t)callback;
- (void)stop;
- (void)pause:(BOOL)pause;

@end
