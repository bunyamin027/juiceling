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

// Rocket on a launch pad: fuel fills with charge, flames grow, lift-off at 100%.
float sdBox2(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + r;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

float bodyHalfW(float y) {
  // y in rocket space: 0 bottom .. 0.62 tip
  float bodyw = 0.085;
  float nose = smoothstep(0.62, 0.38, y);
  return bodyw * sqrt(max(nose, 0.0)) * smoothstep(-0.01, 0.03, y);
}

void main() {
  vec2 fc = vec2(gl_FragCoord.x, uSize.y - gl_FragCoord.y);
  float md = min(uSize.x, uSize.y);
  vec2 uv = (fc - 0.5 * uSize) / md;
  uv.y = -uv.y;
  float t = uTime;
  vec3 col = uBg * 0.15 + mix(uA, uB, 0.5) * 0.12 * smoothstep(0.9, -0.5, uv.y);
  col += step(0.996, hash(floor(fc / 2.0))) * smoothstep(-0.2, 0.6, uv.y) * (0.6 + 0.4 * sin(t * 3.0 + hash(floor(fc / 2.0)) * 30.0));
  float ground = -0.42;
  float lift = smoothstep(0.97, 1.0, uAmount) * (0.15 + 0.1 * sin(t * 0.5));
  float shake = (0.002 + 0.004 * uAmount) * sin(t * 60.0);
  vec2 rp = uv - vec2(shake + uTilt.x * 0.02, ground + 0.08 + lift);

  // launch tower
  vec2 tp = uv - vec2(-0.2, ground);
  if (tp.y > 0.0 && tp.y < 0.62 && abs(tp.x) < 0.035) {
    float lat = max(smoothstep(0.004, 0.0, abs(fract((tp.y + tp.x) * 18.0) - 0.5) - 0.44), smoothstep(0.004, 0.0, abs(fract((tp.y - tp.x) * 18.0) - 0.5) - 0.44));
    float rails = smoothstep(0.006, 0.0, abs(abs(tp.x) - 0.03));
    col = mix(col, vec3(0.25, 0.27, 0.32) + uC * 0.05, max(lat, rails));
    col += uC * step(0.97, fract(tp.y * 6.0)) * step(0.5, fract(t * 1.5)) * 0.8;
  }

  // ground / pad
  if (uv.y < ground) {
    col = mix(vec3(0.05, 0.05, 0.07), uBg * 0.3, smoothstep(ground, ground - 0.3, uv.y));
    col += mix(uC, vec3(1.0, 0.6, 0.2), 0.5) * exp(-abs(uv.x) * 6.0) * exp(-(ground - uv.y) * 12.0) * 0.6 * uAmount;
  }
  vec2 pp = uv - vec2(0.0, ground + 0.02);
  if (abs(pp.x) < 0.18 && abs(pp.y) < 0.02) col = vec3(0.22, 0.23, 0.27) + vec3(1.0) * smoothstep(0.004, 0.0, abs(pp.y - 0.018)) * 0.4;

  // flames
  float flameLen = 0.05 + 0.3 * uAmount;
  vec2 fp = rp - vec2(0.0, -0.005);
  if (fp.y < 0.0) {
    float fy = -fp.y / flameLen;
    float fw = 0.055 * (1.0 - fy) * (1.0 + 0.15 * sin(fy * 20.0 - t * 40.0));
    float n = fbm(vec2(fp.x * 18.0, fp.y * 10.0 + t * 12.0));
    float f = smoothstep(fw, fw * 0.3, abs(fp.x) + (n - 0.5) * 0.03) * step(fy, 1.0);
    vec3 fcol = mix(vec3(1.0, 0.98, 0.9), mix(uC, vec3(1.0, 0.5, 0.1), 0.5), smoothstep(0.0, 0.5, fy));
    fcol = mix(fcol, uA, smoothstep(0.5, 1.0, fy));
    col += fcol * f * (0.9 + 0.5 * uGlow) * (0.5 + 0.5 * uAmount);
    col += mix(uC, vec3(1.0, 0.6, 0.2), 0.5) * exp(-length(fp * vec2(1.5, 0.6)) * 9.0) * 0.6 * uAmount;
  }
  // smoke puffs at the base
  vec2 sp = uv - vec2(0.0, ground + 0.01);
  float puff = fbm(vec2(sp.x * 6.0 + t * 0.3, sp.y * 8.0 - t * 0.5));
  float mask = exp(-length(sp * vec2(2.2 - uAmount, 7.0)) * 2.5);
  col = mix(col, vec3(0.8, 0.78, 0.85) * (0.5 + 0.5 * puff) + mix(uC, vec3(1.0, 0.6, 0.2), 0.5) * 0.35 * uAmount, smoothstep(0.3, 0.7, puff * mask * 1.6) * (0.25 + 0.75 * uAmount));
  // fins
  vec2 fq = vec2(abs(rp.x), rp.y);
  float fin = step(0.07, fq.x) * step(fq.x, 0.13) * step(0.0, fq.y) * step(fq.y, 0.16 - (fq.x - 0.07) * 1.6);
  if (fin > 0.5) col = mix(uC, uA, 0.3) * (0.5 + 0.5 * smoothstep(0.13, 0.07, fq.x)) + vec3(1.0) * 0.05;

  // body
  float hw = bodyHalfW(rp.y);
  if (abs(rp.x) < hw && rp.y > 0.0 && rp.y < 0.62) {
    float nx = rp.x / max(hw, 0.001);
    float sh = sqrt(max(1.0 - nx * nx, 0.0));
    vec3 bc = vec3(0.88, 0.9, 0.95) * (0.35 + 0.75 * sh) + vec3(1.0) * pow(sh, 20.0) * 0.4 * step(nx, 0.0);
    // fuel window stripe filling with charge
    float fuelTop = 0.06 + 0.3 * uAmount;
    if (abs(nx) < 0.55 && rp.y > 0.06 && rp.y < 0.36) {
      bc = mix(uBg * 0.5, bc * 0.3, 0.3);
      if (rp.y < fuelTop) bc = mix(uA, uC, (rp.y - 0.06) / 0.3) * (1.1 + 0.6 * uGlow) * (0.6 + 0.5 * sh) + vec3(1.0) * smoothstep(0.006, 0.0, abs(rp.y - fuelTop)) * 0.8;
      bc += vec3(1.0) * step(0.96, fract((rp.y - 0.06) / 0.03)) * 0.15;
    }
    // porthole
    float pw = length(rp - vec2(0.0, 0.44));
    if (pw < 0.032) bc = mix(vec3(0.15, 0.16, 0.2), mix(uB, vec3(1.0), 0.3) * (0.5 + uGlow), smoothstep(0.03, 0.022, pw)) + vec3(1.0) * smoothstep(0.012, 0.0, length(rp - vec2(-0.01, 0.452))) * 0.6;
    // nose tint
    bc = mix(bc, mix(uC, uA, 0.3) * (0.4 + 0.7 * sh), smoothstep(0.5, 0.52, rp.y));
    col = bc;
  }
  col += mix(uA, uC, 0.5) * exp(-abs(abs(rp.x) - hw) * 120.0) * step(0.0, rp.y) * step(rp.y, 0.6) * 0.25 * uGlow;
  col *= 1.0 - 0.35 * dot(uv, uv);
  fragColor = vec4(tone(col * 1.1), 1.0);
}
