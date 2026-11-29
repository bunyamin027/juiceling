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

// A glass of juice that fills with charge: ice, straw, bubbles, fruit slice, condensation.
float halfW(float y) { return mix(0.2, 0.25, clamp((y + 0.36) / 0.66, 0.0, 1.0)); }

void main() {
  vec2 fc = vec2(gl_FragCoord.x, uSize.y - gl_FragCoord.y);
  float md = min(uSize.x, uSize.y);
  vec2 uv = (fc - 0.5 * uSize) / md;
  uv.y = -uv.y;
  float t = uTime;
  vec3 col = backdrop(uv);
  vec2 p = uv - vec2(uTilt.x * 0.015, -0.06);
  float yb = -0.36;
  float yt = 0.30;

  // table glow and reflection
  col += mix(uA, uB, 0.5) * exp(-abs(p.y - yb + 0.02) * 40.0) * smoothstep(0.45, 0.0, abs(p.x)) * 0.4 * uGlow;

  float w = halfW(p.y);
  float inGlass = step(abs(p.x), w) * step(yb, p.y) * step(p.y, yt);
  float wall = 0.012;
  float inner = step(abs(p.x), w - wall) * step(yb + 0.035, p.y);
  float level = yb + 0.035 + uAmount * (yt - yb - 0.07);
  float surf = level + p.x * (-uTilt.x * 0.25) + 0.006 * sin(p.x * 30.0 + t * 3.0);
  float nx = p.x / w;
  float cyl = sqrt(max(1.0 - nx * nx, 0.0));

  if (inGlass > 0.5) {
    vec3 g = backdrop(uv + vec2(nx * 0.03, 0.0)) * 0.7;
    if (inner > 0.5 && p.y < surf) {
      float depth = clamp((surf - p.y) / 0.5, 0.0, 1.0);
      vec3 lc = mix(uB * 1.2, uA * 0.9, depth);
      lc *= 0.55 + 0.6 * cyl;
      lc += mix(uB, vec3(1.0), 0.4) * pow(cyl, 8.0) * 0.25;
      // bubbles
      vec2 bq = vec2(p.x * 26.0, p.y * 26.0 - t * 3.0);
      vec2 bid = floor(bq);
      vec2 bf = fract(bq) - 0.5;
      float rnd = hash(bid);
      float bub = rnd > 0.9 ? smoothstep(0.22, 0.12, length(bf + vec2(sin(t + rnd * 9.0) * 0.15, 0.0))) - smoothstep(0.12, 0.0, length(bf)) * 0.5 : 0.0;
      lc += vec3(1.0) * bub * 0.6;
      // straw seen through the juice (refracted)
      float sx = 0.06 + (p.y - yb) * 0.32 + nx * 0.02;
      float straw = smoothstep(0.016, 0.012, abs(p.x - sx - 0.02));
      lc = mix(lc, mix(uC, vec3(1.0), step(0.5, fract(p.y * 18.0))) * 0.7, straw * 0.6);
      g = lc * (0.6 + 0.6 * uGlow);
      // meniscus line
      g += vec3(1.0) * smoothstep(0.008, 0.0, abs(p.y - surf)) * 0.8;
    }
    // surface ellipse highlight
    if (inner > 0.5 && p.y >= surf && p.y < surf + 0.025 * (1.0 - nx * nx)) g = mix(g, mix(uB, vec3(1.0), 0.5), 0.6);
    // glass walls and streaks
    float edge = smoothstep(w - wall - 0.004, w, abs(p.x));
    g += vec3(1.0) * edge * 0.35 + uA * edge * 0.2;
    g += vec3(1.0) * smoothstep(0.03, 0.0, abs(nx + 0.68)) * 0.35;
    g += vec3(1.0) * smoothstep(0.015, 0.0, abs(nx - 0.55)) * 0.15;
    // thick base
    if (p.y < yb + 0.035) g = mix(g, vec3(0.75, 0.85, 0.95) * 0.5 + uA * 0.1, 0.6);
    // condensation drops
    vec2 dq = p * vec2(40.0, 30.0);
    float dd = length(fract(dq) - 0.5 - (vec2(hash(floor(dq)), hash(floor(dq) + 3.0)) - 0.5) * 0.4);
    g += vec3(1.0) * step(0.8, hash(floor(dq) + 7.0)) * smoothstep(0.12, 0.05, dd) * 0.35 * step(p.y, level + 0.05);
    col = g;
  }
  // rim ellipse
  float rim = length(vec2(p.x / 0.25, (p.y - yt) / 0.03));
  col += vec3(1.0) * smoothstep(0.08, 0.0, abs(rim - 1.0)) * 0.6;

  // ice cubes floating at the surface
  for (int k = 0; k < 2; k++) {
    float fk = float(k);
    vec2 ic = vec2(-0.07 + fk * 0.11, surf - 0.01 + 0.008 * sin(t * 1.5 + fk * 2.0));
    vec2 q = rot(0.3 + fk * 0.5 + sin(t * 0.7 + fk) * 0.08) * (p - ic);
    vec2 b = abs(q) - vec2(0.045);
    float d = length(max(b, 0.0)) + min(max(b.x, b.y), 0.0) - 0.01;
    if (d < 0.0 && uAmount > 0.08) {
      vec3 icec = mix(vec3(0.85, 0.95, 1.0), uB, 0.25) * 0.6 + vec3(1.0) * smoothstep(-0.012, 0.0, d) * 0.6;
      icec += vec3(1.0) * smoothstep(0.02, 0.0, abs(q.x + q.y + 0.03)) * 0.3;
      col = mix(col, icec, 0.75);
    }
  }

  // straw above the juice
  float sxa = 0.06 + (p.y - yb) * 0.32;
  float sTop = yt + 0.16;
  if (p.y > surf && p.y < sTop) {
    float straw = smoothstep(0.016, 0.012, abs(p.x - sxa));
    vec3 sc = mix(uC, vec3(1.0), step(0.5, fract((p.y + p.x) * 18.0)));
    sc *= 0.6 + 0.5 * smoothstep(0.016, 0.0, abs(p.x - sxa + 0.006));
    col = mix(col, sc, straw);
  }

  // fruit slice on the rim
  vec2 fsp = p - vec2(-0.23, yt + 0.035);
  float fr = length(fsp);
  if (fr < 0.085) {
    float seg = abs(fract(atan(fsp.y, fsp.x) / (2.0 * PI) * 8.0) - 0.5);
    vec3 citrus = mod(uVariant, 3.0) < 1.0 ? vec3(1.0, 0.55, 0.08) : (mod(uVariant, 3.0) < 2.0 ? vec3(0.55, 0.9, 0.15) : vec3(1.0, 0.85, 0.15));
    vec3 fcol = mix(citrus * 1.1, vec3(1.0, 0.95, 0.8), smoothstep(0.075, 0.085, fr));
    fcol = mix(fcol, vec3(1.0, 0.95, 0.85) * 0.9, smoothstep(0.06, 0.0, seg * fr * 6.0) * step(fr, 0.07));
    col = fcol * (0.7 + 0.4 * uGlow);
  }

  col *= 1.0 - 0.35 * dot(uv, uv);
  fragColor = vec4(tone(col * 1.1), 1.0);
}
