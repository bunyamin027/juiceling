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

// Plasma globe: tendrils from the electrode to the glass; more and brighter with charge; tilt steers them.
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

float angDiff(float a, float b) {
  float d = mod(a - b + PI, 2.0 * PI) - PI;
  return abs(d);
}

void main() {
  vec2 fc = vec2(gl_FragCoord.x, uSize.y - gl_FragCoord.y);
  float md = min(uSize.x, uSize.y);
  vec2 uv = (fc - 0.5 * uSize) / md;
  uv.y = -uv.y;
  vec3 col = backdrop(uv) * 0.7;
  vec2 c = vec2(0.0, -0.08);
  vec2 p = uv - c;
  float R = 0.36;
  float r = length(p);
  float ang = atan(p.y, p.x);

  // base pedestal
  vec2 bp = uv - vec2(0.0, c.y - R - 0.02);
  float baseW = 0.14 + max(0.0, -bp.y) * 0.5;
  float base = step(abs(bp.x), baseW) * step(-0.2, bp.y) * step(bp.y, 0.04);
  vec3 bcol = vec3(0.05, 0.05, 0.06) + vec3(0.25) * pow(1.0 - abs(bp.x) / baseW, 6.0) * 0.4;
  bcol += mix(uA, uC, 0.5) * exp(-abs(bp.y - 0.03) * 90.0) * 0.8 * uGlow;
  col = mix(col, bcol, base);

  // glass sphere interior
  float inside = smoothstep(R + 0.003, R - 0.003, r);
  vec3 gcol = uBg * 0.25 + mix(uA, uB, 0.5) * 0.08 * (1.0 - r / R);
  gcol += mix(uA, uC, 0.5) * exp(-r * 8.0) * 0.4 * uGlow;

  // tendrils
  float count = 4.0 + floor(uAmount * 9.0);
  vec2 tiltDir = uTilt;
  float tiltAng = atan(-tiltDir.y + 0.0001, tiltDir.x + 0.0001);
  float tiltPow = clamp(length(tiltDir) * 1.5, 0.0, 1.0);
  for (int k = 0; k < 13; k++) {
    float fk = float(k);
    if (fk >= count) break;
    float baseA = fk / count * 2.0 * PI + 0.35 * sin(uTime * 0.4 + fk * 1.7) + noise(vec2(fk, uTime * 0.3)) * 1.2;
    baseA = mix(baseA, tiltAng + (fk / count - 0.5) * 1.2, tiltPow * 0.7);
    float s = clamp(r / R, 0.0, 1.0);
    float wander = (noise(vec2(s * 3.0 + fk * 5.0, uTime * 1.3 + fk)) - 0.5) * 1.4 * s
                 + (noise(vec2(s * 12.0 + fk, uTime * 4.0)) - 0.5) * 0.25 * s;
    float a = baseA + wander;
    float d = angDiff(ang, a) * r;
    float w = mix(0.006, 0.0025, s);
    vec3 tc = mix(mix(uA, vec3(1.0), 0.4), uC, s);
    float flick = 0.75 + 0.25 * sin(uTime * 30.0 + fk * 3.0);
    gcol += tc * (exp(-d / w) * 1.2 + exp(-d * 60.0) * 0.18) * flick * smoothstep(0.05, 0.12, r) * (0.6 + 0.6 * uGlow);
    // hot spot where the tendril touches the glass
    vec2 hp = vec2(cos(a), sin(a)) * R;
    float hd = length(p - vec2(cos(baseA + (noise(vec2(3.0 + fk * 5.0, uTime * 1.3 + fk)) - 0.5) * 1.4), sin(baseA + (noise(vec2(3.0 + fk * 5.0, uTime * 1.3 + fk)) - 0.5) * 1.4)) * R);
    gcol += uC * exp(-hd * 45.0) * 0.5 * flick;
  }

  // electrode
  float er = 0.05 + 0.015 * sin(uTime * 8.0);
  gcol += mix(vec3(1.0), uA, 0.3) * (smoothstep(er, er * 0.6, r) * 1.5 + exp(-r * 25.0) * 0.8);

  // glass rim and highlights
  float rim = smoothstep(R - 0.05, R, r) * inside;
  gcol += mix(uA, vec3(1.0), 0.4) * pow(rim, 3.0) * 0.6;
  vec2 hl = p - vec2(-0.14, 0.17);
  gcol += vec3(1.0) * smoothstep(0.09, 0.0, length(hl * vec2(1.0, 1.8))) * 0.25;
  gcol += vec3(1.0) * smoothstep(0.012, 0.0, abs(r - R * 0.93)) * smoothstep(0.5, 1.5, ang) * smoothstep(2.6, 1.8, ang) * 0.35;

  col = mix(col, gcol, inside);
  col += mix(uA, uC, 0.5) * exp(-abs(r - R) * 30.0) * 0.25 * uGlow;

  col *= 1.0 - 0.35 * dot(uv, uv);
  fragColor = vec4(tone(col * 1.1), 1.0);
}
