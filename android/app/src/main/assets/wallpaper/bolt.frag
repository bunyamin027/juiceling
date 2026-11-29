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

// Neon 3D lightning bolt that fills with energy up to the charge level; arcs crawl on its edge.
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

float sdBolt(vec2 p) {
  vec2 v0 = vec2(0.06, 0.42);
  vec2 v1 = vec2(-0.17, 0.02);
  vec2 v2 = vec2(-0.01, 0.02);
  vec2 v3 = vec2(-0.09, -0.42);
  vec2 v4 = vec2(0.18, 0.05);
  vec2 v5 = vec2(0.02, 0.05);
  vec2 v6 = vec2(0.14, 0.42);
  float d = dot(p - v0, p - v0);
  float s = 1.0;
  for (int i = 0; i < 7; i++) {
    vec2 a = v0;
    vec2 b = v6;
    if (i == 1) { a = v1; b = v0; }
    if (i == 2) { a = v2; b = v1; }
    if (i == 3) { a = v3; b = v2; }
    if (i == 4) { a = v4; b = v3; }
    if (i == 5) { a = v5; b = v4; }
    if (i == 6) { a = v6; b = v5; }
    vec2 e = b - a;
    vec2 w = p - a;
    vec2 q = w - e * clamp(dot(w, e) / dot(e, e), 0.0, 1.0);
    d = min(d, dot(q, q));
    bool c1 = p.y >= a.y;
    bool c2 = p.y < b.y;
    bool c3 = e.x * w.y > e.y * w.x;
    if ((c1 && c2 && c3) || (!c1 && !c2 && !c3)) s = -s;
  }
  return s * sqrt(d) - 0.012;
}

vec3 shadeBolt(vec2 p, float t) {
  float d = sdBolt(p);
  vec3 col = vec3(0.0);
  float inside = smoothstep(0.002, -0.002, d);
  vec2 e = vec2(0.002, 0.0);
  vec2 g = vec2(sdBolt(p + e.xy) - sdBolt(p - e.xy), sdBolt(p + e.yx) - sdBolt(p - e.yx)) / 0.004;
  float bevel = clamp(-d / 0.045, 0.0, 1.0);
  vec3 n = normalize(vec3(-g * (1.0 - bevel) * 1.6, 1.0));
  float dif = max(dot(n, normalize(vec3(-0.5, 0.6, 0.7))), 0.0);
  float spec = pow(max(dot(reflect(vec3(0.0, 0.0, -1.0), n), normalize(vec3(-0.5, 0.6, 0.7))), 0.0), 30.0);
  float level = -0.42 + uAmount * 0.84 + 0.012 * sin(p.x * 40.0 + t * 4.0);
  float filled = smoothstep(level + 0.004, level - 0.004, p.y);
  float flow = fbm(vec2(p.x * 8.0, p.y * 5.0 - t * 1.5));
  vec3 energy = mix(uA * 1.2, uC * 1.3, flow) * (1.1 + 0.6 * uGlow) * (0.6 + 0.6 * bevel);
  energy += vec3(1.0) * smoothstep(0.012, 0.0, abs(p.y - level)) * 1.2;
  vec3 glass = uBg * 0.5 + mix(uA, uB, 0.5) * 0.1 + uA * dif * 0.15;
  col = mix(glass, energy, filled);
  col += vec3(1.0) * spec * 0.9 + mix(uA, uC, 0.5) * (1.0 - bevel) * 0.9;
  return col * inside;
}

void main() {
  vec2 fc = vec2(gl_FragCoord.x, uSize.y - gl_FragCoord.y);
  float md = min(uSize.x, uSize.y);
  vec2 uv = (fc - 0.5 * uSize) / md;
  uv.y = -uv.y;
  float t = uTime;
  vec3 col = backdrop(uv);
  float sc = 0.95;
  vec2 c = vec2(uTilt.x * 0.02, -0.04);
  vec2 p = (uv - c) / sc;
  p.x += p.y * uTilt.x * 0.15;
  float d = sdBolt(p);

  // outer neon glow and floor reflection
  col += mix(uA, uC, 0.4) * (exp(-max(d, 0.0) * 22.0) * 0.55 + exp(-max(d, 0.0) * 6.0) * 0.2) * (0.4 + 0.8 * uAmount) * uGlow;
  vec2 rp = vec2(p.x, -0.9 - p.y);
  float rd = sdBolt(rp);
  float floorY = -0.47;
  if (p.y < floorY) {
    col += shadeBolt(rp, t) * 0.18 * smoothstep(-0.9, floorY, p.y);
    col += mix(uA, uC, 0.4) * exp(-max(rd, 0.0) * 20.0) * 0.15;
  }
  col += mix(uA, uC, 0.5) * exp(-abs(p.y - floorY) * 60.0) * smoothstep(0.5, 0.0, abs(p.x)) * 0.35 * uGlow;

  vec3 b = shadeBolt(p, t);
  col = mix(col, b, smoothstep(0.002, -0.002, d));

  // electric arcs crawling along the edge
  float ang = atan(p.y, p.x);
  for (int k = 0; k < 3; k++) {
    float fk = float(k);
    float slot = floor(t * 8.0 + fk * 5.0);
    float jag = (noise(vec2(ang * 9.0 + fk * 4.0, slot)) - 0.5) * 0.03;
    float ad = abs(d - 0.018 - jag);
    float on = step(0.55, noise(vec2(ang * 2.5 + t * 3.0 * (fk + 1.0), fk * 7.0))) * step(0.3, hash(vec2(slot, fk)));
    col += mix(vec3(0.85, 0.95, 1.0), uC, 0.3) * (exp(-ad * 500.0) * 1.4 + exp(-ad * 80.0) * 0.25) * on * (0.4 + uAmount);
  }

  // sparks rising
  for (int k = 0; k < 24; k++) {
    float fk = float(k);
    float life = fract(t * (0.3 + 0.3 * hash(vec2(fk, 1.0))) + hash(vec2(fk, 2.0)));
    vec2 sp = vec2((hash(vec2(fk, 3.0)) - 0.5) * 0.6 + sin(life * 6.0 + fk) * 0.03, -0.45 + life * 1.1);
    float sd = length(p - sp);
    col += mix(uC, uA, life) * smoothstep(0.006, 0.0, sd) * (1.0 - life) * (0.5 + uAmount);
  }

  col *= 1.0 - 0.35 * dot(uv, uv);
  fragColor = vec4(tone(col * 1.1), 1.0);
}
