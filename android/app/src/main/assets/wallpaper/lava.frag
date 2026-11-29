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

// Lava lamp: glowing wax blobs rise and merge; more of them as the phone charges.
float lampW(float y) {
  // y from -0.32 (bottom) to 0.32 (top)
  float s = (y + 0.32) / 0.64;
  return mix(0.12, 0.06, s) + 0.05 * sin(PI * s);
}

void main() {
  vec2 fc = vec2(gl_FragCoord.x, uSize.y - gl_FragCoord.y);
  float md = min(uSize.x, uSize.y);
  vec2 uv = (fc - 0.5 * uSize) / md;
  uv.y = -uv.y;
  float t = uTime;
  vec3 col = backdrop(uv) * 0.8;
  vec2 p = uv - vec2(uTilt.x * 0.01, -0.02);
  col += mix(uA, uC, 0.4) * exp(-length(p * vec2(1.6, 0.8)) * 3.5) * 0.35 * uGlow;
  float w = lampW(p.y);
  bool inGlass = abs(p.x) < w && abs(p.y) < 0.32;
  if (inGlass) {
    vec3 g = mix(uB * 0.25, uB * 0.5, smoothstep(0.32, -0.32, p.y));
    float field = 0.0;
    float n = 4.0 + floor(uAmount * 6.0);
    for (int k = 0; k < 10; k++) {
      float fk = float(k);
      if (fk >= n) break;
      float sp = 0.08 + 0.08 * hash(vec2(fk, 1.0));
      float y = -0.3 + 0.6 * (0.5 + 0.5 * sin(t * sp * (0.6 + uAmount) + fk * 2.3));
      float x = (hash(vec2(fk, 2.0)) - 0.5) * 0.08 + 0.02 * sin(t * 0.5 + fk);
      float rr = 0.03 + 0.025 * hash(vec2(fk, 3.0));
      vec2 d = (p - vec2(x, y)) * vec2(1.0, 0.8);
      field += rr * rr / max(dot(d, d), 0.00001);
    }
    // pool of wax at the bottom
    field += 0.0025 / max(pow(p.y + 0.34, 2.0), 0.00001);
    float wax = smoothstep(0.9, 1.1, field);
    vec3 wc = mix(uA, uC, smoothstep(-0.3, 0.3, p.y)) * (1.0 + 0.6 * uGlow);
    wc += vec3(1.0) * smoothstep(1.6, 3.0, field) * 0.25;
    g = mix(g, wc, wax);
    g += wc * smoothstep(0.4, 0.95, field) * (1.0 - wax) * 0.35;
    float nx = p.x / w;
    g += vec3(1.0) * smoothstep(0.1, 0.0, abs(nx + 0.6)) * 0.25 + mix(uA, vec3(1.0), 0.5) * smoothstep(0.8, 1.0, abs(nx)) * 0.4;
    col = g;
  }
  col += mix(uA, uC, 0.5) * exp(-abs(abs(p.x) - w) * 90.0) * step(abs(p.y), 0.32) * 0.3;
  // cap and base (metal cones)
  vec2 cp = p - vec2(0.0, 0.32);
  float capW = mix(0.06, 0.035, clamp(cp.y / 0.07, 0.0, 1.0));
  if (cp.y > 0.0 && cp.y < 0.07 && abs(cp.x) < capW) {
    float nx = cp.x / capW;
    col = vec3(0.55, 0.57, 0.62) * (0.3 + 0.9 * sqrt(max(1.0 - nx * nx, 0.0))) + vec3(1.0) * smoothstep(0.1, 0.0, abs(nx + 0.4)) * 0.4 + uC * 0.05;
  }
  vec2 bp = p - vec2(0.0, -0.32);
  float baseW = mix(0.12, 0.17, clamp(-bp.y / 0.16, 0.0, 1.0));
  if (bp.y < 0.0 && bp.y > -0.16 && abs(bp.x) < baseW) {
    float nx = bp.x / baseW;
    col = vec3(0.55, 0.57, 0.62) * (0.25 + 0.9 * sqrt(max(1.0 - nx * nx, 0.0))) + vec3(1.0) * smoothstep(0.08, 0.0, abs(nx + 0.4)) * 0.4 + uC * 0.05;
    col += mix(uA, uC, 0.3) * exp(-abs(bp.y) * 60.0) * 0.8 * uGlow;
  }
  col *= 1.0 - 0.35 * dot(uv, uv);
  fragColor = vec4(tone(col * 1.1), 1.0);
}
