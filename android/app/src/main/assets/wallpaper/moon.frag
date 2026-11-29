#version 300 es
precision highp float;
precision highp int;
uniform vec2 uSize;
uniform float uTime;
uniform float uAmount;
uniform float uGlow;
uniform vec2 uTilt;
uniform float uVariant;
uniform vec3 uBg;
uniform vec3 uA;
uniform vec3 uB;
uniform vec3 uC;

out vec4 fragColor;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float noise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  f = f * f * (3.0 - 2.0 * f);
  return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
             mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
  float v = 0.0;
  float a = 0.5;
  for (int i = 0; i < 5; i++) {
    v += a * noise(p);
    p *= 2.03;
    a *= 0.5;
  }
  return v;
}

mat2 rot(float a) {
  float c = cos(a);
  float s = sin(a);
  return mat2(c, -s, s, c);
}

vec3 tone(vec3 c) {
  c = max(c, vec3(0.0));
  float m = max(max(c.r, c.g), c.b);
  if (m < 0.0001) return c;
  vec3 o = c * ((1.0 - exp(-m * 1.3)) / m);
  return mix(o, vec3(1.0), smoothstep(1.4, 3.5, m) * 0.3);
}

const float PI = 3.14159265;

vec3 backdrop(vec2 uv) {
  vec3 col = uBg * 0.06;
  // big colored light swirls at the sides
  vec2 q = rot(0.6) * uv;
  float sw1 = fbm(vec2(q.x * 1.3 + uTime * 0.05, q.y * 0.6 - uTime * 0.08));
  float band1 = exp(-abs(uv.x + 0.45 + 0.25 * sin(uv.y * 2.5 + uTime * 0.3) + (sw1 - 0.5) * 0.5) * 7.0);
  float band2 = exp(-abs(uv.x - 0.5 + 0.2 * cos(uv.y * 2.0 - uTime * 0.25) - (sw1 - 0.5) * 0.4) * 8.0);
  col += uC * band1 * 0.55 * (0.6 + 0.4 * sw1);
  col += uB * band2 * 0.45 * (0.6 + 0.4 * sw1);
  col += uA * 0.22 * uGlow * exp(-length(uv - vec2(0.0, -0.08)) * 3.2) * (0.3 + uAmount);
  for (int i = 0; i < 7; i++) {
    float fi = float(i);
    vec2 bp = vec2(hash(vec2(fi, 1.0)) - 0.5, hash(vec2(fi, 2.0)) - 0.5) * vec2(1.0, 1.8);
    bp += 0.04 * vec2(sin(uTime * 0.3 + fi), cos(uTime * 0.25 + fi * 2.0));
    float r = 0.025 + 0.05 * hash(vec2(fi, 3.0));
    float d = length(uv - bp);
    col += mix(uC, vec3(1.0, 0.85, 0.5), hash(vec2(fi, 4.0)) * 0.5) * 0.18 * smoothstep(r, r * 0.2, d);
  }
  return col;
}

// The moon waxes with charge: crescent at low battery, full moon at 100%. Sea reflection below.
vec3 moonColor(vec2 q, float R, float phi) {
  float r = length(q) / R;
  vec3 n = vec3(q / R, sqrt(max(1.0 - r * r, 0.0)));
  vec3 L = vec3(sin(phi), 0.12, -cos(phi));
  float lit = smoothstep(-0.04, 0.06, dot(n, normalize(L)));
  vec2 tc = n.xy * 2.4 + vec2(uVariant * 1.7, 0.0);
  float maria = smoothstep(0.45, 0.62, fbm(tc * 1.3));
  float craters = 0.0;
  for (int k = 0; k < 7; k++) {
    float fk = float(k);
    vec2 cc = vec2(hash(vec2(fk, 1.0)), hash(vec2(fk, 2.0))) * 1.6 - 0.8;
    float cr = 0.06 + 0.1 * hash(vec2(fk, 3.0));
    float d = length(n.xy - cc) / cr;
    craters += smoothstep(1.0, 0.85, d) * 0.25 - smoothstep(1.15, 1.0, d) * smoothstep(0.9, 1.0, d) * 0.3;
  }
  vec3 surf = mix(vec3(0.92, 0.9, 0.86), vec3(0.55, 0.56, 0.6), maria * 0.7) * (0.85 + 0.25 * fbm(tc * 6.0)) - craters * 0.4;
  surf = mix(surf, surf * mix(vec3(1.0), uC, 0.25), 0.5);
  vec3 dayc = surf * (0.25 + 0.95 * max(dot(n, normalize(L)), 0.0) + 0.25) * (0.8 + 0.4 * uGlow);
  vec3 earthshine = surf * 0.06 + uA * 0.03;
  return mix(earthshine, dayc, lit);
}

void main() {
  vec2 fc = vec2(gl_FragCoord.x, uSize.y - gl_FragCoord.y);
  float md = min(uSize.x, uSize.y);
  vec2 uv = (fc - 0.5 * uSize) / md;
  uv.y = -uv.y;
  float t = uTime;
  float f = clamp(uAmount, 0.02, 1.0);
  float phi = acos(1.0 - 2.0 * f);
  float sea = -0.42;
  vec2 mc = vec2(uTilt.x * 0.03, 0.02 + uTilt.y * 0.02);
  float R = 0.27;
  vec2 p = uv;
  bool refl = p.y < sea;
  if (refl) p = vec2(p.x + 0.01 * sin(p.y * 90.0 + t * 2.0) * (sea - p.y) * 6.0, 2.0 * sea - p.y);

  vec3 col = mix(uBg * 0.5, mix(uA, uBg, 0.6) * 0.8, smoothstep(0.8, -0.4, p.y));
  col += step(0.997, hash(floor(fc / 2.0))) * (0.5 + 0.5 * sin(t * 2.0 + hash(floor(fc / 2.0)) * 40.0)) * (1.0 - f * 0.6);
  vec2 q = p - mc;
  float r = length(q);
  col += mix(uA, uC, 0.5) * exp(-max(r - R, 0.0) * 6.0) * 0.35 * (0.2 + f) * uGlow;
  col += vec3(0.9, 0.9, 1.0) * exp(-max(r - R, 0.0) * 25.0) * 0.25 * f;
  if (r < R + 0.002) {
    vec3 m = moonColor(q, R, phi);
    col = mix(col, m, smoothstep(R + 0.002, R - 0.002, r));
  }
  // drifting clouds
  float cl = fbm(vec2(p.x * 2.5 + t * 0.03, p.y * 6.0));
  col = mix(col, mix(uB, vec3(0.9), 0.3) * 0.35 * (0.4 + f), smoothstep(0.55, 0.8, cl) * 0.6 * smoothstep(sea, sea + 0.3, p.y));
  if (refl) {
    col *= 0.45;
    col += vec3(0.9, 0.9, 1.0) * f * 0.25 * exp(-abs(uv.x - mc.x) * 18.0) * step(0.5, hash(vec2(floor(uv.y * 120.0), floor(t * 3.0)))) ;
  }
  // distant shore line
  float shore = sea + 0.015 + 0.02 * fbm(vec2(uv.x * 4.0 + uVariant, 3.0)) * smoothstep(0.1, 0.5, abs(uv.x));
  if (uv.y > sea && uv.y < shore) col = uBg * 0.15;
  col *= 1.0 - 0.35 * dot(uv, uv);
  fragColor = vec4(tone(col * 1.1), 1.0);
}
