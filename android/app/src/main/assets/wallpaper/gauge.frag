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

// Neon speedometer: needle locked to charge, lit scale, metal bezel, sparks.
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

float sweepAngle() { return radians(mod(uVariant, 2.0) < 0.5 ? 270.0 : 240.0); }

float segDist(vec2 p, vec2 a, vec2 b, out float h) {
  vec2 pa = p - a;
  vec2 ba = b - a;
  h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
  return length(pa - ba * h);
}

void main() {
  vec2 fc = vec2(gl_FragCoord.x, uSize.y - gl_FragCoord.y);
  float md = min(uSize.x, uSize.y);
  vec2 uv = (fc - 0.5 * uSize) / md;
  uv.y = -uv.y;
  vec3 col = backdrop(uv);

  vec2 c = vec2(0.0, -0.04);
  vec2 p = uv - c;
  p += uTilt * 0.025 * length(p);
  float r = length(p);
  float ang = atan(p.y, p.x);
  float sweep = sweepAngle();
  float a0 = PI * 0.5 + sweep * 0.5;
  float tt = mod(a0 - ang + 4.0 * PI, 2.0 * PI) / sweep;
  float inArc = step(tt, 1.0);
  float R = 0.4;

  // rev jitter, stronger when charge is high
  float level = clamp(uAmount + sin(uTime * 13.0) * 0.004 + sin(uTime * 7.3) * 0.006 * uAmount, 0.0, 1.0);

  // outer glow halo
  col += mix(uA, uC, 0.5) * exp(-abs(r - R) * 18.0) * 0.25 * uGlow;

  // dial face
  float face = smoothstep(R + 0.003, R - 0.003, r);
  vec3 fcol = uBg * 0.35 + vec3(0.015) * sin(r * 420.0) + mix(uA, uC, 0.5) * 0.08 * exp(-r * 6.0);
  fcol += uA * 0.12 * smoothstep(0.32, 0.18, r) * uGlow;
  col = mix(col, fcol, face);

  // metal bezel
  float bez = smoothstep(R - 0.004, R, r) * smoothstep(R + 0.042, R + 0.036, r);
  float bn = (r - R) / 0.04;
  float sheen = 0.5 + 0.5 * cos(ang - 2.2 - uTilt.x);
  vec3 metal = vec3(0.22, 0.23, 0.27) * (0.35 + 1.4 * sheen * (1.0 - abs(bn - 0.5) * 1.6)) + uC * 0.08;
  metal += vec3(1.0) * pow(sheen, 12.0) * smoothstep(0.6, 0.2, abs(bn - 0.4)) * 0.6;
  col = mix(col, metal, bez);

  // scale track
  float tr = 0.335;
  float track = smoothstep(0.016, 0.010, abs(r - tr)) * inArc;
  float lit = step(tt, level) * inArc;
  vec3 grad = mix(uA, uC, tt);
  col = mix(col, uBg * 0.6 + grad * 0.08, track * (1.0 - lit));
  col = mix(col, grad * 1.5 + 0.15, track * lit);
  col += grad * exp(-abs(r - tr) * 55.0) * 0.6 * lit * uGlow;

  // ticks
  float f10 = abs(fract(tt * 10.0 + 0.5) - 0.5) / 10.0 * sweep * r;
  float f50 = abs(fract(tt * 50.0 + 0.5) - 0.5) / 50.0 * sweep * r;
  float major = smoothstep(0.0032, 0.0018, f10) * step(0.262, r) * step(r, 0.305);
  float minor = smoothstep(0.0018, 0.0008, f50) * step(0.288, r) * step(r, 0.305);
  float tick = max(major, minor * 0.7) * step(tt, 1.002);
  vec3 tc = mix(vec3(0.35), grad * 1.6 + 0.2, step(tt, level));
  col = mix(col, tc, tick);
  // red zone
  col += vec3(1.0, 0.15, 0.1) * smoothstep(0.85, 0.9, tt) * inArc * smoothstep(0.012, 0.0, abs(r - 0.245)) * 0.8;

  // needle
  float na = a0 - level * sweep;
  vec2 dir = vec2(cos(na), sin(na));
  float hh;
  float d = segDist(p, -dir * 0.05, dir * 0.31, hh);
  float w = mix(0.012, 0.0025, hh);
  float needle = smoothstep(w, w - 0.0025, d);
  vec3 ncol = mix(mix(uC, vec3(1.0, 0.3, 0.2), 0.4), vec3(1.0, 0.95, 0.85), smoothstep(0.004, 0.0, d) * 0.7);
  col += mix(uC, vec3(1.0, 0.35, 0.2), 0.4) * exp(-d * 70.0) * 0.55 * uGlow;
  // needle shadow
  float ds = segDist(p - vec2(0.01, -0.012), -dir * 0.05, dir * 0.31, hh);
  col *= 1.0 - 0.5 * smoothstep(0.02, 0.0, ds) * face;
  col = mix(col, ncol * 1.3, needle);

  // hub
  float hub = smoothstep(0.052, 0.048, r);
  vec2 hn = p / 0.05;
  float hs = clamp(1.0 - length(hn - vec2(-0.35, 0.35)), 0.0, 1.0);
  vec3 hcol = vec3(0.12, 0.13, 0.16) + vec3(0.8) * pow(hs, 3.0) + uC * 0.15;
  hcol = mix(hcol, uC * 1.4, smoothstep(0.022, 0.018, r) * smoothstep(0.012, 0.016, r));
  col = mix(col, hcol, hub);

  // sparks from the needle tip
  vec2 tip = dir * 0.31;
  for (int k = 0; k < 16; k++) {
    float fk = float(k);
    float life = fract(uTime * (0.9 + hash(vec2(fk, 1.0))) + hash(vec2(fk, 2.0)));
    vec2 v = vec2(hash(vec2(fk, 3.0)) - 0.5, hash(vec2(fk, 4.0)) * 0.6 + 0.1) * 0.35;
    vec2 sp = tip + v * life + vec2(0.0, -0.25) * life * life;
    float sd = length(p - sp);
    float fade = (1.0 - life) * smoothstep(0.0, 0.05, life);
    col += mix(vec3(1.0, 0.8, 0.4), uC, life) * (smoothstep(0.006, 0.0, sd) * 1.5 + exp(-sd * 120.0) * 0.4) * fade * (0.3 + uAmount);
  }

  col *= 1.0 - 0.35 * dot(uv, uv);
  fragColor = vec4(tone(col * 1.15), 1.0);
}
