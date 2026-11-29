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

// Energy reactor: plasma core inside rotating 3D rings; ring segments light with charge; arcs jump.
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

float sdTorus(vec3 p, vec2 t) { return length(vec2(length(p.xz) - t.x, p.y)) - t.y; }

vec3 ringSpace(vec3 p, float i) {
  float sp = (0.35 + 0.25 * i) * (mod(i, 2.0) < 0.5 ? 1.0 : -1.0) * (0.6 + uAmount);
  p.xz = rot(uTilt.x * 0.6) * p.xz;
  p.yz = rot(0.5 + i * 0.75 + uTilt.y * 0.4) * p.yz;
  p.xy = rot(i * 1.1) * p.xy;
  p.xz = rot(uTime * sp) * p.xz;
  return p;
}

float ringRadius(float i) { return 0.95 + i * 0.32; }

float map(vec3 p, out float id) {
  float d = 1e3;
  id = -1.0;
  float rings = 3.0;
  for (int k = 0; k < 3; k++) {
    float i = float(k);
    if (i >= rings) break;
    float dt = sdTorus(ringSpace(p, i), vec2(ringRadius(i), 0.075));
    if (dt < d) { d = dt; id = i; }
  }
  return d;
}

void main() {
  vec2 fc = vec2(gl_FragCoord.x, uSize.y - gl_FragCoord.y);
  float md = min(uSize.x, uSize.y);
  vec2 uv = (fc - 0.5 * uSize) / md;
  uv.y = -uv.y;
  vec2 sv = uv + vec2(0.0, 0.14);
  vec3 col = backdrop(uv);
  vec3 ro = vec3(0.0, 0.0, 6.0);
  vec3 rd = normalize(vec3(sv, -1.9));

  // core (analytic, behind rings handled by depth)
  float coreR = 0.32 + 0.28 * uAmount;
  float dc = length(cross(rd, -ro));
  float tCore = dot(-ro, rd) - sqrt(max(coreR * coreR - dc * dc, 0.0));
  float coreHit = step(dc, coreR);
  vec3 coreCol = vec3(0.0);
  if (coreHit > 0.5) {
    vec3 cp = ro + rd * tCore;
    vec3 cn = normalize(cp);
    float turb = fbm(cn.xy * 4.0 + cn.z * 2.0 + vec2(uTime * 0.7, -uTime * 0.5));
    float facing = max(dot(cn, -rd), 0.0);
    float veins = pow(1.0 - abs(turb * 2.0 - 1.0), 6.0);
    coreCol = mix(uA * 1.3, vec3(1.25, 1.2, 1.1), pow(facing, 2.5) * 0.85) * (1.1 + 0.6 * uGlow);
    coreCol += mix(uC, vec3(1.0), 0.3) * veins * 1.2;
    coreCol += uA * pow(1.0 - facing, 2.0) * 1.2;
  }
  col += mix(uA, uC, 0.4) * exp(-max(dc - coreR, 0.0) * 3.0) * (0.5 + 0.7 * uAmount) * uGlow;
  col = mix(col, coreCol, coreHit);

  // rings
  float t = 0.0;
  float id = -1.0;
  bool hit = false;
  for (int i = 0; i < 70; i++) {
    float d = map(ro + rd * t, id);
    if (d < 0.002) { hit = true; break; }
    t += d;
    if (t > 10.0) break;
  }
  if (hit && (coreHit < 0.5 || t < tCore)) {
    vec3 p = ro + rd * t;
    float tmp;
    vec2 e = vec2(0.002, 0.0);
    vec3 n = normalize(vec3(map(p + e.xyy, tmp) - map(p - e.xyy, tmp), map(p + e.yxy, tmp) - map(p - e.yxy, tmp), map(p + e.yyx, tmp) - map(p - e.yyx, tmp)));
    vec3 lp = ringSpace(p, id);
    float a = (atan(lp.z, lp.x) + PI) / (2.0 * PI);
    float segs = 24.0;
    float seg = floor(a * segs);
    float on = step(seg / segs, uAmount);
    float gap = smoothstep(0.0, 0.08, fract(a * segs)) * smoothstep(1.0, 0.92, fract(a * segs));
    vec3 metal = vec3(0.08, 0.09, 0.11) * (0.4 + 0.6 * max(dot(n, normalize(vec3(-0.4, 0.7, 0.5))), 0.0));
    metal += vec3(1.0) * pow(max(dot(reflect(rd, n), normalize(vec3(-0.4, 0.7, 0.5))), 0.0), 40.0) * 0.8;
    float stripe = smoothstep(0.55, 0.1, abs(lp.y) / 0.075);
    vec3 neon = mix(uA, uC, id / 2.0) * (1.3 + 0.6 * uGlow);
    col = metal + neon * on * gap * stripe * 1.2 + uA * 0.05 * (1.0 - on) * gap * stripe;
    // light from the core on the inner face
    col += mix(uA, uC, 0.5) * max(dot(n, normalize(-p)), 0.0) * 0.35 * uAmount;
  }

  // lightning arcs from core to the ring
  float arcs = 2.0 + floor(uAmount * 4.0);
  for (int k = 0; k < 6; k++) {
    float fk = float(k);
    if (fk >= arcs) break;
    float slot = floor(uTime * 6.0 + fk * 3.7);
    float ang = hash(vec2(slot, fk)) * 2.0 * PI;
    vec2 a0 = vec2(cos(ang), sin(ang)) * coreR * 0.33;
    vec2 a1 = vec2(cos(ang), sin(ang)) * (0.95 * 0.33) * (0.8 + 0.4 * hash(vec2(fk, slot + 1.0)));
    vec2 pa = sv - a0;
    vec2 ba = a1 - a0;
    float hh = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
    vec2 perp = normalize(vec2(-ba.y, ba.x));
    float jag = (noise(vec2(hh * 12.0, slot * 3.0)) - 0.5) * 0.06 * sin(hh * PI) + (noise(vec2(hh * 40.0, slot)) - 0.5) * 0.015;
    float d = abs(dot(pa - ba * hh, perp) - jag);
    float along = step(0.0, dot(pa, ba)) * step(dot(pa, ba), dot(ba, ba));
    float flick = step(0.35, hash(vec2(floor(uTime * 20.0), fk)));
    col += mix(vec3(0.9, 0.95, 1.0), uC, 0.3) * (exp(-d * 350.0) * 1.6 + exp(-d * 55.0) * 0.45) * along * flick;
  }

  // particles drawn into the core
  for (int k = 0; k < 40; k++) {
    float fk = float(k);
    float life = fract(uTime * (0.25 + 0.4 * uAmount) + hash(vec2(fk, 7.0)));
    float ang = hash(vec2(fk, 8.0)) * 2.0 * PI + life * 2.5;
    float rad = mix(0.55, 0.06, life);
    vec2 pp = vec2(cos(ang), sin(ang)) * rad;
    float d = length(sv - pp);
    col += mix(uC, uA, life) * smoothstep(0.005, 0.0, d) * 1.2 * sin(life * PI);
  }

  col *= 1.0 - 0.35 * dot(uv, uv);
  fragColor = vec4(tone(col * 1.1), 1.0);
}
