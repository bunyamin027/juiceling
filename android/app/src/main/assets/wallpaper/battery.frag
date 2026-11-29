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

// Neon glass battery: cells light up with charge, particle helix, energy cable.
float sdBox(vec3 p, vec3 b, float r) {
  vec3 q = abs(p) - b + r;
  return length(max(q, 0.0)) + min(max(q.x, max(q.y, q.z)), 0.0) - r;
}

float yawA() { return sin(uTime * 0.5) * 0.35 + uTilt.x * 0.8; }

vec3 toLocal(vec3 p) {
  p.xz = rot(yawA()) * p.xz;
  p.yz = rot(-0.12 + uTilt.y * 0.3) * p.yz;
  return p;
}

float shell(vec3 p) {
  vec3 q = toLocal(p);
  float body = sdBox(q, vec3(0.62, 1.05, 0.42), 0.16);
  float cap = sdBox(q - vec3(0.0, 1.17, 0.0), vec3(0.24, 0.1, 0.18), 0.06);
  return min(body, cap);
}

float cellCount() { return 4.0 + mod(uVariant, 3.0); }

float cells(vec3 p, out float idx) {
  vec3 q = toLocal(p);
  float n = cellCount();
  float hgt = 1.76 / n;
  float i = clamp(floor((q.y + 0.88) / hgt), 0.0, n - 1.0);
  idx = i;
  vec3 c = q - vec3(0.0, -0.88 + hgt * (i + 0.5), 0.0);
  return sdBox(c, vec3(0.44, hgt * 0.36, 0.26), 0.07);
}

vec3 shellNormal(vec3 p) {
  vec2 e = vec2(0.002, 0.0);
  return normalize(vec3(shell(p + e.xyy) - shell(p - e.xyy), shell(p + e.yxy) - shell(p - e.yxy), shell(p + e.yyx) - shell(p - e.yyx)));
}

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
  // energy cable from the bottom edge
  if (uv.y < -0.48) {
    float beam = exp(-abs(uv.x) * 70.0) * (0.6 + 0.6 * uAmount);
    col += mix(uA, vec3(1.0), 0.3) * beam;
    for (int k = 0; k < 5; k++) {
      float fk = float(k);
      float yk = -0.54 - fk * 0.06 + fract(uTime * 0.8) * 0.065;
      float e = length(vec2(uv.x / 0.11, (uv.y - yk) / 0.025));
      col += mix(uC, uA, fk / 5.0) * exp(-abs(e - 1.0) * 10.0) * (0.35 + 0.65 * uAmount) * uGlow;
    }
  }
  return col;
}

