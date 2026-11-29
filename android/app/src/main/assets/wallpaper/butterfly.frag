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

// Swarm of glowing neon butterflies; more of them as the phone charges; light dust trails.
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

float ell(vec2 q, vec2 c, vec2 dir, vec2 r) {
  vec2 a = q - c;
  vec2 u = normalize(dir);
  return length(vec2(dot(a, u) / r.x, dot(a, vec2(-u.y, u.x)) / r.y)) - 1.0;
}

float wingDist(vec2 q) {
  float up = ell(q, vec2(0.42, 0.34), vec2(1.0, 0.85), vec2(0.5, 0.3));
  float lo = ell(q, vec2(0.28, -0.3), vec2(0.9, -1.1), vec2(0.3, 0.18));
  return min(up, lo);
}

vec2 flyPos(float id, float t) {
  float sp = 0.55 + 0.4 * hash(vec2(id, 9.0));
  return vec2(sin(t * 0.31 * sp + id * 2.1) * 0.34 + sin(t * 0.7 + id) * 0.06,
              cos(t * 0.23 * sp + id * 1.3) * 0.6 + sin(t * 0.5 + id * 3.0) * 0.1) + uTilt * 0.12;
}

void main() {
  vec2 fc = vec2(gl_FragCoord.x, uSize.y - gl_FragCoord.y);
  float md = min(uSize.x, uSize.y);
  vec2 uv = (fc - 0.5 * uSize) / md;
  uv.y = -uv.y;
  float t = uTime;
  vec3 col = backdrop(uv);
  // soft light rays from above
  col += mix(uA, uC, 0.5) * 0.08 * pow(0.5 + 0.5 * sin(uv.x * 9.0 + uv.y * 3.0 + t * 0.2), 6.0) * smoothstep(-0.6, 0.8, uv.y);

  float count = 2.0 + floor(uAmount * 8.0);
  for (int k = 0; k < 10; k++) {
    float id = float(k);
    if (id >= count) break;
    float hero = id < 0.5 ? 1.0 : 0.0;
    float depth = hero > 0.5 ? 1.0 : 0.25 + 0.6 * hash(vec2(id, 4.0));
    float size = hero > 0.5 ? 0.24 : mix(0.06, 0.12, depth);
    vec2 c = hero > 0.5 ? vec2(sin(t * 0.25) * 0.08, 0.02 + sin(t * 0.4) * 0.05) + uTilt * 0.08 : flyPos(id, t);
    vec2 c2 = hero > 0.5 ? vec2(sin((t + 0.05) * 0.25) * 0.08, 0.02) : flyPos(id, t + 0.05);
    vec2 vel = c2 - c;
    float head = clamp(vel.x * 25.0, -0.5, 0.5);
    // dust trail
    for (int j = 1; j < 7; j++) {
      float fj = float(j);
      vec2 tp = flyPos(id, t - fj * 0.12) + vec2(sin(fj * 3.0 + id), cos(fj * 2.0)) * 0.01;
      float td = length(uv - tp);
      col += mix(uA, uC, depth) * smoothstep(0.006, 0.0, td) * (1.0 - fj / 7.0) * 0.8 * depth;
    }
    vec2 q = rot(head) * (uv - c) / size;
    float flap = 0.2 + 0.8 * abs(sin(t * (hero > 0.5 ? 3.2 : 7.0 + 3.0 * depth) + id * 1.7));
    vec2 wq = vec2(abs(q.x) / flap, q.y);
    float w = wingDist(wq);
    vec3 wc1 = mix(uA, uB, depth);
    vec3 wc2 = mix(uC, vec3(1.0), 0.2);
    if (w < 0.0) {
      float r = length(wq);
      float veins = smoothstep(0.9, 1.0, abs(sin(atan(wq.y, wq.x) * 7.0)));
      float spots = smoothstep(0.12, 0.05, length(wq - vec2(0.62, 0.36))) + smoothstep(0.08, 0.03, length(wq - vec2(0.36, -0.36)));
      vec3 wc = mix(wc1 * 1.2, wc2 * 1.3, smoothstep(0.15, 0.85, r)) * (0.7 + 0.6 * uGlow);
      wc += mix(wc2, vec3(1.0), 0.6) * smoothstep(-0.14, 0.0, w) * 1.3;
      wc += vec3(1.0) * veins * 0.25 + vec3(1.0) * spots * 0.9;
      wc *= 0.6 + 0.4 * flap;
      col = mix(col, wc * (0.55 + 0.6 * depth), 0.8) + wc * 0.15;
    }
    col += mix(wc1, wc2, 0.5) * exp(-max(w, 0.0) * 3.0) * 0.35 * (0.4 + depth) * uGlow;
    float body = length(q / vec2(0.05, 0.32)) - 1.0;
    if (body < 0.0) col = mix(col, vec3(0.05) + wc2 * 0.3, 0.9);
  }

  col *= 1.0 - 0.35 * dot(uv, uv);
  fragColor = vec4(tone(col * 1.1), 1.0);
}
