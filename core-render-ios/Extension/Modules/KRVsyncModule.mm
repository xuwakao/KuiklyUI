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

#import "KRVsyncModule.h"
#import "KuiklyRenderThreadManager.h"

#import "KRDisplayLink.h"

@implementation KRVsyncModule {
    KRDisplayLink *_frames;
    BOOL _observingRoot;
    BOOL _rootDestroyed;
}

- (void)registerVsync:(NSDictionary *)args {
    [_frames stop];
    _frames = nil;
    dispatch_queue_t queue = [KuiklyRenderThreadManager contextQueue];
    KuiklyRenderCallback callback = args[KR_CALLBACK_KEY];
    if (!queue || !callback || _rootDestroyed) return;
    // The Kotlin destroy message is asynchronous. Stop the native clock when
    // its owner disappears, even if the context queue cannot deliver it in time.
    KuiklyRenderView *root = self.hr_rootView;
    if (!_observingRoot && [root isKindOfClass:KuiklyRenderView.class]) {
        _observingRoot = YES;
        __weak KRVsyncModule *weakSelf = self;
        [root performWhenRenderViewDeallocWithTask:^{
            KRVsyncModule *module = weakSelf;
            if (!module) return;
            module->_rootDestroyed = YES;
            [module unRegisterVsync:@{}];
        }];
    }
    // Registration and lifecycle changes arrive on main. Keep delivery on
    // Kuikly's context queue and bind the callback to this registration only.
    _frames = [KRDisplayLink new];
    [_frames startOnQueue:queue callback:^{ callback(@{}); }];
}

- (void)pauseVsync:(NSDictionary *)args {
    [_frames pause:YES];
}

- (void)resumeVsync:(NSDictionary *)args {
    [_frames pause:NO];
}

- (void)unRegisterVsync:(NSDictionary *)args {
    [_frames stop];
    _frames = nil;
}

@end
