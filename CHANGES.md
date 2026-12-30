# Ronaq divergences from upstream KuiklyUI

## 85. Repeated lazy keys and scoped layout recovery

2026-12-29 — Two independent rows for one product could share a key and abort
measurement of the whole scene. The owner requested client-wide protection.
LazyLayoutIntervalContent now assigns a private identity to subsequent owners
of an explicit key. Both direct lookups and NearestRangeKeyIndexMap share the
same mapping per content, including offscreen and prefetched positions.
Unique keys retain their values and unkeyed items keep positional identity.

SubcomposeLayout offers an opt-in LocalSubcomposeFailureHandler for normal
measurement and placement. The owner must remove the failed subtree before
retrying. Outside a boundary, existing behavior is unchanged. Cancellation
and fatal errors propagate. This does not isolate independent recomposition,
lookahead, asynchronous callbacks, drawing or native process failures.

## 84. Display-paced iOS rendering

2026-12-28 — The owner requested ProMotion across the iOS app. The previous
KRVsyncModule used a fixed 60 Hz timer even on high-refresh displays.
KRDisplayLink now uses the display range where supported, with a coalescing
dispatch source for the serial render queue. Compose retains the pause/resume
contract from §59. Scroll, ripple and loop animations share the preference.
The optional FPS monitors no longer cap measurements at 60. The iPhone host
must opt in with CADisableMinimumFrameDurationOnPhone. Screen policy still
controls the actual cadence. Image and video playback retain their media timing.

## 83. Preserve physical Android frames under a system RTL locale

2026-11-23 — FrameLayout's default START gravity resolved to RIGHT under Arabic
system layout direction, ignoring the leftMargin coordinates already resolved by
Compose. Distinct birthday columns could therefore share the same right edge;
headers and centered actions also shifted. View.frame now explicitly sets
LEFT|TOP on FrameLayout.LayoutParams (including the API23-and-earlier setter and
unattached fallback). Other parent parameter types and logical layout/text
direction remain unchanged. Native English/Arabic control and screen evidence:
host docs/issue/birthday-rtl-layout.md. No business-specific picker code is added.

## 82. Do not synthesize spring rebound for timed pager animations

2026-10-31 — `animateScrollToPage(..., tween(...))` converted a timed
animation to an underdamped0.8 spring. Stable exact integration fixed numerical
instability in section81, but intentional underdamped target crossing still
caused a short visible reverse movement. The timed-spec fallback now uses
critical damping1, retaining native animated scrolling and the duration field.
Explicit SpringSpec damping/velocity paths and gesture settling are unchanged.
Native adapters still do not reproduce arbitrary Tween easing/delay exactly;
this correction removes the invented rebound, not that pre-existing limitation.
Host investigation/build/Pixel comparison: docs/progress/events-wallet-header.md.

## 81. Keep Android spring scrolling stable across long frames

2026-10-30 — `KRSpringAnimation` used one semi-implicit Euler step per animator
callback. At the existing64ms cap, a220ms/0.8 spring is unstable: an intended1080px
move first hits the3240px strip's end, then oscillates and overflows. Pixel native
command/frame/scroll traces reproduce this with a minimized room; no second tab
command is needed. Exact damped-spring evolution now covers under/critical/over
damping with the same stiffness, damping, initial velocity, pause cap and end
thresholds. The clock is monotonic and no per-frame object is allocated. No motion
or loop is disabled. Pure regression cases cover long/irregular frames, the old
instability, frame partition, reverse velocity and damping branches. Native outcome
is recorded in host `docs/progress/event-tab-oscillation.md`; test/build evidence
remains distinct from device acceptance.

## 80. Unify Android compile SDK at36

2026-10-30 — Owner requests a single Android compilation platform for the offline
release toolchain. All41 tracked Android compileSdk/compileSdkVersion declarations
now use36, including Kotlin-version configurations and examples. Minimum/target
SDKs, plugin/language versions and runtime sources are unchanged. This removes
lower-platform requirements from the publisher source inventory. The active
Kotlin2.1.21 configuration passed a signed GP Release build and bounded Pixel
API27 cold-start/navigation smoke. Historical language variants are normalized,
not claimed individually validated. Host evidence:
`docs/progress/kuikly-compile36.md`.

## 79. Keep host live-video policy outside the framework

2026-10-26 — The live-video portion of `5fd39203` incorrectly embedded one
host's stream paths, JS adapter globals, inline/CORS choices and live HLS buffer
settings in KRVideoView. Those decisions now live in the resident application's
KRResidentVideoView, registered through the existing renderViewExport factory.
The framework retains generic source/teardown cleanup, playback-resume events,
fatal HLS error filtering and redacted logging. It no longer selects a host
adapter or imposes live latency policy based on a URL. Other recent gesture,
pager, modal, layout and optional diagnostic fixes remain component-level.
The migration and bounded recent-commit audit are recorded in the host's
`docs/design/kuikly-framework-boundary.md` and matching progress record.

## 78. H5 bordered children retain authoritative layout coordinates

2026-10-18 — `KuiklyRenderCSSKTX.setFrame` overwrote parent-border compensation,
then a one-shot child flag skipped it after subsequent frames. Labels therefore
shifted right/down by the parent border width. H5 now derives CSS positions from
raw frames after writing their base dimensions, including current parent borders
and the existing p/span own-border expansion. Border-property changes refresh
existing children, deferred insertion reads current borders, unmanaged children
are ignored, and caller Frame objects are not mutated. Mini-app conversion and
the safe non-uniform-border policy are unchanged. Direct renderer regressions
live in Ronaq `BorderChildPositionTest`; evidence is tracked in
`docs/progress/text-family-inheritance.md`. No per-label/font/device offsets.

## 77. H5 text measurement does not create scroll containers

2026-10-18 — H5 RichTextProcessor used overflow-y:auto for unclamped labels.
Inline icon baselines can exceed the measured line box, causing visible scroll
indicators at the ends of gift-panel labels. Unclamped text/measurement probes
now retain visible overflow; explicit line clamps retain hidden overflow.
No character stripping, font changes, offsets or native/mini-app behavior change.
The host also aligns its html/body font so root-default Canvas metrics match
visible labels. Evidence: Ronaq docs/issue/web-room-paint-details.md.

## 76. Browser Canvas backing-store pixel density

2026-10-18 — `core-render-web/base/.../KRCanvasView.kt` previously allocated one
pixel per logical CSS unit, enlarging low-resolution vector edges on HiDPI screens.
Real browser canvases now allocate ceil(logical size × finite positive DPR), keep
CSS/hit bounds unchanged and install an absolute logical-to-backing transform.
FRAME/reset recheck density; unchanged dimensions are never reassigned. Reset
clears physical bounds under identity before restoring the base transform, so
repaint cannot accumulate scale. saveLayer/radial defaults remain logical.
The MiniCanvasElement path already scales internally and stays unchanged.
No new clock/listener, image cache, media resolution policy or native-host change.
Source/runtime evidence: Ronaq `docs/progress/web-canvas-density.md`; direct real
Canvas class tests live in its Web host test suite.

## 75. Rejected software blur opacity metadata experiment

2026-10-17 — Pixel's software backdrop is alpha255 but marked hasAlpha=true. A bounded
software-only metadata candidate passed pure predicate tests, but same-process four-window
control RT17.5/20.1/20.6/19.9ms showed no repeatable benefit. Candidate, helper, setter and
tests removed, original KRBlurView restored; no scene clipping, capture suppression or
new cache shipped. Native transparent-recapture fixture remained unexecuted and was removed,
not counted PASS. Evidence retained in Ronaq docs/issue/pixel-room-jank.md DELTA8/TASK10.

Every change this fork carries, why it exists, and which PRD clause drove it.
本 fork 相对上游的全部改动、原因，以及对应的 PRD 依据。

The rules that govern this file are in the client's `CLAUDE.md`:

- Only **framework-level general capability** lives here. Business bridges — SVGA,
  VAP, Agora, Tencent IM — stay in `bridge/` and must never sink into the fork.
- Each upstream file changes in its own commit, unmixed, so future merges stay cheap.
- Prefer upstreaming. Once a change is merged upstream its maintenance cost is gone.
- 仅框架级通用能力入 fork；业务桥接留在 bridge/。每个上游文件单独成 commit。优先回流上游。

---

## 1. `KNode` delivers `LocalLayoutDirection` to the node — RTL

**Files** · `compose/.../ui/node/KNode.kt`
**Driven by** · Charter C-5 (Arabic is a launch language, not a later addition)
**Date** · 2026-08-07

### What upstream Compose does

`LayoutNode.compositionLocalMap`'s setter is the single point where a node learns the
three locals that decide how it measures:

```kotlin
density          = value[LocalDensity]
layoutDirection  = value[LocalLayoutDirection]
viewConfiguration = value[LocalViewConfiguration]
```

`Row`, `Arrangement`, `Alignment` and `padding(start/end)` all read
`layoutDirection` back out through the measure scope.

### What goes wrong here

`KNode` — the `LayoutNode` subclass this renderer instantiates for *every* composed
layout, via `ComposeUiNode.LayoutConstructor` / `ShadowLayoutConstructor` — overrides
`compositionLocalMap` with its own setter that forwards **only** `density`.
`layoutDirection` and `viewConfiguration` are dropped on the floor.

Because the override shadows the base property, `LayoutNode`'s setter never runs for a
KNode at all. So:

- `CompositionLocalProvider(LocalLayoutDirection provides Rtl)` is inert. Every node in
  the tree measures `Ltr` no matter what the application provides, and an Arabic build
  renders Arabic copy in a left-to-right layout.
- A direction *change* has no path whatsoever. Switching language inside a running app
  swapped the strings and left the layout untouched — see the before screenshot in the
  client's `docs/issue/kuikly-rtl-layout.md`.

This also explains an earlier misdiagnosis on this fork: a probe placed in
`LayoutNode`'s setter "never fired", which was read as *nothing sets the map*. The map
is set on every node; the base setter is simply shadowed.

### The change

```kotlin
override var compositionLocalMap = CompositionLocalMap.Empty
    set(value) {
        field = value
        density = value[LocalDensity]
        // Ronaq: also deliver LocalLayoutDirection, as LayoutNode's own setter does.
        layoutDirection = value[LocalLayoutDirection]
        …
    }
```

`viewConfiguration` is deliberately **not** added. It is a separate upstream omission
with its own blast radius — touch slop, long-press and double-tap timings for the whole
app — and belongs in its own change with its own gesture evidence, not in an RTL fix.

### Superseded

This replaces the earlier divergence *"Layout direction is inherited at attach"* in
`ui/node/LayoutNode.kt` (`layoutDirection = parent?.layoutDirection ?: owner.layoutDirection`),
which was a workaround for the symptom above. It has been removed: it only ever
propagated the scene's create-time direction, so a runtime change still reached nothing,
and it masked the real defect. Verified redundant — with it removed, the Arabic Home, Me
and Settings screens are pixel-identical to the build that still carried it.

`ui/layout/LookaheadScope.kt` is now the only node factory in the module that does not
set `SetResolvedCompositionLocals`. Its node is virtual (`isVirtual = true`, asserted to
carry no modifier) so nothing measures with its direction, and upstream androidx omits it
there too. Left as-is.

## 2. `TextAlign.Start` / `End` resolve against the layout direction — RTL

**Files** · `compose/.../foundation/text/KuiklyTextExtension.kt`,
`compose/.../foundation/text/modifiers/TextStringRichNode.kt`,
`compose/.../foundation/text/BasicTextField.kt`,
`compose/.../foundation/text/CoreTextField.kt`
**Driven by** · Charter C-5
**Date** · 2026-08-07

### What goes wrong here

The native text view understands only absolute `left` / `center` / `right`, so the
Compose `TextAlign` has to be resolved before it is handed over. Both places that do
this collapsed the relative values onto the left:

```kotlin
// KuiklyTextExtension.applyTextAlign
TextAlign.Left, TextAlign.Unspecified, null -> LEFT
TextAlign.Center -> CENTER
TextAlign.Right  -> RIGHT
else             -> LEFT      // Start, End, Justify
```

Compose's contract (`resolveParagraphStyleDefaults`) is that `Unspecified` resolves to
`Start`, and `Start` / `End` resolve against the layout direction. Two consequences:

- **RTL**: text always hugged the left edge. Invisible for a wrap-content label, wrong
  for any text that fills its box — a `weight(1f)` row label, a `fillMaxWidth` title. On
  the Arabic Me and Settings screens the rows mirrored correctly (icon and chevron
  swapped sides) while every label stayed pinned to the left, which reads as a broken
  layout rather than an RTL one.
- **LTR**: `TextAlign.End` rendered *left*. Wrong in every locale.

### The change

`applyTextAlign` and `TextAreaAttr.setTextStyle` take the layout direction and resolve
`Start` / `End` against it; `Justify` and unresolved values follow `Start`, which is what
the old `else` branch intended. Callers supply the direction they already hold:
`TextStringRichNode` from `requireLayoutDirection()`, `CoreTextField` from
`LocalLayoutDirection.current` (it already read it for `resolveDefaults`).

Two propagation points were needed because a direction change is not a content change:

- `TextStringRichNode` records the direction its alignment was resolved against and
  re-resolves in `measure` when it differs. A direction change reaches a modifier node
  only as a measurement invalidation — `updateLayoutProperties()` does not re-run — so
  without this a text whose content did not change (a number, a Latin name) would keep
  the previous direction's alignment after an in-app language switch.
- `CoreTextField` adds `set(layoutDirection)` alongside `set(textStyle)`, for the same
  reason: the style is unchanged when only the language changes.

Behaviour in LTR is unchanged by construction, and confirmed by pixel-identical English
screenshots across the change (see Verification).

## Verification (§1 and §2)

Device: emulator `emulator-5560`, android-35, 1080x2400, `gp` debug, mock server on
:8099. Screenshots in the client's `build/rtl-evidence/`.

- **Arabic at launch** (`--es lang ar`) — Home, Me, Square, Chats, Room and Settings are
  structural mirrors of their English counterparts: grid start edge, row order, tab
  order, chip order, mic-seat numbering, composer, back chevrons, icon/label/value
  columns, and now the labels themselves.
- **Arabic by in-app switch** (Settings → العربية, no restart) — the Settings screen is
  pixel-identical to the launched-in-Arabic build apart from which language row carries
  the checkmark. Before this change the same action produced Arabic text in an
  unmirrored left-to-right layout.
- **English** — Home, Me and Settings are pixel-identical to the pre-change build
  (0 pixels differing above threshold, status bar excluded).
- `scripts/check-rules.sh`: `RESULT: PASS gates=9`.
- `scripts/walk-flow.sh`: **not established — SKIPPED, not passed.** Another process was
  driving the same emulator throughout (`com.android.commands.monkey` in logcat, eight
  launches in a 45-second sample), and the script's own `app was not in front; bringing it
  back` notice accompanied every failed step. The flows it reported failing — wallet,
  tasks, rank — were then exercised by hand with a foreground guard and behaved normally.
  This gate needs re-running on an uncontended device before the change is accepted.

### Upstream

Both are worth offering, and both restore documented Compose semantics rather than
adding a Ronaq concept:

- §1 is one line and repairs an override that silently diverges from its own base class.
  A maintainer may prefer to delete the `KNode` override entirely and inherit
  `LayoutNode`'s — that is the better shape, but it also starts forwarding
  `viewConfiguration`, which is a gesture-timing change and needs its own evidence.
- §2 is a plain bug for `TextAlign.End` even outside RTL markets.

## 3. The iOS text renderer stops forcing left-to-right — RTL

**Files** · `core-render-ios/Extension/AdvancedComps/KRRichTextView.m`
**Driven by** · Charter C-5
**Date** · 2026-08-07

### What goes wrong here

On iOS every Arabic string rendered with its characters in **reversed order** — «رونق» as
«قنور», «الإعدادات» as «تاداعإلا» — while the layout around it mirrored correctly and
Latin text was untouched. Android and Web render the same shared Kotlin correctly, so
nothing above the renderer was reversing the string.

`KRRichTextShadow` builds the `NSAttributedString` for every text node and stamps two
"force LTR" decisions onto it:

```objc
// p_createSpanAttributedStringWithAttributes — every span
[attributedString addAttribute:NSWritingDirectionAttributeName
                         value:@[@(NSWritingDirectionLeftToRight | NSWritingDirectionOverride)]
                         range:range];
// p_applyTextAttributeWithAttr — every paragraph style
style.baseWritingDirection = NSWritingDirectionLeftToRight;
```

The first one is the defect. `LeftToRight | Override` is the Unicode **LRO** control
(U+202D): it does not merely pick a base direction, it *overrides the bidi class of every
character in the range*, so strong right-to-left characters are resolved to an even
(left-to-right) embedding level and laid out in logical order from the left. Arabic then
reads backwards. Latin is unaffected because LTR is where the algorithm already put it.

Measured directly against CoreText, `اللغة` with a system font:

| attributes | run direction | character indices in visual order |
| --- | --- | --- |
| `LRO` + base LTR (as shipped) | LTR | `0, 1, 2, 3, 3, 4` — logical order, drawn leftward |
| base LTR, no `LRO` | RTL | `4, 3, 3, 2, 1, 0` — correct |
| natural base, no `LRO` | RTL | `4, 3, 3, 2, 1, 0` — correct |

The same probe explains why `Google` stayed readable inside an Arabic line: under `LRO`
every run is left-to-right, which happens to be right for the Latin one. That also rules
out "reverse the string to compensate" as a fix — it would break exactly that case.

The second one, `baseWritingDirection`, is a real but separate defect: it does not reverse
anything, it decides where a *mixed* line's runs sit. With a hardcoded left-to-right base,
`المتابعة عبر Google` put `Google` against the right edge; the Web renderer puts it on the
left, which is what an Arabic reader expects.

### The change

- Drop the `NSWritingDirectionAttributeName` override from text spans and from the
  attachment placeholder span. U+FFFC is bidi-neutral and should take its neighbours'
  direction like any inline object.
- `style.baseWritingDirection = NSWritingDirectionNatural` — the TextKit default: the
  paragraph takes the direction of its first strong character.

Alignment is not affected: §2 already resolves `TextAlign.Start` / `End` in Kotlin and
hands the native view an absolute `left` / `right`.

### Verification (§3)

Device: simulator iPhone 16 `0E856C63-3808-4174-B808-4999C982DFAB`, iOS 18.6, Debug,
`useLocalKuikly=true`, mock server on :8099. Screenshots in the client's
`build/rtl-evidence/ios/`, `ar-launch-*.png` / `en-*.png` before, `after-*.png` after.

- **Arabic at launch** — Login, Home, Me and Settings read correctly:
  «رونق», «الإعدادات», «اللغة», «سياسة الخصوصية», «من يمكنه مراسلتي», «مركز VIP».
- **Mixed line** — «المتابعة عبر Google» is correct end to end, with `Google` on the left
  as the Web capture `build/rtl-evidence/web/ar-launch-login.png` draws it. Before the
  change the Arabic was reversed around a correctly-ordered `Google`.
- **English regression** — Login, Home and Me are **pixel-identical** to the pre-change
  build (0 pixels differing above threshold, status bar excluded). English Settings
  differs in exactly one 104x39 region: the «العربية» row of the language list, which is
  the fix.
- **CoreText unit check** — 12 Latin/Turkish strings (including `Türkçe`,
  `Sign in (recommended)`, `1,234 coins`, `Room #12 — Lv.7`) produce byte-identical glyph
  IDs and positions before and after. Only the string containing Arabic differs.
- `RonaqAppUITests/RonaqFlowTests` — `testEnglishBaselineScreens`,
  `testArabicLaunchScreens`, `testArabicByInAppLanguageSwitch`,
  `testGuestReachesHomeAndTheTabsRespond`: all pass.

### Known limitation

Base direction is inferred per paragraph from the first strong character rather than taken
from `LocalLayoutDirection`. A string that *starts* with Latin in an Arabic build therefore
gets a left-to-right base. Carrying the real direction across the bridge means a new text
prop in the Kotlin core plus all four renderers, and would need Android and Web evidence
this change does not have. Not attempted here.

`core-render-android`'s `KRRichTextView.createStaticLayoutBuilder` hardcodes
`setTextDirection(TextDirectionHeuristics.LTR)`, which is the same class of defect as the
`baseWritingDirection` half — Android has no equivalent of the `LRO` override, which is why
Arabic glyph order is right there. Left alone: it cannot be verified without an Arabic
emulator run, and per the client's `CLAUDE.md` an unverified RTL change does not ship.

### Upstream

Worth offering, and narrowly scoped. Neither line has a test or a stated reason behind it —
both arrive with the comment «强制使用LTR文本方向» in the initial open-source drop
(`b35568f4`), and `62432216` only renamed the deprecated constant. Removing the `LRO`
override is not a behaviour trade-off: it makes every right-to-left script render at all,
and provably changes nothing for Latin.

## 4. The Compose DSL stops capping font weight at 700

**Files** · `compose/.../foundation/text/KuiklyTextExtension.kt`,
`compose/.../foundation/text/BasicTextField.kt`
**Driven by** · `prototype/` — the presentation baseline (parent `CLAUDE.md` §4). The
design declares 800 or 900 on the labels that carry a screen; `:shared` already asks for
a weight above 700 at 260 call sites (136 of them `FontWeight.Black` or `ExtraBold` by
name), and every one of them rendered 700.
**Date** · 2026-08-09

### What goes wrong here

Every label the design draws at 800 or 900 rendered at 700, on every screen at once. The
cap is one `when` in the Compose text path:

```kotlin
// KuiklyTextExtension.applyFontWeight — before
FontWeight.W100 -> "300"
…
FontWeight.W700, FontWeight.W800, FontWeight.W900 -> "700"
```

`FontWeight.Black` and `FontWeight.Bold` were therefore indistinguishable, and `W100`
came out two rungs heavier than asked. A second, independent table in
`TextAreaAttr.setTextStyle` did the same to text fields, and folded 600 onto bold as
well:

```kotlin
if (it.weight <= 400) fontWeightNormal()
else if (it.weight == 500) fontWeightMedium()
else if (it.weight == 600) fontWeightBold()   // 600 → "700"
else if (it.weight >= 700) fontWeightBold()   // 800, 900 → "700"
```

**Nothing below this layer required either.** The cap is a mapping, not a renderer
limit, and the evidence is in the renderers themselves:

| layer | what it does with the `fontWeight` prop |
| --- | --- |
| `core` `TextAttr` | already offers `fontWeightExtraBold()` = `"800"`, `fontWeightBlack()` = `"900"` |
| iOS `KRConvertUtil` | `gFontWeightMap` maps `"800"` → `UIFontWeightHeavy`, `"900"` → `UIFontWeightBlack` |
| Android `KRRichTextBuilder.FontWeightSpan` | keys on `"800"` / `"900"` for its extra-bold and black stroke widths |
| Web `KuiklyRenderCSSKTX` / `KRRichTextView` | assigns the string straight to CSS `font-weight` |

Every one of them has understood 100..900 all along; only the DSL narrowed it.

### The change

Both tables now go through one function, `FontWeight?.toKuiklyFontWeight()`, which snaps
the weight to the nearest hundred in 100..900 and emits it. Snapping is deliberate: the
iOS and Android tables key on those exact strings and fall back to *regular* for anything
else, so forwarding an arbitrary `FontWeight(650)` verbatim would render it lighter than
the 600 beneath it. `TextAreaAttr` has only three weight setters, so the text-field path
writes the same `TextConst.FONT_WEIGHT` prop those setters write.

### Verification (§4)

Web build on 127.0.0.1:8231 against the design on 127.0.0.1:8111, both at 430x932 @2x
under touch emulation, driven through `scripts/web-harness.mjs`.

Login screen, computed `font-weight` per string, design vs implementation:

| string | design | impl before | impl after |
| --- | --- | --- | --- |
| `Ronaq` | 900 | 700 | **900** |
| `Continue with Google` | 800 | 700 | **800** |
| `Continue with Phone` | 800 | 700 | **800** |
| `Voice rooms, friends & gifts…` | 400 | 400 | 400 |
| `Explore as guest` | 400 | 400 | 400 |

Home screen census went from `{400, 700}` to `{400, 700, 800, 900}` — 900 on `Create
Room`, `Golden Gala Week`, `Claim +50`, `LIVE`; 800 on `Daily check-in` and the day
chips; 700 retained on the room-card tags. `./gradlew :shared:compileKotlinJs` passes.

### Known limitation — the web build renders no weight above 600 *yet*, for a second reason

The mapping was half the gap. The other half is not in the fork and cannot be fixed here:
**the web build loads no font.** `document.fonts.size === 0`, no `@font-face` is declared
in `h5App/src/jsMain/resources/index.html`, and nothing sets a `FontFamily`, so text
resolves to the platform default — PingFang SC on the macOS baseline — which has no face
above Semibold. Measured in that browser, `Continue with Google` at 15px:

| declared weight | 400 | 600 | 700 | 800 | 900 |
| --- | --- | --- | --- | --- | --- |
| PingFang SC (default) | 150.72px | 154.75px | 154.75px | 154.75px | 154.75px |
| Helvetica | 143.44px | — | 154.98px | 154.98px | 154.98px |

One synthesised bold serves 600 and above; 700, 800 and 900 are metrically identical. The
design bundles Cairo at 400/600/700/800/900 as `@font-face` and gets five distinct faces.