void main() {
  vec2 fc = vec2(gl_FragCoord.x, uSize.y - gl_FragCoord.y);
  float md = min(uSize.x, uSize.y);
  vec2 uv = (fc - 0.5 * uSize) / md;
  uv.y = -uv.y;
  vec2 sv = uv + vec2(0.0, 0.16);
  vec3 ro = vec3(0.0, 0.0, 5.6);
  vec3 rd = normalize(vec3(sv, -1.9));
  vec3 col = backdrop(uv);
  float n = cellCount();

  float t = 0.0;
  float minD = 1e3;
  float tm = 0.0;
  bool hit = false;
  for (int i = 0; i < 80; i++) {
    float d = shell(ro + rd * t);
    if (d < minD) { minD = d; tm = t; }
    if (d < 0.001) { hit = true; tm = t; break; }
    t += d;
    if (t > 9.0) break;
  }
  col += mix(uA, uB, 0.4) * exp(-max(minD, 0.0) * 3.5) * 0.35 * uAmount * uGlow;
  float pxw = 1.6 / md * tm / 1.9;
  float cover = hit ? 1.0 : 1.0 - clamp(minD / pxw, 0.0, 1.0);

  if (cover > 0.0) {
    vec3 p = ro + rd * tm;
    vec3 nn = shellNormal(p);
    float cosi = max(dot(nn, -rd), 0.0);
    vec3 lp0 = toLocal(p);
    vec3 inside = backdrop(uv + nn.xy * 0.05) * 0.3 + mix(uA, uB, 0.5) * (0.16 + 0.1 * smoothstep(1.0, -1.0, lp0.y));
    vec3 glowAcc = vec3(0.0);
    float t2 = 0.02;
    float idx = 0.0;
    for (int i = 0; i < 48; i++) {
      vec3 q = p + rd * t2;
      float d = cells(q, idx);
      float L = clamp(uAmount * n - idx, 0.0, 1.0);
      vec3 cc = mix(uA, uB, idx / max(n - 1.0, 1.0));
      glowAcc += cc * step(0.001, L) * L * exp(-max(d, 0.0) * 22.0) * 0.05;
      if (d < 0.001) {
        float pulse = L < 0.999 ? 0.55 + 0.45 * sin(uTime * 6.0) : 1.0;
        if (L > 0.0) {
          vec3 lq = toLocal(q);
          float hgt = 1.76 / n;
          float cy = (lq.y + 0.88 - hgt * (idx + 0.5)) / (hgt * 0.36);
          float core = exp(-abs(cy) * 1.6) * exp(-abs(lq.x) * 2.5);
          float gloss = smoothstep(0.2, 0.9, cy) * 0.5 + smoothstep(-0.2, -1.0, cy) * -0.25;
          inside = cc * (1.2 + 0.8 * uGlow) * pulse * (0.55 + 0.45 * L) * (1.0 + gloss)
                 + mix(cc, vec3(1.0), 0.65) * core * 1.1 * L;
        } else {
          inside = mix(uA, uB, 0.5) * 0.12 + cc * 0.06;
        }
        break;
      }
      t2 += max(d, 0.012);
      if (t2 > 2.4) break;
    }
    vec3 rr = reflect(rd, nn);
    vec3 obj = inside + glowAcc;
    obj += mix(uA, vec3(1.0), 0.25) * pow(1.0 - cosi, 2.0) * 1.8 * uGlow;
    obj += mix(uA, vec3(1.0), 0.6) * smoothstep(0.35, 0.0, cosi) * 0.8;
    obj += vec3(1.0) * smoothstep(0.82, 0.9, rr.x) * smoothstep(-0.2, 0.3, rr.y) * 0.35;
    obj += vec3(1.0) * pow(max(dot(rr, normalize(vec3(-0.6, 0.55, 0.6))), 0.0), 60.0) * 1.8;
    obj += vec3(1.0) * smoothstep(0.85, 0.95, rr.y) * 0.12;
    // faint digital dot grid on the glass
    vec3 lq = toLocal(p);
    vec2 g = fract(lq.xy * 22.0) - 0.5;
    obj += uA * smoothstep(0.12, 0.0, length(g)) * 0.08;
    col = mix(col, obj, cover);
  }

  // smoky light ribbons spiralling around the battery
  float yaw = yawA();
  float strands = 2.0 + mod(floor(uVariant / 3.0), 2.0);
  float yw = sv.y * (5.6 / 1.9);
  float fade = smoothstep(-1.75, -1.2, yw) * smoothstep(1.85, 1.3, yw);
  float speed = 0.8 + uAmount * 2.4;
  for (int s = 0; s < 3; s++) {
    float fs = float(s);
    if (fs >= strands) break;
    for (int j = 0; j < 4; j++) {
      float fj = float(j);
      float a = yw * 2.2 - uTime * speed + fs * 6.2831 / strands + fj * 0.09;
      float R = 1.0 + 0.06 * fj + 0.05 * sin(yw * 3.0 + uTime + fj);
      vec3 pos = vec3(cos(a) * R, yw, sin(a) * R);
      pos.xz = rot(-yaw) * pos.xz;
      float sx = pos.x * 1.9 / (5.6 - pos.z);
      float wob = (fbm(vec2(yw * 3.0 + fj, uTime * 0.6 + fs)) - 0.5) * 0.03;
      float d = abs(sv.x - sx + wob);
      float front = pos.z > 0.0 ? 1.0 : (cover > 0.5 ? 0.15 : 0.6);
      float spark = step(0.93, hash(floor(vec2(sv.y * 260.0 + fj * 17.0, fs + floor(uTime * 12.0) * 0.0)))) ;
      vec3 rc = mix(uC, uA, 0.5 + 0.5 * sin(yw * 1.5 + fs));
      float w = 0.0016 + 0.0012 * fj;
      float dust = step(0.82, hash(floor((sv + vec2(wob * 3.0, 0.0)) * vec2(180.0, 220.0)) + fj * 3.0 + fs)) * exp(-d * 28.0);
      col += rc * (exp(-d / w) * (0.6 - fj * 0.1) + exp(-d * 30.0) * 0.12 + spark * exp(-d * 400.0) * 1.2 + dust * 0.7)
             * front * fade * (0.45 + 0.75 * uAmount) * uGlow;
    }
  }

  col *= 1.0 - 0.35 * dot(uv, uv);
  fragColor = vec4(tone(col * 1.15), 1.0);
}
