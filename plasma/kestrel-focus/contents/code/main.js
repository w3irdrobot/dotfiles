"use strict";

// KWin's Border shader trait exposes frame-relative vertex positions, including
// on windows whose client or animated decoration draws its own shadow.
const borderTrait = 1 << 8;
const shader = effect.addFragmentShader(Effect.MapTexture | borderTrait, "outline.frag");
let outlined = null;
let animation;
let widthAtFocus;

// EffectWindow reports maximize transitions. For a window that predates the
// effect, recognize the work area on a Kestrel output with or without its panel.
function fillsWorkArea(window) {
    const frame = window.geometry;
    const screen = window.screen.geometry;
    const aligned = frame.x === screen.x && frame.width === screen.width &&
        frame.y + frame.height === screen.y + screen.height;
    if (!aligned) return false;
    if (frame.y === screen.y) return true;
    return effects.stackingOrder.some(panel => panel.dock && panel.screen === window.screen &&
        panel.y === screen.y && panel.y + panel.height === frame.y);
}

function focusTarget() {
    const window = effects.activeWindow;
    if (!window || window.fullScreen || window.minimized || window.popupWindow) return null;
    if (!window.normalWindow && !window.dialog) return null;
    if (window.kestrelMaximized ?? fillsWorkArea(window)) return null;
    return window;
}

function update() {
    const target = focusTarget();
    if (outlined && target !== outlined) {
        cancel(animation);
        outlined = null;
    }
    if (!target) return;

    if (target !== outlined) widthAtFocus = target.width;
    // KWin scales the shadow margins of its crossfade surface as the window resizes.
    const shadowWidth = target.expandedGeometry.width - target.width;
    const surfaceWidth = target.width + shadowWidth * target.width / widthAtFocus;
    effect.setUniform(shader, "surfaceWidth", surfaceWidth);
    effect.setUniform(shader, "frameSize", [target.width, target.height]);
    effect.setUniform(shader, "windowOpacity", target.opacity);
    if (target !== outlined) {
        animation = set({
            window: target,
            duration: 1,
            keepAlive: false,
            // A completed crossfade paints the live client below the outline.
            // KWin otherwise shows the shader's snapshot for as long as it is set.
            animations: [
                { type: Effect.CrossFadePrevious, frozenTime: 1 },
                { type: Effect.Shader, fragmentShader: shader }
            ]
        });
        outlined = target;
    }
}

function watch(window) {
    if (!window.normalWindow && !window.dialog) return;
    window.windowMaximizedStateChanged.connect((w, horizontal, vertical) => {
        w.kestrelMaximized = horizontal && vertical;
        if (w === effects.activeWindow) update();
    });
    const updateActive = () => {
        if (window === effects.activeWindow) update();
    };
    window.windowFullScreenChanged.connect(updateActive);
    window.windowFrameGeometryChanged.connect(updateActive);
    window.windowExpandedGeometryChanged.connect(updateActive);
    window.windowOpacityChanged.connect(updateActive);
}

effects.windowAdded.connect(watch);
effects.windowActivated.connect(update);
for (const window of effects.stackingOrder) watch(window);
update();