So after this change the web DOM matches the design's weights exactly and **iOS and
Android render differently immediately** (their system fonts do have Heavy and Black, and
Android's span picks a heavier stroke per rung), while web will not look different until
a family with those faces is bundled and selected. That is app-side work — a webfont in
`h5App`'s `index.html` plus a `FontFamily` in the shared theme — and is reported rather
than done here, because the fork must not carry product assets.

### Upstream

Worth offering, and it is a plain bug rather than a trade-off: the mapping contradicted
the layer directly beneath it, which has always accepted 100..900, and no test or comment
defended the collapse. The snapping rule is the only judgement call, and it can be dropped
if upstream would rather widen the iOS and Android tables to interpolate.

## 5. `Modifier.border` can draw the dashed and dotted styles core already models

**Files** · `compose/.../foundation/Border.kt`
**Driven by** · `prototype/` — the presentation baseline (parent `CLAUDE.md` §4): an
unoccupied mic seat is `1.5px dashed rgba(255,255,255,.15)`, the "Become guardian" chip
`1px dashed rgba(255,255,255,.3)`
**Date** · 2026-08-09

### What goes wrong here

`BorderModifierNode.draw` hardcoded the line style:

```kotlin
view.getViewAttr().border(Border(width.value, BorderStyle.SOLID, color.toKuiklyColor()))
```

`BorderStyle` has had `SOLID` / `DOTTED` / `DASHED` since the initial open-source drop,
`Attr.border` serialises whichever it is given, and the web renderer assigns it straight
to CSS `border-style`. Only the Compose DSL threw the choice away, so a dashed outline —
which the design uses for every "this slot is empty, act on it" affordance — could not be
expressed at all, and the client's `unimplemented.md` recorded it twice as *"this
renderer has no dash"*. It has one; the DSL did not reach it.

### The change

An optional `style: BorderStyle = BorderStyle.SOLID` on the three `Modifier.border`
overloads, threaded through `BorderModifierNodeElement` to the node and into `Border`.
Every existing call site is source-compatible and keeps solid borders by construction.

The parameter type is core's own `BorderStyle` rather than a new Compose enum: it is
already in `Modifier.border`'s file (it was the hardcoded constant), it is what `Attr`
takes, and inventing a parallel enum would mean a mapping table for three values.

### Verification (§5)

Verified in the browser with a real caller: `RoomScreen`'s mic grid passes
`style = if (seat.occupant == null) BorderStyle.DASHED else BorderStyle.SOLID`, and the
two empty seats in the Saudi Majlis room report
`border: 1px dashed rgba(255, 255, 255, 0.15)` at 58x58 with a 50% radius. The design's
own DOM for the same seats reports `1px dashed rgba(255, 255, 255, 0.15)` at 56x56.
Occupied seats in the same grid still report `solid`, as does every other bordered
element on the screen (chips, banner, avatars, LIVE pill) — the default did not move.

### Upstream

Worth offering. It exposes a capability the kit already ships end to end and adds no
concept: one defaulted parameter, no behaviour change for any existing call site, and the
renderers need no work. `androidx` has no dashed-border modifier, so a maintainer may want
the parameter named or placed differently, but the gap it closes is real for any design
system that uses a dashed outline for an empty slot.

## 6. A sweep (conic) gradient brush, and the web renderer that draws it

**Files** · `compose/.../ui/graphics/Brush.kt`,
`compose/.../ui/text/style/TextForegroundStyle.kt`,
`core-render-web/base/.../ktx/KuiklyRenderCSSKTX.kt`
**Driven by** · `prototype/` — the presentation baseline (parent `CLAUDE.md` §4): the
lucky wheel disc is
`conic-gradient(#8E1B4B 0deg 45deg, #3B2B8E 45deg 90deg, … #B4233A 315deg 360deg)`
**Date** · 2026-08-09

### What goes wrong here

The kit had `Brush.linearGradient` and its horizontal / vertical shorthands, and nothing
else. Every ring in the design — the eight-wedge lucky wheel, the rotating avatar frames,
the halo behind a live badge — had to be approximated by a horizontal ramp, and the
client's `RoomScreen` says so in a comment at each site.

For the wheel the approximation loses the part that carries the meaning. The wheel exists
to be pointed at: the pointer sits at twelve o'clock and a spin settles on a wedge. A
smooth left-to-right ramp has no wedges, so the pointer indicates nothing, and no amount
of colour tuning recovers it. This is the one case where "closest available brush" is not
a near miss but a different object.

### The change

`Brush.sweepGradient(…)`, matching `androidx.compose.ui.graphics.Brush.sweepGradient`
(offset 0 at three o'clock, clockwise, optional pixel `center`) with one addition: a
`startAngle` in degrees. A wheel or ring nearly always wants its first boundary at twelve
o'clock, and without the parameter that has to be folded into every stop by hand, which
is exactly the kind of arithmetic that silently rotates a wheel by one wedge.

A hard boundary is a repeated colour at two adjacent offsets, as in CSS. The design's
disc is:

```kotlin
Brush.sweepGradient(
    0.000f to wedge0, 0.125f to wedge0,
    0.125f to wedge1, 0.250f to wedge1,
    …
    0.875f to wedge7, 1.000f to wedge7,
    startAngle = -90f,
)
```

**Transport.** The core layer models a background gradient as one string under the
`backgroundImage` prop, `linear-gradient(<directionOrdinal>,<color> <stop>,…)`, parsed
positionally by each renderer. A sweep goes in the same prop as
`sweep-gradient(<startAngleDeg> <centreXFraction> <centreYFraction>,<color> <stop>,…)`,
and `getCSSBackgroundImage` turns it into `conic-gradient(from <angle-90>deg at x% y%, …)`.
The fixed -90 is the difference between the two conventions: CSS starts a conic gradient
at twelve o'clock, `Brush.sweepGradient` at three.

**Why the brush asks which renderer it is talking to.** `SweepGradient.applyTo(view)`
emits the sweep form only when `pageData.isWeb`, and otherwise falls back to
`backgroundLinearGradient` with the same stops — Android, iOS, OHOS and the mini-program
runtime all take the fallback. This is not a preference between platforms; two of those
renderers cannot survive the string at all:

- Android `KRCSSBackgroundDrawable.parseBackgroundImage` slices at a fixed
  `"linear-gradient(".length` and then calls `.toInt()` on what it finds — a
  differently-prefixed value is a `NumberFormatException`, not a fallback.
- iOS `UIView+CSS.p_tryToParseWithLinearGradient` requires the same prefix and returns
  `NO` without it, leaving the view with no background at all.

So the fallback is the approximation callers write by hand today, and nothing regresses
where the capability is not yet implemented. Giving Android, iOS and OHOS a real sweep is
a change inside each renderer (Android has `android.graphics.SweepGradient`; iOS needs a
drawn `CGGradient` since `CAGradientLayer` has no conic type) and is **outstanding** —
listed here so the next person does not have to rediscover why web is ahead.

> **Corrected by §7 (2026-08-10).** Android and iOS now parse and draw the sweep form.
> Two statements above did not survive contact with the platforms and are left in place
> only because this file records what was believed at the time: iOS **does** have a conic
> `CAGradientLayer` (`kCAGradientLayerConic`, iOS 12 / macOS 10.14), so no drawn
> `CGGradient` was needed; and Android's `GradientDrawable` *can* build a sweep shader but
> never gives it stop positions, so the Android half is not a straight port of the linear
> parser. The `pageData.isWeb` gate in `SweepGradient.applyTo` is **still in place** and
> still has to be lifted before either renderer sees a sweep — see §7 «What is still
> missing».

`SweepGradient` deliberately has **no companion object**; its two constants are private
top-level ones. With them in a companion, `:shared`'s `kspKotlinJs` died with
`KotlinIllegalArgumentException … from RAW_FIR to TYPES, current declaration phase
COMPANION_GENERATION` the moment a shared file referenced `Brush.sweepGradient` — KSP's
Analysis API resolves this module from source under `useLocalKuikly=true`, and it cannot
take that companion. Moving the constants out fixed it with no other change. Do not put
one back without re-running `./gradlew :shared:compileKotlinJs`.
（`SweepGradient` 刻意不带 companion object：带上后，共享层一旦引用
`Brush.sweepGradient`，`:shared:kspKotlinJs` 即在 COMPANION_GENERATION 阶段崩溃。）

`TextForegroundStyle.from` resolves a sweep brush to `Unspecified` rather than a
`BrushStyle`: the text path converts a background-image string into a foreground span and
only parses the linear form, so a sweep would arrive there unpaintable. Text keeps its
declared colour instead.

### Verification (§6)

Web build on :8231 against the design on :8111, driven through `scripts/web-harness.mjs`.

Verified with the real caller: `RoomScreen`'s lucky wheel now builds its disc with
`Brush.sweepGradient(colorStops = wheelWedgeStops(), startAngle = WHEEL_TOP_DEG)`, and the
rendered disc is eight discrete wedges with a visible boundary per prize and the first
boundary at twelve o'clock under the pointer — the same reading as the design's own
`conic-gradient(#8E1B4B 0deg 45deg, …)`. The element reported
`linear-gradient(to right, …)` before and `conic-gradient(from …deg at 50% 50%, …)` after.

An earlier instrumented build, in which every `Brush.horizontalGradient(List)` was routed
through the sweep, confirmed the same conversion on unrelated elements and that the
angle convention holds (`startAngle = -90f` arrives as CSS `from -180deg`, since the
renderer subtracts a further 90 for the twelve-o'clock CSS origin).

Regression: with the instrumentation removed, every gradient on the room screen reports
`linear-gradient` again, byte-identical to the pre-change strings.

Frames: `build/wh-fork-evidence/` — `impl-wheel-before-sweep.png`,
`impl-wheel-after-sweep.png`, `design-wheel.png`.

### Upstream

`Brush.sweepGradient` restores an androidx API this port dropped rather than adding a
Kuikly concept, and the renderer half is 30 lines beside the linear parser. Worth
offering. A maintainer may reasonably want the three remaining renderers in the same
change, and may prefer the fallback to live in each renderer rather than in the brush —
both are improvements on this shape, and neither was reachable from a web-only slice.

## 7. Android and iOS draw the sweep gradient the web renderer already draws

**Files** · `core-render-android/.../css/drawable/KRCSSBackgroundDrawable.kt`,
`core-render-ios/Extension/Category/UIView+CSS.m`
**Driven by** · `prototype/` — the presentation baseline (parent `CLAUDE.md` §4): the
lucky wheel disc is
`conic-gradient(#8E1B4B 0deg 45deg, #3B2B8E 45deg 90deg, … #B4233A 315deg 360deg)`, and
the wheel float is `conic-gradient(#FF5C8A,#F5C15C,#4EE1C1,#7B5CFF,#FF5C8A)`
**Date** · 2026-08-10

### What goes wrong here

§6 added `Brush.sweepGradient` and taught the web renderer to draw it, and recorded why
the other three renderers could not take the string at all. Both reasons were real:

- Android `KRCSSBackgroundDrawable.parseBackgroundImage` sliced at a fixed
  `"linear-gradient(".length` and then called `.toInt()` on whatever that produced —
  a `NumberFormatException` on any other prefix, not a fallback.
- iOS `CSSGradientLayer.p_tryToParseWithLinearGradient` required the same prefix and
  returned `NO` without it; `initWithLayer:cssGradient:` ignored the result, so the layer
  ended up with no colors and drew **nothing**.

So the wheel is eight discrete wedges on web and a smooth left-to-right ramp on the two
platforms that ship. The wedge boundaries are the part that carries the meaning — the
pointer sits at twelve o'clock and has to indicate one prize — so this is not a colour
nuance, it is a different object.
Web 已能绘制扫描渐变，Android／iOS 仍只能得到横向渐变近似；分格边界正是指针语义的
前提，故此为实质缺口而非色彩细节。

### The change

Both renderers now recognise
`sweep-gradient(<startAngleDeg> <cxFrac> <cyFrac>,<argb> <stop>,…)` in the same
`backgroundImage` prop the linear form travels in, and draw it with the platform's own
conic primitive. Neither renderer gained a Ronaq concept; both gained a second `if` at
the point where they already branch on the string's prefix.

**Android** — `parseSweepGradient` resolves the string, `applySweepGradient` sets
`gradientType = SWEEP_GRADIENT` and the gradient centre. Two things are not obvious:

- **`GradientDrawable` never hands a sweep its stop positions.** Its `SWEEP_GRADIENT`
  branch builds `SweepGradient(x0, y0, tempColors, tempPositions)` where `tempPositions`
  is initialised to `null` and only filled when `mUseLevel` is set — `st.mPositions` is
  read by the linear and nothing else. Checked in the platform sources shipped with the
  SDK for API 30, 35 and 36; all three are identical. `setColors(colors, offsets)` is
  therefore inert for a sweep on every API level, and the offsets have to be resolved
  before the drawable sees them. The stops are sampled into 1024 evenly spaced colors,
  which is exactly what a `null` position array means to the shader. A hard boundary
  survives as a blend one sample wide — `360 / 1023 = 0.35°`, which on the design's 228dp
  disc at 3x (684px across, 2149px around) is 2.1px.
  GradientDrawable 的扫描分支恒以 null 位置数组构建着色器（API 30/35/36 平台源码一致），
  故 setColors(colors, offsets) 对扫描渐变不生效；色标须在交给 drawable 前解析为
  1024 个等距颜色，硬分界退化为 0.35° 的过渡（设计转盘上约 2.1 像素）。
- **The drawable is reused across views**, so `updateBackgroundImage` now restores
  `gradientType = LINEAR_GRADIENT` on the linear and the empty paths. Without that, the
  next linear gradient to land on a recycled view would be drawn as a sweep.

`parseBackgroundImage` keeps its signature and its linear behaviour, and stops throwing:
a sweep handed to a caller that can only draw a line — a text foreground span, an image
mask — now yields the same stops laid along `LEFT_RIGHT`, which is the approximation
those callers would have had to write by hand. An unrecognised prefix yields a
transparent gradient rather than an exception.

**iOS** — `p_tryToParseWithSweepGradient` runs when the linear parse declines, and
`p_applySweepGeometry` sets `type = kCAGradientLayerConic`. The locations pass through
untouched, so the wedges are true hard stops rather than a sampled ramp.
`kCAGradientLayerConic` has existed since **iOS 12 / macOS 10.14** — §6's claim that
`CAGradientLayer` has no conic type was wrong, and the drawn `CGGradient` it called for
is not needed. The pod's iOS deployment target is exactly 12.0, but its macOS target is
10.13, so the assignment sits behind `@available` and falls back to the linear path
(`TO_RIGHT`, the same approximation as before) when the type is unavailable.

The whole turn is placed by rotating one ray, which is what the SDK header says the
property means: «the gradient is centered at `startPoint` and its 0-degrees direction is
defined by a vector spanned between `startPoint` and `endPoint`». `endPoint` is therefore
`startPoint + 0.5·(sin θ, −cos θ)`, half a unit away in every case — the header also says
overlapping points are undefined — and θ = 0 gives straight up, the canonical
`(0.5, 0.5) → (0.5, 0)` conic recipe, which is the configuration the app's own wheel uses.
整圈方位由一条射线的旋转决定（SDK 头文件即如此定义 endPoint）；θ=0 即正上方，
亦即本应用转盘实际使用的配置。

### The angle convention, which is not what `Brush.sweepGradient` documents

`Brush.sweepGradient`'s KDoc says offset `0` sits at three o'clock and `startAngle`
rotates from there, «as in `androidx.compose.ui.graphics.Brush.sweepGradient`», and gives
`startAngle = -90f` as the way to put the first boundary at twelve o'clock. **The wire
does not mean that.** What is actually implemented, end to end, is

> offset `0` is drawn `startAngleDeg − 90` degrees clockwise from **twelve** o'clock

— a half turn away from the KDoc. Three independent facts pin it, and they agree with
each other:

| where | what it says |
| --- | --- |
| `getCSSBackgroundImage` (web) | emits CSS `conic-gradient(from startAngle − 90 …)`, and CSS measures `from` clockwise from twelve o'clock |
| `RoomScreen.WHEEL_TOP_DEG` | `90f`, commented «so the sweep's offset 0 sits at twelve o'clock» |
| `prototype/` | `#8E1B4B 0deg 45deg` — the first wedge starts at twelve o'clock |

Under the KDoc's reading, `startAngle = 90f` would put offset `0` at six o'clock and the
shipped web wheel would be four wedges out of register with the design. It is not. So the
KDoc is the odd one out, and **these two renderers implement the wire, not the KDoc** —
that is what keeps all three platforms showing the same wheel.
KDoc 与线上实际语义相差 180°；Web 渲染层、调用方与设计三者互相印证，故本次以线上语义
为准，三端因此一致。

Fixing the mismatch is a one-line change in *either* direction — `getCSSConicGradient`'s
`- 90f` becomes `+ 90f`, or the KDoc is rewritten — but it cannot be done in one place:
whichever is chosen, `WHEEL_TOP_DEG` moves with it, and that is `:shared`. It is left
alone here deliberately rather than half-corrected. **Do not "fix" the `- 90f` on its own.**

### What is still missing

- **`SweepGradient.applyTo` still gates the sweep form on `pageData.isWeb`**, so neither
  renderer receives the string yet and this change is inert until that goes. The gate was
  correct when it was written — it existed precisely because these two renderers could not
  survive the string — and its removal is a one-line change in `compose/.../Brush.kt`:
  emit `BACKGROUND_IMAGE` unconditionally and keep the `backgroundLinearGradient` fallback
  for OHOS and the mini-program runtime only. That file was outside this change's scope.
  该网关仍在，故本次改动在其解除前不生效。
- **OHOS has no sweep.** `core-render-ohos` was not touched and still needs the fallback.
- **`Paint.toKuiklyLinearGradient`** still resolves a sweep shader to `null`, so a Canvas
  draw paints the flat paint colour. Unchanged from §6.
- **Android below API 29 is unaffected by this change either way** — the sampled ramp does
  not use `setColors(colors, offsets)`, so the sweep behaves identically from API 21 up.
  The *linear* path's pre-existing API-29 floor is untouched.

### Verification (§7)

**Device verification is outstanding, and this is a skip rather than a pass.** No emulator
or simulator was reachable from this change; per the client's `CLAUDE.md` an unverified
claim is a skip. What was established:

- `:core-render-android:compileDebugKotlin` — BUILD SUCCESSFUL.
- `clang -fsyntax-only -fobjc-arc -Wunguarded-availability` on `UIView+CSS.m` against the
  iOS simulator SDK at `-target arm64-apple-ios12.0-simulator`: clean. Against the macOS
  SDK at `-target arm64-apple-macos10.13`: the three pre-existing `NSBezierPath.CGPath`
  warnings and nothing from the new code, i.e. the `@available` guard is sufficient at the
  pod's real macOS floor.
- **The arithmetic was executed, not reasoned about.** A model of `parseSweepGradient` /
  `sampleTurn` / `rampColorAt`, transcribed statement for statement, was run on the exact
  wire string the brush emits for the wheel disc. Reading the resulting ramp the way
  `android.graphics.SweepGradient` reads it — sample `i` at turn `i/1023` clockwise from
  three o'clock — reproduces the design's own wedge at all 16 compass points sampled
  (1°, 44°, 46° … 359°), exact hex, no mismatch.
- The same model for the wheel float's smooth five-colour ramp, evaluated every 5° around
  the whole turn, is within **1/255** of the design's `conic-gradient` — the 1024-sample
  quantisation and nothing else. This is the case that would have exposed a wrap-around
  error: a quarter of that ring crosses offset 1, and a naive rotation that clamped the
  ends would have flattened it.
- Rendered side by side in a browser — the design's own CSS, the Android ramp positioned
  by Android's rule, and the iOS locations positioned by the conic layer's rule — the three
  discs are the same picture: 26612 pixels compared inside each disc, **0.68%** differing
  by more than 8/255 for Android (mean error 0.45/255) and **0.24%** for iOS (mean 0.23),
  every one of them on a wedge boundary. Android's larger residual is the sampled ramp's
  0.35° blend, exactly as predicted. Frames in the client's `build/wi-fork/`.

What that does **not** establish: that `GradientDrawable` with `SWEEP_GRADIENT` and a
1024-entry ramp renders as the model says on a real device (Skia may resample a long stop
list into a smaller lookup table on the GPU path, which would widen the boundary blend);
that `kCAGradientLayerConic` accepts duplicate `locations` for hard stops; that iOS unit
coordinates run top-left for a conic layer as they demonstrably do for the axial one; or
that either platform's rounded-corner clipping composites the new shader correctly. Each
needs a device.
以上未证实：真机上的实际绘制、CAGradientLayer 对重复 locations 的处理、锥形图层的单位
坐标方向，以及圆角裁剪与新着色器的合成 —— 均须真机验证。

### macOS

`kCAGradientLayerConic`'s angle «increases in the direction of rotation of positive x-axis
towards positive y-axis». On iOS that reads clockwise, because the unit coordinate space
runs y-down in practice — which is also how the existing linear helper
`hr_setStartPointAndEndPointWithLayer` reads it («to bottom» runs `y = 0 → 1`). If a macOS
host presents the layer y-up, the sweep runs counter-clockwise there. Not compensated:
macOS is not a target of this product, and an untested `#if TARGET_OS_OSX` branch would be
worse than a recorded caveat.

### Upstream

Worth offering, and both halves are ordinary renderer work rather than a Ronaq concept:
they complete a capability the kit's own Compose DSL already exposes. The Android half
carries one finding a maintainer will want independently — `GradientDrawable` silently
drops sweep positions, which makes `setColors(colors, offsets)` a trap for anyone
implementing this the obvious way. The natural shape for upstream is this change plus the
`pageData.isWeb` removal plus OHOS in one series, which is what a maintainer asked for in
§6 and what a single-renderer slice could not deliver.

## 8. The Android text renderer draws a real face per weight instead of faking every one

**Files** · `core-render-android/.../expand/component/text/TypefaceUtil.kt`,
`core-render-android/.../expand/component/text/KRRichTextBuilder.kt`,
`core-render-android/.../expand/component/KRRichTextView.kt`,
`core-render-android/.../expand/component/KRCanvasView.kt`
**Driven by** · `prototype/` — the presentation baseline (parent `CLAUDE.md` §4). The
design is set in Cairo at 400/600/700/800/900 and gets five distinct faces; §4 above made
the DSL stop capping the request at 700, and `ARCHITECTURE.md` §2.1 then had the app embed
those same five files. Android could reach exactly one of them.
**Date** · 2026-08-10

### What goes wrong here

Android never draws a heavy face. It draws the regular one and widens the paint stroke:

```kotlin
// KRRichTextBuilder.FontWeightSpan — 900 strokes at 2.5/50 of the text size
tp.style = Paint.Style.FILL_AND_STROKE
tp.strokeWidth = strokeWidth * tp.textSize
```

That was a reasonable thing to do while the only face available was the system one. It
stopped being reasonable when the product started shipping five real Cairo files: four of
them (~660 KB of the APK) were unreachable, because nothing in the renderer can name a
weight to the host.

The chain is short and every link drops the weight:

| layer | what it knows |
| --- | --- |
| `KRTextProps` | has both `fontWeight` ("900") and `fontFamily` ("Cairo,sans-serif") |
| `FontFamilySpan` / `buildSimpleText` / `KRCanvasView` | pass **only the family** to the loader |
| `TypeFaceLoader` | caches one typeface per `(name, italic)` — no weight in the key |
| `IKRFontAdapter.getTypeface` | takes a family name; there is no weight parameter |

So the host is asked "give me Cairo" and answers with Cairo-Regular, whatever weight the
label declared. The synthesised stroke then does the rest, at every weight, forever.
链上每一环都把字重丢掉：属性层两者都有，span 层只传族名，加载器按 (name, italic) 缓存，
适配器接口根本没有字重参数。宿主只被问到「给我 Cairo」，于是永远得到 Regular。

### Which of the two proposed shapes to take — and why neither, quite

The gap was recorded with two candidate fixes: a weight argument on `IKRFontAdapter`, or
`KuiklyTextExtension.applyFontFamily` folding the resolved weight into the family string.
Taken literally, both are worse than they look.

**Folding the weight into the family string in the Compose DSL is the wrong layer.**
`fontFamily` is not an Android string; it is a wire prop that four renderers read
verbatim, and two of them already resolve weight correctly *because* the string is clean:

- web — `RichTextProcessor` assigns it straight to CSS `font-family`. The five
  `@font-face` rules in `h5App`'s `index.html` are keyed on `font-weight`, so web already
  picks a real face per weight; a weight-qualified family would at best be inert and at
  worst invalidate the declaration.
- iOS — `KRConvertUtil` hands family **and weight** to
  `hr_fontWithFontFamily:fontSize:fontWeight:`. iOS already has the parameter this change
  is about, and the shared theme's `Cairo,sans-serif` chain exists precisely to reach that
  handler (see `ComposeTheme.RonaqFontFamily`'s note). Mangling the family would defeat it.

It would also fix only text written through the Compose DSL, leaving the core Kuikly DSL,
the canvas and the text field where they are. And it does not avoid an interface change —
it makes one out of strings, since every Android host adapter would have to learn the
encoding without a signature to tell it so. «不改接口» 只是把接口改成了未文档化的字符串约定。

**A weight argument on `IKRFontAdapter` is the right idea in the wrong place.** It is what
iOS did, and upstream has extended this interface exactly once before in exactly that
shape (`getTypeface(fontFamily, contextParams, result)`, defaulted to the older overload).
But a Kotlin interface method with a body compiles to `DefaultImpls` here — this module
sets no `-Xjvm-default` — so it is a compile break for any **Java** adapter, and it makes
every host implement something before it sees any benefit.

**What this change does instead**: it folds the weight into the family name — the second
idea — but inside `TypeFaceLoader`, where the encoding never leaves Android, rather than
in the shared DSL where it would corrupt a prop three other renderers depend on. The
loader asks the host for `Cairo-Bold` before it asks for `Cairo`, using the host's own
naming, and no interface changes at all.

The naming is not a Kuikly invention: `Family-Weight` is the PostScript face name that
`[UIFont fontWithName:]` takes on iOS and that a static `@font-face` file carries on web,
so a host that ships one file per weight has already named them this way. Ronaq's adapter
had those names in its map before this change, with a comment saying so — it needed no
edit to be served. And asking the adapter for a name it may not own is already a supported
query: that is exactly how `Cairo,sans-serif` falls through to the platform today.

### The change

`TypeFaceLoader.resolve(family, italic, weight)` returns a `ResolvedTypeface` — the face,
plus whether it really carries the requested weight. The three sites that fake weight
(`FontWeightSpan` via `KRRichTextBuilder`, `KRRichTextView.buildSimpleText`,
`KRCanvasView.flushTextCommand`) now stroke only when it does not.

The resolution walks the family chain exactly as before, and per name:

1. ask the host for `"$name-$faceName"` (`Bold` for 700, `Black` for 900, `BoldItalic`,
   …; null for an unstated or non-hundred weight, which skips the step entirely);
2. accept it **only if it is a different face from what the same host returns for the bare
   name**;
3. otherwise fall through to the pre-existing bare-name and platform-family lookups.

Step 2 is the guard that keeps this safe for adapters nobody has seen. An adapter that
answers every name with one typeface has not selected by weight, and its text still needs
the stroke; without the check such a host would silently lose every bold on screen. It
also, usefully, makes weight 400 self-correcting: Ronaq's adapter maps both `Cairo` and
`Cairo-Regular` onto one cached instance, so the probe is rejected and nothing changes —
which is right, since 400 strokes at zero anyway.
第 2 步是给「素未谋面的适配器」留的保险：对任何名字都返回同一 typeface 的宿主并未按字重
挑选，其文本仍须描边加粗；缺此判断，这类宿主界面上的粗体会无声变细。

Deliberately **not** done: `Typeface.create(family, weight, italic)` (API 28+), which
would let the *platform* pick a weighted face out of a system family. It is tempting and
it is a bigger change than it looks — it would move the metrics of every existing app's
text on the system font, on one API level and up, with no host opt-in. Only a face the
host names is preferred here, so the invariant is exact:

> **Nothing changes for a host whose adapter returns null for names it does not own —
> which is the contract the loader has always required.**

Two incidental notes, both inside the rewritten function:

- The adapter result is now read from a local. It used to be read from a variable reused
  across loop iterations, so an adapter that never invoked the callback — or a null
  adapter — could leak the previous name's answer into the next name's test. Reachable
  only in the italic + no-adapter corner, but it is not worth preserving.
- The cache bound moved 10 → 32, because the key now carries a weight: one family at five
  weights is five entries, and two families would have thrashed the old bound. A
  `Typeface` is a thin handle onto a shared, usually mmapped native font.

`IKRFontAdapter` is **unchanged**. So is every file under `compose/`.

### Verification (§8)

**Device verification is outstanding, and this is a skip, not a pass.** A parallel task
owns the emulator and the simulator this wave; per the client's `CLAUDE.md` an unverified
claim is a skip. What was established:

- `:core-render-android:compileDebugKotlin` — BUILD SUCCESSFUL, no new warnings.
- `:shared:compileKotlinJs` — BUILD SUCCESSFUL from `--rerun-tasks`. `:shared:jsTest` —
  BUILD SUCCESSFUL, 31 tests, 0 failures (`GiftRules` 12, `Search` 8, `PhoneCountry` 7,
  `Localization` 4). Neither could have been affected: `core-render-android` appears in
  the JS build only as a *configured* project and compiles no JS task (185 tasks in the
  log, one mention, and it is `Configure project`).
- **The resolution was executed, not reasoned about.** `createTypeface`,
  `postScriptFaceName`, `hostTypeface`, `parseWeight`, `getFontWeight` and the three call
  sites were transcribed statement for statement and run against models of three real
  adapters — Ronaq's (its exact asset map and its file-keyed instance cache), KuiklyUI's
  own demo adapter, and a deliberately lenient one. Typeface identity is modelled as
  object identity, which is what `Typeface` gives Kotlin's `===` and `!=` since it does
  not override `equals`. 33 checks, 0 failures. The material ones:

  | case | before | after |
  | --- | --- | --- |
  | Ronaq host, `Cairo,sans-serif` at 600 | Cairo-Regular + 0.30px stroke | **Cairo-SemiBold, no stroke** |
  | …at 700 | Cairo-Regular + 0.45px | **Cairo-Bold, no stroke** |
  | …at 800 | Cairo-Regular + 0.60px | **Cairo-ExtraBold, no stroke** |
  | …at 900 | Cairo-Regular + 0.75px | **Cairo-Black, no stroke** |
  | …at 400 / 500 (no such file) | Cairo-Regular + 0 / 0.15px | unchanged |
  | demo adapter, any weight | DEFAULT + stroke | unchanged, all four weights |
  | no adapter at all | DEFAULT + stroke | unchanged |
  | lenient adapter (answers every name) | House-Regular + stroke | unchanged — the guard holds |
  | `Satisfy,Cairo` at 400 and 700 | one family | still one family, not Satisfy + Cairo-Bold |
  | 50 resolves of one weight | — | 2 adapter calls; 6 weights → 6 cache entries |

  (strokes at 15px, the design's body size.) Both text paths were run: the plain `Text`
  one — `TextConst.VALUE` → `buildSimpleText`, which is what almost every label in this
  app takes — and the `AnnotatedString` span one.

What that does **not** establish, and each of these needs a device:

- that `Typeface.createFromAsset` on the four heavy Cairo files yields faces whose glyphs
  and metrics are what the design draws — the model asserts which *file* is selected, not
  what Skia does with it;
- that removing `FILL_AND_STROKE` does not shift baselines or line boxes anywhere that
  was silently relying on the stroke's extra width, which is a layout change on every
  screen at once and the one thing most likely to surprise;
- that Arabic shaping is intact in the heavy faces (Cairo is an Arabic-first family, but
  four of its faces have never been rendered by this app);
- that the extra adapter call per new `(family, italic, weight)` triple is invisible
  against the room screen's frame budget — it is once per triple and then cached, but
  「once per triple」 is a claim about the cache, not a measurement.
以上均须真机验证：四个重字重字面的实际字形与度量、去掉描边后基线与行盒是否位移、
重字重下的阿拉伯文整形，以及新增适配器调用对帧预算的影响。

### Upstream

Worth offering, and it is narrow: no interface changes, no new concept, four files in one
renderer, and a stated invariant that a non-participating host is byte-identical. The
argument a maintainer will want to weigh is step 2, the different-face guard — it is the
price of inferring weight support instead of declaring it, and a maintainer who would
rather declare it can replace the guard with a defaulted `IKRFontAdapter` overload without
touching anything else in this change. The `Typeface.create(family, weight, italic)`
question is left open on purpose and belongs in its own change with its own metrics
evidence.

The parallel gap on iOS is already closed upstream (`hr_fontWithFontFamily:fontSize:
fontWeight:`), which is the strongest argument that Android's omission is an oversight
rather than a decision.


## 9. Test tags survive semantics merging

**Files** · `compose/src/commonMain/kotlin/com/tencent/kuikly/compose/extension/KuiklySemantisHandler.kt`
**Driven by** · `mobile/docs/design/test-tags.md`, and through it the parent `CLAUDE.md`
requirement that the client be drivable by automated tests on Android, iOS and Web. The
framework already routes `Modifier.testTag` to `viewIdResourceName`, `accessibilityIdentifier`
and `data-testid`; this makes it arrive for the nodes automation needs most.
**Date** · 2026-08-16

### What goes wrong here

`onSemanticsChange` read every property, test tags included, from the MERGED semantics
tree:

```kotlin
val allNodes = semanticsOwner.getAllSemanticsNodes(mergingEnabled = true)
```

Merging is right for accessibility — a screen reader should hear one control rather than
each of its parts — and wrong for a test tag, which names one exact node the author
marked. A node carrying only a `testTag` is folded into whichever ancestor merges its
descendants, and the tag is gone before it can be applied.

The nodes this loses are the ones automation needs most: containers. Measured on the room
screen with the gift sheet open, 79 tagged nodes exist in the unmerged tree and 70 in the
merged one. The nine lost were the sheet body, the chat list, the composer field and the
marquee — every one a container whose children arrived perfectly well. A suite could
therefore address a gift tile but not the sheet holding it, and a chat row but not the
feed, which is exactly backwards: the container is what tells a test which screen it is
looking at.

A second, smaller loss sits behind the same line. `node.layoutNode as? KNode<*>` silently
skips a semantics node whose layout node has no view — composables built on `Layout`
produce `KNode(VirtualNodeView(), isVirtual = true)`, and some produce a plain
`LayoutNode`.

### What this fork does instead

Read the two trees for their two purposes. Accessibility text, role and state description
keep the merged tree. Test tags get their own pass over the unmerged tree, and resolve to
the nearest rendering node rather than requiring the semantics node to be one — descending
rather than ascending, so a tag stays inside the subtree its author marked instead of
landing on a parent that may hold several marked children.

Cost is one extra traversal per semantics change.

### Evidence

Web, Kuikly H5 renderer, room 66120 with the gift sheet open, counting
`document.querySelectorAll('[data-testid]')`:

| tag | before | after |
| --- | --- | --- |
| `room.chatFeed` | absent | present |
| `room.chatInput` | absent | present |
| `room.marquee` | absent | present |
| `room.chatRow#<id>` | 0 rows | 5 rows |
| `gift.root` | absent | present |
| room total | 44 | 52 |

### Upstreamability

High, and worth doing. Nothing here is Ronaq-specific: any Kuikly Compose app that reads
`testTag` from an automated suite loses the same container tags, and the fix is a
behaviour correction rather than a new feature.

---

## iOS renderer: marked views must be reachable in the accessibility tree

Files: `core-render-ios/Extension/Category/UIView+CSSDebug.{h,m}`,
`core-render-ios/Extension/Category/UIView+CSS.m`
Driver: mobile repository test-tag rule (testability ships with the feature); PRD clauses
are those of the screens under automated test, R-4 among them.

### The defect

XCUITest can reach a view only if it IS an accessibility element or CONTAINS one. The
renderer promoted a marked view to an element only when `subviews.count == 0` — a check
made at the moment the tag was applied, which for a container is before any child exists.
A marked container whose self-drawn children carried no accessibility of their own was
therefore neither an element nor a holder of one, and vanished from the tree entirely.

Measured on the room screen (fully rendered, simulator, iOS 18.6): the screen exposed
exactly two identifiers — its root and the one marked node that happened to be a leaf.
The composer, send button and feed were all marked, on screen, and unreachable. Every
other screen looked fine only because its marked nodes happened to be leaves or to wrap
native controls.

Three further writers made any per-view fix unstable: `setCss_accessibility`,
`setCss_accessibilityRole` and the clickable branch of the style application each set
`isAccessibilityElement` directly, and recomposition re-runs them against a view whose
children have been detached — so a settled container was re-promoted and swallowed its
subtree again (reproduced every time the keyboard opened).

### What this fork does instead

One deferred pass over every marked view, scheduled on the main queue whenever a tag is
applied or a subtree attached, so it always sees the finished tree:

1. a marked view with no accessible direct child becomes an element (a wrapper around a
   native control stays a container — an element is opaque, and hiding a text field costs
   it keyboard focus, measured as "neither element nor any descendant has keyboard focus"
   on sign-in);
2. every marked ancestor of a marked view is demoted to a container;
3. (added 2026-08-23) a view promoted to an element takes the drawn text of the subtree
   it swallows as its accessibilityLabel — UILabels collected in document order, an
   author-set `accessibility` prop never overridden. An element is opaque, so without
   this the swallowed text reads (and automates) as a mute button: measured on the room
   feed, every row exposed an identifier and no words — UIKit's own label synthesis is
   too shallow for nested text — leaving rows unreadable to VoiceOver and unassertable
   to XCUITest alike. Recomputed on every pass, so a reused list cell heals on the pass
   its re-applied tag schedules.

The three direct writers defer to that pass for any view carrying a test tag. Marked
nodes thus form their own tree — innermost as elements, everything above as containers —
and both kinds are reachable.

Two rejected attempts are recorded because their failure modes will tempt again: a
recursive subtree scan on every insertion hung the main thread until the watchdog killed
the app; a sticky "contains marked content" flag carried upward was order-dependent and
spread through re-parented wrappers, hiding views that contained nothing.

### Evidence

Room screen, simulator, before → after: 2 reachable identifiers → all 10
(`room.root`, `chatFeed`, `chatInput`, `sendBtn`, `chatRow#…`, four buttons), stable
across keyboard open and recomposition. Cross-host proof: `scripts/room-across-hosts.sh`
web+iOS+Android PASS, the iOS leg driven entirely through these identifiers. Label
merging: the live signal run (ronaq-mobile `scripts/wired-signals-ios.sh`) asserts the
room feed's SENTENCES on iOS through exactly this read.

### Upstreamability

High. The reachability rule is UIKit's, not Ronaq's; any Kuikly app driving XCUITest by
testTag hits the same wall. The deferred-pass shape is the part worth upstreaming intact —
the per-view variants are the two documented dead ends.

---

## 10. Pull-to-refresh works on a grid, not only on a list

**Files** · `compose/.../material3/PullToRefresh.kt`
**Driven by** · Home PRD H-1.5 (下拉刷新, P0) and the 2026-08 design revision, which
removed the refresh BUTTON in favour of the gesture
**Date** · 2026-08-26

### What upstream offers

One entry point, `LazyListScope.pullToRefreshItem(state, onRefresh, scrollState:
LazyListState, …)`, which places the header as the list's first item.

### Why that is not enough

Ronaq's home feed is a `LazyVerticalGrid` — H-1.5 is a two-column waterfall, and H-7.3
post cards span both columns. There is no list to hang the header on, so a P0 gesture
had no way to exist on the one screen the PRD names.

### What this fork changes

Nothing about the mechanism, which already worked for grids everywhere it mattered.
`ScrollableState.kuiklyInfo` and `ScrollableState.isAtTop()` both handle `LazyGridState`
— `isAtTop()` even applies the `hasPullToRefresh` index offset for grids and staggered
grids. Only the entry point was list-shaped.

1. `PullToRefreshItem`'s `scrollState` parameter widens from `LazyListState` to
   `ScrollableState`. Every line inside it was already calling `ScrollableState`
   extensions; nothing else in the body changes, and list behaviour is bit-for-bit what
   it was.
2. `LazyListScope.pullToRefreshItem`'s parameter widens the same way.
3. A new `LazyGridScope.pullToRefreshItem` places the header with
   `span = { GridItemSpan(maxLineSpan) }` — a refresh indicator occupying one column of
   a two-column grid is not a refresh indicator.

Staggered grids, pagers and plain scroll states are reachable through the same
signature now; only the grid one has an entry point, because that is the one this app
needs and an unused overload is an untested one.

### Verified

On hardware, not by compiling: `scripts/retest-pull-refresh-android.mjs` performs a slow
900 ms downward swipe on the feed and asserts that `room/getHotRoomList` is requested
again afterwards — a header that animates without refetching is the failure that check
exists for. The web renderer's list does not over-scroll, so the header draws there and
its caption never advances; that is the H5 scroll container, not this change, and web is
not a host this gesture ships on.

### Upstreaming

Worth offering as-is. It removes a restriction rather than adding a behaviour, and the
grid support it exposes is upstream's own.

---

## 11. An untagged ancestor must not swallow the tagged views beneath it

File: `core-render-ios/Extension/Category/UIView+CSSDebug.m`
Driver: mobile repository test-tag rule (testability ships with the feature); the
per-element design-alignment sweep across all six themes on all three hosts.

### The defect

An accessibility element is opaque: nothing beneath it is reachable. The pass that
promotes a marked view to an element already knew that, and demoted a marked view's
ancestors so they could not hide it — but only the ancestors that were themselves marked:

```objc
for (UIView *parent = view.superview; parent != nil; parent = parent.superview) {
    if (parent.css_testTag.length > 0 || parent.css_debugName.length > 0) {
        parent.isAccessibilityElement = NO;
    }
}
```

UIKit promotes a view of its own accord once it looks interactive, and Kuikly's clickable
wrapper looks exactly like that. Such a wrapper carries no test tag and no debug name, so
the loop walked straight past it and left it promoted — with every tagged descendant
sealed inside.

### The measurement

On a real iPhone (00008150-000651A6010A401C), on the Me tab, `app.debugDescription`
returned ONE element for the whole page:

```
Button, 0x1473ea300, {{16.0, -51.0}, {370.0, 80.0}}, label: 'R ronaq-rtc Lv.1
ID 900000002 · 🌍 Lv.1 0 / 500 · Lv.2 1 Fans 1 Following 0 Visitors ✦ Wallet 45,410
coins Recharge 🎁 Gift Wall 🎙 My Room Not created yet ♛ VIP Center ⚜ Noble Center
Open 30 days 💞 CP Space 🎯 Task Center ⭐ My Level Lv.1 🎒 Backpack 🎖 Badges
📨 Invite Friends ✿ Dress Up Store ⚑ My Family ⚙ Settings'
```

Twelve identifiers live inside that label and not one of them could be queried. The web
host publishes all twelve, so the divergence is this renderer's, not the shared UI's.

### The change

Demote EVERY ancestor of a tagged view, marked or not:

```objc
for (UIView *parent = view.superview; parent != nil; parent = parent.superview) {
    parent.isAccessibilityElement = NO;
}
```

A view that contains a tagged view is a container by definition; the semantics belong to
the children, which carry their own labels and traits.

### Verification

`scripts/retest-theme-ios.py` on the same iPhone, all six themes:

| | surfaces matching their token |
| --- | --- |
| before | 9 (gulf only — the sweep could not reach Settings again to switch theme) |
| after | **84** (14 surfaces × 6 themes) |

The one remaining skip is `home.myRoomBtn`, which this account does not have: the app
draws `home.createRoomBtn` in its place, which is a data state and not a defect.

### VoiceOver

This is a gain, not a trade. The swallowed children carry their own labels and traits;
before the change a VoiceOver user met one element reading forty words in a single
breath, with no way to reach anything inside it.

### Upstreaming

Worth offering as-is. It is general accessibility capability with no Ronaq concept in it,
and it makes the existing pass do what its own comments already say it intends.

## 12. Radial gradients (`Brush.radialGradient`, `backgroundRadialGradient`)

**What.** A radial gradient a view can carry as its BACKGROUND, on all three renderers:
`Brush.radialGradient(...)` in the Compose layer, `Attr.backgroundRadialGradient(...)` in
core, and a `radial-gradient(<cx> <cy> <r>,<argb> <stop>,…)` wire form parsed by the
Android, iOS and web renderers. Centre and radius are FRACTIONS of the view; the radius
is a fraction of its HEIGHT.

**Why.** The design states page glows as CSS radial gradients — gulf's `--roomGrad`
opens `radial-gradient(130% 68% at 50% -6%,rgba(245,193,92,.14) 0%,…)`. The fork had
linear, horizontal, vertical and sweep brushes and no radial, so the shared layer drew
the glow as a stack of 56 stroked annuli on a full-screen `Canvas`.

Measured on a Pixel 2 (Android 8.1), login screen, eight seconds idle:

| | frames | janky | 50th |
| --- | --- | --- | --- |
| 56 annuli + the dot pattern | 44 | 100% | 350 ms |
| dot pattern only | 51 | 100% | 300 ms |
| neither | 610 | 0.33% | 9 ms |
| **radial background + dot pattern** | **438** | 100% | **40 ms** |

The glow alone cost ~290 ms per frame, and it was re-issued on EVERY frame because the
brand mark runs an infinite animation that keeps the frame loop alive. As a background
the renderer draws it once. The remaining 40 ms is the dot pattern, which is a tiled
background (`background-size: 22px`) and needs tiling support to move the same way.

**Radius is the HEIGHT, not the shorter side.** The design's glows are ellipses wider
than the screen in every skin, so the vertical extent is what shapes them; a circle of
the width would be a different shape.

**PRD basis.** No clause requires a gradient primitive. It serves the appearance
baseline (`prototype/`) and the 60 fps budget in `ARCHITECTURE.md §3` — this screen was
running at about 2.5.

**Files.** `compose/.../ui/graphics/Brush.kt`, `compose/.../ui/text/style/TextForegroundStyle.kt`,
`core/.../base/Attr.kt`, `core-render-android/.../css/drawable/KRCSSBackgroundDrawable.kt`,
`core-render-web/.../ktx/KuiklyRenderCSSKTX.kt`, `core-render-ios/.../UIView+CSS.m`.

---

## 13. Sticky headers work on a grid, not only on a list

**Files** · `compose/.../foundation/lazy/grid/LazyGridDsl.kt`
**Driven by** · Home PRD H-1.4 (category strip) and the prototype, where the strip is
`position:sticky; top:0` on the feed
**Date** · 2026-09-02

### What upstream offers

`LazyListScope.stickyHeader(key, contentType, content)` — the item's content is wrapped in
a `HoverView`, which is the platform's own hover view: the native scroller repositions it
on every scroll, so the pinning costs no recomposition. `LazyListMeasure` then keeps the
header composed after it scrolls past, through `StickyItemsPlacement.applyStickyItems`.

`LazyGridScope` has neither. Upstream says so in `stickyHeaderWithMarginTop`'s own KDoc:
"More investigations needed to make sure sticky headers API is suitable for various more
generic usecases, e.g. in grids."

### Why that is not enough

Ronaq's home feed is a `LazyVerticalGrid` — H-1.5 is a two-column waterfall and H-7.3 post
cards span both columns, so the list cannot be swapped in (the same reason recorded in §10).
H-1.4's category strip has to pin to the top of that feed. With no grid entry point the
client had built the strip as a floating sibling of the grid, positioned from the reported
offset of a same-height spacer item inside it. That is a hand-rolled offset that reads a
layout pass behind the scroll it follows, it pins to a computed number rather than to the
top of anything, and it costs a second node and a `derivedStateOf` on `layoutInfo` per frame.

### What this fork changes

One public extension, no change to the sealed `LazyGridScope` and no change to the measure:

```kotlin
fun LazyGridScope.stickyHeader(
    key: Any? = null,
    contentType: Any? = null,
    modifier: Modifier = Modifier,
    content: @Composable LazyGridItemScope.() -> Unit
)
```

It emits an ordinary `item` with `span = { GridItemSpan(maxLineSpan) }` — a header occupying
one column of a two-column grid is not a header, and a hover view can only pin a whole line —
and it does the two things a sticky header is:

1. wraps the content in `StickHeader`, the same `HoverView` the list's `stickyHeader` uses;
2. pins the item through `LocalPinnableContainer`, so it stays composed once it scrolls out
   of the window. Without this the hover view would be disposed with its item and the header
   would simply vanish mid-scroll — the grid's own `LazyGridMeasure` already carries the
   other half of this (`calculateExtraItems`, whose comment reads "只处理固定项目
   (pinnedItems) — 这些通常是 fullSpan 的 stickyHeader"), so this only supplies the pin the
   comment was already expecting;
3. lifts the header to `zIndex(1000f)`, which is what `stickyHeaderWithMarginTop` already
   does with its own. A pinned header is by definition over content that is still moving,
   and a renderer that paints by sibling order paints the later items on top of it. Android
   never showed this — `KRHoverView.adjustHoverViewLayerIfNeed` re-fronts hover views on
   every scroll — but the web renderer paints by `z-index`, and without this the room cards
   drew straight through the pinned strip (measured; the first web run of
   `retest-sticky-strip-web.mjs` caught it as a frame where the card's avatar row covered
   two chips). The caller's own `modifier` is applied after, so it can still override.

The `modifier` parameter is applied to the pinning node itself rather than to the content
inside it, so layout stated there survives the pin. That is what lets a header reach back
past the grid's own horizontal `contentPadding` and sit flush with the screen edge, which
H-1.4's full-bleed strip needs and which nothing inside the hover view can do.

Nothing else moves. `LazyListScope.stickyHeader` is untouched, the grid measure is untouched,
and a grid that never calls this is byte-for-byte the grid it was.

### Verified

On hardware and in a browser, not by compiling — `scripts/retest-sticky-strip-android.py`
and `scripts/retest-sticky-strip-web.mjs` in the client repository.

Android, Pixel 2 (HT7BP1A01905, Android 8.1, 1080x1920 @ 420dpi), read from
`dumpsys activity top -a` because `uiautomator dump` cannot read a Kuikly window (the
Choreographer callback means it never reports idle, and a failed dump then serves the
previous screen from the dump file):

```
KRRecyclerView{0,0-1080,1544}                  the feed's scroller
  KRRecyclerContentView{0,0-1080,1619}
    KRView{42,69-1038,179}                     top bar — inset by the feed's 16dp padding
    KRHoverView{0,734-1080,878}                the strip — ONE of them, full width
      KRRecyclerView{0,5-1080,139}             the chip row: 2dp in, 51dp tall
```

The strip is a hover view, it is a child of the feed's own content view rather than a
sibling of the feed, there is exactly one of it in the window, its box is the design's
(54.9dp against 55dp; band 1.9dp in, 51.0dp tall), and it is 1080px wide where its sibling
items are 996px — the full-bleed reach-back, measured.

**The pin itself could not be exercised on that phone**, and this is recorded rather than
waved through: the deployment serves one room, so the feed's content is 1619px against a
1544px viewport — 75px of travel, while the strip sits 734px into the content. It can never
reach the top there. The strip did travel exactly 75px for 75px of scroll, and the check
reports the pin as SKIPPED with those numbers.

The pin was measured on the web build instead, where the viewport is something a check may
size (420x340). The composition that has to survive being scrolled past is `commonMain` —
this same item, the same pinned-item bookkeeping in `LazyGridMeasure` — so the half the
phone cannot reach is exercised there:

| scrolled | strip top | top bar top | card top |
| --- | --- | --- | --- |
| 0 | 288 | 26 | 346 |
| 40 | **9** | -14 | 306 |
| 480 | **9** | -454 | -134 |
| 960 | **9** | -934 | -614 |

The strip rides up with the content, stops at the feed's top edge and stays there to the
pixel across 920px of further scrolling, with one copy of it at every offset, while the top
bar and the room card keep travelling underneath.

### Upstreaming

Worth offering as-is, and it is the smaller half of the question upstream left open in
`stickyHeaderWithMarginTop`'s KDoc. It adds an entry point over machinery upstream already
has on both sides — the hover view for the pinning, `LazyLayoutPinnableItem` and the grid
measure's `pinnedItems` path for the composition — and changes no existing behaviour.

---

## 14. The web hover view pins where the header actually sits, and stops fighting the renderer

**Files** · `core-render-web/.../expand/components/KRHoverView.kt`
**Driven by** · Home PRD H-1.4 (the category strip is `position:sticky; top:0`), reached
through §13
**Date** · 2026-09-02

### What it did

`KRHoverView` caches the view's resting offset once, in `onAddToParent`:

```kotlin
val totalTop = getTotalTop(grandParent)
top = ele.style.top.pxToFloat()
grandParent?.addEventListener("scroll", {
    if (grandParent.scrollTop > top - hoverViewMarginTop) { /* fixed */ }
    else { ele.style.position = "absolute"; ele.style.top = top.toPxF() }
})
```

Two things are wrong with that, and §13's sticky grid header met both.

**A node has no frame when it is added to its parent.** `ele.style.top` is empty at that
moment, so `top` is `0` and `totalTop` is `0`. `scrollTop > 0` is true at the FIRST scrolled
pixel, so the header pinned immediately rather than when the scroll reached it. Measured on
the web build: the strip's own offset was 279px into the feed, and it jumped to the top
after 40px of scrolling — 185 → 9 in a single wheel notch, while the room card beside it
moved the 40px it should have.

**The resting branch writes `style.top` on every scroll event.** That races the renderer,
which caches the frame it last applied and skips an update it believes is already there.
With the banner carousel above it, the strip ended up parked one banner's height above its
place — visibly overlapping the check-in card — at rest, with no scrolling involved and
nothing to correct it.

### The change

Read the offset only once a real frame exists and only ever WRITE on a state change:

- `top` is refreshed from the renderer's FRAME prop, so it never reads the pinned
  `style.top` back as the content position.
- `totalTop` is taken whenever the view transitions into the pinned state rather than at
  insertion, by which time layout has happened; re-reading it also follows a scroller moved
  by a viewport or ancestor relayout between pins.
- `position`/`top` are written only when crossing into or out of the pinned state. While
  resting, the renderer keeps ownership of the frame.
- the stored scroll callback is detached on removal/destruction, so a discarded header is
  not retained by its former scroller and re-adding a view cannot stack listeners. A
  reattachment also marks the pin state unknown, forcing the element to synchronize with
  the new scroller even when both old and new containers happen to compute the same state.

### Verified

`scripts/retest-sticky-strip-web.mjs` in the client repository, 420x300 viewport, reading
element boxes rather than a screenshot:

| scrolled | strip top | room card top |
| --- | --- | --- |
| 0 | 185 | 243 |
| 40 | 145 | 203 |
| 80 | 105 | 163 |
| … | 65, 25 | 123, 83 |
| 200 | **9** | 43 |
| 288 | **9** | -45 |

The strip now travels one pixel per scrolled pixel until it reaches the feed's top edge,
then holds there to the pixel while the cards keep going under it. Before the change the
same run pinned after the first notch and reported the strip at 9px for every offset.

Neither of these two RENDERER defects exists on Android: `KRHoverView` there re-reads its
`cssFrame` from the FRAME prop and re-fronts hover views on every scroll, so it has no stale
offset and no write race.

**That is not the same as "Android was never affected", which is what this section said until
2026-09-02 and which is wrong.** The sentence covered the two defects in this file and was
read as covering the sticky header. A third defect, in `compose`'s own `KNode`, froze the
header's position on every platform — §15 — and this claim of immunity is most of the reason
it went a day without being looked for on a phone. Android's renderer is fine; the header
above it was not.

### Upstreaming

Worth offering as-is. It is a defect fix in upstream's own component with no Ronaq concept
in it, and it makes the component do what its own comments already say it intends.

---

## 15. A sticky header's position stops being frozen at the first layout

**Files** · `compose/.../ui/node/StickyHeaderCacheManager.kt`,
`compose/.../ui/node/KNode.kt`, `core-render-web/.../expand/components/KRHoverView.kt`
**Driven by** · Home PRD H-1.4 (the category strip pins to the top of the feed) and H-1.2
(the operational banner, which is the item that lands above it), reached through §13
**Date** · 2026-09-02

### What it did

`KNode.updateKuiklyViewFrame` routes every hover view's frame through
`StickyHeaderCacheManager`:

```kotlin
fun getCachedStickyPosition(itemKey: Any, currentPos: Offset): Offset {
    val cachedData = stickyHeaderCacheMap[itemKey]
    return if (cachedData == null) {
        stickyHeaderCacheMap[itemKey] = StickyHeaderCache(currentPos)   // first layout
        currentPos
    } else {
        cachedData.position                                             // every layout after
    }
}
```

The position a sticky header is measured at **the first time it is laid out** is the position
the renderer is given **for the life of the list**. Nothing invalidates it.

The cache is there for a real reason. A sticky header stays composed after the scroll passes
it, and `LazyGridMeasure` / `LazyListMeasure` then place it immediately above the first
visible line rather than where the item belongs — an offset that moves with every scrolled
pixel. The hover view decides when to pin by comparing the scroll offset against this frame,
so it needs the header's own place, not that moving one. Holding it still is right. Holding
it still forever is not.

Ronaq's home feed inserts an item ABOVE the strip after the first paint: H-1.2's banner comes
from `banner/list`, on a slower wire than the feed, and `HomeScreen` emits the banner area
only once a banner is delivered. When it lands, the check-in card and the strip both move down
— and the strip does not. Measured on the web build, 420x340, with the framework's own numbers
printed from `updateKuiklyViewFrame`:

```
KUIKLY-PROBE hover pos=Offset(0, 176) cached=Offset(0, 176)     before the banner
KUIKLY-PROBE hover pos=Offset(0, 301) cached=Offset(0, 176)     after it
```

| | banner | check-in card | strip | |
| --- | --- | --- | --- | --- |
| before | — | 82..164 | 176..231 | correct: one 12dp gap under the card |
| after | 80..193 | **207..289** | **176..231** | the strip is ON the card, at rest |

Two things follow from one cause, and both are what the owner reported:

- the strip **draws over the check-in card** with no scrolling involved;
- it **pins a banner's height too early** — the hover view compares the scroll against 176,
  so at 200px of scroll it is already fixed to the top of the feed while the check-in card is
  still on screen at 7..89, under it.

This is `commonMain`. **Android and iOS run it.** §14's Verified section said "Android was
never affected", meaning the two web renderer defects recorded there; that sentence has been
corrected, because as written it claimed an immunity this defect does not grant.

### The change

**`StickyHeaderCacheManager` records, rather than freezes.** `getCachedStickyPosition` takes
`positionIsItsOwn` and replaces the recorded position whenever the measure is authoritative:

```kotlin
return if (cachedData == null || positionIsItsOwn) {
    stickyHeaderCacheMap[itemKey] = StickyHeaderCache(currentPos)
    currentPos
} else {
    cachedData.position
}
```

**`KNode` decides which it is, from the position it already has.** The header's offset is
measured relative to the scroller's visible box before the scroll offset is folded into it, so
a non-negative main axis means the header has not reached the top edge — it is still an
ordinary item, and the measure is reporting where it sits. Above that edge the measure may be
reporting the synthetic offset, so the recorded position stands. The rule needs no new state
and no knowledge of the measure's internals.

**The web hover view survives a frame arriving while it is pinned**, which it did not have to
before, because the frame never changed. `Element.setFrame` writes `position:absolute` and the
resting `top` unconditionally, so a relayout under a pinned header dropped it back into the
content mid-scroll. `KRHoverView` now takes its resting offset from the FRAME prop itself —
the renderer's own value, and available exactly when a frame exists, unlike `onAddToParent` —
tracks the pinned state in a field rather than reading it back off the element, and re-decides
after every frame. It still writes only on a state change, for the reason §14 records.

`totalTop` — where the scroller itself sits on the page, which is where a pinned view has to
be placed — is taken at every transition into PIN. §14 moved it off `onAddToParent`, because
nothing in the ancestor chain has a frame at insertion; reading it from the FRAME prop instead
would walk back into the same hole, since a node's own frame says nothing about whether its
scroller has one yet. A pin is the first moment the answer is certainly available, and
re-reading on later pins follows any viewport or ancestor relayout in between.

Android and iOS need no renderer change: both re-run `updateFrameToHoverIfNeed` after applying
a frame and after every scroll, which already re-asserts the pin.

### Verified

`scripts/retest-sticky-strip-web.mjs` in the client repository, rewritten for this. It now
judges the strip against the box of the item in FRONT of it rather than only against the top
of the feed, and runs a second leg in which the banner is delivered late — at the transport,
in the server's own shape, on a page that has already drawn.

Against the same bundle with the cache reverted to upstream and everything else in place:

```
CHECK FAIL late banner: the strip sits where its item sits until the feed scrolls past it
                        — off by 176 vs 301 at 0px; 136 vs 261 at 40px; 96 vs 221 at 80px
CHECK FAIL late banner: it never draws over the check-in card above it
                        — strip 176..231 over check-in 207..289 at 0px
```

and with the change:

```
CHECK ok   late banner: the strip sits where its item sits until the feed scrolls past it
                        — 25 offsets, 8 in the flow and 17 pinned
CHECK ok   late banner: it never draws over the check-in card above it
CHECK ok   late banner: it travels one pixel per scrolled pixel before it pins — worst drift 0px
CHECK ok   late banner: it pins at the top of the feed — pinned at 0px from the feed's top edge
CHECK ok   late banner: and stays there, to the pixel — 17 offsets across 640px of further scroll
RESULT: PASS
```

The strip now reads 301..356 under a check-in card at 207..289, travels one pixel per scrolled
pixel to the top, and pins there. The leg without the banner is unchanged, across 4000px of
scrolling down and back up, including the list's own offset re-anchor.

**Android and iOS are NOT verified on hardware.** The reasoning above says they take the fix
from `commonMain` and need no renderer change, and `:shared:compileDebugKotlinAndroid` passes,
but neither phone was free during this work and §14's own history is the argument against
accepting a renderer read as a measurement. `scripts/retest-sticky-strip-android.py` carries
the same two assertions and is ready to run; it also no longer has to skip the pin, because
`scripts/seed-cloudcone-rooms.py` gives the deployment a feed deep enough to reach it — the
absence of which is why §13 could not exercise the pin on the phone.

### Upstreaming

Worth offering as-is, together with §13. It is a defect in upstream's own cache with no Ronaq
concept in it: the cache's purpose is to survive the measure's synthetic offset for a pinned
header, and this makes it stop applying to layouts that are not that.

---

## 16. A flat background replaces a gradient instead of hiding behind it

**Files** · `compose/.../ui/graphics/Brush.kt`, `compose/.../foundation/Background.kt`
**Driven by** · the task centre's claim pill; a control that cannot act must not wear an
accent fill (the honest-failure rule in the client's `CLAUDE.md`)
**Date** · 2026-09-04

### What upstream does

A background reaches this renderer as one of two DIFFERENT view properties:

```kotlin
// SolidColor.applyTo(view, alpha)
view.getViewAttr().backgroundColor(value.modulate(alpha).toKuiklyColor())   // -> backgroundColor

// LinearGradient.applyTo(view, alpha)
view.getViewAttr().backgroundLinearGradient(direction, *stops)              // -> backgroundImage
```

`BackgroundNode.draw` calls whichever the current brush is, on the view the node is
attached to.

### What goes wrong

Neither call clears the other's property, and a view is REUSED — across items of a lazy
list, and whenever a node is recycled. A node that drew a gradient and then draws a flat
colour sets `backgroundColor` and leaves `backgroundImage` in place, so the gradient is
still painted over the new flat fill. The flat colour is applied and invisible.

Measured on the Pixel (HT7BP1A01905) 2026-09-03, task centre, seventeen rows: every
pill's ink was correct — the accent-ink pills where a tap acts, grey `--sub` ink where it
cannot — while the last two rows in the list, whose views were recycled from accent-pill
rows, kept the accent GRADIENT under their grey ink. Two dead controls wearing a live
control's fill, stable across repeated scrolling in both directions.

It is not a task-centre problem. Any two-state surface in a scrolling list where one state
is a gradient and the other is flat has it, on all three platforms, because both `applyTo`
implementations are in `commonMain`.

### The change

`SolidColor.applyTo(view, alpha)` and `BackgroundNode.draw`'s brush-less branch clear
`Attr.StyleConst.BACKGROUND_IMAGE` before setting the colour — and only where the view
actually carries one:

```kotlin
val attr = view.getViewAttr()
if (attr.getProp(Attr.StyleConst.BACKGROUND_IMAGE) != null) {
    attr.setProp(Attr.StyleConst.BACKGROUND_IMAGE, "")
}
attr.backgroundColor(value.modulate(alpha).toKuiklyColor())
```

The renderers already understand the empty value as "no gradient" —
`KRCSSBackgroundDrawable.updateBackgroundImage` resets the gradient type and stops for it,
which is where §12's own reuse fix lives — so no renderer change is needed and the fix is
one written once for all three.

**Conditional on purpose.** Writing the empty value unconditionally would put
`backgroundImage` into the prop map of every flat surface in the app, and
`Props.setPropsToRenderView` reads that key's PRESENCE — not its value — to decide whether
iOS needs a `WRAPPER_BOX_SHADOW_VIEW`. Clearing only where a gradient was keeps the key out
of maps that never had it, so no view gains a wrapper it did not have before.

### Verification

`scripts/cloudcone-tasks-android.mjs` on the Pixel, and the screenshot beside it: all
seventeen pills flat-grey where they cannot act, accent where they can, unchanged after
scrolling the list end to end twice. The shared suite passes on all three targets.

**iOS and Web are NOT verified on hardware.** Both take the fix from `commonMain` with no
renderer change, and `:shared:iosSimulatorArm64Test` and `:shared:jsTest` pass, but neither
host was driven through a two-state list during this work.

### Upstreaming

Worth offering as-is. It is a defect in upstream's own view-property handling with no Ronaq
concept in it: two brush kinds write two properties and neither retracts the other.

## 17. The web input takes a programmatic value, and reports its editing state back

**Files** · `core-render-web/base/.../expand/components/KRTextFieldView.kt`,
`core-render-web/base/.../expand/components/KRTextAreaView.kt`
**Driven by** · O-2 (Edit Profile's seeded drafts must be visible where they are edited);
the client's testability rule — a field automation cannot read is a field automation
cannot verify
**Date** · 2026-09-03

### What goes wrong here

A `BasicTextField`'s value reached the web DOM only when a person typed it. Every
programmatic value — the seeded Edit Profile name, a search query written by a tag tap, a
composer cleared after Send — left the DOM input untouched, and the client grew a family
of workarounds: a ghost `Text` drawn OVER the input until the first keystroke (which then
DOUBLED the text on Android, where the value does arrive — the OPPO screenshot that opened
this work), and rebuild-the-node `key(...)` wrappers timed to each programmatic change.

The chain has one missing link, and it is not where the first report guessed. The compose
side DOES push every programmatic change: `CoreTextField.set(value)` primes the `"text"`
prop cache and calls `setTextInputState` — a *method* — on the render view. Android
(`KRTextFieldView.setTextInputState`, line 673) and iOS (`css_setTextInputState`)
implement that method. The web views' `call()` knew `setText`, `focus`, `blur` and the
two cursor methods, and dropped everything else into `super.call`. The primed prop cache
then also swallowed any business-side `setProp("text", …)` written to repair it, which is
why no app-layer fix was possible (recorded in the client's `SearchScreen.kt`, now
updated).

### The change

Both web views implement the same three pieces, mirroring the Android renderer:

- **`setTextInputState` (method)** — parse the `TextInputState` payload, truncate to the
  element's `maxlength` the way typed input would have been (programmatic assignment
  bypasses the DOM's own enforcement; Android truncates through its filters), apply the
  text, clamp and apply the selection (`try/catch`: number/email inputs refuse
  `setSelectionRange`), and — never focus. Then report the resulting state through the
  `textInputStateChange` callback, exactly as Android does after a programmatic set (its
  TextWatcher is suppressed during the set, so `textDidChange` does not fire there
  either).
- **`getTextInputState` (method)** — answer with the payload shape of Android's
  `createTextInputStateParamMap`: text, clamped selection, composition `-1`/`-1` (the DOM
  does not expose a composing range here), no `length` (nullable upstream; Android also
  omits it unless a limit type is set).
- **`textInputStateChange` (event)** — on every DOM `input` event, report text AND real
  selection. This is not optional polish; without it the method alone REVERSES typed
  text: `CoreTextField`'s only web-fired event was `textDidChange`, which carries no
  selection, so its handler reports `TextRange.Zero` upward, the next `set(value)` sees
  an editing state that differs from what it last synced, resyncs — and the caret lands
  at 0 before the next keystroke. Measured on the sign-in screen: `2813073485` typed at
  40 ms/char arrived as `5847303182`. With the event in place the Kotlin side hears the
  same editing state the DOM holds, `hasSameEditingState` suppresses the echo, and the
  same drive types cleanly at 0 ms/char.
- The DOM listener is installed once and later prop applications replace only its
  callback. Kuikly may re-apply an event prop after recomposition; adding a listener on
  every application would deliver each later keystroke more than once.

### Verification (§17)

Web bundle against the live cloudcone-1 deployment (`web-live.sh --upstream
https://testapi.nicepm.top`), Chrome via CDP, account 2813073485:

- **Edit Profile** — the seeded name `1101A` renders INSIDE the DOM input
  (`edit.nameField` input.value == "1101A"), zero duplicate text nodes in the edit
  screen; before this change that input rendered blank and the client drew the ghost
  overlay instead. Screenshot in the session's scratchpad
  (`web-edit-profile-after-fix.png`).
- **Search** — tapping trending chip «PK Arena» fills `search.field`'s input with
  `PK Arena`; this is the exact repro the client's DEFECT comment recorded as impossible.
- **DM composer** — with the client's rebuild-per-send `key(...)` removed, Send empties
  the field programmatically (three consecutive runs, message delivered each time), and
  17 characters typed at 20 ms/char into a freshly opened thread arrive in order with the
  renderer logging ZERO programmatic writes during typing (prototype-patched
  `value`/`setSelectionRange`/`focus`).
- **Typing regression** — the password field takes `12345678a` at 0 ms/char intact
  (instrumented: no `SETVALUE`/`SETSEL` entries during typing).

### Known limitation

`CoreTextField.set(value)` composes its pushed state from the app's `value`, which on JS
can lag one scheduler hop behind the native events already reported (a `StateFlow` echo
is a queued task; recomposition is a frame callback). In that window a push can carry a
stale text with a newer selection, and the renderer cannot tell it from a legitimate
mid-echo transform — Android has the identical logic and the identical theoretical
window. It was observed ONCE, on the first-ever keystroke after a thread's first open on
a congested main queue (first char rotated to the end), and did not reproduce across
three instrumented re-runs of the same flow plus the stress typing above. Recorded
rather than papered over: a renderer-side heuristic that drops "suspicious" pushes would
also drop legitimate programmatic clears, which are the point of this change.

**Superseded 2026-09-03: the rotation reproduced, was traced, and is closed — see the
addendum below.** It was not (only) the scheduler hop; two renderer-side defects in this
same file made the window reachable on every cold mount.

`selectionChange` (Android's caret-move event) is still not raised on web; the compose
side only uses it to keep its selection mirror fresh, and every case this change was
driven by works without it. Composition (IME) ranges are reported as "none", matching
what Android's param map reports.

### Addendum (2026-09-03) — the cold field's first keystroke, reproduced and closed

The render sweep reproduced the rotation on a FRESHLY MOUNTED sign-in field, 2 of 3
cold runs: `0123456789` typed at 40 ms/char arrived as `1234567890` — the first
character displaced to the end. Warm fields typed 3/3 clean. This burned a real sign-in
attempt (the password went up scrambled), which is what promoted it from "recorded
limitation" to defect.

Instrumenting every programmatic write to the DOM input (value setter,
`setSelectionRange`, with stacks) caught the mechanism in the act on the cold run:

```
[2795ms] input event      value="0" sel=1,1     ← keystroke 1, DOM correct
[2813ms] setTextInputState value="0" sel=0,0    ← programmatic push, caret pinned to 0
[2838ms] input event      value="10" sel=1,1    ← keystroke 2 inserts at the start
```

One push, text right, selection zero, one frame after the first keystroke; every later
keystroke then inserts before the displaced character. The zero selection is the
compose fallback's fabrication (`textDidChange` carries no selection, so its handler
reports `TextRange.Zero` for text its sync mirror has not seen), echoed back through
`set(value)` before the full-state event settles the mirror — the §17 coupling, biting
through a gap this file left open. Two renderer defects made that gap reachable:

- **`textDidChange` gained one DOM listener per prop application.** Kuikly re-applies
  an event prop whenever its handler lambda recomposes, and only the
  `textInputStateChange` listener had an install-once guard. Measured live: by the 8th
  keystroke the field had 1 state-change listener and 8 did-change listeners, so each
  keystroke reached the Kotlin side once with its selection and N times without it.
  CoreTextField suppresses exactly ONE `textDidChange` per `textInputStateChange`
  (`pendingTextInputStateText` is one-shot); every duplicate walked the
  selection-fabricating fallback.
- **Nothing ordered the two events.** Android's single TextWatcher invokes
  `textInputStateChange` first, then `textDidChange`, from one installation point. Here
  they were independent DOM listeners whose order was whatever prop application
  happened to produce, and each delivery is a separate queued task
  (`KuiklyRenderCoreContextScheduler` is `setTimeout`), so on a cold, congested first
  frame the text-only report could act on the compose side before the full-state one.

The fix is in two parts, `KRTextFieldView` and `KRTextAreaView` both:

- **One watcher, Android's order.** ONE `input` listener per view, installed once,
  invoking `textInputStateChange` then `textDidChange`; and every other
  listener-adding event prop (`inputFocus`, `inputBlur`, `inputReturn`,
  `keyboardHeightChange`, `textLengthBeyondLimit`) got the same install-once guard,
  replacing only its callback on re-application — an accumulated `inputReturn`
  listener means one Enter submits N times.
- **An edit-generation handshake**, so a push that predates edits can be recognized
  instead of guessed at. The renderer counts user edits (+1 per DOM `input` event,
  never for programmatic writes) and stamps every reported state with the count;
  `CoreTextField` echoes the last generation it saw on every push
  (`TextInputState.generation`, optional and never encoded when null — the payload is
  byte-identical for Android/iOS, which neither stamp nor read it). A push whose
  echoed generation is older than the renderer's current one was built without
  knowledge of the newest keystrokes; the renderer refuses it and answers with the
  CURRENT state so the Kotlin mirror converges — a deliberate programmatic write that
  lost such a race is re-pushed by the next sync with a fresh generation. This closes
  the remaining cold window the listener fix alone leaves open: the initial mount
  push is delivered through a queued task, and under cold-start congestion it can
  execute after a fast first keystroke, which would wipe it.

Verified on the live web build: 5/5 cold-mount runs (fresh Chrome profile and page
load per run) on `password.accountField` type `0123456789` in order, with zero
programmatic writes observed during typing; a warm field types in order throughout.

**What this does NOT close** — the Known limitation above survives, narrowed. A
`set(value)` whose TEXT comes from an app `value` that lags behind events compose has
ALREADY consumed carries the CURRENT generation, so the handshake cannot fault it.
Concretely, on the client's Edit Profile screen (select-all → delete → immediate
retype against a ViewModel-seeded value), roughly one warm run in three still catches
the app's lagging value being pushed back over the first retyped character — the
sweep's own pre-fix evidence shows the byte-identical final string, so this window is
older than these fixes and is not widened by them. It is upstream's controlled-input
semantics meeting an async value round-trip; a fix belongs in how `BasicTextField`'s
String overload composes stale text with newer selection, and is recorded rather than
heuristically patched, for §17's original reason: any renderer-side guess that drops
"suspicious" same-generation pushes also drops legitimate programmatic clears.

### Upstreaming

Worth offering as-is. It is renderer parity, not a Ronaq concept: the Kotlin core's
`AutoHeightTextAreaView` / `InputView` / `TextAreaView` all expose
`setTextInputState` / `getTextInputState` / `textInputStateChange`, two of the three
shipped renderers implement them, and the web renderer silently implements none — every
Kuikly Compose app with a prefilled or programmatically cleared text field is blank or
stale on web today. The reversed-typing coupling between the method and the event is the
finding a maintainer will want: implementing the method without the event makes web
WORSE, which may be why neither was attempted.

---

## 18. A pinned grid item stops being placed twice, which was killing the grid's scroll

**Files** · `compose/.../foundation/lazy/grid/LazyGridMeasure.kt`;
repro page `demo/.../compose/LazyGridPullToRefreshDemo.kt`
**Driven by** · Home PRD H-1.5 (pull-to-refresh, infinite feed) and H-1.4 (the sticky
strip), reached through §10 and §13 — the owner's report: the home feed scrolls past its
last card into endless blank, and after that a pull at the top scrolls instead of
refreshing
**Date** · 2026-09-03

### What upstream does

`measureLazyGrid` composes three groups of off-viewport items:

- `extraLinesBefore` / `extraLinesAfter` — whole lines within `beyondBoundsLineCount` of
  the visible range (`LazyVerticalGrid` defaults this to 3);
- `extraItemsBefore` / `extraItemsAfter` — pinned items outside the VISIBLE range:
  `calculateExtraItems(filter = { it in 0 until firstItemIndex })`, where
  `firstItemIndex` is the first visible item.

Both bounds are real, and they overlap: a pinned item whose line sits inside the
beyond-bounds window — behind the viewport, within 3 lines of it — passes both filters
and is measured twice, as its line and as a pinned extra. Both wrappers are positioned,
`placeChildren` places the same `LayoutNode` twice, and the layout pass aborts:

```
java.lang.IllegalStateException: Place was called on a node which was placed already
    at LazyGridMeasuredItem.place(LazyGridMeasuredItem.kt:213)
    at LazyGridMeasureKt.measureLazyGrid_B7IOLXc$lambda$8(LazyGridMeasure.kt:383)
```

A full-span sticky header pinned through `LocalPinnableContainer` (§13) walks into this
window the moment it pins and one more line scrolls by — but any pinned item does, §13 or
not; focus pinning reaches the same code.

### What that did to the feed

The render host catches the exception (one line in the log, no dialog), and the grid is
poisoned: from that pass on it consumes NOTHING — measured on the Pixel (HT7BP1A01905),
framework probe in the scroll sync, on Ronaq's Home:

```
KUIKLY-GRIDMEASURE first=4 last=11 ... extraBefore=[3] positioned=[3,2,1,3,4,...] DUP=[3]
KUIKLY-SCROLL off=1499 d=2 consumed=0 real=null content=9000
...
KUIKLY-SCROLL off=17766 d=1 consumed=0 real=null content=24748
```

Both of the owner's symptoms fall out of `consumed=0`:

- **the endless blank**: the exact content size is only ever computed when the LAST item
  is reported visible; a grid that no longer scrolls never reports it, so the native
  scroller keeps its 3000dp estimate and keeps EXPANDING it as the offset approaches the
  edge. Measured: offset 17766px into a 24748px content view whose real content is
  ~2800px — the strip pinned at the top of five screens of nothing;
- **the dead pull-to-refresh**: the pull header arms on `isAtTop()`, which reads the
  COMPOSE side's first visible item — frozen mid-list. At the visual top the native
  offset reads 0 and the compose side still says "item 4", so the gesture is taken as a
  plain scroll. On the way back up from the blank the app also died outright once
  (process restart to the login gate), which is consistent with a poisoned layout being
  re-entered under fling pressure.

### The change

The pinned-item pass starts where the composed window ends, not where the visible range
ends — the bound the LIST measure has always used (`createItemsBeforeList`:
`if (index < start)`, `start` behind the beyond-bounds window):

```kotlin
val firstComposedItemIndex =
    extraLinesBefore.firstOrNull()?.items?.firstOrNull()?.index ?: firstItemIndex
... filter = { it in 0 until firstComposedItemIndex }
val lastComposedItemIndex =
    extraLinesAfter.lastOrNull()?.items?.lastOrNull()?.index ?: lastItemIndex
... filter = { it in (lastComposedItemIndex + 1) until itemsCount }
```

While the pinned item is inside the window, its beyond-bounds line keeps it composed and
placed at its natural offset; once it leaves the window, the pinned pass takes over
exactly as before. Nothing else moves, and a grid with no pinned items measures
byte-for-byte what it did.

### Verified

`demo/.../LazyGridPullToRefreshDemo.kt` — a `LazyVerticalGrid` in the home feed's exact
shape (PTR item, full-span rows, a LATE-arriving full-span row, grid `stickyHeader`,
28 finite cards) — on the Pixel (HT7BP1A01905, Android 8.1, 1080x1920 @ 420dpi):

- before: first fling past the strip throws the double-place, then `consumed=0` on every
  event, content grew 9000 → 12937px and kept the scroll alive over blank;
- after: zero exceptions across 8 hard flings; every scrolled pixel consumed
  (`d=28 consumed=28 toBtm=28` at the end); the exact size is computed the moment the
  last card shows (`real=8450 content=8450`) and the native scroll STOPS at
  `8450 - 1920 = 6530px`; the strip still pins (hover frame at the offset, to the px)
  including far beyond the prefetch window; pull-to-refresh arms at the top after the
  full traversal (IDLE → PULLING → REFRESHING), and §15's late-banner reposition is
  unchanged (strip resting frame moves down by the banner's height when it lands).

On Ronaq's Home (the fixed build, no probes): the feed stops at its last seeded card,
the pull at the top draws the header and refetches (`getHotRoomList` count rises), and
the §13/§15 sticky checks still hold. The client repository's
`retest-pull-refresh-android.mjs` carries the traversal leg as a permanent check.

### Upstreaming

Worth offering as-is, ideally with §13. The overlap is upstream's own: their grid gained
beyond-bounds lines AND kept androidx's pinned-item pass, without the boundary androidx's
list keeps between the two. Their own `calculateExtraItems` comment says the pinned items
are "usually fullSpan stickyHeaders", so the collision is on their roadmap's happy path.

## 19. The web list hears touch on every device, so pull-to-refresh works where touch arrives

**Files** · `core-render-web/h5/.../components/list/H5ListView.kt`
**Driven by** · Home PRD H-1.5 (pull-to-refresh on the home feed), the browser leg of
§10, and the client's testability rule — a gesture automation cannot deliver is a
gesture automation cannot verify
**Date** · 2026-09-03

### What it did

`setScrollEvent` bound its touch listeners only when `matchMedia("(pointer: coarse)")`
matched — that is, only when the device's PRIMARY pointer is imprecise. On a
coarse-pointer phone browser everything worked. Everywhere else that touch events can
still occur — a touch-screen laptop whose primary pointer is a fine mouse, a desktop
Chrome driven by synthesized touch (CDP `Input.dispatchTouchEvent`, which is how every
committed web gesture check drives the page) — the browser scrolled the list natively
and this element heard nothing.

For plain scrolling that is invisible: the native pan moves the scroller, `scroll`
events still fire, offsets still report. Pull-to-refresh is the one gesture that CANNOT
ride the native path: at `scrollTop = 0` there is nothing to scroll, the pull exists
only as this element's own transform on its content (`handleMoveCommon`), and that code
never ran. Measured against the live build in the web-live window (a fine-pointer
desktop Chrome): a 240px touch pull at the top produced ZERO displacement, no caption
change, no refetch — while the identical synthetic-touch pipeline panned the same
scroller 400 → 215px mid-list. The scroller's own state was correct throughout
(`hasPullToRefresh: true`, nested scroll and paging off): §10's grid wiring reaches web
intact, and the gesture died purely at this gate.

### The change

Bind the touch listeners unconditionally. The gate conflated "primary input" with
"possible input": the browser only ever dispatches `TouchEvent`s when a touch actually
happens, so on a device that never produces one the listeners are inert, and on every
device that does — coarse, hybrid, or driven — the pull works. The mouse path keeps its
own `(pointer: fine)` gate; hybrid devices (both queries true) already ran both sets of
listeners before this change, so the coexistence is not new.

### Verified

Client repository `scripts/retest-pull-refresh.mjs` against the live deployment
(`web-live.sh --upstream`), attached to the shared fine-pointer Chrome window: the
touch pull now displaces the feed, the caption speaks, `room/getHotRoomList` is asked
again, the feed returns to rest, and the hang-leg (a refresh whose answer never comes)
still releases. Android is untouched by this file; on the Pixel (HT7BP1A01905), the
freshly built APK's pull at the feed's top re-asks `room/getHotRoomList` (logcat, 200)
and the feed settles back — verified by direct gesture because the committed
`retest-pull-refresh-android.mjs` is currently blocked before its first assertion by
`uiautomator dump: could not get idle state` (the home cards' badge animation never
lets the screen idle; screen-diff bbox 419,473..967,1483), which is unrelated to the
PTR path and predates these changes' build.

### Upstreaming

Worth offering as-is. The H5 renderer is the only renderer with an input-modality gate
in front of its gesture handling, and the gate costs upstream the same three users it
cost here: touch-screen laptops, DevTools device emulation, and any automation that
drives gestures the way a person makes them.

---

## 20. A pinned hover stays inside its own scroller's paint order, instead of over the whole page

**Files** · `core-render-web/.../expand/components/KRHoverView.kt`
**Driven by** · Home PRD H-1.4 (the sticky category strip) and R-3 (the room screen it
must never paint over), reached through §13/§14
**Date** · 2026-09-03

### What it did

The hover element carries a large `z-index` — the compose sticky headers give it 1000,
lifted above the grid's own items (§13) — and, while pinned, `position: fixed`. Ordinary
Kuikly web views never establish stacking contexts, so both properties resolved against
the PAGE's root stacking context: the hover out-stacked not only its list's items but
every sibling screen drawn after its own. With a room screen open over Home, Home's
sticky category strip painted OVER the room and took its taps — `room.seat#2` hit-tested
to `home.categoryChip#dating`, `room.toolsBtn` sat under `home.categoryChip#radio`. On
Android this cannot happen: a child's elevation reorders it within its parent view only.

This is the follow-on hole of §14: that change fixed WHERE the hover pins; this one
fixes WHOM it is allowed to paint over.

### The change

When the hover binds its scroller, the scroller becomes a stacking context:
`isolation: isolate`. `isolation` creates a stacking context and nothing else — unlike
`transform` it does NOT become the containing block for fixed descendants, so the
pinning coordinates and `getTotalTop`'s page-offset arithmetic are untouched. The
hover's 1000 now competes only inside its own scroller: above the content it hovers
over, below everything drawn after that scroller — an overlay bar, a dialog, another
screen. The property stays on the scroller after the hover leaves; a stacking context
on a scroll container is inert on its own, and clearing it per-hover would need
reference counting for a container that can host several hovers.

### Verified

Against the live web build: with a room open over Home, no `home.categoryChip#*` is the
topmost element at any point of the viewport, in LTR and in Arabic RTL; with Home on
top, the strip still travels 1:1 with the scroll, pins at its offset, and paints above
the room cards passing under it (the §13/§14 checks).

### Upstreaming

Worth offering together with §13/§14. It restores the containment every other renderer
already has; any Kuikly web app that layers screens in one page and uses a sticky
header on a lower layer currently ships this bleed-through.

---

## 21. iOS: a gradient background must not push later siblings under earlier ones

**Files** · `core-render-ios/Extension/Category/UIView+CSS.m` (`hrv_insertSubview:atIndex:`)
**Driven by** · the real-iPhone render sweep on Ronaq's room screen (R-3/R-5): with any
bottom sheet open, the chat-filter pills, the collapsed bar's six controls and the gold
gift entry painted OVER the sheet and its scrim, and the gift circle physically
overlapped the PK sheet's Confirm — a tap-interception hazard
**Date** · 2026-09-04

### The defect

On iOS only, every child inserted into the room's root container after first build — the
float column, then each bottom sheet — landed one position lower than addressed, directly
below the container's last standing child. The room's main column (header, seats, feed,
composer bar) therefore ended up natively LAST, above every sheet composed after it, so
the sheet's scrim dimmed the float column and nothing else, and the bar's circles drew
over the sheet card. Android and Web rendered the same composition correctly.

### The measurement

A temporary bridge trace plus a periodic native-tree dump on the device (iPhone 17,
iOS 26.2) pinned each step. The Kotlin side addressed every insert correctly:

```
INSERT p=430 c=618 idx=2 count=2 subs=[motif,column]      ← float column, append
didAddSubview           nowAt=1 of 3 subs=[motif,float,column]
INSERT p=430 c=627 idx=3 count=3 subs=[motif,float,column] ← tools sheet, append
didAddSubview           nowAt=2 of 4 subs=[motif,float,sheet,column]
```

`insertSubview:atIndex:` itself, verified at the UIKit boundary with the argument and the
array on both sides, placed the child one slot early. The isolating probe took Kuikly out
of the picture entirely:

```
UIKITPROBE dirty want=2 got=1 | clean want=2 got=2      (every sample, 13/13 snapshots)
```

`dirty` is a bare `UIView` whose layer carries one stray non-view sublayer at sublayer
index 0 — exactly what this renderer's css `backgroundImage` creates by calling
`[self.layer insertSublayer:gradientLayer atIndex:0]` — and `clean` is the same three
views without it. UIKit resolves the numeric subview index against the layer's sublayer
list, so one leading non-view sublayer shifts every index-addressed insertion down by
one. The room's root Box carries the theme's linear-gradient background, which is why
the room was the screen that showed it; a container with a plain colour is immune, which
is why nothing else did. The gradient layer's own `zPosition = -1` kept the background
itself painting underneath, hiding the corruption until a sheet had to stack.

Ruled out on the way, each with a measurement: compose placement `zIndex` (all children
z=0), `bringToFront` (no core callers), the a11y promotion pass (toggles
`isAccessibilityElement` only), view reuse (pointers stable, no REMOVE lines), and any
reordering API — a swizzle trap on all six subview-mutation entry points caught nothing
but UIKit's own text-field and scroll-indicator hoists.

### The change

`hrv_insertSubview:atIndex:` — the single choke point every Kuikly container insert goes
through — now captures the sibling that should end up immediately above the new view,
issues the indexed insert as before (container subclasses hook
`insertSubview:atIndex:` — mask, scroll content, the root view — and must keep seeing
it), then verifies the landing spot and re-anchors with
`insertSubview:belowSubview:` when it is off. View-relative insertion is resolved
through the sibling's own layer and is immune to stray sublayers. On a container UIKit
places correctly the verification is two array reads and no correction. macOS is
excluded: its compat shim already inserts with `addSubview:positioned:relativeTo:`.

`KRWrapperView.moveToSuperview:` still performs one direct index-addressed insert when a
scroll view is wrapped; a gradient-background parent of a scroller would reproduce the
shift there. Not changed here — no such composition exists in this app — recorded so the
next stacking defect near a scroller checks it first.

### Verified

On the device (00008150-000651A6010A401C), same build, three probes per 2-second
snapshot over a full room session:

```
MARKER raw want=3 got=2 | hrv want=3 got=3     (raw UIKit still shifted; choke point correct)
room.root children: [motif, column, float]                    — composition order
room.root children: [motif, column, float, sheet]             — sheet open, sheet LAST
```

Screenshots: with the tools sheet open the card covers the bar and the gift entry, the
scrim dims the seat grid and header; after dismissal the bar, pills and float column
render exactly as before. The full sweep items 03/05/06/07 (room metrics, PK sheet and
board, rocket panel, mic layout) re-run green — the sheet CTAs take their taps, and the
collapsed bar's first-frame position check still passes.

### Upstreaming

Worth offering as-is. The trap is UIKit-general — any Kuikly iOS app that sets
`backgroundImage` (every gradient) on a container and later inserts a child by index
ships this misordering — and the fix is behavior-preserving where UIKit already places
correctly.

---

## 22. Selection suppression stops silencing select-all inside web inputs

**Files** · `core-render-web/h5/.../components/list/H5ListView.kt`,
`core-render-web/h5/.../processor/EventProcessor.kt`
**Driven by** · the client's testability rule (every committed sign-in driver clears a
field with Ctrl/Cmd+A before retyping), found while verifying §17's addendum
**Date** · 2026-09-04

### What it did

With `KuiklyProcessor.preventDefaultSelect` on (the default), both the list element and
every pan-handling element bound `selectstart` with an unconditional `preventDefault()`.
The suppression exists to stop accidental TEXT selection while a mouse drag pans a
list. But `selectstart` bubbles, so the same listener saw every selection begun in an
`<input>`/`<textarea>` hosted under it and cancelled those too: Cmd+A (and
`document.execCommand("selectAll")`, and mouse text selection) left the caret
collapsed while typing kept working — which reads as a broken keyboard, not as a
scroll optimization. Measured on the live build: Cmd+A in the Edit Profile name field
kept `selectionStart == selectionEnd`, and the committed sign-in helper's
select-all-then-delete clear silently became "type after the old value" — the exact
concatenated-credentials failure `scripts/web-tap.mjs` documents.

### The change

Both `selectstart` listeners keep suppressing, except when the event's target is an
editable control — a text input, a textarea, or a `contenteditable` host
(`isEditableTarget`). A selection that starts inside an editable control is never the
accidental page-text selection the suppression is for.

### Verified

Live web build: Cmd+A in `edit.nameField` selects 0..length (was collapsed);
Ctrl+A on macOS still moves the caret to the line start, which is that key's native
binding, not a defect; the sign-in helper's clear works again. List mouse-drag panning
still selects no page text.

### Upstreaming

Worth offering as-is; any Kuikly web app with a text field inside a scrolling list
ships this defect whenever `preventDefaultSelect` is on, and the guard is one
target check.

## 23. An Android programmatic blur actually lowers the keyboard, whichever way the field goes

**Files** · `core-render-android/.../expand/component/KRTextFieldView.kt`
**Driven by** · the client's app-wide outside-tap dismissal (owner ruling 2026-09-05:
every screen where an input raises the keyboard must lower it on a tap elsewhere)
**Date** · 2026-09-05

### What it did

`setBlur()` (the `blur` view method, the terminus of the compose side's
`stopInput`) called `clearFocus()` and posted `hideSoftInputFromWindow`. Two ways
that failed to blur:

1. **The field stays composed** (a login form, a search pill): `clearFocus()` asks
   the framework to re-assign window focus, and in touch mode the first
   `focusableInTouchMode` view in the tree is this same `EditText` (or a sibling
   field). Focus bounced straight back, the focus listener fired `inputFocus`, the
   compose side re-requested `startInput`, and the keyboard re-opened ~80 ms after
   hiding. Measured on the Pixel (HT7BP1A01905, Android 8.1): STOP_INPUT immediately
   followed by START_INPUT on every programmatic blur of a still-composed field.

2. **The field leaves the tree in the same gesture** (the room composer collapsing):
   the bridge call for `blur` addressed a node that no longer existed and was
   dropped. The keyboard still went down — by accident: nothing focusable was left,
   so the served view's death took the IME with it. Fix 1's focus sink removes that
   accident: focus now parks on the render root, the IMM keeps serving it, and the
   keyboard stood over a collapsed composer (the exact defect the client's
   keyboard-dismiss sweep caught after the sink landed alone).

### The change

- `setBlur()` first parks focus on the nearest `KuiklyRenderView` ancestor
  (`FOCUS_BEFORE_DESCENDANTS` + `focusableInTouchMode`, then `requestFocus()`), so
  the re-assignment lands on a surface that is not an input.
  `FOCUS_BEFORE_DESCENDANTS` only redirects focus *searches*; the direct
  `requestFocus()` in `setFocus` and in a user tap is unaffected.
- The hide no longer relies on the field's own liveness: not `view.post` (a
  detached view's post queues until a re-attach that never comes) and not only the
  field's `windowToken` (null once detached) — the decor window's token on the main
  handler.
- `onDetachedFromWindow` hides the IME when the IMM still names this view as the
  one it serves (`imm.isActive(this)` — not `isFocused`, which `removeView` has
  always cleared before detach is dispatched). A field that a UI collapse removes
  mid-gesture can no longer strand the keyboard.

iOS (`resignFirstResponder`) and web (`ele.blur()`) do not re-assign focus to an
input on blur, so both fixes are Android-only.

### Verified

Pixel HT7BP1A01905, live cloudcone build: `scripts/keyboard-dismiss-android.mjs` —
gate/search/edit/family (persistent fields: outside tap lowers, field/anchor tap
keeps), room composer and seat-emote panel (removed field: stage tap lowers), all
PASS; the room's Send keeps the keyboard up for the next message. Web leg
(`scripts/keyboard-dismiss-web.mjs`) all PASS, unchanged renderer.

### Upstreaming

Worth offering: any Kuikly Android app that calls `blur()` on a still-composed field
gets the bounce, and any that removes a focused field after the focus sink exists
gets the stranded keyboard.

## 24. §16's gradient retraction reaches web, instead of being discarded as invalid CSS

**Files** · `core-render-web/base/.../ktx/KuiklyRenderCSSKTX.kt`,
`core-render-web/base/.../expand/components/KRRichTextView.kt`
**Driven by** · the same rule §16 was: a control that cannot act must not wear an accent
fill (the honest-failure rule in the client's `CLAUDE.md`)
**Date** · 2026-09-07

### What §16 assumed

§16 made `SolidColor.applyTo` and `BackgroundNode.draw` clear `BACKGROUND_IMAGE` before
painting a flat colour, and said "the renderers already understand the empty value as *no
gradient*", citing Android's `KRCSSBackgroundDrawable`. It also recorded, honestly, that
**web was not verified on hardware**.

### What goes wrong on web

Web does not understand it. The empty value reaches `getCSSBackgroundImage("")`, which
parses it as a gradient:

```kotlin
val startIndex = value.indexOf("(")                 // -1 on ""
val spilt = value.substring(startIndex + 1, value.length - 1).split(",")   // [""]
// ...
return "$bgImage)"                                  // "linear-gradient(to top,)"
```

`linear-gradient(to top,)` is invalid CSS. Assigning it to `style.backgroundImage` is a
no-op the browser performs **silently** — no exception, nothing in the console — so the
old gradient stays painted over the new flat fill. Exactly the defect §16 fixed
everywhere else.

Measured 2026-09-07 on the Square room picker's three group chips, in the long-lived
browser window `scripts/web-live.sh` opens:

| | FOLLOWING | JOINED | RECENT |
| --- | --- | --- | --- |
| open on FOLLOWING | `linear-gradient(...)` | `none` | `none` |
| after tapping RECENT | `linear-gradient(...)` | `none` | `linear-gradient(...)` |
| after tapping JOINED | `linear-gradient(...)` | `linear-gradient(...)` | `linear-gradient(...)` |

Every chip that had ever been selected kept the accent gradient, so three chips out of
three read as selected at once. The same reading on the Pixel showed one — Android
honours the empty value, which is why §16 read as complete.

### The change

`getCSSBackgroundImage` returns `""` for an empty value, before any parsing. Guarded in
the PARSER rather than at each call site, so the CSS property table and the rich-text
view are both covered by one line. `KRRichTextView.setBackgroundImage` additionally
returns early on the empty value: its gradient branch clips the background to the text and
paints the glyphs transparent, which is not what "there is no gradient any more" should do.

### Verification

`scripts/room-picker-web.mjs` (16 checks, PASS) plus the computed-style table above,
re-read after the fix: exactly one chip carries a gradient at any time, and it is the
selected one. Android re-run unchanged (`scripts/room-picker-android.mjs`, 17 checks,
PASS) — it never had the defect. iOS is unaffected: this is a web-renderer file.

### Upstreaming

Worth offering with §16, which it completes. Upstream's own parser cannot read the value
upstream's own compose layer sends.

## 25. A web text field stops wearing the browser's furniture, and writes in the app's font

**Files** · `core-render-web/base/.../expand/components/KRTextAreaView.kt`,
`core-render-web/base/.../expand/components/KRTextFieldView.kt`
**Driven by** · Charter C-5 (the product ships one type system across EN / AR / TR); the
presentation-baseline rule in the root `CLAUDE.md` §4
**Date** · 2026-09-07

### What goes wrong

A `<textarea>` and an `<input>` are form controls, and a form control does not inherit the
page. Three browser affordances no other host draws showed through every field the app
styles itself:

- **the font** — a `<textarea>` defaults to `monospace`, so multi-line fields wrote in a
  typewriter face while their own placeholder, which the renderer draws as a `<p>`, wrote
  in Cairo. Measured: `getComputedStyle(textarea).fontFamily === "monospace"` on the
  Square composer, against `Cairo, sans-serif` everywhere else on the page;
- **the focus ring** — the browser's blue `outline`, drawn over whatever border the design
  gave the field;
- **the resize grip and the scrollbar** — the corner handle let a reader drag the writing
  area out of the panel that frames it, and the platform scrollbar sat inside a rounded
  118 px box.

Android and iOS draw none of the three, so a field that was right on two hosts looked
unfinished on the third.

### The change

Both views set `font-family: inherit` and `outline: none` on the element they create;
`KRTextAreaView` additionally sets `resize: none` and takes the host page's own
`list-no-scrollbar` class, which is where `::-webkit-scrollbar` can be expressed at all —
an inline style cannot carry a pseudo-element.

`inherit` and not a hardcoded family: a field that states a family still overrides it
through `FONT_FAMILY`, and one that states none now takes the page's instead of the
browser's.

### Verification

The Square composer in the live window: `fontFamily` `Cairo, sans-serif`, `resize` `none`,
`outline-style` `none`, `scrollbar-width` `none`, and the screenshot beside it. The
sign-in fields are the `<input>` half and are unchanged in layout.

### Upstreaming

Worth offering as-is. Nothing in it is Ronaq-specific: it is the standard reset any web
renderer needs so a styled field is the field the caller described.

## 26. `HorizontalPager` stops mirroring its pages under RTL — RTL

**Files** · `compose/.../foundation/pager/MeasuredPage.kt`
**Driven by** · Charter C-5 (Arabic is a launch language)
**Date** · 2026-09-09

### What upstream Compose does

A pager measures in Ltr and mirrors ONCE at placement — `PagerMeasure` carries the note
"Enforces Ltr layout direction as it is mirrored with placeRelative later", and
`MeasuredPage.place` calls `placeRelativeWithLayer`, which flips x under Rtl. Upstream then
reverses the SCROLL direction to match, through `scrollingContainer(...)` and
`reverseLayout`, so layout and gesture agree.

### What goes wrong here

This fork does neither half of the second part. `reverseLayout` is commented out of both
`HorizontalPager` and `VerticalPager` (`Pager.kt:110`, `:131`, `:197`, `:218`) and
`.scrollingContainer(...)` is commented out of `LazyLayoutPager` — horizontal scrolling is
delivered by the native `ScrollerView`, whose content offsets are Ltr and know nothing about
layout direction.

So the placement mirror happens on its own, against an unmirrored scroller:

- page 0 is DRAWN at the right-hand end of the strip while `scrollToPage(index)` and the
  drag both compute offsets from the index as though it were at the left;
- the content therefore travels AGAINST the finger — measured on a Pixel in Arabic, a
  finger moving right to left moved the current page from x 0 to x +121 and pulled the
  next page in from x -959;
- and the pager contradicted the tab row above it: with the row reading
  `Home@834 Mine@665 Explore@377`, the pager held Home at x -1080 from Mine — first tab on
  the right of the row, on the left of the pager.

The vertical branch of the same function has never had this, because it already places
absolutely.

### The change

One line: the horizontal branch places with `placeWithLayer` like the vertical one, so a
page's box lands where its index says. Layout and the native scroller now agree.

After: tapping Mine puts Home at x +1080, a finger moving right to left moves Mine to x
-143 and brings Home in from x +937, and it settles on Home. The content follows the
finger and the entering page comes from the side the tab row says it is on.

### What this asks of callers

**Direction is the caller's decision now, made once.** A right-to-left surface reverses its
page ORDER — `MainTab.entries.reversed()` and the like — which is one explicit choice in one
place instead of two mirrors that only cancel by luck. The Ronaq client's shell, Home and
Moments pagers all do this; see `docs/issue/home-tag-swipe-needs-the-strip-outside-the-scroller.md`.

**Not addressed here**: `LazyListMeasuredItem`, `LazyGridMeasuredItem` and
`LazyStaggeredGridMeasure` place horizontally with `placeRelativeWithLayer` too and carry the
same asymmetry. They are left alone because no measurement has been taken of them — a
horizontal `LazyRow` scrolled in Arabic is the case to check — and a blind sweep would be a
change without evidence.

*Later (2026-09-23):* that measurement was taken, and the lazy lists got a different fix
from this one — §30 keeps their placement mirrored and maps the offset instead, because
reversing a list's order would put its scroll origin on the last item.

## 27. The Compose `Canvas` batches its frame's draw commands, and web learns to receive them

**Why.** Unbatched, every canvas primitive is its own bridge crossing. `CanvasContext`
already had the batching path — `batchDraw = true` buffers into a `JSONArray` and `flush()`
sends it as one `batchDraw` call, and the fork's own doc says it 「可大幅减少 bridge 调用
次数…显著提升性能」 — but nothing in any tree ever set the flag, so the path was dead code.
It cost the DSL `Canvas` nothing to leave off, because `CanvasView.draw()` calls
`context.flush()` either way. It cost the Compose `Canvas` a great deal: that path does not
go through `CanvasView.drawCallback` at all — `KuiklyCanvas` builds its own `CanvasContext`
— so its commands were always sent one at a time.

Measured on the Pixel 2 / Android 8.1 the client treats as its low-end reference, room
screen: `Slow issue draw commands` fired on 100% of frames and the room sat at ~97 ms.
A single `drawLine` is six canvas ops, and the client's gift-flight decoration issues on
the order of 600–750 ops per recipient per frame. Full numbers and the attribution caveats:
the Ronaq client's `docs/issue/room-screen-frame-cost-on-pixel.md`.

**What changed.**

- `compose/.../ui/KuiklyCanvas.kt` — the context it builds is created with
  `batchDraw = true`, and the buffer is sent when the node's draw pass ends. `KNode.draw`
  already brackets that pass (`canvas.view = view` … `super.draw` … `canvas.view = null`),
  so the unbind is the frame boundary and the `else` arm of the `view` setter is where the
  flush belongs. Dropping the buffer there instead would be a frame silently not drawn.
  The `reset` the setter sends stays unbatched and therefore still lands first.
- `core/.../views/CanvasView.kt` — `CanvasContext.flush()` becomes public. It was
  `internal`, which the Compose module cannot reach across a module boundary; without it
  that path could buffer but never send.
- `core-render-web/.../expand/components/KRCanvasView.kt` — **the web renderer now answers
  `batchDraw`**, replaying each `{m, p}` entry through its own `call`, the same shape the
  Android arm uses. Android, iOS and OHOS already implemented the method; web did not, so
  enabling batching without this would have rendered every Compose canvas as nothing on
  web — silently, since an unknown method falls through to `super.call`.

**Verified.** `:shared` compiles for Android, JS and iOS; `:core-render-web:base`
compiles. `:shared:testDebugUnitTest` 1387 tests, 0 failures. Installed on the Pixel and
looked at: the room's canvas-drawn surfaces — seat rings, chips, gift art — all still
draw, which is the failure this change could plausibly have caused. Web and iOS are
compiled but NOT yet run with batching on; the web arm in particular is new code on a path
that previously did not exist, and wants a browser check before anyone leans on it.

**PRD basis.** None required — no clause asks for a drawing primitive. It serves
`ARCHITECTURE.md §3`'s 60 fps merge gate on the low-end device, the same budget §12's
radial-gradient work served.

**Upstreamable.** Nothing here is Ronaq-specific: the flag, the flush and the web arm are
general capability, and the web handler closes a gap between renderers that upstream would
want closed regardless.

## 28. A rounded view the outline clips is not clipped a second time with `clipPath` — Android

**Files** · `core-render-android/.../css/decoration/KRViewDecoration.kt`

**What.** `KRViewDecoration.drawCommonDecoration` ran `clipPath(w, h, canvas)` on every
draw of every view with a border radius: build the round-rect path, `canvas.drawPath` it
with a transparent paint, `canvas.clipPath` it. It did so even when
`setOutlineViewProviderIfNeed` had already given the view a `ViewOutlineProvider` and
`clipToOutline = true` — the outline is the clip on that view, and the path clip was a
second one over it. Now `clipPath` returns first when the target view's `clipToOutline`
is set, on N (24) and later. The path clip still runs where the outline cannot be used: a
view with a box shadow, a custom (possibly concave) clip path, or `useOutline` turned off
— exactly the cases `setOutlineViewProviderIfNeed` already sends down that road — and
under `isBeforeM` (API 21–23, the predicate is `SDK_INT <= M`), where `getOutline` widens
the outline by the border width on purpose (so a foreground border is not clipped) and
the path clip is what keeps the corner tight.

**Why.** `canvas.clipPath` is a non-rectangular clip, which HWUI cannot serve from the
fast path; each one is a stencil/mask step for everything drawn under it. A page of
rounded rows, rounded cards, rounded tiles and dots issues tens of them a frame. On a
Pixel 2 the VIP centre's horizontal swipe measured with `dumpsys gfxinfo framestats`
(2026-09-19, after its image decoding was already fixed): 26–33 ms of draw-command issue
per frame, 60–75 ms per frame in all, 100 % janky. With this change: 6 ms of issue,
12–14 ms per frame, 120 frames in the same window — the 60 fps budget in
`ARCHITECTURE.md §3`. The outline clip is what the platform's own rounded cards use, and
it has been anti-aliased since API 21; the only visual difference is on the views that
were never outline-clipped anyway, and there is none.

**Verified.** Measured as above on the Pixel 2 (walleye), and the VIP centre looked at on
it and on the OnePlus PJU110 afterwards: rounded rows, rounded cards, the dots, the
header's round back button and the wallet's tiles all keep their corners. Not measured on
OHOS; the file is Android's.

**Upstreamable.** Yes — the double clip is a general cost on every rounded view, and the
change keeps the path clip for the cases that need it.

## 29. An off-by-default invalidation probe in the Android renderer

**Files** · `core-render-android/.../performace/frame/KRInvalidationProbe.kt` (new) ·
one-line hooks in `KuiklyRenderView.kt` (`onDescendantInvalidated`, `requestLayout`,
`dispatchDraw`), `css/ktx/KRCSSViewExtension.kt` (`setCommonProp`),
`expand/component/KRView.kt` (`draw`), `KRImageView.kt` (`onDraw`),
`list/KRRecyclerView.kt` (`draw`)

**What.** A diagnostic the host can switch on (`KRInvalidationProbe.enabled`; Ronaq's
debug `UiDumpReceiver` does so on `--es krProbe on`). While on, it tallies per
Choreographer frame: every prop `setCommonProp` wrote and to which view (`frame`,
`transform`, `opacity` with their values), every view invalidated under the root and,
once a second, the stack that invalidated it, every `requestLayout` that reached the
root with its stack, and every view whose `draw()` ran — that is, re-recorded its
display list. One logcat line per frame under `KRProbe`. Off, each hook is a volatile
read. It keeps the Choreographer ticking while on, so it must not be read for what the
app does in the background.

**Why.** "Who invalidates what, each frame" is the question behind every Android jank
this renderer has had, and neither `dumpsys gfxinfo` (where the time went) nor a
perfetto trace (`Record View#draw()` names no view on AOSP) answers it. On 2026-09-19 it
settled in one run that a drag of the VIP centre re-records nothing (five `transform`
props a frame, `setTranslationX` → `damageInParent`, zero `draw()` calls, 60 fps on a
MediaTek G35), while a changed `frame` prop — `KuiklyRenderExtension.kt:191`
`layoutParams = lp` → `View.setLayoutParams` → `requestLayout` — flags every ancestor
`PFLAG_INVALIDATED` (that is what `View.requestLayout` does), so the Home feed's
height-animated level meters re-record 79–91 `KRView`s and run a measure/layout pass
every frame, 17–20 fps on that phone. Details in Ronaq's
`docs/progress/vip-scroll-sync.md`.

**Verified.** Built into Ronaq's debug APK and run on the OnePlus PJU110 (Android 14):
VIP centre at rest, across a drag, and the Home feed. Release builds carry the hooks
(volatile reads) and no switch.

**Upstreamable.** Yes — general diagnostic, no Ronaq types; the switch is the host's.

## 2026-09-19 — Opt-in render cache for bounded static subtrees (Android)

`KRView` accepts `renderCache=1` to use a hardware layer, and clears it on property reset.
This is a rendering hint, not a data or lifecycle change: descendant invalidations rebuild
Android's cached texture normally. Default views retain no extra texture. Callers should
use it only for small static artwork containers, not full scrolling pages or video.
Ronaq Home header A/B on PJU110: banner plus board caches reached59.7fps while the
uncached loaded-header capture dropped frames. Final production integration still under
verification; see mobile docs/progress/combo-cannon-and-feed-performance.md.
Other renderers may ignore this optimization hint without changing visuals or behavior.

## Cache inverse layer transforms during pointer processing (2026-09-20)

`compose/.../ui/platform/RenderNodeLayer.kt` previously allocated and inverted a
matrix on every inverse coordinate lookup, including unchanged layers. OPPO VIP
pointer sampling shows this path during hit testing. Cache the inverse until the
forward matrix changes; forward recalculation invalidates it even when a forward
lookup happens before the next inverse lookup. Preserve the existing identity
fallback for singular matrices. Transform tests cover rotation, scaling, resize,
return to identity, and singular transforms after a populated cache.

`core-render-android/.../core/KuiklyRenderCore.kt` temporarily traces event names
and synchronous waits for this investigation; no event payloads are recorded and
callback synchronization semantics are unchanged. Remove after investigation.

The temporary `PointerPhaseTrace` hook is off by default. The debug Android UI
receiver enables platform trace spans for layout preparation, synthetic pointer
updates, hit testing, and dispatch while collecting a trace. It records only
phase names. These diagnostics must be removed before closing the investigation.

## Source image blur reuse (2026-09-20, in progress)
Room Pearl glass reuses a blurred source wallpaper, rather than sampling the animated room tree. Android `CachedImageBlur` coalesces image-worker requests under a bounded 2 MiB bitmap LRU, keyed by bitmap generation/dimensions/radius/sample tier. Capability tiers use low-RAM/memory class/API, never device names. Width96/150/240, maximum output height512; RenderScript context is destroyed after each miss. Views receive independent drawables sharing the immutable result bitmap. Eviction never recycles an in-use bitmap. Runtime frame-based adaptation and cross-platform cache parity remain to be validated/implemented.

## 2026-09-20 optional backdrop capture budget

KRBlurView Android accepts optional `adaptiveRefresh` (default off). It reuses its existing downsampled backdrop bitmap between captures, with 33/66/100ms capability baseline and measured capture cost limiting updates to at most 200ms. Foreground UI is not throttled. Existing callers retain their refresh behavior. This is enabled on the room gift sheet only; Android runtime verification pending.

## Backdrop capture boundary and idempotent image blur (2026-09-20)
`KRImageView.setBlurRadius` now skips unchanged values so recomposition does not
resubmit an identical bitmap blur/upload. `KRBlurView` backdrop capture stops at
its own draw boundary using a private, stackless capture sentinel and restores
canvas state in `finally`. It no longer toggles later siblings GONE/VISIBLE
(which requested layout and could still capture ancestor siblings above the panel).
Hidden blur views do not capture. `KRBlurView.capture` trace slices expose cost.
Existing target-ref capture remains unchanged. Runtime performance verification
is recorded in mobile/docs/progress/room-pearl.md; this is not a cross-device FPS guarantee.

## Android structured Canvas batch parameters (2026-09-20)
CPU samples of simultaneous gift flights showed JSON stringification and parsing on
both framework/UI threads. CanvasContext has an opt-in structuredBatchParams flag
(default false); Compose enables it only for this Android renderer. Android accepts
both old parameter strings and object parameters, reusing each parsed object for its
command. Other hosts retain the existing wire format. No geometry/sample count is
removed. The flag must not be enabled on legacy Android hosts lacking this parser.
Structured Canvas batches also coalesce consecutive move/line/quadratic/cubic/close
operations into one numeric `pathOps` array. Ordering across style/transform/arc
commands and frames is preserved by flushing at every non-path command. Legacy
hosts keep individual commands. Shared CanvasBatchWireTest verifies exact signed
coordinates, operation order, two-frame separation and legacy string compatibility.
Adaptive backdrop captures wait until panel geometry settles, and switch to a cached
snapshot when measured capture cost exceeds8ms (half a60Hz frame). New attachment,
position or size invalidates that snapshot. A delayed invalidation guarantees the
initial capture even for static content. Foreground remains live; slow devices no
longer pay recurring full-tree software captures. Non-adaptive callers are unchanged.
The packed path payload uses Base64 little-endian IEEE754 float words (opcode then
coordinates), not decimal JSON values. This preserves exact Float precision while
avoiding per-point number formatting/parsing. The wire test decodes independently
and checks signed coordinates and complete opcode ordering. All non-Android hosts
continue the previous string-command protocol.

### Explicit hardware backdrop recording (Android 12+)
- Adaptive BlurView with one explicitly supplied, separate source subtree records
  cached hardware display lists into RenderEffectBlur rather than repainting all
  content into a software bitmap. Ancestor/self sources are rejected to prevent
  recursive RenderNode graphs; unsupported/untargeted callers retain bitmap capture.
- Preserve crop coordinates and blur radius. Add captureContent/filter/hardwareCapture
  trace sections to distinguish source capture from filtering costs. OPPO baseline:
  source capture54.3ms, filtering0.22ms. OPPO hardware trace:44 captures,
  source mean0.53ms/max1.04ms; total mean0.67ms/max1.30ms. Actual room blur
  retained. Cold GPU shader compilation still causes long frames; this is not
  a complete opening-latency fix. Older Android and software export unverified.
- Clearing source tags now clears the old binding and invalidates its capture cache.

### Pointer position bookkeeping
- Update or remove each pointer directly instead of iterating the snapshot map and
  searching the input list again. Preserves mouse hover/release, mouse exit even
  when pressed, touch/stylus release and pointers absent from the current event.
- Three ComposeSceneInputHandler regression tests pass on Android JVM. Removes
  quadratic bookkeeping and a snapshot iterator on the synchronous input path;
  device latency benefit must be measured separately, not inferred from tests.

### 2026-09-20: Reuse unchanged RenderEffect blur filters
`RenderEffectBlur` now updates its immutable RenderEffect only when radius changes,
independently of content recording. Both bitmap and explicit hardware capture paths
retain content refresh. This avoids replacing the same filter on each adaptive
capture; driven by the owner requirement for high-frame-rate real room backdrops.
No claim of a standalone latency reduction without controlled device evidence.

### 2026-09-20: Explicit backdrop source revisions
`KRView` exposes an internal opt-in revision for descendant draw invalidations,
self invalidations, native property updates and changed layout. `KRBlurView`
reuses a separately captured hardware subtree only while revision, radius, source
identity, dimensions and screen position remain unchanged and no dirty/transient
state exists. Attachment/geometry/source changes discard reuse; untracked sources
and software capture keep existing behavior. Identical target-list updates no
longer reset capture. Framework basis: Android ViewGroup.onDescendantInvalidated
https://developer.android.com/reference/android/view/ViewGroup#onDescendantInvalidated(android.view.View,%20android.view.View)
OPPO stable-panel trace eliminates repeated blur layer recording, but total render
time remains similar. Dynamic invalidation verification is still incomplete.

### 2026-09-20: Memory-bounded raster cache hint
`KRView.adaptiveRenderCache` opt-in reuses a native hardware layer, respecting
hardware availability, low-RAM classification and memoryClass>=192MiB. A conservative
8bytes/pixel estimate must fit memoryClass/32 (bounded4..16MiB). No device-model
branches. Size changes re-evaluate, detachment/reset releases, reattachment restores
only when allowed. Normal View invalidation keeps content current. Existing explicit
renderCache behavior is unchanged. Unmeasured on low-RAM/API21 devices.

### 2026-09-21: Elliptical radial gradient backgrounds
`Brush.radialGradient` takes an optional `radiusX` — the horizontal semi-axis as a
fraction of the view's WIDTH beside `radius` as the vertical one of its HEIGHT — and
`Attr.backgroundRadialGradient` gains the matching overload; the wire form grows an
optional fourth head token, `radial-gradient(cx cy r rx,…)`, and the three-token form
stays the circle it was. Android paints the ellipse itself in `KRCSSBackgroundDrawable`
(a circular `RadialGradient` shader under a local x-scale matrix over the drawable's own
rounded rect, stroke inset and clip; the platform pass keeps only the stroke, since
`GradientDrawable`'s radial is one length), iOS uses the stated semi-axis directly as
`CAGradientLayer`'s unit `endPoint.x`, and the web emits `ellipse rx% ry%`. Motivated by
the VIP centre's lamp-lit cards and rows (`ellipse 95% 130%` / `ellipse 100% 190%` in
the design): a circle of the height extinguished a row's ends four rows early. Verified
on the OPPO (Android); iOS compiled on the simulator; web unverified on a browser.

### 2026-09-23: Pull-to-refresh no longer springs back on a still-moving release
`PullToRefresh.kt`: a release that asks for a refresh marks the state `awaitingRefreshAck`
and bumps `releaseSeq`. Until the caller's `isRefreshing = true` is seen, the REFRESHING
failsafe and the sync effect's false branch stand down. Before this, a scroll emission in
the frame between `onRefresh()` and the caller's `true` read the gap as "the refresh already
ended" and reset to IDLE: contentInset 0 animated, then contentInset 80 animated a few ms
later. The list sprang toward rest and was pulled back down, on one release in twelve on the
iPhone (the one with momentum). The wait is bounded by an effect keyed on `releaseSeq`, at
least 3 frames and 100 ms. At that deadline the flag clears unconditionally, and the band
returns to IDLE only if the caller never acknowledged, so a declined refresh or a true→false
round trip between compositions still releases the band. Opt-in timing traces sit beside it:
`KRScrollView.m` logs `[ptr-trace]` under the launch argument `-ptrTrace YES`, and
`KRRecyclerView.kt` logs tag `KRPtr` when `log.tag.KRPtr` is DEBUG. Evidence:
Ronaq `docs/issue/ios-pull-to-refresh-carpet-and-spring.md`.

### 2026-09-23: Say what a failed UI batch dropped, and what happened to an unknown tag
Diagnostics for a debuggable-build crash seen once in about 25 cold launches on the OPPO:
`AssertionError` at `KuiklyRenderLayerHandler.innerRemoveRenderView`, a removal of a view
tag the render layer never registered. D8 force-enables assertions in debuggable builds,
so a release build skips the removal silently instead. The leading hypothesis, from code
reading, is that one task of a main-queue batch throws an `Exception`, and
`KuiklyRenderCoreUIScheduler.runMainQueueTasks` catches it and drops every later task of
the batch, a `createRenderView` among them. The Ronaq exception adapter only logs, so the
view is never created, and its later removal fails the assertion.
- `runMainQueueTasks` logs (tag `KRTagTrace`) which task threw and names up to 40 of the
  tasks it dropped. Each scheduled native call now carries its method, tag and detail as
  raw fields, formatted only on failure.
- `KuiklyRenderLayerHandler` keeps a bounded history (4096 tags) of create,
  create-dropped and remove per tag. A removal of an unknown tag logs that tag's history,
  the handler's identity and age, and the registry size (`KRTagTrace`), and puts the same
  report in the assertion message, which the crash buffer keeps.
No behaviour changes: the same assertion fires in the same place.

## 30. Horizontal lazy lists and grids scroll with the finger under RTL — RTL

**Files** · `compose/.../gestures/MirroredScrollAxis.kt` (new) · `gestures/MirroredScrollHost.kt`
(new, review) · `gestures/KuiklyScrollInfo.kt` · `ui/layout/SubcomposeLayout.kt` · `ui/node/KNode.kt` ·
`views/ScrollViewEx.kt` · `layout/SubcomposeLayoutEx.kt` · `extension/ModifierNestScroll.kt` (review) ·
a comment in `foundation/lazy/LazyListState.kt` ·
test `compose/src/commonTest/.../gestures/MirroredScrollAxisTest.kt` (new)
**Driven by** · Charter C-5; the owner's ruling 「要修」 (2026-09-23) on the Ronaq issue
`docs/issue/rtl-horizontal-list-drags-backwards.md`
**Date** · 2026-09-23

### What upstream Compose does

A horizontal lazy item is placed with `placeRelativeWithLayer`
(`LazyListMeasuredItem.kt:247`, `LazyGridMeasuredItem.kt:219`,
`LazyStaggeredGridMeasure.kt:1477`), which mirrors it inside the list's visible box under
Rtl. Upstream then reverses the gesture to match through
`scrollingContainer(reverseDirection = …)`, so placement and gesture agree.

### What goes wrong here

`scrollingContainer` is commented out (`LazyList.kt:150-157`); the gesture belongs to the
host's native scroller, which is physically left-to-right on every host, and the bridge
copied its offset straight across in both directions (`SubcomposeLayout` scroll handler
native → Compose; `KNode.updateKuiklyViewFrame` item frame = placed x + `composeOffset`).
One mirror, no reversal: a finger moving d scrolled Compose forward by d, which moved the
mirrored items by +d and their native frames by +2d, so on screen the content moved +d —
against the finger — and at rest (native offset 0) the later items sat at negative x where
no offset could reach them. Measured: Pixel, Home's tag strip, a finger 900 → 200 moved the
chips −886 in English and +889 in Arabic; headless Chromium (whose DOM scroller has no RTL
at all) shifted every Arabic chip +243 for `scrollLeft` 0 → 243, each chip's own `left`
+2× that. The old "two layers each mirror" explanation in the issue record was wrong:
`LinearLayoutManager`'s own reversal only switches on under an RTL SYSTEM language (§31).

### The change

The bridge owns right-to-left; every native scroller stays physically left-to-right. For a
**mirrored** scroller — horizontal, `LocalLayoutDirection` Rtl, state `LazyListState`,
`LazyGridState` or `LazyStaggeredGridState` — the native offset is the mirror image of the
LOGICAL one (the offset the list would have in left-to-right, where 0 is the first item):

```
nativeMax = max(0, C - W)          C: content size pushed to native, W: viewport (px)
native    = nativeMax - logical    (its own inverse)
frame.x   = pos.x + nativeMax - composeOffset
```

An item then sits on screen at `frame.x - native = pos.x`, where Compose placed and
hit-tests it, and a finger that lowers the native offset raises the logical one.

- `MirroredScrollAxis` holds the arithmetic and bookkeeping, host-free: `toNative`,
  `toLogical` (rounds when mirrored, so a host reporting 899.99994 for 900 still reads as
  the first item; truncates as before otherwise), `frameOriginX`, the re-anchor planner and
  a stale-event filter. `KuiklyScrollInfo.axis` carries one per scroller.
- Every Kotlin quantity the bridge keeps — `composeOffset`, `contentOffset`,
  `currentContentSize`, `realContentSize`, the `isAtTop` / `tryExpandStartSize*` logic, the
  `+2000dp` growth, the `LazyListState.Saver` — stays as it was and is now read as logical.
  Only values crossing to or from the host are converted: the `scroll`, `dragEnd` and
  `scrollEnd` handlers (`KuiklyScrollInfo.offsetFromHost`), `applyOffsetDelta` (reads and
  writes), `restoreScrollerViewOnReuse`, `KNode.updateKuiklyViewFrame` /
  `updateScrollViewOffset`, and the nested-scroll modes `Modifier.nestedScroll` declares
  (forward / backward swap, see the review below). The `ignoreScrollOffset` match still
  compares raw native values.
- **Re-anchoring.** A mirrored list's logical start is the host's physical END, so a change
  of `C - W` (the 3000 dp default growing by 1500 dp, the collapse to the real size once the
  last item is visible, a new viewport) moves every item's native x and the native offset
  by the same Δ. `updateContentSizeToRender` is the one place that happens: it shifts the
  content children (from their Kotlin-side frames, as `applyOffsetDelta` does) and the
  offset by Δ in one batch — frame first when growing, offset first when shrinking, so a
  browser's `scrollLeft` clamp and Android's deferred write (`canScrollImmediately`) never
  see an out-of-range pair. `KNode.updateFrame` calls it when a mirrored scroller's own size
  changes. The logical offset does not change across a re-anchor. A content-size re-anchor
  (which fires from the scroll handler, mid-drag and mid-fling) moves the host's offset
  RELATIVE to wherever the host is (`shiftContentOffset`, §32) on iOS, Android and web, as
  long as the host has reported its offset since Kotlin last wrote it absolutely; a viewport
  re-anchor, a re-anchor from an offset only Kotlin has written, and every host without §32
  write it absolutely (see "Device regression, 2026-09-23" below). Either way the move runs
  with nested scrolling on SELF_ONLY, as `applyOffsetDelta` guards its own moves.
- **Stale events.** Hosts deliver scroll events through the Kotlin context queue, so events
  produced before the host applied a re-anchor arrive in pre-shift coordinates. They are
  dropped when they lie within half the distance between the host's pre-write position and
  the value Kotlin wrote last, measured from the former ("nearer the one than the other"
  until the review of the fixes below); the first event outside that disarms the filter; at
  most 32 are dropped (8 until the device regression below). Each dropped event moves the
  pre-write reference to itself, and after a relative move the written one with it; a second
  relative re-anchor during such a run adds its Δ to where the host has got to. Taking an
  event wrongly costs at most |Δ|, until the events sent after the shift arrive.
- **Short strips** (I6): mirrored content is never narrower than its viewport — the content
  frame is `max(C, W)` wide — or a strip of three chips would sit outside a content view
  only C wide (Android's `FrameLayout` clips).
- A direction flip at runtime rewrites the content frame and offset from the logical value
  (`KuiklyScrollInfo.resyncNative`, from a `SideEffect`).

For every other scroller — vertical ones, pagers (§26 places them absolutely), `ScrollState`
(`ScrollableTabRow` places `left - scrollState.value` itself, `TabRow.kt:1093`) — the flag is
false, every conversion is the identity and the code path is the one it was.

### Verification

- **JVM** — `./gradlew :KuiklyUI:compose:testDebugUnitTest --tests '*MirroredScrollAxisTest'`
  (from the Ronaq client's `mobile/`): 26 tests, 0 failures, as of the review below (19 at
  first, then over a copy of the bridge; the review moved them onto the production bridge).
- **Build** — `:shared:compileDebugKotlinAndroid :shared:compileKotlinJs
  :shared:compileKotlinIosSimulatorArm64 :shared:testDebugUnitTest` (1793 tests, 0
  failures), `:KuiklyUI:compose:testDebugUnitTest`, `:androidApp:compileApkDebugKotlin`.
  HarmonyOS: no toolchain here; the change is common Kotlin only, nothing under
  `core-render-ohos`, no new expect/actual.
- **Web, headless** — Ronaq `scripts/lazyrow-direction-web.mjs`, Chromium (CDP touch) and
  WebKit (stepped `scrollLeft`), Arabic and English, before and after; results in the issue
  record.
- **Devices** — not run in this change (no phone was free); the Android and iPhone checks
  are recorded as PENDING, with commands, in the issue record.

### Known limits

- A fling longer than `KRMaxAllowedDistance` (6500 pt) on iOS runs on `KRContentOffsetAnimator`
  towards an absolute target; a re-anchor during it stops it (§32), as an absolute write did.
  Chip strips do not fling that far.
- A horizontal `stickyHeader` under Rtl is unsupported: `StickyHeaderCacheManager` stores
  native positions and is not shifted by a re-anchor. No call site.
- `ScrollableTabRow` / a horizontal `ScrollState` under Rtl is untouched (another model, no
  call site).
- Horizontal grids and staggered grids are in the mirrored set on the strength of the same
  placement code and the unit tests; no product screen uses one.
- HarmonyOS behaviour is unverified. `ContentSizeExtensions.kt:330-332` waits 25 ms after a
  size change before writing an offset on OHOS; if OHOS ships, the re-anchor may need the
  same delay.

### Rejected

§26's contract (place absolutely, callers reverse the order) puts logical offset 0 on the
LAST item, so every Arabic strip would open at its end, and asks 11 call sites to reverse
server order. Native RTL per host is three or four implementations, and web `scrollLeft`
under `direction: rtl` means different things per engine. A `scaleX(-1)` flip breaks
Compose hit testing and Android's nested hand-off. Core `ScrollerView.transformInput/
OutputContentOffset` misses `dragEnd`, `scrollEnd`, `willDragEnd` and `curOffsetX`.

### Upstreaming

General capability, no Ronaq types. Upstream would likely rather restore
`scrollingContainer`'s reversal on hosts that can, but the bridge's virtual content size
makes this Kotlin-side mapping the one place that serves every host.

### Review, 2026-09-23

An adversarial review of `bfc99ae3..3e38b901` (with the Ronaq side) reported five findings.
The three below concern the fork and are fixed here; one sub-claim of the first did not
hold. The other two (the probes, the record's claims) are the Ronaq client's. Ronaq issue
record, "Review 2026-09-23".

1. **A re-anchor mid-gesture stopped an iOS fling** (fixed). Every change of `C - W` wrote
   the native offset absolutely, from the scroll handler: through `css_contentOffsetWithParams`
   to `-setContentOffset:animated:NO` (`KRScrollView.m`), which ends a UIScrollView
   deceleration — the same call Kuikly itself uses to stop one (`css_abortContentOffsetAnimate`).
   The collapse fires as the last chip first shows, so a fling towards the end of an Arabic
   strip would stop with that chip part-shown, and every growth step mid-fling would stop it
   too. On Android and web the fling survives, but the absolute value (`lastNative + Δ`, from
   the event Kotlin was answering) dropped the motion the host made since: a jerk back of a
   frame or two. Now a content-size re-anchor calls `shiftContentOffset` (§32), which moves
   the offset by Δ from wherever the host is and leaves the drag or deceleration running; a
   viewport re-anchor stays absolute, because the host has just resized its own frame and may
   already have clamped its offset. The re-anchor move is also wrapped in the SELF_ONLY
   nested-scroll guard `applyOffsetDelta` uses. Not a regression, and left alone: the review
   said the absolute write also arms `skipNestScrollLock` for the rest of the gesture, but
   the content view's own `setFrame:` (`KRScrollContentView`) arms it on every content-size
   change, which left-to-right lists make at the same moments.
2. **The unit tests exercised a copy of the bridge** (fixed). The host operations moved
   behind `MirroredScrollHost` (production: `ScrollerMirroredHost`), the mirrored
   `applyOffsetDelta` into `KuiklyScrollInfo.applyMirroredOffsetDelta`, and the handlers'
   conversion into `KuiklyScrollInfo.offsetFromHost`. The model now drives those production
   functions against a fake scroller that clamps like a browser (so write ORDER shows) and,
   for flings, models iOS's stop-on-absolute-write and a one-frame event lag. Each of these
   production mutations now fails at least one test: flipping the children's sign in
   `applyMirroredOffsetDelta`, writing the offset before the frame when growing or the frame
   before the offset when shrinking, dropping `toLogical`, the Android `-0.01dp` changed,
   the re-anchor written absolutely, the guard removed, a viewport re-anchor shifted. The
   old `assertNull(... ?.takeIf { axis.mirrored })` could never fail; `planReanchor` now
   returns null whenever not mirrored and the test asserts it.
3. **Nested-scroll directions were physical** (fixed; no call site). `Modifier.nestedScroll`
   declares forward (towards the list's end) and backward; hosts apply them to the native
   offset growing and shrinking (`KRRecyclerView` `parentDx > 0`). On a mirrored list those are
   the other way round. The modifier now records the declared modes on the scroller
   (`DeclaredNestedScrollKey`) and applies them through `MirroredScrollAxis.hostNestedModes`,
   again after binding and when the mirror flips.

Tests: `MirroredScrollAxisTest` 26/26. With the refactor alone, before the fixes, 5 of them
failed, one per finding; the issue record lists them and the mutations.

### Device regression, 2026-09-23

The owner's device regression on the OPPO (720 px at 2.25 px/dp) found two defects in this
bridge. The evidence is in Ronaq `docs/evidence/regression-2026-09-23/rtl-language/`, and the
record is the issue's "Regression edge cases 2026-09-23" section.

1. **A re-anchor shifted from an offset the host never reached.** Seen on the Mine sub-tabs in
   Arabic (751 px of content in 720). At rest the first tab should sit 36 px from the right
   edge. It sat 5 px from it, 31 px out of place (`superseded/android-mine-ar`,
   `FOLLOWING@487`), or 31 px from it, 5 px out of place (`android/mine-ar`, `FOLLOWING@461`).
   A forward finger then moved the strip 0 px.
   - *Why.* Every Android write the laid-out content has no room for waits for the next
     layout pass, and is dropped there if it still does not fit
     (`KRRecyclerView.tryApplyPendingSetContentOffset`). A shift waits behind it
     (`tryApplyPendingShift`), then lands clamped on wherever the host really is.
   - *The sequence.* The binding and the first frame write the start absolutely before the
     host has laid anything out: 6750, then 6030. The real size then arrives at rest, from
     `LaunchedEffect(scrollViewSize)`, and the collapse to 751 px shifts by −5999. At the
     layout pass the 6030 write no longer fits and is dropped. The shift runs from 0 and
     clamps at 0. Kotlin believes 31. Every tab sits 31 px right of where Compose placed it,
     and the host cannot move forward at all.
   - *Fix.* `MirroredScrollAxis.hostReported` is true only when `lastNative` is an offset the
     host itself reported, or one reached from it by relative moves. A content-size re-anchor
     shifts only then. Otherwise it writes absolutely, and that write replaces the one the
     host is holding. A reported offset comes from every event a fling or a drag sends, so
     §32's mid-fling shift is unchanged.
2. **The stale filter let a long lag through as a jump.** Seen on the Home tag strip in
   Arabic, 1 in 18 forward flings (`home-ar-blank-strip`): after a fling, Compose had
   composed chips 0..14 at x 3599..5274 while the host showed the strip's end.
   - *Why.* A Kotlin thread that falls behind a fling at a re-anchor hears a run of events
     in the old coordinates. The 9th was taken whatever it was. A host that had moved more
     than half of Δ since Kotlin's last event was also taken, since the references did not
     move. Read with the new `nativeMax`, such an event is a jump of the whole re-anchor:
     after the collapse, back towards the first chip.
   - *Fix.* A dropped event becomes the pre-write reference, and after a relative move the
     written reference moves with it. The budget is 32 events.
   - *Uncertainty.* This is one way to reach the dump; the device did not show which one
     happened. The first defect is another, whenever a re-anchor at rest follows a write the
     host dropped. Device check PENDING.

Tests (`MirroredScrollAxisTest`, now 32):

- **New model host.** `AndroidListHost` models `KRRecyclerView`'s write semantics: a frame
  takes effect at the layout pass, a write that does not fit is held and then dropped, a
  shift waits behind a held write, and dp become px through `toPxI`.
- **Before the fix**, four new tests failed:
  - `aStripThatBarelyOverflowsOpensAtItsStartOnAndroid`: the first tab at 487 px instead of
    456, the device's number;
  - `aReanchorShiftsOnlyFromAnOffsetTheHostReported`;
  - `aFlingHeardLateNeverRunsBackwards`: at lag 12 Compose was taken from 7934 back to
    1853. At lag 16 the fling settled with Compose at the end and the host 3754 px short of
    it, with no event left to correct it: the model's blank strip;
  - `aLongLagOfStaleEventsIsFollowedNotCountedOut`.
- **Also added**: `anAbsoluteWriteIsNotDraggedAlongByTheHost` and `onlyTheHostSaysWhereItIs`.
- **Mutations.** Each of these, applied alone, fails at least one test:
  - shifting whatever `hostReported` says;
  - no tracking;
  - a budget of 8;
  - tracking after an absolute write;
  - `accept` not setting `hostReported`, which also fails two of §32's fling tests.

### Review of the fixes, 2026-09-23

An adversarial review of the device-regression fixes above (`2e2fac75..53735858`) reported two
defects in the stale filter. Both are fixed in `MirroredScrollAxis`; Ronaq issue record,
"Review of the regression fixes 2026-09-23".

1. **A small re-anchor against the host's motion held Kotlin back for the whole budget** (F1).
   "Nearer the pre-write position than the written one" is true of every event when the host
   moves AWAY from the written position further in one event than half of Δ, in either
   coordinates, and the following kept it true event after event. With the budget at 32, a
   fling that ended inside the run lost its last event too, and Compose rested away from the
   host with nothing to correct it. The trigger is real on Android: `calculateContentSize`
   reads the content frame back as Float dp times density, truncated, and some widths read a
   pixel short (5.3% of widths 1000..39999 at 2.625 px/dp, 4.6% at 2.75, 2.9% at 3.5, none at
   2.0, 2.25 or 3.0), so mid-strip, with no growth due, the content size steps down a pixel and
   the list re-anchors by -1; a fling back towards the first chip then goes against it. Now an event is stale only within half of Δ of
   the pre-write reference. That is strictly narrower than the old rule, so nothing the old rule
   took is dropped now; what it no longer drops is an event that has moved further than half
   of Δ, which is off by at most Δ if it was in the old coordinates.
2. **A second relative re-anchor during a run of dropped events threw the run away** (F3,
   latent). `commitReanchor` reset the written reference to `lastNative + Δ`, and `lastNative`
   does not follow dropped events, so the next old-coordinate event read as a jump of the whole
   first re-anchor. Now a relative re-anchor during a run adds its Δ to the followed reference;
   an absolute one still lands where it says. It needs a relative re-anchor from outside the
   scroll handler during a drop run (the viewport's `LaunchedEffect`, growth inside
   `applyMirroredOffsetDelta`); none was observed.

Tests (`MirroredScrollAxisTest`, now 35). Three new ones failed before the fix and pass after:

- `aSmallReanchorAgainstTheHostsMotionIsNotHeldBack`: the axis alone, a backward fling across
  a -1 px re-anchor; the first event after the shift was dropped.
- `aFlingBackAcrossAOnePixelReanchorIsFollowedAllTheWay`: the bridge, at 2.625 px/dp, on a
  host that reads its frame back as `calculateContentSize` does (`FakeScroller.readsFrameInDp`;
  a 10765 px frame reads as 10764); Compose stood 60 px from the host after the second event.
  It relies on 32-bit Float arithmetic, as the JVM and Android have, and asserts that the
  one-pixel re-anchor happened.
- `aSecondReanchorDuringARunOfStaleEventsKeepsWhereTheHostGotTo`: the old-coordinate event
  after the second re-anchor was taken.

Mutations, each applied alone: the old comparison fails the two F1 tests; resetting the
written reference fails the F3 test; a budget of 8 and no following each still fail the tests
that pinned them.

## 31. Android: the list renderer is pinned left-to-right

**Files** · `core-render-android/.../list/KRRecyclerView.kt`
**Driven by** · §26 and §30, which both assume a physically left-to-right native scroller
**Date** · 2026-09-23

**What.** `KRRecyclerView` sets `layoutDirection = LAYOUT_DIRECTION_LTR` in its `init`.

**Why.** The Ronaq manifest sets `android:supportsRtl="true"`, so under a right-to-left
SYSTEM language the RecyclerView resolves Rtl, and a horizontal `LinearLayoutManager`
reverses itself (`resolveShouldLayoutReverse`). That would put the native scroller's origin
on the right and break §26 (pages placed absolutely) and §30 (the mirror is the bridge's)
at once. The app's own language switch never touches the Android locale (Ronaq
`RonaqActivity.kt:200-216`), so the pin is a no-op on every phone whose system language is
left-to-right — every run so far.

**Verified.** Compiles (`:androidApp:compileApkDebugKotlin`). Not observed: it needs a phone
whose system language is Arabic, which is the owner's decision to change and restore
(PENDING in the Ronaq issue record). Children of the list inherit the pin; text direction
is resolved per paragraph (first strong), so Arabic text still renders right-to-left.

**Upstreamable.** Yes, for any renderer that keeps direction in the bridge.

## 32. List renderers shift the content offset relative to where they are — iOS, Android, web

**Files** · `core-render-ios/Extension/Components/KRScrollView.m` ·
`core-render-android/.../list/KRRecyclerView.kt` ·
`core-render-web/base/.../list/KRListView.kt` · `core-render-web/base/.../element/IListElement.kt` ·
`core-render-web/h5/.../list/H5ListView.kt`
**Driven by** · §30's review, finding 1 (Ronaq `docs/issue/rtl-horizontal-list-drags-backwards.md`,
"Review 2026-09-23")
**Date** · 2026-09-23

**What.** A new render method, `shiftContentOffset` with params `"dx dy"` in dp: move the
list's content offset by (dx, dy) from wherever it is at that moment.

- **iOS** (`css_shiftContentOffsetWithParams:`): the plain `setContentOffset:` setter, which
  UIScrollView lets a drag or a deceleration carry on from; `-setContentOffset:animated:`
  (the `contentOffset` method) ends a deceleration. The nested-scroll record
  `lContentOffset` (and `tempLastContentOffsetForMultiLayerNested`) moves with it, so the
  coordinator does not read the shift as a scroll step; `skipNestScrollLock` is left alone.
  A fling running on `_ku_coreAnimator` (over `KRMaxAllowedDistance`) is stopped first, as an
  absolute write stops it.
- **Android**: a relative `scrollBy`, which a RecyclerView fling (driven by its own
  `OverScroller` deltas) survives. Like `contentOffset`, it waits for the next layout while
  the content view is not yet wide enough (`canScrollImmediately`), and an absolute
  `contentOffset` call drops a pending shift.
- **Web** (`H5ListView`): `scrollBy` on the element (`pagingEnabled`: the paging helper's
  offset plus the shift). `IListElement` gains the method with a no-op default; the
  mini-program element keeps it.

**Why.** §30 re-anchors a mirrored lazy list mid-gesture: the content moves by Δ and the
offset must move by the same Δ in the same batch. Written as an absolute target it stopped
an iOS fling dead and, on every host, dropped the motion made since the event Kotlin was
answering. Only §30's content-size re-anchor sends it, and only to `isIOS`, `isAndroid` and
`isWeb` pages (`ScrollerMirroredHost.canShiftOffset`); HarmonyOS, macOS and mini programs keep
the absolute write, so nothing is sent to a renderer that does not implement it.

**Verified.** Android: compiles (`:KuiklyUI:core-render-android:compileDebugKotlin` in the
Ronaq gate). iOS: `clang -fsyntax-only` against the iPhoneSimulator and macOS SDKs, clean.
Web: in the Ronaq web bundle, headless Chromium, synthetic touch flings in Arabic cross the
growth and collapse re-anchors of the Store, Backpack and Home strips without stopping (Ronaq
`scripts/lazyrow-direction-web.mjs`, the issue record) — and so do they on the bundle with the
absolute write: Chromium does not end a fling on a programmatic scroll. The web shows the
shift is harmless there, not that it was needed; the iOS failure it fixes is known from
UIKit's semantics and the fork's own use of them, not observed. The iPhone fling-to-end
check and the Android runs are PENDING in the issue record. HarmonyOS is
untouched (`core-render-ohos` not changed, and it is never sent the method).

**Upstreamable.** Yes: a relative offset move is a general list capability.

## 33. Android: a nested list that starts a gesture keeps it

**Files** · `core-render-android/.../list/KRRecyclerView.kt` · `list/NestedTouchGestureClaim.kt`
(new, review) · test `core-render-android/src/test/.../list/NestedTouchGestureClaimTest.kt` (new,
review) · `core-render-android/build.2.1.21.gradle.kts` (a `testImplementation`, review)
**Driven by** · Ronaq's 2026-09-23 device regression (`docs/evidence/regression-2026-09-23/rtl-language/`,
`home-ar-blank-strip/run.log` `end-13`, `android/mine-ar/run.log`); the reference client's pager;
Ronaq issue `docs/issue/rtl-horizontal-list-drags-backwards.md`, "Regression edge cases 2026-09-23"
**Date** · 2026-09-23

**What.** A horizontal list nested in a horizontal list decides at the first nested move of
each touch gesture whether it keeps the gesture (`keepsHorizontalTouchGesture`).

- **Can scroll the gesture's way.** It keeps the gesture to its end. For the rest of that
  gesture its parent neither scrolls itself nor passes the motion on to its own parents, in
  `onNestedPreScroll` and `onNestedScroll`. The parent does not stop the list's drag when
  nothing was consumed past its end.
- **Cannot scroll that way.** It is at that edge, or it fits. The parent takes the gesture,
  as before.
- **Unchanged.** Flings (`TYPE_NON_TOUCH`), vertical nesting and explicit PARENT_FIRST modes:
  a move in a direction the list declared PARENT_FIRST is the parent's first, on every move,
  and decides nothing (so the decision falls at the first move the list does not give its
  parent first). A pager as the nested list is unchanged too, whether a Compose pager (no
  fling) or a paging list: it never keeps a gesture, so a pager in a pager hands over as §26
  left it.

**Why.** Kuikly's default nested mode is SELF_FIRST, and `scrollParentIfNeeded` asks on every
move whether the target can still scroll. So a drag that begins in the middle of a tag strip
and runs past its end hands the rest of the finger to the Home pager mid-gesture, and can
flip Home's sub-page. The regression saw this in Arabic, on the Home tag strip
(`android/home-ar/run.log`, `home-ar-blank-strip/run.log`, `end-13`) and the Mine sub-tabs
(`android/mine-ar/run.log`, `end-1` and `fling-back`). The English runs of the same steps did
not hand over at all: `android/home-en/run.log` `end-12` ran 114 px past the end, and the
page stayed put. Why the two directions differ on Android is not established here.

`NestedHorizontalChildInterceptor` is not the path. Once the child has scrolled a move,
RecyclerView asks its parents not to intercept for the rest of the gesture. While a nested
scroll is running, the parent's `onInterceptTouchEvent` returns before it consults the
interceptors anyway.

**Reference.** The reference client (lingoandroid; `origin/main` has the same lines) puts these
strips in an androidx `ViewPager`: the Hot page's scrollable `TabLayout` (`fragment_hot.xml:123-136`)
and the Mine page's (`fragment_mine.xml:83-100`), both pages of `vp_party`
(`fragment_party.xml:56`, `PartyFragment.kt:185-186`). `ViewPager.onInterceptTouchEvent`
(viewpager 1.0.0, `ViewPager.java:2080-2085`) sets `mIsUnableToDrag` on the first move that a
nested view under the finger can scroll. `:2046-2050` then keeps the pager out for the rest of
the gesture, and `HorizontalScrollView` asks for the gesture once it drags. A gesture that
starts with the strip at its edge (or fitting) is the pager's.

Nothing here reads the layout direction: `canScrollHorizontally` is physical. It changes
left-to-right strips the same way, which is also what the reference does.

**Review, 2026-09-23.** An adversarial review found that the first version overrode an
explicit PARENT_FIRST (fork finding F2): a list that could scroll kept the gesture at its first
move, so `onNestedPreScroll` handed the parent nothing and `scrollParentIfNeeded`'s PARENT_FIRST
branches were never reached, although this section said they were unchanged. No Ronaq list
declares PARENT_FIRST, so nothing was broken yet. The decision moved into
`NestedTouchGestureClaim`, which holds no view, and a PARENT_FIRST direction is now never kept
and decides nothing. `core-render-android` gained a JVM test source set for it
(`kotlin-test-junit`, the build's Kotlin version).

**Verified.** Compiles (`:KuiklyUI:core-render-android:compileDebugKotlin`, and
`:androidApp:compileApkDebugKotlin` in the Ronaq gate). The decision is unit-tested:
`:KuiklyUI:core-render-android:testDebugUnitTest`, `NestedTouchGestureClaimTest`, 6 tests, of
which `aParentFirstDirectionIsTheParentsOnEveryMove` failed on the decision as first written
and passes now. The wiring in `onNestedPreScroll` / `onNestedScroll` has no JVM seam. The
device check (Ronaq
`scripts/lazyrow-direction-android.mjs`, check `keeps-its-gesture`) is PENDING in the issue
record. iOS and web were not changed and not measured for this. The regression saw the
hand-over on Android only. On iOS, a list with no `nestedScroll` modifier is outside Kuikly's
coordinator, which acts only on a declared priority
(`KRScrollView+NestedScroll.m:97-122` creates it only when a priority is set;
`NestedScrollCoordinator.mm:448-455`), so what happens mid-gesture there is UIKit's own. On
the web, browsers latch a scroll gesture to the element it began on.

**Upstreamable.** Yes, as an option; upstream may prefer SELF_FIRST's hand-over by default.

## 34. Image views load at their on-screen pixel size — iOS

**Files** · `core-render-ios/Extension/Category/UIView+KRVisibility.{h,m}` (new) ·
`Extension/Components/KRImageView.{h,m}` · `Extension/Category/UIView+CSS.m`
(`setCss_transform:`) · `Extension/Modules/KRMemoryCacheModule.m`
**Driven by** · Ronaq's image pipeline work (owner, 2026-09-24: 「上面提到的那些都要解决」);
Ronaq `docs/design/image-pipeline.md` §4.2.1, gap G-1 of `docs/research/image-pipeline-gap-2026-09-24.md`
**Date** · 2026-09-24

**What upstream does.** `KRImageView` asks the host's image handler for a picture the moment
`src` is set — usually before the view has a frame — and every other image setter (tint,
colour filter, blur, cap insets) asks again while no picture is held
(`KRImageView.m` `setCss_*`). A handler cannot know how large the picture will be drawn, so a
host that wants to decode at display size has nothing to size by; and `bounds` would not be
enough anyway, because an ancestor's scale transform (Compose `Modifier.scale` is a
`graphicsLayer` transform) enlarges the pixels a view covers without changing its bounds.

**The change.**

- **Load when sized.** `-setImageWithSrc:`, the one path every loader of the view goes
  through, records the source while the view's bounds are empty and loads it from
  `-layoutSubviews` once they are not. Layout runs after Kuikly's frame setter has restored
  the view's transform (`setCss_frame:` resets it, sets the frame, applies it again) and in
  the same Core Animation transaction, so a picture the handler has in memory still appears
  in the pass the view was bound. Android's renderer already waits for a frame
  (`KRImageView.kt` `setSrcLazyTask`).
- **`kr_requestedPixelSize`**: the pixels the current load was issued for — the new
  `-[UIView kr_displayPixelSize]` (bounds × screen scale × the scale of the view's own and
  every ancestor's transform, each axis clamped to at least 1 so a view that mounts shrunk
  for an entrance is not sized at its smallest) — or zero for a load without a size. A
  handler reads it; the view keeps it with a `KRImageRefreshCache` entry.
- **Upgrade, never downgrade.** The view asks again, keeping its current picture, when it
  now covers more than an eighth more pixels than its load was issued for: on a size change
  (layout), on `didMoveToWindow`, and on a new coalesced *geometry* notice that
  `setCss_transform:` posts whenever it sets an enlarging transform.
- **Loads without a size.** `kr_loadsWithoutSize` exempts a view that never gets a frame —
  `KRMemoryCacheModule` sets it on its off-screen loader, which Compose `imageResource` and
  Canvas `drawImage` read. `kr_needsSourcePixels` is YES while the image is stretched by cap
  insets or drawn as a nine-patch, whose insets are measured in the image's own pixels
  (Android's renderer excludes the same views from resizing, `needResize`). And a view that is
  in a window but still has no size 0.25 s after its source arrived — a wrap-content image,
  sized by the resolution its picture reports — loads without one rather than never.
- **`UIView (KRVisibility)`**: `kr_displayPixelSize`, and a weak observer registry with
  coalesced notices (`kr_addViewTreeObserver:`, `kr_noteViewTreeChange:`, delivered at most
  once per main run-loop turn). This section adds the geometry notice; the visibility notice
  and predicate follow in the next section.

Nothing here names an image library: the handler still decides what to load and how.

**Verified.** Ronaq's hosted iOS unit bundle, `KRImageViewSizingTests` (10 tests: src before a
frame waits; `src` + `capInsets` and `src` + `tintColor` before a frame issue one load after
layout; an exempt view loads at once; an enlarging ancestor scale is counted and a shrinking
one is not; growth past a step re-asks and small growth and shrinking do not; an enlarging
`transform` prop re-asks on the next turn; a view with no size loads after the grace; a
recycled view keeps its issued size). All 10 fail on `bb4c2251` and pass here
(`scripts/ios-unit-tests.sh`, iPhone 17 simulator). No device run yet.

**Upstreamable.** Yes: load-when-sized and the display size are general; the geometry notice
could become a documented hook.

## 35. Effective visibility, the `occluded` prop, and a content-view hook for image views — iOS, Android, Compose

**Files** · iOS `Extension/Category/UIView+KRVisibility.{h,m}` (predicate, `css_occluded`) ·
`Extension/Category/UIView+CSS.m` (`setCss_visibility:`, `setCss_opacity:`) ·
`Extension/Components/KRScrollView.m` (`setContentOffset:`) · `Extension/Components/KRImageView.{h,m}`
(`kr_presentContentView:posterImage:`, `kr_contentView`) · Android
`expand/visibility/KRVisibility.kt` (new) + test `expand/visibility/KRVisibilityTest.kt` (new) ·
`const/KRConst.kt` (`OCCLUDED`) · `css/ktx/KRCSSViewExtension.kt` (`occluded`, notices on
`visibility`/`opacity`) · `expand/component/list/KRRecyclerView.kt` (notice on scroll) · Compose
`extension/ModifierOccluded.kt` (new)
**Driven by** · Ronaq's image pipeline work (owner, 2026-09-24); Ronaq
`docs/design/image-pipeline.md` §4.2.5, §4.4; gaps G-3, G-6, G-25 of the 2026-09-24 audit
**Date** · 2026-09-24

**What upstream does.** Nothing tells a component whether it can be seen. Kuikly hides a lazy
list's reused slot on the slot's ROOT (`SubcomposeLayoutEx.kt:62-93`), composes items beyond the
viewport without hiding them (`LazyDsl.kt:338,395`), and an app that keeps several pages composed
has no way to say which of them are covered. An animated component checking only itself (UIKit's
`hidden`, Android's `visibility`) keeps playing in all those places. And `KRImageView` can only
show a `UIImage`: a loader that advances frames itself must go through `-setImage:`, which fires
`loadSuccess`/`loadResolution` and redoes tint, filter and blur for every frame.

**The change.**

- **One predicate, both platforms.** A view is effectively visible when it is in a window (iOS) /
  attached (Android), part of it lies inside the window (iOS: its bounds converted to the window;
  Android: `getGlobalVisibleRect`), and neither it nor any ancestor is hidden / not `VISIBLE`, at
  alpha 0.01 or less, or `occluded`. iOS `-[UIView kr_isEffectivelyVisible]`, Android
  `KRVisibility.isEffectivelyVisible(view)` over a view-free `isEffectivelyVisible(attached,
  insideWindow, chain)` that the JVM test exercises.
- **`occluded`**, a generic common prop (1/0): the subtree is laid out and attached but not on
  the glass. Nothing about layout or drawing changes; it is reset on reuse like every common prop.
  Compose: `Modifier.occluded(Boolean)` over `setProp`. The web renderer ignores unknown common
  props (`KuiklyRenderCSSKTX.kt` `setCommonProp` looks the key up in `propHandlers` and returns
  false; nothing reaches the DOM), so it needs no change.
- **Notices.** The `visibility`, `opacity` (when it crosses 0.01) and `occluded` props and a list
  scroll post a *visibility* notice, coalesced to one delivery per main-looper / run-loop turn
  (iOS `UIView kr_noteViewTreeChange:`, §34; Android `KRVisibility.noteChange`). A component that
  animates re-evaluates the predicate when it hears one; window changes need none (UIKit sends
  `didMoveToWindow`, Android `onAttachedToWindow`/`onDetachedFromWindow`).
- **iOS content-view hook.** `-[KRImageView kr_presentContentView:posterImage:]` shows a view the
  loader animates as the image view's only content subview, under its corner clip and gradient
  mask, following its content mode; `loadSuccess` and `loadResolution` fire once with the poster.
  It answers NO, changing nothing, when the view applies processing only an image can carry
  (tint, colour filter, blur, cap insets, nine-patch) or loads without a size. The content goes on
  a new `src`, on any image bound through the view, and on reuse; it is never put in the refresh
  cache, so a recycled row asks its loader again rather than showing a frozen poster.

No image library is named: which views animate, and how, is the host's.

**Verified.** Ronaq's iOS unit bundle: `KRVisibilityTests` (7: on screen, not in a window, hidden,
transparent and occluded ancestors, reset on reuse, outside the window's bounds, one coalesced
notice, no notice for an opacity change that stays visible, a scroll's notice) and
`KRImageViewContentHookTests` (5: events once with the poster's size, refusals, removal on a new
source, a still and reuse, reuse asks the loader again, content mode followed), plus Ronaq's host
tests that play animated content through the hook. Android: `:KuiklyUI:core-render-android:testDebugUnitTest`,
`KRVisibilityTest` (5). The Android wiring into image and animation views is Ronaq's TASK-A4 and
is not in this section. No device run yet.

**Upstreamable.** Yes: the predicate, the notices and `occluded` are general; the content-view hook
is a small, optional extension of the image component.

## 36. base64 images decode at the size their view covers — iOS

**Files** · `core-render-ios/Extension/Components/KRImageView.{h,m}` (`p_setBase64Image:`,
`+kr_decodeImageData:pixelSize:fill:`, the upgrade path)
**Driven by** · Ronaq's image pipeline work (owner, 2026-09-24); Ronaq `docs/design/image-pipeline.md`
§4.2.7, gap G-12 of the 2026-09-24 audit
**Date** · 2026-09-24

**What upstream does.** A base64 source is decoded whole with `+[UIImage imageWithData:]` —
lazily, so the pixels are produced at first draw on the main thread — and the decoded image
replaces the base64 text in the memory-cache module under the same key, so every later view
of it gets that one picture whatever its size.

**The change.** With §34's load-when-sized, the view knows the pixels it covers when the base64
branch runs. It decodes with `CGImageSourceCreateThumbnailAtIndex` on the existing background
queue — the largest size that fits (aspect fit) or the smallest that covers (aspect fill,
stretch), EXIF orientation applied, never larger than the source, decoded immediately — and
caches the result under the base64 key plus that size (`<key>#<w>x<h>`, `f` for fill), so a
later, larger view decodes its own; the base64 text stays under its own key. A view with no
size (the memory-cache module's, a cap-inset view) or a natural-size content mode decodes the
whole image, as before, under the plain key. A view that grows past a step asks again (§34's
upgrade now covers base64). The decode is public as `+kr_decodeImageData:pixelSize:fill:`.

**Verified.** Ronaq's iOS unit bundle, `RonaqLocalImageTests` `testBase64IsDecodedToTheBox`
(cover, fit, whole, never upscaled, EXIF-rotated). The module path itself needs a render view
with its memory-cache module and is checked on the device. No device run yet.

**Upstreamable.** Yes.

## 37. Image views give back a load nobody can see; web images decode off the main thread — iOS, web

**Files** · `core-render-ios/Extension/BridgeProtocol/KuiklyRenderBridge.h`
(`-hr_cancelImageLoadForImageView:`), `core-render-ios/Extension/Components/KRImageView.m`
(`-didMoveToWindow`, `-setCss_src:`, the abandon and re-ask methods),
`core-render-web/base/src/jsMain/kotlin/com/tencent/kuikly/core/render/web/expand/components/KRImageView.kt`
**Driven by** · Ronaq's image pipeline work (owner, 2026-09-24); Ronaq `docs/design/image-pipeline.md`
§4.2.8 and §4.14, gaps G-10 and G-29 of the 2026-09-24 audit
**Date** · 2026-09-24

**What upstream does.** On iOS, an image view hands its URL to the expand handler and never
speaks to it again unless the source changes; the only cancel in the protocol is a nil URL,
which also clears the picture. A view that scrolls out of a list, or a page that closes,
leaves its loads running: they download and decode into the handler's cache for a view that
is gone. A view cleared for reuse (source set to nil) says nothing either, so its old load
can still arrive — over a picture the refresh cache has since supplied. On the web, the
`<img>` decodes on the main thread at first paint.

**The change.**
- A new optional expand-protocol method, `- (BOOL)hr_cancelImageLoadForImageView:`, asks the
  handler to drop the load a view is waiting for without touching what it shows; it answers
  YES when a load was outstanding. It is never called from `-dealloc` — a handler that must
  let go of a freed view ties its hold to the view's lifetime instead (an associated object),
  because forming a weak reference to a deallocating view crashes.
- `KRImageView` tracks whether a handler accepted a source and has not delivered a picture
  for it (cleared by any picture bound, by animated content presented through §35's hook,
  and by a matched completion of the block forms). When it leaves its window with such a
  load, it gives the load back a main-queue turn later — a view moved between parents in
  one pass is back in a window by then and keeps it. When the handler answers YES, the view
  asks again for its source on its return, at the size it covers then, keeping any picture
  it already shows (an upgrade in flight is asked for again the same way). When the handler
  answers NO (the load failed, say), nothing is re-asked: moving a view is not a retry.
- Changing the source to a different one (including nil, as reuse does) gives the old
  source's load back first.
- The web `KRImageView` sets `decoding="async"` on its `<img>`, before any `src`.
  `loading="lazy"` is deliberately not set: a pager composes neighbouring pages off screen,
  and lazy loading would make their pictures pop in during a swipe.

Handlers that do not implement the new method behave as before: loads run to completion.
On macOS the compat layer delivers `didMoveToWindow`, so the same path applies there.

**Verified.** Ronaq's iOS unit bundle, `KRImageViewAbandonTests` (11 cases): leaving the
window gives the load back; returning asks again at the current size; a move between parents
in one pass keeps it; a delivered picture, or a handler with nothing outstanding, means no
cancel and no re-ask; an upgrade given back keeps the picture and is asked for again;
clearing the source gives its load back; and end to end with Ronaq's handler, a detached
view's download is cancelled and a returning view's picture arrives. Web: Ronaq's Playwright
suite (`e2e/img-decoding.spec.ts`) on Chromium and WebKit. No device run yet.

**Upstreamable.** Yes.

## 38. Android: the renderer's blur cache answers memory pressure

**Files** · `core-render-android/.../KuiklyRenderMemory.kt` (new) ·
`core-render-android/.../expand/component/blur/CachedImageBlur.kt` (`evictAll`, `sizeBytes`)
**Driven by** · Ronaq's image pipeline work (owner, 2026-09-24: every gap of the audit is to be
closed); Ronaq `docs/design/image-pipeline.md` §4.8, gap G-16 of the 2026-09-24 audit
**Date** · 2026-09-25

**What the fork did.** `CachedImageBlur` (a Ronaq addition, "Source image blur reuse",
2026-09-20: the room's blurred wallpaper) keeps up to 2 MiB of blurred bitmaps in an `LruCache`. Nothing outside it
could empty that cache, so it held its bitmaps through every `onTrimMemory`, even with the app
in the background.

**The change.** `KuiklyRenderMemory.onTrimMemory(level)`, a public entry a host calls from its
application's `onTrimMemory` (and from `onLowMemory`), empties the renderer's own bitmap caches
— today the blur cache — at every level, the rule image libraries apply to their evictable
entries. Eviction never recycles: a view that shows a blurred drawable keeps it, and the bitmap
goes when the last view lets go. `cachedBitmapBytes()` reports what the caches hold, for a
host's diagnostics. No upstream file changes.

**Verified.** Ronaq's Android host calls it next to Fresco's trim; the device check is
`am send-trim-memory` with the host's `ronaq-image` stats line (Ronaq TASK-A1). No JVM test: the
cache is an `android.util.LruCache`, which the fork's JVM tests cannot run without an Android
runtime, and the entry has no decision to test.

**Upstreamable.** The blur cache is Ronaq's; the entry point itself is general.

## 39. Android: an image view cancels what it no longer wants and gives back what it was lent

**Files** · `core-render-android/.../adapter/KRImageRequest.kt` (new) ·
`.../expand/component/image/KRDrawableHolds.kt` (new) + test `KRDrawableHoldsTest.kt` (new) ·
upstream `adapter/IKRImageAdapter.kt` (`fetchDrawableForView`, `releaseDrawable`) ·
upstream `expand/component/image/KRImageLoader.kt` (`fetchImageForView`, `releaseDrawable`) ·
upstream `expand/component/KRImageView.kt` (the load handle, the holds, `KRWrapperImageView`
destroying its inner views)
**Driven by** · Ronaq's image pipeline work (owner, 2026-09-24); Ronaq `docs/design/image-pipeline.md`
§4.9, gaps G-17 and G-19 of the 2026-09-24 audit
**Date** · 2026-09-25

**What upstream does.** `IKRImageAdapter.fetchDrawable` hands a drawable to a callback and that is
the whole conversation: the view cannot cancel a load (a row scrolled away still downloads and
decodes), and the adapter never learns when the view is done with a drawable. An adapter over an
image library whose bitmaps are reference-counted and pooled (Fresco) therefore has to copy every
still out of the library — the library's bitmap may be reused for another picture the moment its
reference closes — so each picture exists twice, once outside the library's budget and trim.

**The change.**

- `IKRImageAdapter.fetchDrawableForView(option, params, callback): KRImageRequest?` — a load for
  an image view, with a handle it cancels (`KRImageRequest.cancel()`); after a cancel the adapter
  delivers nothing. `releaseDrawable(drawable)` — the view no longer draws or reads a drawable it
  received there; called once per drawable, on the main thread. Both default to today's
  behaviour (the plain fetch, no handle; release does nothing), so an adapter that implements
  neither is unaffected. `KRImageLoader` forwards both.
- `KRImageView` uses them for every non-base64 source. It cancels on a new `src`, a reset, its
  destruction, and when it leaves its window before the picture came — a main-looper turn later,
  so a view moved between parents in one pass keeps its load — and asks again when it returns.
  A result that arrives for a load it no longer wants goes straight back. Results reach the main
  thread through the main looper rather than `View.post`, which parks a runnable for a view out of
  the window and would never give its drawable back.
- **When a drawable goes back** (`KRDrawableHolds`, view-free): not while the view keeps it as the
  source it re-tints and re-blurs from; not while what it draws was made from it — the drawable, a
  tint or colour-filter copy (`constantState.newDrawable()` shares the bitmap), a nine-patch built
  over its bitmap, or a blur that fell back to its input; not while the blur task reads it off the
  main thread. Two frames after the last of those (`Choreographer`), because the render thread may
  still be drawing the frame recorded before the view let go; then exactly once. A drawable the
  view was not lent — a base64 or memory-cache-module picture — is never given back.
- On destruction the view draws nothing lent from then on and lets everything go.
  `KRWrapperImageView` destroys its inner image and placeholder views, which are not render nodes
  and were never destroyed by anyone.

The base64 path and `KRMemoryCacheModule.cacheImage` keep the plain fetch: their drawables live
in a module map for the page's life.

**Verified.** `:KuiklyUI:core-render-android:testDebugUnitTest`, `KRDrawableHoldsTest` (11): a
replaced picture goes back two frames later and not before; the blur task holds it; a blur that
finishes after the view moved on gives the old picture back; destruction gives everything back;
never twice; a tint copy replaced by a new tint keeps it; a nine-patch holds it until a new
source; the old derivative stays drawn until the new source's blur arrives; a stale result goes
back at once; a drawable the view was not lent is never given back; held again before the frames
ran means kept. The same suite against a rule that gives a picture back as soon as the view stops
keeping it (no frames, no task hold) fails 5 of the 11. Ronaq's host implements both entries over
Fresco (TASK-A2); the device checks (fast scroll with logcat free of recycled-bitmap errors, the
blurred room background entered and left repeatedly) are Ronaq's device phase.

**Upstreamable.** Yes: both entries are defaulted and vendor-neutral.

## 40. Android: an image view asks for the pixels it covers, and for the source's only when it must

**Files** · `core-render-android/.../expand/component/image/KRImagePixelSize.kt` (new) + test
`KRImagePixelSizeTest.kt` (new) · upstream `css/animation/KRCSSAnimation.kt`
(`KRCSSTransform.applyTransform` posts a geometry notice) · upstream
`expand/component/KRImageView.kt` (`createImageLoadOption`, the upgrade, base64 keys)
**Driven by** · Ronaq's image pipeline work (owner, 2026-09-24); Ronaq `docs/design/image-pipeline.md`
§4.10 and §4.2.1's rule, gaps G-18 and G-27 of the 2026-09-24 audit, design review 1 findings 7
and 8
**Date** · 2026-09-25

**What upstream does.** `createImageLoadOption` asks for the view's frame in pixels. A frame
excludes the scale of an ancestor's transform (`Modifier.scale` is a view's `scaleX`/`scaleY`), so
a picture under an enlarging ancestor is decoded smaller than it is drawn — the seat headwear under
`scale(1/0.7)` got 168 px for 240 on screen. The request is never re-asked when the view grows.
`needResize` is false for a nine-patch or cap-inset view — whose insets are in source pixels — but
also whenever a `loadResolution` listener is set, which every Compose image sets, so an adapter
honouring it decoded every Compose picture whole. A base64 picture decoded for one view replaces
the base64 text in the memory-cache module, so every later view of it gets that one decode.

**The change.**

- The request size is the frame times the product of the scale magnitudes of the view and every
  ancestor, **held at 1 or more per axis** (`KRImagePixelSize`): a transform that shrinks is usually
  the first frame of an entrance, and a decode taken then would be drawn upscaled afterwards.
- A view whose covered size grows by **more than one eighth** in either dimension asks again,
  keeping its picture until the larger one arrives — checked when its frame is set, when it is
  attached (ancestors attached late), and on the coalesced *geometry* notice
  (`KRVisibility.CHANGE_GEOMETRY`, §35) that `KRCSSTransform.applyTransform` now posts whenever it
  applies an enlarging scale. Only views with a sized load listen, and only while attached. Never
  smaller.
- `needResize` is false only for a nine-patch or cap-inset view. A view that turns into one after a
  sized load (its `capInsets`, `dotNineImage` or `resize` arrived after its frame) reloads at the
  source's pixels. The `loadResolution` term is gone: the resolution reported is the decoded
  picture's, proportional to the source — what Ronaq's iOS renderer reports as well (§34).
- A base64 picture decoded at a size is kept under its key plus that size (`<key>#<w>x<h>`); the
  base64 text stays under the key, so a larger view decodes its own (the iOS twin is §36).

**Verified.** `:KuiklyUI:core-render-android:testDebugUnitTest`, `KRImagePixelSizeTest` (5): an
enlarging ancestor counted (168 → 240), scales multiply along the chain and a mirror is not a
shrink, a shrinking transform held at 1, the covered size rounded up and never below the frame, an
eighth as the step and never downwards. The wiring into the view and the transform notice are
checked on a device (Ronaq TASK-A3: seat headwear sharper at 1/0.7, bundled art at request size).

**Upstreamable.** Yes; the `loadResolution` change is a behaviour change an upstream reviewer should
weigh (it favours memory over reporting the source's resolution).

## 41. Android: an animated picture stops while it cannot be seen

**Files** · `core-render-android/.../expand/visibility/KRUnseenPause.kt` (new) + test
`KRUnseenPauseTest.kt` (new) · `.../expand/visibility/KRVisibility.kt` (§35's file:
`visibleOrUnknown`) · upstream `expand/component/KRImageView.kt` (observes the notices while it
shows an animatable)
**Driven by** · Ronaq's image pipeline work (owner, 2026-09-24); Ronaq `docs/design/image-pipeline.md`
§4.4, AC-7, INV-5..7, gap G-25 of the 2026-09-24 audit
**Date** · 2026-09-25

**What upstream does.** An image view starts any `Animatable` it is given and stops it only on a
new source, a reset or its destruction. Android draws views under an opaque overlay and views
placed outside the window, so an animated picture on a covered tab page or in a lazy list's
off-screen item keeps advancing and decoding frames; only a detached or `GONE` view stops being
drawn.

**The change.**

- `KRUnseenPause`, view-free: a looping animation whose view is not effectively visible (§35's
  predicate) is paused, and resumed when visible again — only if the rule paused it; one that
  stopped on its own stays stopped; a one-shot is never paused (the caller says which); an unknown
  answer changes nothing.
- `KRVisibility.visibleOrUnknown(view)`: the predicate, or null while the view is attached but not
  laid out (it cannot be placed against the window yet), false when detached.
- `KRImageView` listens to §35's notices while it shows an `Animatable` (and, from §40, while it
  has a sized load) and applies the rule: on a notice, a turn after it is given an animatable or
  attached (after that pass's layout), and when it leaves the window. Its own attachment is tracked
  from its callbacks, because `isAttachedToWindow` still answers true inside
  `onDetachedFromWindow`. An image library's animated drawable that is not drawn frees its
  prepared frames on its own schedule (Fresco: two seconds).

The same rule is public for a host's own animated views (Ronaq's `RonaqAnimationView` host uses it
for SVGA, Lottie, animated WebP/GIF and VAP).

**Verified.** `:KuiklyUI:core-render-android:testDebugUnitTest`, `KRUnseenPauseTest` (6): pause
and resume, a one-shot never paused, a self-stopped animation not restarted, unknown changes
nothing, repeated notices pause and resume once, new content forgets the pause. The device checks
(Perfetto/gfxinfo: no animated-drawable draws from a covered page; no ticks in hidden slots) are
Ronaq's device phase.

**Upstreamable.** Yes.

## 42. iOS: content the renderer moves is re-checked for visibility; a pulse posts geometry once

**Files** · upstream `core-render-ios/Extension/Category/UIView+CSS.m` (`setCss_transform:`,
`setCss_frame:`)
**Driven by** · Ronaq's iOS image pipeline re-audit (owner, 2026-09-25: 「ios imagepipeline也要继续研究和实现啊」);
Ronaq `docs/design/image-pipeline.md` §17 (re-audit D4, D6), INV-23
**Date** · 2026-09-25

**What §34/§35 did.** The coalesced view-tree notice carried *visibility* for `visibility`,
`opacity` crossing 0.01, `occluded` and a scroll, and *geometry* for every transform whose scale
is above 1.

**What was wrong.**

- A view moved by its layer's translation — a pager page slid by `graphicsLayer.translationX`, an
  entrance banner — or by a frame the renderer sets goes on or off the glass with no notice, so a
  host's player that paused while it was off screen stayed paused after it arrived (and one that
  left kept playing), until some unrelated notice came.
- A pulse that returns to the same scale above 1 every beat (a gift panel's beat, a heart) posted a
  geometry notice on every frame of every beat, and every image view under any composed page
  re-measured itself on each.

**The change.**

- `setCss_transform:` posts *visibility* whenever it sets a transform, and *geometry* only when the
  view's scale is larger than any it has had since its transform was last reset (kept per view,
  cleared with the transform).
- `setCss_frame:` posts *visibility* when the frame it sets differs from the one before.

Both still coalesce to one delivery per main run-loop turn. An observer that only cares about
geometry (the image view's upgrade check) ignores the visibility bit at the cost of one call.

**Verified.** Ronaq's hosted iOS unit bundle: `KRVisibilityTests` — a transform and a changed frame
post a visibility notice, the same frame again posts nothing, six 1.3 beats post one geometry
notice and a new largest scale posts another (both red before: 0 notices, and 6); Ronaq's
`RonaqMovedContentTests` — a looping picture presented off the glass plays when a translation brings
its page on and stops when it leaves, and one moved by layout stops and plays again (red before).

**Upstreamable.** Yes, with §34/§35.

## 43. Android: moved content is re-checked for visibility, a pulse posts geometry once, and an image view keeps what it shows

**Files** · `core-render-android/.../expand/visibility/KRVisibility.kt` (§35's file: `noteTransform`,
`forgetTransform`) · `core-render-android/.../expand/component/image/KRImageSizing.kt` (new) + tests
`KRImageSizingTest.kt`, `css/animation/KRCSSTransformNoticeTest.kt` (new) · upstream
`css/animation/KRCSSAnimation.kt` (`KRCSSTransform.applyTransform`, `resetTransform`) · upstream
`css/ktx/KRCSSViewExtension.kt` (the `frame` prop) · upstream `expand/component/KRImageView.kt` (the
upgrade, the failure report, the cancel) · upstream `build.2.1.21.gradle.kts` (`testOptions`)
**Driven by** · Ronaq's image pipeline, review 2 of the Android tasks (owner, 2026-09-24 and
2026-09-25: 「上面提到的那些都要解决」); Ronaq `docs/design/image-pipeline.md` §4.4, §4.10, INV-6, INV-13,
INV-23, AC-2, AC-21 — the Android twin of §42
**Date** · 2026-09-25

**What §35/§40/§41 did.** The coalesced notice carried *visibility* for `visibility`, `opacity`,
`occluded` and a list's scroll, and *geometry* for every transform whose scale is above 1. An image
view asked again whenever it covered an eighth more pixels than its last request, and reported any
failed load.

**What was wrong.**

- A view moved by its transform's translation — a pager page slid by `graphicsLayer.translationX`
  (Ronaq's VIP centre), an entrance — or by a frame the renderer sets went on or off the glass with
  no notice. An animated picture bound while off screen was paused by §41 and stayed frozen on its
  first frame after the swipe brought it on; a looping VAP there was released and stayed blank.
  Before §41 nothing paused, so this was new.
- A pulse to the same scale above 1 (a gift panel's beat, a heart) posted a geometry notice on every
  frame, and every image view with a sized load walked its ancestors on each.
- An animated picture was upgraded like a still: the larger request is a new cache entry whose
  frames are the file's size again (an image library does not resize animated frames), so the clip
  restarted from its first frame — a one-shot replayed — and its frames were held twice.
- A failed upgrade or re-ask fired `loadFailure` over the picture of the same source the view
  already showed; Ronaq's VIP tiles then swap a good picture for ⊘.
- An upgrade cancelled because the view left its window kept its larger size as "asked for", so on
  its return the view compared against a size it never got and never asked again.

**The change.**

- `KRCSSTransform.applyTransform` posts *visibility* for every transform it applies, and *geometry*
  only when the view's scale exceeds the largest it has had since its transform was reset
  (`KRVisibility.noteTransform`, kept per view in a weak map, cleared by `resetTransform` through
  `forgetTransform`).
- The `frame` prop posts *visibility* when the frame it sets differs from the one before.
- `KRImageView` keeps what it asked for against what it shows in `KRImageSizing` (view-free): it never
  upgrades an animated picture; a failed load over a picture of the same source keeps the picture
  and reports nothing; a load cancelled before it arrived puts the view back on the size it shows.
- The module's JVM tests run over the mockable android.jar with default values
  (`unitTests.isReturnDefaultValues`), so a test can drive `KRCSSTransform` on a plain `View`.

Every notice still coalesces to one delivery per main-looper turn.

**Verified.** `:KuiklyUI:core-render-android:testDebugUnitTest`: `KRCSSTransformNoticeTest` (4) — a
page slid off and back by a translation posts a visibility notice each time, six beats to 1.3 post one
geometry notice and a new largest scale another, a reset starts the history again, a shrink is never
geometry; red before the change (no visibility notice; six geometry notices). `KRImageSizingTest` (8)
— the growth step, never for an animated picture, a cancelled upgrade re-asked, a first load cancelled
leaves nothing to upgrade, a failed upgrade not retried until the view grows further, unsized loads
never upgrade, a failure over a picture not reported, a reset. The swipe on a device (a preview that
moves after it lands) is Ronaq's device phase.

**Upstreamable.** Yes, with §35/§40/§41.

## 44. iOS: an image view keeps the picture a re-ask fails over, and processing set over content shows

**Files** · upstream `core-render-ios/Extension/Components/KRImageView.m`
(`p_handleImageLoadCompletion:`, `setCss_tintColor:`, `setCss_colorFilter:`, `setCss_blurRadius:`,
`setCss_capInsets:`, a `setCss_dotNineImage:` setter)
**Driven by** · Ronaq's image pipeline, review 2 of the iOS tasks (owner, 2026-09-25:
「ios imagepipeline也要继续研究和实现啊」); Ronaq `docs/design/image-pipeline.md` §4.2.1, §4.2.5, AC-22,
INV-24 — the iOS twin of §43's failure rule
**Date** · 2026-09-25

**What §34/§35/§37 did.** A view asks its loader again, keeping its picture, when it grows past a
step or returns to a window after giving its load back; a loader may show an animated picture as
content over the view (`-kr_presentContentView:posterImage:`), refused when the view carries a tint,
a colour filter, a blur, cap insets or a nine-patch at that moment. Since Ronaq's loader reports
failures (its §17 D5), a failed load fires `loadFailure`.

**What was wrong.**

- A re-ask that failed — an upgrade whose larger picture could not be fetched — fired `loadFailure`
  over the picture of the same source the view still showed; Ronaq's VIP tiles then replace a good
  tile with ⊘.
- A tint, a colour filter or a blur set AFTER content was presented was applied to the view's image
  under the content, whose frames are not processed: invisible. Cap insets or a nine-patch set after
  a sized load stretched a picture decoded at display size by insets in the source's pixels (and
  content cannot be stretched at all).

**The change.**

- A failed load while the view shows a picture of its source (`_originImage`) is not reported and the
  picture stays. A first load (no picture yet) is reported as before.
- Setting a tint, a colour filter or a blur while content is shown removes the content; the poster,
  already the view's `_originImage`, shows processed as a still — what the loader shows a view that
  has the processing from the start.
- Setting cap insets or `dotNineImage` on a view that holds a sized picture or content asks the loader
  again at the source's pixels (no size), keeping what it shows until they arrive. `dotNineImage`
  gains a setter for it (it had none, so a late change applied only to the next picture).

**Verified.** Ronaq's hosted iOS unit bundle: `RonaqImageFailureTests` — an upgrade whose larger
picture fails keeps the picture and fires no `loadFailure` (red before: 1); `KRImageViewContentHookTests`
— a tint, a colour filter and a blur set over presented content remove it and show the processed
poster, cap insets set after a sized load ask again without a size (red before: the content stayed,
no second request).

**Upstreamable.** Yes, with §34/§35/§37.

## 45. Pagers say where a released drag is going, and images can wait for their page

**Files** · `compose/.../foundation/pager/PagerState.kt` (`settleTargetPage`) ·
`compose/.../coil3/AsyncImagePainter.kt` (`LocalAsyncImageLoading`, `deferredImageSource`) · tests
`compose/src/commonTest/.../foundation/pager/SettleTargetPageTest.kt`,
`compose/src/commonTest/.../coil3/DeferredImageSourceTest.kt` (new)
**Driven by** · the Ronaq owner's pager ruling of 2026-09-25 (「好的，按建议做」: a pager keeps its
neighbour pages built, as the native ViewPager's default `offscreenPageLimit` does, and a neighbour
makes no data request, starts no animation and loads no heavy image until it is the current page);
Ronaq `docs/design/load-more.md` Part B, `docs/issue/pager-neighbour-pages.md`
**Date** · 2026-09-25
**Numbered** · 34 on the fork branch `load-more`; 45 since the integration of 2026-09-26, where the
`image-pipeline` branch keeps 34 to 44

**What.** Two read-only capabilities. Neither changes what any existing caller sees.

- **`PagerState.settleTargetPage: Int`.** The page a released drag is settling to, from the moment
  the finger lifts until the snap state is cleared; -1 otherwise. `kuiklyWillDragEnd` already
  decided that page and kept it in `snapTargetRelocatedPage`, an internal plain field (relocated
  by key when the item set moves under a settle). The field is now snapshot state and the getter
  is public, so a composition, a `derivedStateOf` or a `snapshotFlow` can follow it. An animated
  programmatic scroll (`animateScrollToPage`) starts its snap without a target and leaves it at -1,
  as before.
- **`LocalAsyncImageLoading: ProvidableCompositionLocal<Boolean>`**, default `true`. While a
  subtree provides `false`, `rememberAsyncImagePainter` gives the painter a null source for an
  `http(s)` model (`deferredImageSource`), so no request goes out and the painter shows its
  fallback, as a null model always has. Bundled (`assets://`) and inline (`data:`) sources are
  untouched. When the local turns `true` the painter's `remember` key changes and the load starts.

**Why.** Ronaq's Home and Moments pagers keep their neighbour pages built so the first swipe does
not wait for a page to be composed (Android's Compose root handles MOVE synchronously). A
ViewPager's window is centred on `mCurItem`, which is the release target from the finger's lift
(`ViewPager.setCurrentItemInternal`), and a drag that catches a settle populates at once
(`ViewPager.java:2125-2130`). This pager has the same fact but did not publish it: upstream
Compose's `targetPage` answers it, yet reads `isScrollInProgress`, which this renderer can leave
set after a native settle (Ronaq `HomeScreen.kt`'s banner ticker note, measured 2026-09-02), and
`settledPage` reads the same flag. Without the release target, a second swipe caught before the
first settle ends dragged in a page that had not been built (Ronaq design review finding F2).

The image local is the "no heavy image" half of the ruling at the one place every image passes,
instead of at each call site, where the next image added would miss it.

**Reference.** androidx `ViewPager` 1.0.0: `setCurrentItemInternal`, `populate()` deferred to the
settle's end (`:1106-1114`), and populated when a drag catches the settle (`:2125-2130`); the
Ronaq reference client `lingoandroid` `PartyFragment.kt:104-107` (`BEHAVIOR_RESUME_ONLY_CURRENT_FRAGMENT`).

**Verified.** `:KuiklyUI:compose:testDebugUnitTest`: `SettleTargetPageTest` (no target at rest; set
at the snap's start and cleared with the snap; a read registers a snapshot read, which failed with
the field left a plain `var`), `DeferredImageSourceTest` (remote held while off, bundled and inline
kept, everything passes when on). The Ronaq gate compiles the module for Android, JS and iOS. The
device behaviour is measured by Ronaq's `scripts/moments-swipe-probe.mjs` in its verification phase.

**Upstreamable.** Yes. `settleTargetPage` is a narrower `targetPage` that does not depend on
`isScrollInProgress`; the local is a general deferral hook for lazily shown content.

**Correction (2026-09-27).** "`kuiklyWillDragEnd` already decided that page" holds on Android and
iOS only. The H5 pager snaps a released drag itself and fires no `willDragEnd`
(`core-render-web/.../list/H5ListPagingHelper.kt:443-447`), so on the web `settleTargetPage` stays -1
through a settle; Ronaq times the web settle by its own clock instead (`PagerPages.kt`
`WEB_SNAP_MS`, its design's DELTA-PN-1).

## 46. Scrollers count the drags they begin

**Files** · `compose/.../gestures/KuiklyScrollableState.kt` (`dragCount`, `kuiklyOnDragBegin`) ·
`compose/.../scroller/ScrollableStateExtensions.kt` (`ScrollableState.dragsBegun`, the dispatch) ·
`compose/.../ui/layout/SubcomposeLayout.kt` (the `dragBegin` handler, now for every scroller) ·
test `compose/src/commonTest/.../gestures/DragsBegunTest.kt` (new)
**Driven by** · the Ronaq owner's paging ruling of 2026-09-25 (「任何页面的加载更多都不应该存在这种情况」: a
list never asks for page after page by itself) and the implementation review of Ronaq's paging
trigger that day (finding NC-F1: the momentum of the gesture that asked a page asked the next one
after it landed); Ronaq `docs/design/load-more.md` §5.2, §5.5
**Date** · 2026-09-25
**Numbered** · 35 on the fork branch `load-more`; 46 since the integration of 2026-09-26, where the
`image-pipeline` branch keeps 34 to 44

**What.** One read-only capability. Nothing existing reads it, and no scroller behaves differently.

- **`ScrollableState.dragsBegun: Int`**, public, snapshot state: how many drag gestures the native
  scroller behind a lazy list, grid, staggered grid, pager or scroll state has begun. 0 for a state
  no native scroller drives.
- The bridge now registers `dragBegin` for every scroller, not only pagers, and counts it. The
  pager's own work in that handler (dropping `ignoreScrollOffset`) is unchanged and still runs for
  pagers only. `ScrollerView.listenScrollEvent` already listened for the event on every scroller
  (`ScrollerView.kt:316-335`), so the hosts send nothing they did not send before.

What begins a drag, per host, is the host's own event: Android `KRRecyclerView` on
`SCROLL_STATE_DRAGGING` (from idle or from a settle: a finger that catches a fling,
`KRRecyclerView.kt:812-816`); iOS `KRScrollView` `scrollViewWillBeginDragging:` (`:310-320`); web
`H5ListView.handleTouchStart` on a touch start, a mouse press, and the first `wheel` event of a
wheel session, which stays open until 300 ms after its last wheel event (`WHEEL_STOP_TIMEOUT`,
`KRConst.kt:320`), so a trackpad's inertia is part of the session that started it. A fling, a
bounce, a programmatic scroll and a relayout never begin one.

**Why.** Compose's `isScrollInProgress` cannot tell a new gesture from the momentum of the last:
every native scroll event sets it, a fling's included, and web's `scrollEnd` fires 200 ms after the
last `scroll` event while a wheel session's inertia can still be arriving at the list's end. Ronaq's
paging trigger asks for a next page at most once per reader gesture, as the native reference
clients do (lingoandroid `ChatActivity.kt:365-367`, a pull; lingoapple `IMMsgVM.m:3358-3361`,
`scrollViewDidEndDecelerating`). Without a gesture signal, a fling or a wheel session whose momentum
outlived a short page asked the next page too.

**Reference.** androidx `RecyclerView` `SCROLL_STATE_DRAGGING`; UIKit
`scrollViewWillBeginDragging:`; the H5 renderer's own wheel session (`H5ListView.kt`, the `wheel`
listener).

**Verified.** `:KuiklyUI:compose:testDebugUnitTest`: `DragsBegunTest` (0 on a new list and grid;
each begin counts once; scroll events and a scroll end do not count; a read registers a snapshot
read). The bridge half on a host: Ronaq's web e2e `e2e/load-more.spec.ts` begins each scroll with a
`wheel` event on the list and asks its page 3 only in a new wheel session, which cannot happen
unless the H5 list's drag begin reaches `dragsBegun` (Ronaq EVID-LM-9). Android and iOS: Ronaq's
device runs in its verification phase.

**Upstreamable.** Yes: a general "a user gesture began" signal for anything that must tell a reader's
new gesture from momentum, which `isScrollInProgress` cannot.

## 47. Compose counts its vsync ticks and its frames

**Files** · `compose/.../container/ComposeFrameCounter.kt` (new) · `compose/.../container/VsyncTickConditions.kt`
(`onDisplayLinkTick` counts) · `compose/.../ui/scene/BaseComposeScene.kt` (`render` counts past its pause
check) · test `compose/src/commonTest/.../container/ComposeFrameCounterTest.kt` (new)
**Driven by** · the Ronaq owner's ruling of 2026-09-27 that nothing animates where it cannot be seen
(「看不见情况下动画肯定要停播啊」); Ronaq `docs/design/image-pipeline.md` §20.8 (G-52, the readouts of
TASK-FU0)
**Date** · 2026-09-27

**What.** Two process-wide totals, read-only, that change nothing the frame loop does:
`ComposeFrameCounter.vsyncTicks` (every callback the page's vsync source hands the scene, whether or
not a frame is due) and `ComposeFrameCounter.framesRendered` (frames the scene produces: past
`render`'s pause check). One writer each, the scene's thread; a host reads them from any thread and
takes differences.

**Why.** Whether a page that is not shown still wakes the Kotlin side every display refresh, and
whether it still recomposes and draws, cannot be seen from a host without a debugger. The iOS vsync
source is a 60 Hz GCD timer on the context queue (`KRVsyncModule.mm`) and the Android one re-posts a
Choreographer callback every frame (`KRVsyncModule.kt`); both run until the page is destroyed, in the
background too. These counters are the before-and-after instrument for stopping them.

**Verified.** `:KuiklyUI:compose:testDebugUnitTest`: `ComposeFrameCounterTest` (every tick counted,
only scheduled draws run; a rendered frame counts once), red on the tick assertion before
`onDisplayLinkTick` counted.

**Upstreamable.** Yes, as a general diagnostic of the frame loop.

## 48. Nothing is visible while the app is not in front

**Files** · `core-render-android/.../expand/visibility/KRVisibility.kt` (§35's file: the window term) + test
`KRVisibilityTest.kt` · upstream `core-render-android/.../KuiklyRenderView.kt`
(`onWindowVisibilityChanged` posts a visibility notice) · `core-render-ios/Extension/Category/UIView+KRVisibility.h/.m`
(the app term, `KRAppPresence`)
**Driven by** · the Ronaq owner's ruling of 2026-09-27 that nothing animates where it cannot be seen
(「看不见情况下动画肯定要停播啊」); Ronaq `docs/design/image-pipeline.md` §20.8 (G-52), AC-33, INV-29
**Date** · 2026-09-27

**What was wrong.** The effective-visibility predicate (§35 on Android, the Ronaq addition on iOS) had
no term for the app itself. With the app in the background or the screen locked, every view kept
answering "visible": Android views stay attached to a window the activity has stopped, and iOS views
stay in theirs. So every observer of the rule — image views with animated pictures, and the host
players Ronaq builds on it — went on playing: a looping SVGA's animator kept ticking on the main
thread, a VAP kept decoding into a surface nobody saw. Android's views were never told at all.

**The change.**

- **Android.** A view is visible only while its window is shown (`View.getWindowVisibility() ==
  VISIBLE`); the window goes `GONE` when the activity stops (the background, the screen off) and comes
  back when it starts. `visibleOrUnknown` answers "not visible", not "unknown", for such a view. The
  root render view posts a visibility notice from `onWindowVisibilityChanged`, so every observer
  re-checks through the rule it already has.
- **iOS.** Nothing is visible while the application is in the background: a flag set on
  `UIApplicationDidEnterBackgroundNotification` and cleared on `WillEnterForeground` (during which
  `applicationState` still reads Background), read from `applicationState` until the first
  notification. Each posts one visibility notice. The observers are registered from `+load` of a small
  class in the same file, so the term holds from launch.

A view that is merely inactive — a system alert over it, Control Center pulled down — stays visible:
it can still be seen.

**Verified.** `:KuiklyUI:core-render-android:testDebugUnitTest`: `KRVisibilityTest` (a view in a window
that is not shown is not visible), red against a predicate that took the term and ignored it. Ronaq's
hosted `KRVisibilityTests` (the background hides every view, one notice each way), red on the
predicate before the app term.

**Upstreamable.** Yes: the predicate's own definition of "can be seen" was missing the app.

## 49. Compose produces no frames while its page is not shown

**Files** · `compose/.../container/PageFrameLoop.kt` (new) + test `PageFrameLoopTest.kt` (new) · upstream
`compose/.../ComposeContainer.kt` (`pageDidAppear`, `pageDidDisappear`, `startFrameDispatcher`)
**Driven by** · as §48; Ronaq `docs/design/image-pipeline.md` §20.8 (G-52, decision 2)
**Date** · 2026-09-27

**What was wrong.** `ComposeContainer.pageDidDisappear` only moved the lifecycle to CREATED. The scene
kept producing frames — every running animation recomposed, laid out and drew — and the vsync source
kept waking the Kotlin side every display refresh: iOS's 60 Hz GCD timer on the context queue
(`KRVsyncModule.mm`) and Android's Choreographer callback re-posted every frame (`KRVsyncModule.kt`),
both until the page was destroyed. The frame conditions carry an `isApplicationActive` term for exactly
this; Kuikly set it only at destroy. §47's counters showed both running in the background.

**The change.** A page's frame loop runs only while the page is shown (`PageFrameLoop`, view-free): a
disappearance — Android's delegator pause, iOS's resign-active and view-did-disappear, a hidden web
tab — sets `VsyncTickConditions.isApplicationActive` false (the scene skips `render`) and, where the
frames come from the vsync module, unregisters the module's source; an appearance registers it again
and sets the term true, which redraws at once. One stop per disappearance, no second source on an
appearance while shown, nothing after destroy; a source started while the page is not shown stops at
once. Web, OHOS and mini-app pages keep their timer (it is not stored), and their scene pauses.

While paused, recomposition, layout, drawing and frame-clock awaiters (animations, `withFrameNanos`)
wait. Coroutines do not: `delay`, flows, snapshot-apply notifications (the global snapshot manager is
not frame-driven) and view models run as before. A composition effect keyed on state that changes
while the page is not shown starts when the page shows again.

**Verified.** `:KuiklyUI:compose:testDebugUnitTest`: `PageFrameLoopTest` (a disappearance pauses the
scene and stops the source, a redraw asked for meanwhile waits; an appearance restarts both; one stop
per disappearance; a source started hidden stops; nothing after destroy), red against a stub that did
what `ComposeContainer` did.

**Superseded in part (2026-09-27, §60).** The trigger and the source stop are gone. Frames are held only
while the host hides the page (§58's CREATED), not on every disappearance: a page merely paused — a popup,
a system dialog, Control Center — keeps drawing (the Ronaq owner's ruling Q-2/Q-6, Ronaq
`docs/design/image-pipeline.md` §20.17, TASK-FU17). The vsync source is no longer unregistered: a held
scene is paused through the same `isApplicationActive` term, and §59's listener stops the native tick.
`PageFrameLoop` and its test were rewritten for that.

**Upstreamable.** Yes, as the use of the upstream term it was written for.

## 50. One-shots pause where nobody can see them

**Files** · `core-render-android/.../expand/visibility/KRUnseenPause.kt` (§41's file: the rule's contract) +
test `KRUnseenPauseTest.kt`
**Driven by** · the Ronaq owner's ruling of 2026-09-27 (「看不见情况下动画肯定要停播啊」), which retires the
one-shot exemption of Ronaq `docs/design/image-pipeline.md` INV-7; §20.8 (G-56), AC-35
**Date** · 2026-09-27

**What changed.** §41's rule was written for looping animations: a one-shot was never paused, so a gift
effect kept its timing and its end wherever its view was. The rule's arithmetic had no notion of a
one-shot — its callers passed `pausable = false` for one — and it keeps none: `pausable` now says only
whether the caller can hold its animation in place. The fork's image view already passed `true` for
every animated drawable, finite ones included, so an image's one-shot animation paused unseen before
this section; Ronaq's animation host now does the same for its one-shot plays, and each continues to its
one end when seen.

**Verified.** `:KuiklyUI:core-render-android:testDebugUnitTest`: `KRUnseenPauseTest` (a one-shot is paused
and resumed like a loop; an animation its caller cannot hold is never paused). The rule's code is
unchanged, so this test was not red; the behaviour change is the host's, red in Ronaq's `UnseenPlaysTest`.

**Upstreamable.** Yes, as documentation of the rule.

## 51. What is clipped away or wholly under an opaque cover is not visible

**Files** · `core-render-android/.../expand/visibility/KRVisibility.kt` (§35's file: the cover registry and
rule, `Box`, `Branch`, `hiddenByCover`, `drawnAbove`) + test `KRVisibilityTest.kt` · upstream
`core-render-android/.../const/KRConst.kt` (`OCCLUDES`) · upstream `core-render-android/.../css/ktx/KRCSSViewExtension.kt`
(the `occludes` prop, set and reset) · `core-render-ios/Extension/Category/UIView+KRVisibility.h/.m`
(`css_occludes`, the clipping-ancestor term, the cover rule) · `compose/.../extension/ModifierOccluded.kt`
(`Modifier.occludes`)
**Driven by** · the Ronaq owner's ruling of 2026-09-27 (「看不见情况下动画肯定要停播啊」); Ronaq
`docs/design/image-pipeline.md` §20.8 (G-57), AC-36, INV-6
**Date** · 2026-09-27

**What was wrong.** The predicate counted as seen two kinds of content nobody could see. On iOS,
content clipped out by an ancestor inside the window: only the window's bounds were checked, so a list
item scrolled out of its list's viewport, the pull header above its list, a clipped carousel's off-screen
card or a zero-height clipped container all read "visible" while they sat inside the window. On both
hosts, content wholly under an opaque surface that is not a page — the seats under a half sheet's solid
body, which covers up to 0.56 of the height — since nothing marked such a surface.

**The change.**

- **Clipping ancestors (iOS).** The view's bounds are intersected with the window and with every
  ancestor that clips (`clipsToBounds`, `masksToBounds`); nothing left is not visible. Android's
  `getGlobalVisibleRect` already intersects the parents that clip their children, and the rect it
  returns is now also the one the cover rule reads.
- **Opaque covers (both).** A generic `occludes` common prop (1/0) marks a view as an opaque cover of the
  rect it occupies; the renderers keep a weak registry of covers and post a visibility notice when one
  is set or cleared. A view is not visible when all of its visible part lies inside one cover that is
  itself visible and drawn above it — above meaning that at their lowest common ancestor the cover's
  branch draws later: the higher z first (Android `View.z`, iOS `layer.zPosition`, which is how each
  renderer applies `zIndex`), then the later child. A cover never hides its own subtree or an ancestor;
  covers are not checked against other covers. A view only partly covered stays visible. A moving cover
  posts the transform and frame notices of §42/§43.
- **Compose.** `Modifier.occludes(Boolean)` sets the prop. Mark only what is opaque.

Unchanged: a view with no area is still "not known" on Android (§41) and not visible on iOS.

**Verified.** `:KuiklyUI:core-render-android:testDebugUnitTest`: `KRVisibilityTest` (a view wholly under a
cover drawn above it; partly under; a cover drawn below; drawing order is z then index), red against a
stub rule. Ronaq's hosted `KRVisibilityTests` (a view scrolled out of a clipping ancestor inside the window;
the same three cover cases with a higher `zPosition`; the notice), red on the clip and the covers before.

**Upstreamable.** Yes: both are what "can be seen" means; the prop is generic.

## 52. A cover that leaves the tree is a visibility change

**Files** · `core-render-android/.../expand/visibility/KRVisibility.kt` (§35's file: `setCover` watches the
cover's attachment) + test `KRVisibilityTest.kt` · upstream `core-render-ios/Handler/KuiklyRenderLayerHandler.mm`
(`p_removeViewWithTag:` posts the notice for a removed cover)
**Driven by** · the Ronaq owner's ruling of 2026-09-27 (「看不见情况下动画肯定要停播啊」: animations stop where
they cannot be seen, and come back correctly); Ronaq `docs/design/image-pipeline.md` §20.15 (CR-A2); §51
**Date** · 2026-09-27

**What was wrong.** §51 posts a visibility notice when the `occludes` prop is set or cleared. A sheet closes by
removal, not by clearing the prop, and the renderers post nothing for a removed view: the only notice came from
the view's reuse reset (`resetCommonProp` / `css_occludes` cleared). Android skips that reset once the view type's
reuse queue holds `MAX_REUSE_COUNT` (50) views (`KuiklyRenderLayerHandler.pushRenderViewHandlerToReuseQueue`);
iOS skips it for a view whose reuse is off (`kr_reuseDisable`, an animation node). Then whatever lay wholly under
the closed sheet stayed paused until some unrelated notice arrived — a scroll, a transform, a frame change.

**The change.**

- **Android.** `KRVisibility.setCover(view, true)` adds one shared `OnAttachStateChangeListener` to the cover (it
  holds no view), which posts a visibility notice when the cover leaves or joins the window; `setCover(view, false)`
  removes it. This covers every way a cover leaves: its own removal, an ancestor's, a parent's `removeView`.
- **iOS.** `p_removeViewWithTag:` reads `css_occludes` before removing the view and posts a visibility notice for a
  cover, whether or not the reuse reset runs. The renderer removes every node of a removed subtree itself
  (`ViewContainer.removeRenderView`), so a cover inside it is removed through this path too.

**Verified.** `:KuiklyUI:core-render-android:testDebugUnitTest`: `KRVisibilityTest.aCoverLeavingTheWindowPostsAVisibilityNotice`
(a cover registers the listener, detach and attach post the notice, clearing the cover removes it), red before.
Ronaq's hosted `KRVisibilityTests.testACoverTheRendererRemovesPostsANoticeWithoutItsReuseReset` (a KRView made a
cover through the layer handler, reuse off, removed: one visibility notice), red before.

**Upstreamable.** Yes, with §51.

## 53. Frame counters an application can read — every host

**Files** · `compose/.../profiler/FrameCounters.kt` (new) · the hooks, one line each:
`compose/.../ComposeSceneMediator.kt` (`renderFrame`: a tick), `compose/.../ui/scene/BaseComposeScene.kt`
(`render`: a render and why; `sendPointerEvent`: a press), `compose/.../ui/node/KNode.kt` (`draw`:
drawn or skipped), `compose/.../animation/core/InfiniteTransition.kt` (`run`: running by label, a
frame), `GlobalSnapshotManager.{android,native,js}.kt` (an apply sent) · test
`compose/src/commonTest/.../profiler/FrameCountersTest.kt` (new)
**Driven by** · Ronaq WORK-PERF-STARTUP-IDLE (`docs/design/perf-startup-idle.md` §5.5 TOOL-1): the
owner's rulings of 2026-09-27 that Home's idle CPU is to be fixed first and that nothing unseen may
animate need a count, on a device and in a product-like build, of what the frame path does
**Date** · 2026-09-27

**What.** A counter object and hooks that feed it. Off by default; nothing reads it unless an
application switches it on (`FrameCounters.enabled = true`, before the first frame) and drains it
(`FrameCounters.drain()` returns one line and starts the next window).

Counted: native ticks delivered to the scene; renders that ran, with what made each necessary
(frame-clock awaiters, a snapshot/layout/draw invalidation, input or a held pointer); `KNode`
draws and skips (and, from §54, nodes only traversed); snapshot apply notifications sent; frames
delivered to infinite transitions; the infinite transitions running, by label (a level, carried
across windows); the delay from a pointer press to the end of the next render.

**Why.** The scratch probe that found Home's idle cost (Ronaq `docs/evidence/perf-2026-09-27/
profile/ios/probe-patch.diff`) was never committed, so no later change could be measured the same
way. Profilers see CPU; they do not see how many renders a second ran while the app was hidden, or
which label kept an animation clock alive.

**Cost when off.** One boolean read per tick, render, node draw and apply; `InfiniteTransition.run`
composes one extra `DisposableEffect` only while counting. Behaviour is unchanged either way.

**Verified.** `:KuiklyUI:compose:testDebugUnitTest`: `FrameCountersTest` (off counts nothing; a
window counts and the next starts from zero; running transitions carry over; a press is timed once
to the end of the next render). On a device through Ronaq's `PerfProbe` (`-perfProbe 1`).

**Integration note (2026-09-27).** §47's `ComposeFrameCounter` (two always-on totals the image pipeline's
readouts difference) and these switchable counters (the perf probe's window) were written on separate
branches and both stay: they have different readers and neither changes what the frame loop does.

**Upstreamable.** Possibly, as a debug facility; it is shaped for one reader per process.

**Follow-up (2026-09-28).** A press that renders nothing (a tap on an inert area) no longer stays
pending until some later render: a press older than one second is dropped when the next render ends,
and replaced by a newer press. Found on the OPPO (Ronaq EVID-PSI-9a).

**Follow-up (review, 2026-09-27).** `BaseComposeScene.render` checks `FrameCounters.enabled` before
calling `onRenderStart`: its arguments (`BroadcastFrameClock.hasAwaiters`, the invalidation tracker)
take a lock each, and were evaluated on every render with the counters off. "One boolean read" is
now true of that hook too.

## 54. A changed node is drawn; its ancestors are only passed through — every host

**Files** · `compose/.../ui/node/DrawMarks.kt` (new) · `compose/.../ui/node/KNode.kt` (`draw`,
`invalidateDraw`) · test `compose/src/commonTest/.../ui/node/DrawMarksTest.kt` (new)
**Driven by** · Ronaq WORK-PERF-STARTUP-IDLE, the owner's ruling of 2026-09-27 that Home's idle CPU is
fixed first (「首页空闲 CPU 偏高：要优先解决」); Ronaq `docs/design/perf-startup-idle.md` §16 R-2 (the
design review's finding that a direct layer write is wrong on this fork)
**Date** · 2026-09-27

**What upstream does.** `KNode.invalidateDraw` sets the node's one flag and calls the parent's,
up to the root. `KNode.draw` returns at once for an unflagged node and otherwise resets its view,
runs the coordinator chain (every layer's `performDrawLayer` multiplying its transform and alpha
into the view, every draw modifier, then the children) and flushes the view's props.

**What went wrong.** The flag meant two things: "my own draw must run" and "a node below me must
be reached". Every ancestor of a changed node therefore reset, redrew and flushed its own view
for nothing — its props came out equal and `setProp` discarded them, after the matrix decomposition
and string building had been paid. Home's room-card level meters change a `graphicsLayer` on 30
bars every frame; on the iPhone that was 81 `KNode` draws per frame (debug 18.1 %, release 6.2 %
of a core; Ronaq EVID-PSI-1), on the OPPO 96 per frame (EVID-PSI-4).

**What changed.** `DrawMarks` keeps the two meanings apart: `self` (the node's own draw must run)
and `descendant` (the pass must come through). `invalidateDraw` marks the node itself and marks its
ancestors `descendant`, stopping at the first already marked. `draw`:

- **Draw** — marked itself: exactly upstream's draw, children included.
- **Visit** — marked for a descendant only: the node's view is left alone; its placed children are
  drawn in z-order, as `InnerNodeCoordinator.performDraw` does. Not when one of its layers is at
  alpha ≤ 0 (`isTransparent()`), because its own draw would not reach them either
  (`RenderNodeLayer.performDrawLayer`).
- **Skip** — nothing here or below changed.

Every kind of change takes this path (transform, alpha, clip, size, a new draw modifier): the
changed node always runs its whole own draw, so a node with several layers still combines them
exactly as before. A direct write of one layer's values to the view — the first design — would
have overwritten the combination (`.alpha(a).graphicsLayer{…}`), since every layer of a node
writes into the node's one view (`NodeCoordinator.updateLayerBlock` hands each layer the
`KNode`'s view).

**Why the props are unchanged.** A `KNode` draws into its own native view and a parent's view holds
nothing of its children's; `KuiklyCanvas` carries state only inside a `CanvasView`'s own pass, and
`KNode.draw` sets `canvas.view` itself. A node's props are therefore a function of what its own draw
reads, so a node whose inputs did not change produces the same props whether or not it is redrawn.
The one difference: a draw modifier that does not call `drawContent()` no longer keeps a changed
descendant from being written. On this fork that never hid the descendant (a native view); it left
its props stale.

**Verified.** `:KuiklyUI:compose:testDebugUnitTest`: `DrawMarksTest` runs upstream's pass and this
one side by side on 400 random trees with random changes, placements and alpha-0 layers for 30
frames each, and asserts that every node ends every frame having drawn the same state version under
both (the same props) and that this pass runs no more own draws; a chain of four under a changing
leaf draws only the leaf (upstream: all four, every frame); a change under an alpha-0 parent waits
until the parent is visible, as upstream. Made to fail by breaking the upward mark (all four cases
fail). On devices: Ronaq's perf probe (`nodes(draw=…,visit=…)`) and the KRInvalidationProbe A/B.

**Upstreamable.** Yes: a general cost of this renderer, nothing Ronaq-specific.

## 55. The prefetch trace builds no message while tracing is off — every host

**Files** · `compose/.../foundation/lazy/layout/LazyListPrefetchTrace.kt` (`log` takes a lambda) ·
its 24 call sites: `ui/scene/BaseComposeScene.kt`, `foundation/lazy/LazyList.kt`,
`LazyListPrefetchStrategy.kt`, `LazyListState.kt`, `foundation/lazy/layout/CacheWindowLogic.kt`,
`KuiklyPrefetchScheduler.kt`, `LazyLayout.kt`, `LazyLayoutPrefetchState.kt` · test
`compose/src/commonTest/.../foundation/lazy/layout/LazyListPrefetchTraceTest.kt` (new)
**Driven by** · Ronaq WORK-PERF-STARTUP-IDLE (`docs/design/perf-startup-idle.md` OPT-4): the owner's
ruling of 2026-09-27 on Home's idle CPU
**Date** · 2026-09-27

**What.** `LazyListPrefetchTrace.log(message: String)` became `inline fun log(message: () -> String)`;
every call passes its message as a lambda. Behaviour with tracing on is unchanged (the message is
built once and goes to `println` and the listener, as before).

**Why.** The argument was built before `log` checked the flag, so `BaseComposeScene.render` formatted
a ~150-character string on every frame with tracing off — allocation every frame, which on Kotlin/
Native feeds the GC (Ronaq EVID-PSI-3, "diagnostic work").

**Verified.** `LazyListPrefetchTraceTest`: off, the lambda never runs; on, it runs once and the
listener hears the message.

**Upstreamable.** Yes.

## 56. A lazy item knows whether it is within a line of the viewport — every host

**Files** · `compose/.../foundation/lazy/layout/LazyItemInViewport.kt` (new: `LocalLazyItemInViewport`,
`ProvideLazyItemInViewport`, `indicesInViewport`, `InViewportCache`) · `compose/.../foundation/lazy/
LazyListItemProvider.kt`, `LazyListState.kt`, `grid/LazyGridItemProvider.kt`, `grid/LazyGridState.kt`
(`isItemInViewport`, the provider around each item) · test `compose/src/commonTest/.../foundation/
lazy/layout/LazyItemInViewportTest.kt` (new)
**Driven by** · Ronaq WORK-PERF-STARTUP-IDLE: the owner's rulings of 2026-09-27 that Home's idle CPU
is fixed first and that an animation which cannot be seen does not run; Ronaq
`docs/design/perf-startup-idle.md` OPT-1 and §16 R-4, R-8
**Date** · 2026-09-27

**What.** A public composition local, `LocalLazyItemInViewport: Boolean`, provided to every item of
a `LazyColumn` / `LazyRow` and a `LazyVerticalGrid` / `LazyHorizontalGrid`: true when the item, as
the list's last measure placed it, overlaps the viewport widened by one line on each side (the
item's own main-axis size plus the item spacing), ANDed with the value the list itself is composed
under. True outside any lazy list; true for every item before a list's first measure (nothing
placed yet). An item the last measure did not place reads false: a list places everything it
composes for the viewport and its beyond-bounds lines, so such an item is on its way in and gets
its answer with the next measure. A pinned sticky header is placed at the viewport's edge and
reads true. Staggered grids and pagers are not covered (no looping content needed them; a pager's
pages have their own visibility in Ronaq).

The answer is computed once per measure result per list state (`InViewportCache`, a set of the
placed indices within one line) and read by each item through a `derivedStateOf`, so a measure
recomposes only the readers whose answer changed.

**Why.** A grid composes `beyondBoundsLineCount = 3` lines past each edge (`LazyGridDsl.kt:78`), and
content in those items runs whatever it runs: on Ronaq's Home, 12 room cards animated a level meter
at 60 fps with 6 of them on the glass (iPhone: 10 running, 4 visible). The one-line margin exists
because on this renderer the native scroller moves first and Compose places items after the fact
(`ScrollableStateExtensions.kt`, `kuiklyOnScroll`), so an answer from Compose's own layout trails
the glass; the next line must already be running when it arrives. `onGloballyPositioned` bounds
cannot answer the question on this fork (they do not follow native scrolling).

**Verified.** `LazyItemInViewportTest`: the viewport and one line either side are in view, two lines
are not; content padding (a negative viewport start) widens it; a pinned header counts whatever its
index; nothing placed or no viewport means every item counts; the cache answers per result, and an
item not placed is out. In Ronaq: `MeterClockTest` (a loop gated on it stops out of view and keeps
its phase), and the perf probe's `meters(composed=…,running=…)` on the phones.

**Upstreamable.** Yes, as a general "is this item near the glass" signal; upstream has none.

## 57. A leaf nobody watches moves without a visibility notice — Android, iOS

**Files** · Android `core-render-android/.../expand/visibility/KRVisibility.kt` (`Observer.watches`,
`isUnwatchedLeaf`, `noteTransform`), `expand/component/KRImageView.kt` (its observer says it watches
its own view) · iOS `core-render-ios/Extension/Category/UIView+KRVisibility.{h,m}`
(`KRViewTreeObserver`'s optional `kr_watchesView:`, `kr_isUnwatchedLeaf`), `UIView+CSS.m`
(`setCss_transform`) · tests: Android `KRLeafTransformNoticeTest.kt` (new), `KRVisibilityTest.kt`;
iOS Ronaq `iosApp/RonaqAppTests/KRVisibilityTests.m`
**Driven by** · Ronaq WORK-PERF-STARTUP-IDLE OPT-15 (`docs/design/perf-startup-idle.md` §5.1): the
owner's ruling of 2026-09-27 on Home's idle CPU
**Date** · 2026-09-27

**What upstream-plus-§42/§43 did.** Every transform the renderer applies posts a visibility notice
(§42 iOS, §43 Android): a transform moves its view and what is under it on or off the glass. Every
visibility observer then re-checks itself — on Android each image view and player walks its
ancestor chain and asks for its global visible rect — once per main-loop turn.

**What changed.** A transform on a view with no children that no registered observer watches posts
no visibility notice: nothing is under it, and it is nobody's ancestor, so no observer's answer can
change. An observer says what it watches — Android `Observer.watches(view)`, iOS `kr_watchesView:`.
Unchanged where it cannot be sure: an Android observer that does not override `watches` watches
every view; an iOS observer that is a view and does not implement `kr_watchesView:` watches itself,
any other one every view. The geometry notice (a new largest scale) is unchanged.

**Why.** Home's room-card equaliser bars are leaves whose transform changes every frame: 36 of them
at idle, each posting a notice that made every image view on the page re-check itself, 60 times a
second (Ronaq EVID-PSI-1 "main-thread transform ops", EVID-PSI-2 main thread 39 % of a core).

**Verified.** Android `KRLeafTransformNoticeTest`: an unwatched leaf moves silently; the watched view
and a view with children still post; an observer that does not say keeps hearing everything; the
existing §43 notice tests (whose observer does not say) unchanged. iOS
`testALeafNobodyWatchesMovesWithoutANotice` in Ronaq's hosted tests.

**Follow-up (review, 2026-09-27): iOS asks only the observers that can answer.** The first iOS
version scanned every registered observer for every moving leaf, and on iOS every image view with a
source is an observer (it reacts only to the geometry notice; `KRImageView` ignores visibility). The
ask grew with the page: in Ronaq's hosted bench, 36 bars a frame cost 53.6 µs with 20 observing views
and 1304 µs with 1000, against 1.8 µs and 42 µs for the one delivery a frame it replaced. Now the
registry keeps a second weak table of the observers that must be asked — those implementing
`kr_watchesView:` and those that are not views — and an observing view is found by one lookup in the
full registry (it watches only itself). Same answers; the bench measures 7.7 µs and 9.4 µs. Tests:
`testALeafIsWatchedOnlyByItselfByAnAskerThatSaysSoOrByAnObserverThatDoesNotSay`,
`testTheLeafCheckDoesNotGrowWithTheObservingViews` (Ronaq's hosted tests). Whether the notice saved
outweighs the ask on a phone is measured on the iPhone (Ronaq design §18 I-2).

**Follow-up (integration with §51, 2026-09-27): a cover is never an unwatched leaf.** §51's `occludes`
covers and this section were written on separate branches. A cover that is a leaf and that no observer
watches — a sheet's solid body — would have moved without a notice, and what lay wholly under it would
have stayed paused after it slid away. `KRVisibility.isUnwatchedLeaf` (Android) and `kr_isUnwatchedLeaf`
(iOS) now answer false for a registered cover. Tests: Android
`KRLeafTransformNoticeTest.aCoverThatIsALeafStillPostsOneWhenItMoves`, red before; iOS
`testACoverThatIsALeafStillPostsANoticeWhenItMoves` in Ronaq's hosted tests.

**Upstreamable.** With §42/§43, if those go upstream.

## 58. A page knows when its host stops showing it — every host

**Files** · core `core/.../pager/Pager.kt` (`PAGER_EVENT_HOST_DID_HIDE`, `…_SHOW`) · compose
`compose/.../HostLifecycle.kt` (new), `compose/.../ComposeContainer.kt` (the lifecycle from it) ·
Android `core-render-android/.../KuiklyRenderView.kt` (`onWindowVisibilityChanged`),
`expand/visibility/KRVisibility.kt` (the window term) · iOS
`core-render-ios/Extension/KuiklyRenderViewControllerBaseDelegator.m` (background / foreground; a
covered controller) ·
web `core-render-web/h5/.../expand/KuiklyRenderViewDelegator.kt` (`visibilitychange`) · tests
`compose/src/commonTest/.../HostLifecycleTest.kt` (new), Android `KRVisibilityTest.kt`
**Driven by** · Ronaq WORK-PERF-STARTUP-IDLE OPT-5 and design §16 R-3, R-5: the owner's ruling of
2026-09-27 that an animation which cannot be seen does not run, "hidden" defined with the owner's
default as stopped or backgrounded, not merely paused (Ronaq Q-PSI-3)
**Date** · 2026-09-27

**What upstream does.** `ComposeContainer` sets its lifecycle to CREATED at `created()` and on
`pageDidDisappear`, RESUMED on `pageDidAppear`. Android pause and iOS resign-active both send
`viewDidDisappear`, so a page under a system sheet was CREATED, and a page whose app had gone to
the background was CREATED too — the two could not be told apart, and nothing said "hidden".

**What changed.**
- Two new pager events: `hostDidHide` and `hostDidShow`. Android sends them from the render view's
  window visibility (`onWindowVisibilityChanged`: GONE while the activity is stopped), iOS from
  did-enter-background / will-enter-foreground, the web from `document.visibilitychange` (sent
  once at attach if the document is already hidden). No host code needs to change.
- `ComposeContainer` keeps two facts, `shown` (true until `hostDidHide`) and `resumed`
  (appear/disappear), and derives the state: shown and resumed → RESUMED; shown only → STARTED;
  not shown → CREATED (`HostLifecycle`). So a launch before the first appear event is STARTED (it
  was CREATED), a pause or resign-active is STARTED (it was CREATED), and the events may arrive in
  either order (Android reports the window visible after `onResume`). A host event after
  `pageWillDestroy` changes nothing.
- Android's `KRVisibility.isEffectivelyVisible` is false while the window is not visible, and the
  window change posts a visibility notice, so looping pictures and players pause while the
  activity is stopped, as iOS's players already do on `appActive`.

`updateAppState` and the scene's frame policy are unchanged: the scene keeps composing while hidden.
(Since §60 the scene's frames are held while the page is CREATED.)

**Integration note (2026-09-27).** §48, on another branch, gave Android's predicate the same window term
and the same `onWindowVisibilityChanged` notice. The merged fork keeps one term
(`KRVisibility.isEffectivelyVisible(…, windowShown)`, §48's, which also makes `visibleOrUnknown` answer
"not visible") and one override, which sends this section's host events and posts the one notice.

**Why.** An application that must stop what nobody can see needs to know the difference between
"paused, still on the glass" and "not on the glass"; the androidx lifecycle states already mean
exactly that (ON_PAUSE → STARTED, ON_STOP → CREATED).

**Verified.** `HostLifecycleTest`: launch before any appear event is STARTED; paused-but-shown is
STARTED; hidden is CREATED; both return orders end RESUMED. Android `KRVisibilityTest`: nothing in
a hidden window is visible. On devices through Ronaq's perf probe (renders while hidden).

**Follow-up (review, 2026-09-27): iOS hides a covered page, as Android does.** On Android a page whose
activity another full-screen activity covers is stopped, so CREATED. On iOS a controller covered by a
full-screen presented or pushed one gets only `viewDidDisappear`, which is STARTED, so its loops kept
running unseen. The delegator now sends `hostDidHide` after a `viewDidDisappear` (the app still in
front: a covering controller, or the controller removed) and `hostDidShow` when the controller
appears again (`viewWillAppear`, or `viewDidAppear` for a host that forwards only that), unless the
app is in the background — the foreground then shows it; a page still covered when the app returns
stays hidden. A sheet that leaves the presenter on screen sends no disappearance and changes nothing.
Test: `KRHostVisibilityEventTests` (Ronaq's hosted tests, a delegator that records its events).

**Upstreamable.** Yes.

## 59. The native tick stops while nothing needs drawing — Android, iOS, web

**Files** · compose `compose/.../container/VsyncTickConditions.kt` (`onPausedChanged`),
`compose/.../ComposeSceneMediator.kt` (`setTickPausedListener`, `startPausableFrameDispatcher`),
`compose/.../ComposeContainer.kt` (the wiring) · core `core/.../module/VsyncModule.kt` (`pauseVsync`,
`resumeVsync`) · Android `core-render-android/.../expand/module/KRVsyncModule.kt` · iOS
`core-render-ios/Extension/Modules/KRVsyncModule.mm` · test
`compose/src/commonTest/.../container/VsyncTickConditionsTest.kt` (new)
**Driven by** · Ronaq WORK-PERF-STARTUP-IDLE OPT-7 (`docs/design/perf-startup-idle.md` §5.3): the owner's
rulings of 2026-09-27 on idle CPU and on nothing unseen running; EVID-PSI-2 measured a static screen
on the OPPO at 16.2 % of a core, most of it the per-vsync tick with nothing to draw
**Date** · 2026-09-27

**What upstream does.** `VsyncTickConditions` computes "paused" (application inactive, or no redraw
scheduled and no pointer held) and the scene skips a paused frame (`BaseComposeScene.render`), but the
native tick is never told: Android's Choreographer callback re-posts itself every vsync, iOS's 60 Hz
GCD timer fires on the Kotlin queue, the web's 12 ms timer runs — each tick crossing into Kotlin for
nothing.

**What changed.** `VsyncTickConditions.onPausedChanged` reports the paused state when it changes
(and once when set). `ComposeContainer` passes it to the vsync module: paused → `pauseVsync`
(Android removes the frame callback and stops re-posting; iOS suspends the timer), unpaused →
`resumeVsync` (Android posts the callback for the next vsync; iOS resumes the timer). On the web the
mediator's timer is cancelled and a fresh one started. The unpause sources are upstream's own: an
invalidation (`needRedraw`), new frame-clock awaiters, a pointer press, the application becoming
active; the two-frame linger (`FRAMES_COUNT_TO_SCHEDULE_ON_NEED_REDRAW`) is unchanged, so a motion is
not cut between two of its frames. HarmonyOS and mini-programs keep the always-on timer. The Kotlin
side and this fork's renderers go together: a stock Android renderer ignores `pauseVsync` and keeps
ticking, but a stock iOS renderer asserts on the unknown method in a debug build (`KRBaseModule`) and
logs an error on every pause and resume in a release build (corrected 2026-09-27; this said every host
"keeps ticking, as before"). The iOS timer is resumed before it is cancelled or released — on
unregister and, since the review of 2026-09-27, in `dealloc`: a module freed while paused (its
`unRegisterVsync` dropped with the render core) released a suspended GCD source, which libdispatch
traps on (reproduced in Ronaq's hosted `KRVsyncModuleTests`: `_dispatch_queue_xref_dispose` from
`-[KRVsyncModule .cxx_destruct]`).

**Cost.** The first frame after a rest can come one vsync later than before (the resume crosses to the
native side). On iOS the resume is an asynchronous module call: it rides the render core's batch to the
main queue and the timer then fires on the Kotlin queue, so it also waits for the main thread to be
free. Kept asynchronous: a synchronous call would run on the Kotlin thread while `registerVsync` and
`unRegisterVsync` run on the main thread, and the module's state would need a lock; the rendered frame
reaches the glass through the main thread anyway. Ronaq measures press-to-render on devices (AC-PSI-7:
≤ 2 vsyncs).

**Verified.** `VsyncTickConditionsTest`: a new listener hears the current state; a redraw resumes and,
two frames later, pauses once; an animation that asks every frame gets no notice; a held pointer keeps
the tick and its release pauses; an inactive application pauses. iOS `KRVsyncModuleTests` (Ronaq's
hosted tests): a pause stops the ticks, twice is still one, a resume restarts them, an unregister while
paused and a release while paused are clean. On devices: the perf probe's `ticks=` at rest.

**Upstreamable.** Yes.

## 60. Compose frames are held only while the host hides the page — every host

**Files** · `compose/.../container/PageFrameLoop.kt` (rewritten: it owns §58's `HostLifecycle` and holds the
frames at CREATED) + test `PageFrameLoopTest.kt` (rewritten) · upstream `compose/.../ComposeContainer.kt`
(`created`, `pageDidAppear`, `pageDidDisappear`, the `hostDidHide` / `hostDidShow` events)
**Driven by** · the Ronaq owner's rulings of 2026-09-27 on what counts as unseen: the room is unseen only
when covered completely (minimised, the app in the background or the screen locked, a full-screen page
over it), never under a popup or a system dialog (Q-2), so Compose frames follow the host lifecycle —
paused (STARTED) keeps drawing, hidden (CREATED) stops (Q-6); Ronaq `docs/design/image-pipeline.md`
§20.17, TASK-FU17
**Date** · 2026-09-27

**What was wrong.** Two branches built the same stop twice. §49 paused the scene and unregistered the vsync
source on every `pageDidDisappear`, which Android sends on pause and iOS on resign-active: a system dialog, a
permission prompt or Control Center over a page froze its scene. §58 and §59 had meanwhile given the page a
lifecycle that tells "paused, still on the glass" (STARTED) from "not on the glass" (CREATED), and a native
tick that stops whenever the scene is paused.

**The change.** One path. `PageFrameLoop` hears the container's four host events, keeps §58's two facts
(shown, resumed) and holds the scene's frames — `VsyncTickConditions.isApplicationActive` false — exactly
while the state is CREATED: once per hide, released on the show that makes the page STARTED or RESUMED,
in either event order (Android resumes before it reports its window visible; iOS returns to the foreground
before it becomes active). An appearance while shown resumes the scene and redraws it at once, as upstream
did on every appearance. The native tick follows from §59: a held scene is paused, so its listener stops the
tick, and the redraw on release starts it; `PageFrameLoop` no longer registers or unregisters the vsync
source. Nothing after destroy.

A page merely paused therefore keeps composing, laying out and drawing — its animations run under a popup or
a system dialog — while a page its host hides produces nothing, and its native tick is stopped.

**Verified.** `:KuiklyUI:compose:testDebugUnitTest`: `PageFrameLoopTest` (a paused page that is still shown
keeps its frames; a hidden page holds them and a redraw asked for meanwhile waits; frames come back in either
return order; one hold per hide, an appearance redraws while shown; nothing after destroy), red against a
stand-in with §49's rule (four of five fail, the first on "the scene keeps moving").

**Upstreamable.** Yes, with §58 and §59.

## 61. A loop the renderer runs by itself — Android, iOS, web

**Files** · compose `compose/.../extension/ModifierLoopAnimation.kt` (new: `LoopAnimation`, `Modifier.loopAnimation`)
+ test `compose/src/commonTest/.../extension/LoopAnimationTest.kt` · Android
`core-render-android/.../css/ktx/KRLoopAnimation.kt` (new) + test `.../css/ktx/KRLoopAnimationTest.kt`, upstream
`.../css/ktx/KRCSSViewExtension.kt` (`setCommonProp` / `resetCommonProp` dispatch) · iOS
`core-render-ios/Extension/Category/UIView+KRLoopAnimation.{h,m}` (new), upstream `UIView+CSS.m` (the frame
path calls `-kr_loopAnimationDidLayout`) · web `core-render-web/base/.../ktx/KRLoopAnimation.kt` (new), upstream
`.../ktx/KuiklyRenderCSSKTX.kt` (a prop handler) · tests Ronaq's hosted `KRLoopAnimationTests` (iOS)
**Driven by** · the Ronaq owner's words of 2026-09-27, 「iPhone 上房间最小化后的悬浮小窗，会让界面一直按 60 帧重绘：这个一定要解决」:
the minimised room's bubble kept Compose rendering 60 frames a second, 24–29 % of a core on the simulator
(Ronaq `docs/design/minimised-room.md` §3.1, §4.1; EVID-R3-4)
**Date** · 2026-09-27

**What upstream does.** An infinite Compose transition asks the frame clock for a frame on every vsync
(`InfiniteTransition.kt:173-188`). So one small looping ornament that is on screen by design — a turning
ring, a level meter — keeps the whole scene recomposing and rendering every frame, and §59's tick stop never
fires (`BaseComposeScene.invalidateIfNeeded` sees the awaiter). Kuikly's own `animation` prop with
`repeatForever` is no substitute: it animates every animatable prop set while it is active, the frame
included, has no visibility pause, and Compose has no path to it.

**What changed.** A generic common prop, `loopAnimation`, that the native renderer animates by itself for
as long as it is set. Compose writes it once (`Modifier.loopAnimation(LoopAnimation(...))`) and asks for no
frame; `null` writes the empty value, which stops the loop.
- Wire form: `"<rotate|scaleX|scaleY|opacity> <from> <to> <legMillis> <reverse 0|1> <linear|easeInOut> <phase>
  <pivotX> <pivotY>"` (degrees for a rotation, factors otherwise; a cycle is two legs when reversed; the
  phase a fraction of a cycle; the pivot fractions of the view's size). Whole numbers are written without a
  fraction, so every platform writes the same text. A malformed value or an unknown property is ignored
  and leaves the view at rest (one log line on Android and iOS).
- The loop owns its property on its node: the node must carry no transform (rotate, scale) or alpha
  (opacity) of its own. Removing the prop, or reusing the view, stops the loop and puts the property back
  at rest (rotation 0, scale 1, opacity 1). A new value replaces the loop and starts at its own phase.
- **Android.** An `ObjectAnimator` on `View.ROTATION`, `SCALE_X`, `SCALE_Y` or `ALPHA`, repeating for ever
  (RESTART or REVERSE); each frame sets one RenderNode property, re-records nothing and involves no Kuikly
  thread. The pivot is set from the view's size and again on every layout. The animator starts when the
  view is first seen (at its phase), pauses when the renderer's predicate says it cannot be seen (window
  hidden, occluded, covered, detached) and resumes when it can (`LoopRunRule`); it watches only its own view,
  so §57's saving on unwatched leaves stays.
- **iOS.** A keyed `CABasicAnimation` (`repeatCount` for ever, `autoreverses`, `timeOffset` for the phase,
  kept across the background). A rotation turns about the centre. The renderer resets the anchor point with
  every frame (`setCss_frame:` → `resetTransformWithView:`), so a scale about another pivot is a whole
  transform built from the size, and the frame path rebuilds it when the size changes, keeping the phase.
  Core Animation draws nothing for a layer off the glass or in the background.
- **Web.** `element.animate(keyframes, { iterations: Infinity, direction: alternate|normal, easing, delay:
  -phase × cycle })` with `transform-origin` from the pivot; the empty value cancels it. Browsers throttle a
  hidden tab's animations.

Not for motion that must end or report (a player or a Compose animation), nor for motion tied to state
that changes often (each change is a prop write). HarmonyOS and the mini-program renderer do not know the
prop and leave the view at rest.

**Verified.** `LoopAnimationTest` (the wire form; null is the empty value) and Android `KRLoopAnimationTest`
(the parse; a malformed value is no loop; start at the phase when seen, pause unseen, resume, stop on
removal from any state; the rest values) — both red while absent. iOS `KRLoopAnimationTests` through the
renderer's own prop path: one keyed animation with the duration, repeat and time offset; the empty value
removes it and leaves the identity; a new frame rebuilds a bottom-pivoted scale and keeps the phase — red
while the renderer did not know the prop (17 failed assertions). The web path compiled; its browser check,
and the Android animator on a device, are Ronaq's minimised-room rows (R6).

**Upstreamable.** Yes: it is a general capability of every renderer.


## 62. Canvas gradient alpha must not inherit a solid primitive — Android

**Files** · `core-render-android/.../expand/component/KRCanvasView.kt` (`DrawStyle.internalApplyStyle`)
**Driven by** · Ronaq owner's2026-09-30 report that the two fitting-stage spotlights disappear near their sweep endpoints.
**Date** ·2026-09-30

**What upstream does.** The Canvas view reuses one Android Paint for every operation and subsequent frame. Assigning a solid color sets its alpha. The gradient branch only assigned a shader, leaving that alpha intact. Android multiplies gradient-stop alpha by Paint alpha: a preceding transparent particle erases the next gradient; a fading one dims it. The effect crosses frames when a solid is the last primitive in the pass.

**What changed.** Set Paint alpha to255 before assigning a gradient shader. Gradient stops retain their own transparency; the following solid still assigns its own color and alpha normally. Fill and stroke share this branch. No new API or wire format, and no business-specific code.

**Verification.** Ronaq's on-device `CanvasGradientTest` invokes the actual DrawStyle and paints an Android Bitmap. Before repair, the transparent-solid case produced alpha0 instead of64, and the fading-solid case produced16 instead of64; both failed. The gradient-to-solid control retained alpha32. After repair all three checks passed on Pixel; a26-second uninterrupted stage recording shows both beams visible through more than two full cycles. The paired native run and stage recording are documented in Ronaq `docs/progress/dress-room.md`, `docs/issue/dress-room-ui-parity.md` and `docs/assets/dress-room-pearl-v1/evidence/spotlight-alpha-review/`.

**Upstreamable.** Yes: alpha isolation is a generic Canvas renderer correction.

## 63. Preserve multiline textarea limits and explicit line height

**Files** · Android `KRTextAreaView.kt`, `KRTextFieldView.kt`, `text/KRRichTextBuilder.kt`; iOS `KRTextAreaView.m`.
**Driven by** · Owner's 2026-10-01 request for auto-growing emoji composers with at most five visible lines and internal scrolling.

**Cause.** Android's `setSingleLine` also changes `maxLines`, so assigning the limit before switching modes silently loses it. The newline return key must keep a real multiline editor. `HRLineHeightSpan` also lacked `UpdateLayout`: Android's `DynamicLayout.ChangeWatcher.onSpanAdded/onSpanChanged` only reflows spans carrying that marker. A span restored after a paste could therefore leave the editor laid out with its smaller default font metrics until the next edit. iOS rebuilds attributed text on draft restore and paste, losing paragraph/baseline attributes; font updates and normal editing must preserve the explicit line height too.

**Change.** Restore the line limit after switching modes, keep newline-key textareas multiline, and make the line-height span trigger Android reflow. Reapply iOS paragraph styling after rebuilding text, changing the font, and non-composing edits while preserving selection. Explicit line height includes spacing, so no additional paragraph line spacing is added. Invalidate iOS cached line fragments after paragraph styling so the live viewport agrees with its content-height query.

**Verification.** Ronaq `ComposerTextAreaTest` passed both native checks on Pixel after both failed before repair. `KRTextAreaLineHeightTests` passed both iOS simulator checks; the live DM editor showed five lines and internally scrolled seven-line content. Build/runtime results and remaining UI limits are recorded in `docs/progress/room-composer-interactions.md`. No send contract or emoji resource contract changes.

**Upstreamable.** Yes: these are generic native textarea corrections.

## 64. Keep inline text controls aligned with native bidi text

**Files** · Android `KRRichTextView.kt`; Compose `TextStringRichNode.kt`, `foundation/text/BasicText.kt`.
**Driven by** · Owner's 2026-10-01 public-text folding ruling: the action follows the visible text, without a separate row or reserved side column.

**Cause.** Android forced every rich paragraph to LTR and calculated an RTL attachment's left edge from its leading (right) edge. Its normal/opposite alignments also interpreted physical wire left/right as paragraph-relative alignment. On renderers that report occupied width, Compose requested attachment coordinates at the initial measuring width even though the native text then drew in a narrower frame. The Arabic action consequently appeared on the wrong side or overlapped the body. Flooring placeholder sizes after a density/JSON float round trip can also remove one pixel from the child, making a fitting localized label ellipsize.

**Change.** Resolve paragraphs from their first strong character while preserving physical left/right alignment; subtract attachment width for RTL runs. Before obtaining placeholder rectangles, remeasure inline text at its final drawing width if its occupied width shrinks. Round inline-child bounds outward so text fitting the declared attachment size is not clipped by the float conversion. There is no new wire field or business-specific renderer behavior.

**Verification.** Pixel native shared-component checks showed the English action immediately after the third line and the Arabic action after the RTL paragraph's ellipsis, with expansion/collapse consuming its own click (parent counter remained0). iPhone16Pro/iOS18.6 simulator showed the same corrected Arabic placement, with no overlap. Both retained an independently folded neighbouring message. Narrow120dp Turkish action truncation reproduced on both platforms before outward rounding; the final Pixel and simulator runs showed the complete action beside the last body line after repair. Evidence and remaining checks are recorded in Ronaq `docs/progress/public-text-folding.md`.

**Upstreamable.** Yes: bidi direction and attachment coordinates are general rich-text capabilities.

## 65. Report nested touch handoffs as pager drags — Android

**Files** · `core-render-android/.../list/KRRecyclerView.kt`
**Driven by** · Explore → Moments touch handoff reproduced on Pixel, 2026-10-02.

A parent pager moved through `scrollParentIfNeeded` uses `scrollBy`, which does not
enter RecyclerView's DRAGGING state. Its ordinary scroll listener therefore never
emits dragBegin. Compose's `dragsBegun` remains unchanged and a tab synchronizer
correctly rejecting stale programmatic scrolls rejects this real touch as well.
Dragging directly over the header succeeds; dragging in Explore's child pager
fails on the same build. Reference Lingo `HomeActivity.kt:1122-1170` accepts the
ViewPager2 page callback for a user gesture, including a child-edge handoff.

Emit one begin before a horizontal pager first consumes nested TYPE_TOUCH motion,
and one end after all its touch children stop. Programmatic scrolls, non-touch
flings, and gestures consumed wholly by a child produce no new pager drag.
Keep the existing nested velocity/snap calculation; the end follows it.

Verification: direct Pixel content handoff now succeeds; its repeated minimized
run still contains one failure and is not accepted as fully passing. OPPO normal
and real minimized-room states each passed five single-swipe round trips plus
Moments inner paging. See Ronaq `docs/progress/explore-moment-2026-10-02.md`
for frozen APK identities and gesture evidence. Default-off KRPagerTouch logs
provide begin/end, nested-child counts and release velocity/age for follow-up diagnosis; they are not
present in the tested OPPO artifact.

## 66. Clip asymmetric sheet corners on older Android

**File** · Android `css/decoration/KRViewDecoration.kt`
**Driven by** · Room sheets expose a rectangular backdrop outside their top corners, 2026-10-02.

Before API 33, a path Outline cannot clip children even when `clipToOutline` is true. The uniform-outline optimization in section 28 consequently skipped the only working clip for top-only rounded sheets. Select Canvas path clipping for asymmetric radii on those systems and save/restore its state through the existing drawing wrappers. Uniform circles/cards retain the fast outline path; API 33+ retains native path clipping. Glass tint, blur and safe-area coverage are unchanged.

Verification: the same native test package, using a real Kuikly context, failed four of five checks on the frozen old Pixel API 27 APK and passed all five on the repair. Tests include hardware-window pixels, rectangular child corner exclusion, square bottom coverage, sibling isolation and reused uniform/asymmetric/no-radius transitions. OPPO API 34 More, Lucky bag and Audience corners were reviewed in the real room; its additional native test package was not installed because of the system confirmation. Initial plain-context fixture runs are explicitly invalidated. See Ronaq `docs/progress/room-sheet-corner-backdrop.md` for subjects and limits.

**Upstreamable.** Yes: generic Android outline capability and Canvas-state handling.

## 67. Preserve flat two-dimensional reflection in Compose transforms

**Files** · Compose `ui/node/KNode.kt`, `KNodeReflectionTest.kt`
**Driven by** · Owner-authorized profile editor Flip repair, 2026-10-04.

Positive scale magnitudes discarded a mirrored basis's negative determinant,
turning horizontal reflection into a 180-degree rotation. For nonsingular,
orthogonal, flat affine2D matrices, retain that determinant in signed scaleX
and restore a proper rotation basis before extracting angles. Explicit guards
leave3D, perspective, singular and unsupported shear paths unchanged. The Attr
wire format, translations, pivot and public API are unchanged; internal test
visibility allows checking the actual emitted native transform values.

Verification: pre-fix Attr-wire tests reproduce sign loss and a reversed Y
basis. Focused tests cover both mirror axes, quarter/arbitrary rotation,
nonuniform scale, translation, repeated flip/reset and legacy controls. Native
recognizable image/export agreement and cross-renderer compatibility remain
required. In particular iOS's pre-existing combined rotation/scale order must
not be inferred correct from the common wire reconstruction test. Current
results and exact subjects: Ronaq `docs/progress/profile-media.md`, DELTA-PM-22.
This entry does not declare full native acceptance.

**Upstreamable.** Yes: general signed2D affine decomposition capability.

## 2026-10-09 Android Play API36 build baseline

The Ronaq host now targets/compiles API36. Keep this fork's default AGP8.9.2
and standalone Gradle8.11.1 wrapper (official SHA256 pinned) aligned with the
host's composite build. Kotlin2.1.21/Kuikly2.7.0/KSP2.1.21-2.0.1 retain their
existing paired identity; no rendering or business code changes. Kotlin permits
higher AGP versions beyond its fully supported table, so actual project build
evidence remains required. Authority: owner2026-10-09 requests removing the Play
target blocker; Android official API36 minimumAGP8.9.1. See host
mobile/docs/progress/android-play-api36.md for actual verification/limits.

## 68. Native pager release targets stay inside the finite page set

**Files** · `compose/.../scroller/PagerStateExtensions.kt`,
`compose/src/commonTest/.../scroller/NativePagerBoundsTest.kt`
**Driven by** · owner-approved finite Events pager; Ronaq
`docs/design/events-native.md`, Pixel crash22:35:05 on2026-10-15
**Date** · 2026-10-15

The native drag-release path clamped to inclusive `pageCount` in both the proposed
and corrected target. A forward fling beyond page2 of3 therefore published target3
through `settleTargetPage`; pixel offset clamping hid the nonexistent target on
screen, but a page consumer crashed while indexing it. Clamp both calculations to
`max(0,pageCount-1)`, including the zero-velocity result when data has shrunk. The
one-page snap policy, animation, key anchoring and pixel alignment are unchanged.
The existing calculation is internal rather than private so common tests exercise
that actual path, not a copied boundary expression. No business behavior added.

Red gate: NativePagerBoundsTest six cases ran, two failed on the old range
(repeated terminal releases and shrinking count). Green/native results are in the
linked Ronaq progress record. Existing SettleTargetPage/DragsBegun tests and three
common-target compilers accompany the change. Upstreamable: yes.

## 69. Bound native-view snapshot update observation

**Files** · compose `ui/node/KNode.kt`, `SnapshotUpdateScope.kt`, `draw/DrawModifier.kt`, `SnapshotDrawScope.kt`, common tests `SnapshotUpdateScopeTest.kt` and `SnapshotDrawScopeTest.kt`
**Date** · 2026-10-16
**Driven by** · actual OPPO production App Web stalls, Ronaq `docs/issue/app-web-performance.md`.

KNode allocated a captured onChanged callback every time runUpdate executed. Compose SnapshotStateObserver keys its ObservedScopeMap by callback identity, so repeated native-view updates appended categories that every later snapshot notification scanned. Frozen production JS confirms the allocation; the OPPO room profile's largest mapped self-work is the same observer scan.

All native-view update targets now share one callback category. Its target re-enters observed update, replacing conditional dependencies instead of calling a raw updater whose newly read states were never registered. Detached targets are ignored, existing clear-on-detach remains, and reattach observes again. This is generic renderer housekeeping; media, animations, timing, bridge and business contracts are unchanged.

Regression: repeated updates across30 scopes notify each once; conditional reads replace stale dependencies; replaced/detached/reattached scopes remain independent. Build and physical evidence are recorded in the owning Ronaq progress record; not inferred from source alone.

Additional same-mechanism defect: drawBehind passed a new `DrawModifierNode::invalidateDraw` reference every Canvas draw; production Kotlin/JS emitted a fresh function for every frame. That caused continuously growing observation categories even in a quiet room. SnapshotDrawScope now supplies one shared callback for all draw targets; notification only invalidates, and the next draw refreshes reads. KNode-only frozen experiment did not fix steady stalls; the per-draw candidate must be measured independently. No animation is removed or slowed.

Final validation: actual observer regressions5PASS; old-callback negative control5FAIL; Android framework and iOSArm64 compile pass. Frozen draw-only probe reduces8s script work6.60s→2.88s but alone fails smoothness, so no full performance win is attributed to this fork change. Ronaq's separately bounded Web-only frame reuse is also required for the measured recurring room-stall repair; see owning evidence/repair-matrix.json.

## 70. Web Canvas batches and host display pacing

**Date**: 2026-10-16. Driven by real OPPO Web gift-animation stutter;
Ronaq `docs/design/web-gift-animations.md`, DELTA-3 through DELTA-6.

Web Canvas uses the existing native JSON engine locally, retaining its lenient /
unsafe-number fallback without changing business JSON's global mode. It also
accepts the existing Android structured parameters and little-endian Float32
pathOps; temporary parameters are scoped to one call and cleared on failure.
Compose opts this wire into Web while retaining other hosts' previous choice.
Same-pass accessibility text reuses the merged semantics config already read;
no accessibility or test tags are removed or cached across passes.

Browser draw-parity tests plus exact production phone measurements are required;
current results live in the owning Ronaq progress record. The experimental rAF
Compose clock was rejected after physical playback regressed; the existing idle-
pausable Web timer remains. This entry does not declare full performance acceptance.

## 71. Keep Pager output bookkeeping out of measure read observation

**Date** · 2026-10-16
**Files** · compose `foundation/pager/PagerState.kt`, common `PagerMeasureObservationTest.kt`
**Driven by** · OPPO App Web quiet-room repeating hidden home/shell/banner measure requests; Ronaq `docs/design/web-gift-animations.md` DELTA10.

applyMeasureResult published never-equal layoutInfo, then fork alignment helpers read the same state inside the observed measure scope. Every publication therefore scheduled another measure. Bound only this output/bookkeeping method with Snapshot.withoutReadObservation; measure inputs remain observed, output writes still notify external readers, and native alignment/RTL/snap policies are unchanged. Actual-method snapshot tests fail twice on old source and must pass after this change. Physical cadence and pager regressions remain separate acceptance gates, not inferred from compilation.

## 72. Rejected pass-local semantics traversal experiment

2026-10-16: candidate child-list memoization passed3 actual-tree parity/freshness/fake-node tests and native compilers but did not establish physical smoothness improvement (finalsingleflow112VAPdraws17.39Hz withscroll/max418ms). Implementation and tests removed; evidence retained in Ronaq web-gift-animations evidence. Existing same-pass merged-config reuse (§70) remains; no new semantics cache shipped.

## 73. Explicit exclusion for retained Web view subtrees

2026-10-16 — KRView adds opt-in subtreeVisibility0/1, used only by Ronaq's
Web PreparedSheet. CSS visibility:hidden alone permits an explicitly visible
retained descendant to paint and intercept room touches. The opt-in stores the
root's authored clip-path once, applies an empty inset(50%) clip while hidden,
then restores it idempotently on reopening. It retains browser layout and native
scroll ranges/offsets; a display:none candidate failed physical nonzero-page
reopening and was replaced before acceptance. Existing generic visibility semantics and native
hosts remain unchanged; dimensions/styles/content and Kotlin measurement stay
retained. Actual renderer browser hit-testing regression plus physical room
reopen/scroll tests are required. Ronaq docs/design/web-gift-animations.md DELTA17.

## 74. Order Web pager offsets and cancel pending writes

2026-10-16 — H5ListPagingHelper applies a nonanimated transform before publishing
its scroll callback. Animated staging and completion timers belong to the helper;
a newer position, touch start, retained-view reuse, or destruction cancels stale
writes. H5ListView invokes the same cancellation at reuse/destruction. Paging
direction, snapping and authored animation duration remain unchanged. Actual
helper/list browser tests reproduce incoherent immediate coordinates and a delayed
write after destruction on the old source, then pass after the repair. This fixes
an independent ordering defect; retained Compose sheet Pager state also needed
Ronaq's separate SaveableStateHolder repair. See owning Ronaq TASK18/TASK20 evidence.

## Finite host-owned native draw and scene phase diagnostics

2026-10-17 — Optional null-by-default observer boundaries attribute Android view
recording/submission and generic Compose scene stages. Hosts explicitly own a
bounded observer lease; the framework preserves original calls, order, arguments,
return values and body exceptions even when the diagnostic callback fails.
Ordinary startup installs no observer. The Android host emits finite scene trace
sections without a platform dependency in common framework code. These are
instrumented attribution tools, not product optimizations or clean-FPS evidence.
Ronaq TASK78/D78-V retains source identity, cleanup flags and partial-boundary
limits; no effect, player, media clock, layout or quality behavior is changed.

## 75. Bound native Android Vsync callbacks behind a busy context queue

2026-10-26 — KRVsyncModule's registerVsync callback now keeps at most one
pending/running frame per registration at the native-to-context callback boundary.
Native Choreographer keeps its existing pause/resume behavior; superseded ticks
are discarded before enqueue. Every other module/event callback remains FIFO and
lossless. Finally releases the gate after callback failure. This addresses stale
frame backlog delaying ordinary events during initial layout on low-end Android;
Ronaq docs/design/splash-finish-latency.md DELTA-2. Actual helper tests exercise
slow consumers, exceptions, enqueue rejection, independent registrations and
concurrent submissions. Physical A/B remains required, not implied by tests.
Process-only kuikly.vsync.coalesce=false is the unbounded diagnostic control;
ordinary launches default to bounded, no persisted configuration.

## Pager neighbours follow visual scroll completion

2026-10-22 — Keep the last aligned beyond-viewport window while a page transition
is moving; genuinely visible and pinned pages still compose, and idle refills the
configured neighbour count. This avoids constructing the hidden third page on the
first scrolling frame without increasing the configured retention. Native snap
completion is observable independently of its offset-alignment bookkeeping.
Web transform paging now publishes scrollEnd from its own transform transitionend;
publishing a requested target offset does not mean that the CSS animation ended.
Replacing/cancelling a target removes its pending completion listener, and unchanged
transforms complete through the existing position callback. Includes regressions for
first-pixel/distant/cancelled transitions, count changes, pin deduplication and the
snap completion observer. PM work WORK-20261021-PM-H5-RESPONSE retains real-host data.

The ordinary tap detector also gives each gesture its own PressGestureScope.
A queued onPress/release can no longer have its release flags reset by the next
gesture when host input is delivered in a batch. Consumption and tap callback
ordering are unchanged; real coalesced tap/cancel/rapid-switch and child-return
regressions are recorded with the PM work. Preloading uses observable scroll/snap
completion rather than the raw host dragging marker, which can outlive a consumed
gesture.

## 76. Map native sticky Hover display positions into Compose input coordinates

**Files** · compose ui/node KNode.kt, NodeCoordinator.kt, StickyVisualCoordinates.kt; common StickyVisualCoordinatesTest.
**Driven by** · Ronaq WORK-20261124-HOME-TABS-HIT-TEST / Home category tap entering underlying room.
**Date** · 2026-11-24

Native Hover moves its frame while the retained lazy item's Compose placement remains offscreen. Keep raw placement and natural-frame cache unchanged. A vertical direct-scroller Hover exposes its current displayed delta using the observed native scroll offset; outer-coordinate conversions apply it once for points, rects and matrices. This keeps hit testing and subsequent press/move/up in the same coordinate space. Non-Hover and horizontal nodes retain zero correction. No native player, paint order, scroll protocol or public API change.

**Verification** · Five focused common JVM tests cover natural/pinned/margin/overscroll/late-cache placement, live native offset, actual coordinator roundtrip/reset, plain-node identity, and multiple layout modifiers applying once. Android native and cross-platform compilation acceptance is tracked in Ronaq docs/progress/home-sticky-hit-test.md; compilation is not host runtime evidence.

## 77. Optional host image loading for the Web ImageView

**Files** · core-render-web/base processor IImageLoadingProcessor.kt (new), KuiklyProcessor.kt; web expand components KRImageView.kt.
**Driven by** · Ronaq WORK-20261124-WEB-LARGE-IMAGE-PIPELINE — the browser decoding 36-megapixel JPEGs to draw 20px avatars (mobile/docs/issue/web-performance-20261124.md, mobile/docs/design/web-large-image-pipeline.md).
**Date** · 2026-11-25

`KuiklyProcessor.imageLoadingProcessor` is a nullable slot, null by default; with it null
every image behaves as before (the resolved URL goes to the `<img>` and the browser decodes
it). A host that registers one gets first refusal of each source in `KRImageView.setSrc`:
the source is withheld from the `<img>` until the loader answers, because writing a large
URL to the `<img>` is the very thing the loader exists to prevent. `onReady` gives a display
copy's URL to show, while load events keep reporting the SOURCE's address and size.
`onBypass` and `onFailed` both take the view's single fallback to the source itself: a
loader that failed is not a picture that failed to load. The box is forwarded on FRAME and
on change (`updateSize`). `shown()` tells the loader the newest copy is on screen, so one it
replaced is not revoked underneath it. A source applied again while the loader is producing
it, or has produced it, is not asked again. The 9-patch path and base64 images are left to
the view. The handle is released on a new source, on removal from the tree and on destroy.

Vendor-neutral: no URL policy, cache, worker or budget lives in the fork, and miniapp and
every other host see no change (nothing registers a loader there). Compose `Image(painter)`
on the Web renders through this same ImageView, so the painter and the memory-cache module
are untouched.

**Verification** · The Web base compiles; the Compose module is unchanged. On a real phone
(OPPO, Chrome) with and without a Ronaq loader over the same feed, three off/on/off groups:
the browser's decoded originals fell from 391 to 22 megapixels per window and main-thread
long-task time by 84%, pictures rendering the same (Ronaq
mobile/docs/evidence/web-large-image-pipeline/20261125-oppo-chrome). The design's absolute
frame gates were not all met there; the remaining stalls were attributed to the app's own
rendering, not to the loader. Ronaq-side limits: mobile/docs/design/web-large-image-pipeline.md §14.

### 2026-11-25 review corrections for entry 77

The optional image handle receives fit updates. Its suspend callback clears a display
copy before the host releases its URL; the host receives the view element to observe
viewport and ancestor attachment. Direct removal clears managed state, and reattachment
restarts the current request. Host scheduler/codec policy remains outside the fork.
Verification pending the integrated six-fix regression and both-device run.


## 78. Browser hover positioning respects transformed pager ancestors

**Date** · 2026-11-25
**Files** · `core-render-web/h5/.../components/H5HoverView.kt`, H5 `KuiklyRenderViewDelegator.kt`
**Driven by** · Actual Pixel Firefox Home Hot/country strip: the list starts at y62.1CSSpx but a pinned header sits at y124.2. Reference `lingoandroid/lib_home/.../HotFragment.kt:820-843` retains category selection; this fixes browser geometry only, not category/feed business behavior.

The previous shared Web hover uses viewport `position:fixed` and sums ancestor tops. H5 paging applies a transform even at translate(0), making the pager the fixed-position containing block. Adding the viewport top again leaves a62.1px gap and also risks horizontal page-coordinate drift. H5 now registers a browser-specific CSS `position:sticky` host. The authoritative FRAME y becomes its natural top margin, and a negative bottom margin cancels the corresponding flow height so separately placed hover siblings do not displace each other. The sticky top remains hoverMarginTop. FRAME updates restore this style after the common absolute-position setter; browser scrolling/resizing/paging determines pinning without JS scroll listeners or viewport-coordinate arithmetic. List isolation still confines z-order below sibling screens. Miniapp retains KRHoverView; Android/iOS/Compose coordinates are unchanged.

Verification and exact candidate identity: Ronaq `mobile/docs/issue/web-home-tabs-position-20261125.md` and `mobile/docs/evidence/web-home-tabs-20261125/`. Pixel before-change scroll geometry showed62.1px repeated error; a controlled native-sticky experiment held0px and hit-tested the opaque strip at the list top. Full compiled candidate, actual category input, resize and return checks are recorded there rather than inferred from compilation.

### 2026-11-25 integrated verification update for entry 77

The six image corrections passed the scoped codec/geometry/visibility regressions on
OPPO Chrome and Pixel Firefox. Interrupted OPPO whole-Home measurements remain invalid;
Pixel whole-Home performance remains below the absolute acceptance gate. See Ronaq
`mobile/docs/progress/web-large-image-pipeline.md` for exact subjects and limitations.

## 79. Avoid unused lazy state in BoxWithConstraints

**Date** · 2026-11-25
**File** · `compose/src/commonMain/kotlin/com/tencent/kuikly/compose/foundation/layout/BoxWithConstraints.kt`
**Driven by** · Ronaq Pixel Home profiling found repeated constraint subcomposition;
this function created a LazyListState that no layout or caller consumed.

Remove only the unused remembered LazyListState and its import. Constraint measurement,
subcomposition, placement and input behavior are unchanged. Ronaq native Android and
iOS builds succeeded; scoped Pixel native Home checks and iPhone native Home/Voice
mirror checks passed. This does not establish native FPS or complete Web performance.
