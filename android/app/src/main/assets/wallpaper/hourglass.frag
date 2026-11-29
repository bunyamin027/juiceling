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

// Neon hourglass: the lower bulb fills with glowing sand as the phone charges.
float bulbW(float y) { return 0.018 + 0.2 * pow(max(sin(PI * clamp(abs(y) / 0.4, 0.0, 1.0)), 0.0), 0.75); }

void main() {
  vec2 fc = vec2(gl_FragCoord.x, uSize.y - gl_FragCoord.y);
  float md = min(uSize.x, uSize.y);
  vec2 uv = (fc - 0.5 * uSize) / md;
  uv.y = -uv.y;
  float t = uTime;
  vec3 col = backdrop(uv);
  vec2 p = uv - vec2(0.0, -0.06);
  p.x -= p.y * uTilt.x * 0.08;
  float w = bulbW(p.y);
  float inside = step(abs(p.x), w) * step(abs(p.y), 0.4);
  float grain = hash(floor(fc / 1.5) + floor(t * 6.0));

  col += mix(uA, uC, 0.5) * exp(-abs(abs(p.x) - w) * 60.0) * step(abs(p.y), 0.4) * 0.35 * uGlow;
  if (inside > 0.5) {
    vec3 g = uBg * 0.3 + mix(uA, uB, 0.5) * 0.05;
    float a = uAmount;
    float mound = 0.06 * (1.0 - clamp(abs(p.x) / 0.2, 0.0, 1.0));
    float lowSurf = -0.4 + a * 0.34 + mound * a;
    float topSurf = 0.03 + (1.0 - a) * 0.34 - 0.07 * (1.0 - clamp(abs(p.x) / 0.18, 0.0, 1.0)) * (1.0 - a);
    vec3 sand = mix(uA, uC, 0.3 + 0.4 * grain) * (0.9 + 0.6 * uGlow) * (0.75 + 0.35 * grain);
    if (p.y < 0.0 && p.y < lowSurf) g = sand * (0.7 + 0.3 * smoothstep(lowSurf - 0.2, lowSurf, p.y));
    if (p.y > 0.03 && p.y < topSurf) g = sand * 0.85;
    if (p.y < 0.0 && abs(p.y - lowSurf) < 0.006) g += vec3(1.0) * 0.5;
    // falling stream
    if (a < 0.999 && p.y < 0.03 && p.y > lowSurf) {
      float s = smoothstep(0.006, 0.0, abs(p.x + 0.002 * sin(p.y * 80.0 + t * 20.0)));
      g += mix(uC, vec3(1.0), 0.4) * s * (0.8 + 0.4 * step(0.5, hash(vec2(floor(p.y * 200.0 + t * 60.0), 1.0))));
    }
    // glass sheen
    float nx = p.x / w;
    g += vec3(1.0) * smoothstep(0.08, 0.0, abs(nx + 0.6)) * 0.22 + vec3(1.0) * smoothstep(0.85, 1.0, abs(nx)) * 0.3;
    col = g;
  }
  // frame plates and posts
  for (int k = 0; k < 2; k++) {
    float sy = k == 0 ? 0.43 : -0.43;
    vec2 q = p - vec2(0.0, sy);
    vec2 b = abs(q) - vec2(0.27, 0.025);
    float d = length(max(b, 0.0)) + min(max(b.x, b.y), 0.0) - 0.01;
    if (d < 0.0) {
      vec3 m = vec3(0.18, 0.12, 0.08) * (0.6 + 0.8 * smoothstep(-0.03, 0.03, q.y)) + uC * 0.06;
      m += vec3(1.0) * smoothstep(0.005, 0.0, abs(q.y - 0.02)) * 0.25;
      col = m;
    }
    col += mix(uA, uC, 0.5) * exp(-max(d, 0.0) * 50.0) * 0.15;
  }
  for (int k = 0; k < 2; k++) {
    float sx = k == 0 ? -0.24 : 0.24;
    float d = abs(p.x - sx) - 0.012;
    if (d < 0.0 && abs(p.y) < 0.42) col = vec3(0.2, 0.14, 0.1) * (0.6 + 0.6 * smoothstep(0.012, -0.012, p.x - sx)) + uC * 0.05;
  }
  // floating sparkles
  for (int k = 0; k < 20; k++) {
    float fk = float(k);
    float life = fract(t * 0.2 * (0.5 + hash(vec2(fk, 1.0))) + hash(vec2(fk, 2.0)));
    vec2 sp = vec2((hash(vec2(fk, 3.0)) - 0.5) * 0.9, -0.5 + life * 1.1);
    col += mix(uA, uC, life) * smoothstep(0.005, 0.0, length(uv - sp)) * sin(life * PI) * 0.9;
  }
  col *= 1.0 - 0.35 * dot(uv, uv);
  fragColor = vec4(tone(col * 1.1), 1.0);
}
