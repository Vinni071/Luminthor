#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;

// Liquid glass lens, applied to whatever is already painted behind a surface.
//
// The glass is a rounded slab with a bevelled rim. Light bends more the closer
// it is to the rim, and each colour channel bends by a slightly different
// amount, which gives the thin chromatic fringe of real glass.

// Set by the engine: size of the backdrop texture, in physical pixels.
uniform vec2 uSize;

// Everything below is in physical pixels of that same texture.
uniform vec4 uRect;         // left, top, width, height of the glass
uniform float uRadius;      // corner radius
uniform float uEdge;        // width of the bevelled rim
uniform float uBend;        // displacement at the rim; > 0 pulls in the outside
uniform float uZoom;        // magnification of the flat centre
uniform float uChroma;      // relative difference between red and blue bending
uniform float uBlur;        // blur radius
uniform float uSaturation;

uniform sampler2D uBackdrop;

out vec4 fragColor;

const int TAPS = 16;
const float GOLDEN_ANGLE = 2.39996323;

vec3 backdrop(vec2 position) {
  vec2 uv = clamp(position / uSize, vec2(0.001), vec2(0.999));
// Up to Flutter 3.44, OpenGL ES stored the backdrop upside down. Newer engines
// define the macro below and already deliver it upright.
#if defined(IMPELLER_TARGET_OPENGLES) && !defined(IMPELLER_OPENGLES_UNFLIPPED_DEPRECATED)
  uv.y = 1.0 - uv.y;
#endif
  return texture(uBackdrop, uv).rgb;
}

float roundedBox(vec2 p, vec2 halfSize, float radius) {
  vec2 q = abs(p) - halfSize + radius;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
}

void main() {
  vec2 halfSize = uRect.zw * 0.5;
  vec2 center = uRect.xy + halfSize;
  vec2 p = FlutterFragCoord().xy - center;
  float radius = min(uRadius, min(halfSize.x, halfSize.y));

  float d = roundedBox(p, halfSize, radius);
  vec2 e = vec2(1.0, 0.0);
  vec2 gradient = vec2(
      roundedBox(p + e.xy, halfSize, radius) - roundedBox(p - e.xy, halfSize, radius),
      roundedBox(p + e.yx, halfSize, radius) - roundedBox(p - e.yx, halfSize, radius));
  vec2 normal = gradient / max(length(gradient), 0.0001);

  // 0 on the flat centre, 1 on the rim, steeper towards the edge.
  float rim = clamp(1.0 + d / max(uEdge, 1.0), 0.0, 1.0);
  float bevel = rim * rim * rim;

  vec2 base = center + p / uZoom;
  vec2 shift = normal * bevel * uBend;
  vec2 red = base + shift * (1.0 + uChroma);
  vec2 green = base + shift;
  vec2 blue = base + shift * (1.0 - uChroma);

  // The rim squeezes the backdrop; blurring it there hides the aliasing.
  float blur = uBlur + abs(uBend) * bevel * 0.12;

  // Only the rim splits colours; one sample serves all three elsewhere.
  bool split = length(shift) * uChroma > 0.25;

  // Turning the taps by a different angle on each pixel hides their pattern in
  // a fine grain, like frosted glass.
  float turn = 6.2831853 * fract(52.9829189 *
      fract(dot(floor(FlutterFragCoord().xy), vec2(0.06711056, 0.00583715))));

  vec3 color = vec3(0.0);
  for (int i = 0; i < TAPS; i++) {
    float angle = turn + float(i) * GOLDEN_ANGLE;
    float reach = blur * sqrt((float(i) + 0.5) / float(TAPS));
    vec2 tap = vec2(cos(angle), sin(angle)) * reach;
    vec3 light = backdrop(green + tap);
    if (split) {
      light.r = backdrop(red + tap).r;
      light.b = backdrop(blue + tap).b;
    }
    color += light;
  }
  color /= float(TAPS);

  float luma = dot(color, vec3(0.2126, 0.7152, 0.0722));
  color = clamp(mix(vec3(luma), color, uSaturation), 0.0, 1.0);
  fragColor = vec4(color, 1.0);
}
