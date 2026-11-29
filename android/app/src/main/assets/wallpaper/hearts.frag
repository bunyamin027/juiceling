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

// Retro pixel hearts: each heart is 10% of the battery; a pixel power bar and CRT glow.
float dot2(vec2 v) { return dot(v, v); }

float sdHeart(vec2 p) {
  p.x = abs(p.x);
  if (p.y + p.x > 1.0) return sqrt(dot2(p - vec2(0.25, 0.75))) - sqrt(2.0) / 4.0;
  return sqrt(min(dot2(p - vec2(0.0, 1.0)), dot2(p - 0.5 * max(p.x + p.y, 0.0)))) * sign(p.x - p.y);
}

vec3 scene(vec2 fcq) {
  float md = min(uSize.x, uSize.y);
  vec2 uv = (fcq - 0.5 * uSize) / md;
  uv.y = -uv.y;
  float t = uTime;
  vec3 col = uBg * 0.25;
  // scrolling pixel stars
  vec2 sq = floor((uv + vec2(t * 0.02, 0.0)) * 60.0);
  col += step(0.985, hash(sq)) * mix(uB, vec3(1.0), 0.5) * (0.4 + 0.6 * step(0.5, fract(t * 2.0 + hash(sq + 1.0))));
  // grid floor
  if (uv.y < -0.3) {
    float z = 0.1 / (-0.3 - uv.y + 0.001);
    float gx = abs(fract(uv.x * z * 3.0 + 0.5) - 0.5);
    float gz = abs(fract(z + t * 0.8) - 0.5);
    col += uB * max(step(0.44, gx) * smoothstep(12.0, 3.0, z), step(0.44, gz)) * exp(-z * 0.3) * 0.8;
  }
  // hearts: 2 rows x 5
  float level = uAmount * 10.0;
  for (int k = 0; k < 10; k++) {
    float fk = float(k);
    float row = floor(fk / 5.0);
    float colIdx = mod(fk, 5.0);
    vec2 hc = vec2((colIdx - 2.0) * 0.17, 0.16 - row * 0.18);
    float fill = clamp(level - fk, 0.0, 1.0);
    float beat = (fill > 0.0 && fill < 1.0) || (fk == floor(level - 0.001) && level >= 10.0) ? 1.0 + 0.08 * max(sin(t * 8.0), 0.0) : 1.0;
    vec2 q = (uv - hc) / (0.075 * beat);
    q.y += 0.55;
    float d = sdHeart(q);
    if (d < 0.0) {
      vec3 hcCol = mix(uA, uC, 0.25);
      bool filled = (q.x + 0.6) / 1.2 < fill;
      vec3 c = filled ? hcCol * (1.2 + 0.5 * uGlow) : uBg * 0.6 + hcCol * 0.08;
      if (filled) c += vec3(1.0) * step(0.55, q.y) * step(q.x, -0.2) * step(-0.45, q.x) * step(q.y, 0.8) * 0.7;
      col = c;
    }
    if (d > 0.0 && d < 0.12) col = mix(col, vec3(0.02), 0.9);
    col += mix(uA, uC, 0.25) * exp(-max(d, 0.0) * 6.0) * 0.12 * step(0.01, fill);
  }
  // power bar
  vec2 bp = uv - vec2(0.0, -0.17);
  if (abs(bp.x) < 0.38 && abs(bp.y) < 0.03) {
    float inner = step(abs(bp.x), 0.365) * step(abs(bp.y), 0.018);
    float pos = (bp.x + 0.365) / 0.73;
    vec3 bc = vec3(0.9);
    if (inner > 0.5) bc = pos < uAmount ? mix(uA, uB, pos) * (1.1 + 0.4 * step(0.5, fract(pos * 24.0 - t * 2.0))) : vec3(0.05);
    col = bc;
  }
  return col;
}

void main() {
  vec2 fc = vec2(gl_FragCoord.x, uSize.y - gl_FragCoord.y);
  float px = uSize.x / (96.0 + 32.0 * mod(uVariant, 2.0));
  vec2 fq = (floor(fc / px) + 0.5) * px;
  vec3 col = vec3(scene(fq + vec2(px * 0.5, 0.0)).r, scene(fq).g, scene(fq - vec2(px * 0.5, 0.0)).b);
  col *= 0.8 + 0.2 * step(0.5, fract(fc.y / max(px * 0.5, 1.0)));
  vec2 v = fc / uSize - 0.5;
  col *= 1.0 - 0.9 * dot(v, v);
  col += uA * 0.02 * uTilt.x;
  fragColor = vec4(tone(col * 1.15), 1.0);
}
