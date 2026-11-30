#version 140
#include "colormanagement.glsl"
#include "sdf.glsl"

uniform float windowOpacity;
uniform vec2 frameSize;
uniform float surfaceWidth;
in vec2 texcoord0;
in vec2 position0;
out vec4 fragColor;

void main()
{
    // Each output paints its part of the window at its own display scale.
    float outputScale = fwidth(position0.x) / (fwidth(texcoord0.x) * surfaceWidth);
    vec2 point = position0 / outputScale;
    vec2 halfSize = frameSize * 0.5;
    float distance = sdfRoundedBox(point, halfSize, halfSize, vec4(4.0));
    float aa = max(fwidth(distance), 0.001);
    float line = 1.0 - smoothstep(0.5 - aa * 0.5, 0.5 + aa * 0.5, abs(distance + 0.5));
    if (line == 0.0) discard;
    const vec3 burntOrange = vec3(200.0, 107.0, 52.0) / 255.0;
    vec4 color = sourceEncodingToNitsInDestinationColorspace(vec4(burntOrange, 1.0));
    fragColor = nitsToDestinationEncoding(color) * (line * windowOpacity);
}
