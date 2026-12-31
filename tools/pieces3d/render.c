// The Licheckers 3D pieces and board materials, drawn by a small ray marcher
// (our own work, no outside models or pictures). See build.py.
//   ./render piece SET VIEW SIDE KING SIZE out.raw
//       SET  0 classic 1 wood 2 glass 3 ruby 4 marble 5 beads 6 bottle tops
//       VIEW 0 from above, 1 from the player's seat (the 3D board)
//   ./render board MATERIAL DARK SIZE out.raw
//       MATERIAL 0 real wood, 1 marble, 2 bark cloth
// out.raw is SIZE x SIZE pixels of RGBA. A piece has radius 1; its picture
// shows 3 x 3 units and holds its own soft shadow.
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#define PI 3.14159265f
typedef struct { float x, y, z; } V;
static V v(float x, float y, float z) { V r = {x, y, z}; return r; }
static V add(V a, V b) { return v(a.x + b.x, a.y + b.y, a.z + b.z); }
static V sub(V a, V b) { return v(a.x - b.x, a.y - b.y, a.z - b.z); }
static V mul(V a, float s) { return v(a.x * s, a.y * s, a.z * s); }
static V had(V a, V b) { return v(a.x * b.x, a.y * b.y, a.z * b.z); }
static V mix(V a, V b, float t) { return add(mul(a, 1 - t), mul(b, t)); }
static float dot(V a, V b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
static V cross(V a, V b) { return v(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x); }
static V norm(V a) { return mul(a, 1 / sqrtf(dot(a, a))); }
static float cl(float x, float a, float b) { return x < a ? a : x > b ? b : x; }
static float len2(float a, float b) { return sqrtf(a * a + b * b); }
static float smooth(float a, float b, float x) { x = cl((x - a) / (b - a), 0, 1); return x * x * (3 - 2 * x); }

// ---- noise, for wood, marble and cloth ----
static float hash(int x, int y, int z) {
  unsigned h = (unsigned)x * 374761393u + (unsigned)y * 668265263u + (unsigned)z * 2147483647u;
  h = (h ^ (h >> 13)) * 1274126177u;
  return (h ^ (h >> 16)) / 4294967295.f;
}
static float noise(V p) {
  int X = (int)floorf(p.x), Y = (int)floorf(p.y), Z = (int)floorf(p.z);
  float x = p.x - X, y = p.y - Y, z = p.z - Z;
  x = x * x * (3 - 2 * x); y = y * y * (3 - 2 * y); z = z * z * (3 - 2 * z);
  float r = 0;
  for (int k = 0; k < 8; k++)
    r += hash(X + (k & 1), Y + (k >> 1 & 1), Z + (k >> 2)) *
         ((k & 1) ? x : 1 - x) * ((k >> 1 & 1) ? y : 1 - y) * ((k >> 2) ? z : 1 - z);
  return r;
}
static float fbm(V p) {
  float s = 0, a = .5f;
  for (int i = 0; i < 5; i++) { s += a * noise(p); p = mul(p, 2.03f); a *= .5f; }
  return s;
}

// ---- shapes ----
static int SET, VIEW, SIDE, KING;
static _Thread_local int mat; // 1 body, 2 crown, 3 inlay, 4 beads
static float cyl(V p, float r, float h, float rd) {
  float dx = len2(p.x, p.z) - r + rd, dy = fabsf(p.y) - h + rd;
  return fminf(fmaxf(dx, dy), 0) + len2(fmaxf(dx, 0), fmaxf(dy, 0)) - rd;
}
static float smin(float a, float b, float k) { float h = fmaxf(k - fabsf(a - b), 0) / k; return fminf(a, b) - h * h * k * .25f; }
static float torus(V p, float R, float r) { return len2(len2(p.x, p.z) - R, p.y) - r; }
#define H .17f // half the height of a piece

// One coin around the origin.
static float coin(V p, int *m) {
  float r = len2(p.x, p.z), a = atan2f(p.z, p.x);
  *m = 1;
  if (SET == 6) { // a bottle top: a shallow cup with 21 folds
    float fold = .5f + .5f * cosf(a * 21);
    float low = smooth(H * .6f, -H, p.y);
    float d = cyl(p, .90f + (.035f + .05f * fold) * low, H, .10f);
    if (SIDE == 1) return d * .8f;                    // dark: lying with the top up
    // Light: the inside is up, with its rim and seal.
    float hole = cyl(sub(p, v(0, H * .75f, 0)), .80f, H * 1.05f, .05f);
    d = fmaxf(d, -hole);
    float seal = cyl(sub(p, v(0, -H * .25f, 0)), .72f, .035f, .03f);
    if (seal < d) { *m = 3; return seal; }
    return d * .8f;
  }
  if (SET == 2 && p.y > 0) p.y -= .10f * (1 - fminf(r * r, 1)); // glass: a lens
  float d = cyl(p, 1.f, H, SET == 2 ? .13f : .055f);
  float top = H - p.y;
  if (SET != 2 && SET != 5) { // milled edge
    float t = .016f * (.5f + .5f * cosf(a * (SET == 1 ? 36 : 48)));
    d += t * smooth(.93f, .99f, r) * smooth(.13f, .09f, fabsf(p.y));
  }
  if (SET == 5) { // a ring of beads in a groove
    d = fmaxf(d, -(torus(sub(p, v(0, H, 0)), .74f, .115f)));
    float n = 22, s = a / (2 * PI) * n, k = floorf(s + .5f) / n * 2 * PI;
    V q = sub(p, v(cosf(k) * .74f, H - .01f, sinf(k) * .74f));
    float b = sqrtf(dot(q, q)) - .092f;
    if (b < d) { *m = 4; return b; }
    return d;
  }
  // Rings on the top face.
  float g1 = len2(fmaxf(fabsf(r - .80f) - .028f, 0), top) - .022f;
  float g2 = len2(fmaxf(fabsf(r - .60f) - .012f, 0), top) - .018f;
  if (SET == 4) { // marble: a gold ring lies in the groove
    float gold = len2(r - .80f, (p.y - H) * 1.4f) - .042f;
    if (gold < d) { *m = 3; return gold * .8f; }
    return d;
  }
  d = fmaxf(d, -g1);
  d = fmaxf(d, -g2);
  // A shallow dish in the middle catches the light.
  if (SET != 2) d = fmaxf(d, 3.2f - sqrtf(r * r + (p.y - H - 3.155f) * (p.y - H - 3.155f)));
  return d;
}

// A crown drawn as a flat raised shape (seen from above).
static float crownFlat(V p) {
  float x = fabsf(p.x), y = -p.z; // up on the picture
  // Band.
  float band = fmaxf(x - .40f, fabsf(y + .25f) - .065f);
  // Points: a zigzag upper edge.
  float hi = x < .20f ? .34f - x * 1.75f : -.01f + (x - .20f) * 1.35f;
  float body = fmaxf(fmaxf(x - .40f - (y + .1f) * .08f, y - hi), -.14f - y) * .72f;
  float d = fminf(band, body);
  float b1 = len2(x, y - .39f) - .075f, b2 = len2(x - .44f, y - .30f) - .07f;
  d = fminf(d, fminf(b1, b2));
  float h = fabsf(p.y) - .025f - .055f * smooth(0, -.11f, d); // rounded like a coin
  return (fminf(fmaxf(d, h), 0) + len2(fmaxf(d + .02f, 0), fmaxf(h + .02f, 0)) - .02f) * .8f;
}
// A real crown standing on the piece (seen from the seat).
static float crownRound(V p) {
  float r = len2(p.x, p.z), a = atan2f(p.z, p.x) + .22f, R = .47f + .20f * p.y;
  float s = a / (2 * PI) * 7, f = fabsf(s - floorf(s) - .5f) * 2;
  float h = .20f + .34f * f;
  float d = fmaxf(fabsf(r - R) - .045f, fmaxf(-p.y, p.y - h)) * .6f - .012f;
  d = smin(d, len2(r - .485f, p.y - .06f) - .075f, .04f);
  float k = floorf(s + .5f) / 7 * 2 * PI - .22f, RR = .47f + .20f * .58f;
  V q = sub(p, v(cosf(k) * RR, .60f, sinf(k) * RR));
  return smin(d, sqrtf(dot(q, q)) - .078f, .05f);
}
static float map(V p) {
  int m;
  float d = coin(sub(p, v(0, H, 0)), &m);
  float top = 2 * H;
  mat = m;
  if (KING && VIEW == 1) { // two coins, and a crown on top
    float e = coin(sub(p, v(0, 3 * H + .012f, 0)), &m);
    if (e < d) { d = e; mat = m; }
    top = 4 * H + .012f;
  }
  if (SET == 2) top += .085f; // on top of the lens
  if (KING) {
    float c = VIEW ? crownRound(sub(p, v(0, top - (SET == 6 && SIDE == 0 ? .2f : .03f), 0)))
                   : crownFlat(sub(p, v(0, top + (SET == 6 && SIDE == 0 ? -.10f : .03f), .02f)));
    if (c < d) { d = c; mat = 2; }
  }
  return d;
}
static V normal(V p) {
  float e = .0015f;
  return norm(v(map(add(p, v(e, 0, 0))) - map(sub(p, v(e, 0, 0))), map(add(p, v(0, e, 0))) - map(sub(p, v(0, e, 0))),
                map(add(p, v(0, 0, e))) - map(sub(p, v(0, 0, e)))));
}
static float march(V o, V d, float mx) {
  float t = 0;
  for (int i = 0; i < 220 && t < mx; i++) {
    float h = map(add(o, mul(d, t)));
    if (h < .0008f) return t;
    t += h * .75f;
  }
  return -1;
}
static float shadow(V o, V d) {
  float t = .02f, r = 1;
  for (int i = 0; i < 70 && t < 6; i++) {
    float h = map(add(o, mul(d, t)));
    if (h < .001f) return 0;
    r = fminf(r, 5 * h / t);
    t += cl(h * .8f, .012f, .25f);
  }
  return r;
}
static float ao(V p, V n) {
  float s = 0, w = 1;
  for (int i = 1; i <= 6; i++) { float h = .05f * i; s += w * (h - map(add(p, mul(n, h)))); w *= .72f; }
  return cl(1 - 1.5f * s, 0, 1);
}

// ---- materials ----
static V woodColour(V p, int dark) { // grain along x
  float ring = fbm(v(p.x * .5f, p.y * 2, p.z * 2.4f)) * 7 + p.z * 1.6f;
  float g = .5f + .5f * sinf(ring * 5), fine = noise(v(p.x * 3, p.y * 30, p.z * 46));
  float pore = smooth(.72f, .9f, noise(v(p.x * 2.2f, 7, p.z * 60)));
  V c = dark ? mix(v(.135f, .058f, .026f), v(.29f, .135f, .062f), g * .65f + fine * .35f)
             : mix(v(.62f, .38f, .17f), v(.86f, .62f, .34f), g * .6f + fine * .4f);
  return mul(c, 1 - pore * (dark ? .35f : .22f));
}
static V marbleColour(V p, int dark) {
  float w = fbm(add(mul(p, 1.3f), v(4, 1, 9)));
  float vein = fabsf(sinf((p.x * 1.1f + p.z * .8f + p.y * .7f + w * 3.6f) * 2.6f));
  float thin = fabsf(sinf((p.x * -.7f + p.z * 1.5f + w * 5.1f) * 3.7f));
  float k = 1 - smooth(0, .16f, vein), k2 = 1 - smooth(0, .07f, thin);
  float cloud = fbm(mul(p, 2.4f));
  if (dark) return mix(mix(v(.012f, .045f, .034f), v(.03f, .105f, .078f), cloud), v(.36f, .47f, .40f), k * .55f + k2 * .35f);
  return mix(mix(v(.86f, .85f, .82f), v(.72f, .72f, .71f), cloud * .9f), v(.22f, .23f, .26f), k * .62f + k2 * .38f);
}
static V barkColour(V p, int dark) { // Ugandan bark cloth: felted, ribbed, uneven
  float rib = .5f + .5f * sinf(p.x * 62 + 5 * fbm(mul(p, 3)));
  float felt = fbm(v(p.x * 26, 3, p.z * 8)), blot = fbm(add(mul(p, 1.4f), v(8, 2, 5)));
  float fibre = noise(v(p.x * 90, 1, p.z * 12));
  float t = cl(.18f * rib + .42f * felt + .5f * blot + .16f * fibre, 0, 1);
  return dark ? mix(v(.085f, .032f, .014f), v(.255f, .105f, .043f), t) : mix(v(.44f, .24f, .105f), v(.80f, .56f, .32f), t);
}
typedef struct { V c; float spec, rough, metal, clear; } M;
static M material(V p, int m) {
  M r = {v(.8f, .8f, .8f), .5f, 40, 0, 0};
  int dark = SIDE;
  if (m == 2) { r.c = VIEW ? v(1.f, .60f, .15f) : v(.93f, .47f, .06f); r.metal = 1; r.spec = 1; r.rough = 90; return r; }
  if (m == 4) { // beads: red, white, blue, yellow, green
    static const V bead[5] = {{.62f, .03f, .03f}, {.85f, .83f, .76f}, {.02f, .13f, .45f}, {.86f, .50f, .03f}, {.03f, .28f, .10f}};
    int k = (int)floorf(atan2f(p.z, p.x) / (2 * PI) * 22 + 22.5f) % 22;
    r.c = bead[k % 5]; r.spec = .9f; r.rough = 120; return r;
  }
  if (m == 3) {
    if (SET == 6) { r.c = v(.78f, .77f, .72f); r.spec = .3f; r.rough = 14; return r; }
    r.c = v(.95f, .62f, .22f); r.metal = 1; r.spec = 1; return r;
  }
  switch (SET) {
    case 0: r.c = dark ? v(.028f, .030f, .034f) : v(.83f, .79f, .69f); r.spec = .55f; r.rough = 46; break;
    // Darker than any dark square, so pieces stand out on their own board.
    case 1: r.c = mul(woodColour(mul(p, 1.15f), dark), dark ? .26f : 1); r.spec = .30f; r.rough = 30; break;
    case 2: r.c = dark ? v(.42f, .012f, .035f) : v(.36f, .68f, .92f); r.spec = 1; r.rough = 220; r.clear = 1; break;
    case 3: r.c = dark ? v(.36f, .016f, .018f) : v(.88f, .80f, .62f); r.spec = .8f; r.rough = 90; break;
    case 4: r.c = marbleColour(mul(p, 1.1f), dark);
      if (dark) { float g = (r.c.x + r.c.y) * .5f; r.c = v(g * .62f, g * .64f, g * .70f); } // black marble
       r.spec = .75f; r.rough = 120; break;
    case 5: r.c = dark ? mix(v(.022f, .014f, .010f), v(.055f, .034f, .022f), noise(v(p.x * 3, p.y * 20, p.z * 34)))
                       : mix(v(.70f, .55f, .36f), v(.84f, .71f, .52f), fbm(mul(p, 5)));
      r.spec = .35f; r.rough = 30; break;
    default: r.metal = 1; r.spec = 1; r.rough = 60;
      r.c = dark ? v(.035f, .115f, .30f) : v(.86f, .85f, .83f);
      if (dark && len2(p.x, p.z) < .62f && p.y > H) { // the painted face
        float q = len2(p.x, p.z);
        r.c = q > .52f ? v(.80f, .70f, .42f) : v(.035f, .115f, .30f);
      }
  }
  return r;
}
static V sky(V d) {
  float u = .5f + .5f * d.y;
  V c = mix(v(.10f, .10f, .11f), v(.66f, .70f, .74f), u);
  // A big soft window and a warm lamp.
  float w = smooth(.80f, .93f, dot(d, norm(v(-.55f, .8f, -.35f))));
  float l = powf(fmaxf(dot(d, norm(v(.85f, .5f, .3f))), 0), 14);
  return add(c, add(mul(v(1, .98f, .94f), 1.9f * w), mul(v(1, .80f, .55f), .8f * l)));
}
static V shade(V o, V d, float t, int m, int depth) {
  V p = add(o, mul(d, t)), n = normal(p), L = norm(v(-.55f, 1.05f, -.42f));
  M k = material(p, m);
  float sh = shadow(add(p, mul(n, .006f)), L), A = ao(p, n), df = fmaxf(dot(n, L), 0) * sh;
  V amb = mul(mix(v(.24f, .20f, .17f), v(.46f, .49f, .54f), .5f + .5f * n.y), A);
  V c = had(k.c, add(amb, mul(v(1.50f, 1.42f, 1.28f), df)));
  V r = sub(d, mul(n, 2 * dot(d, n)));
  float fr = .04f + .96f * powf(1 - fmaxf(-dot(d, n), 0), 5);
  V rc = sky(r);
  if (depth < 1) {
    V o2 = add(p, mul(n, .012f));
    float t2 = march(o2, r, 5);
    if (t2 > 0) { map(add(o2, mul(r, t2))); rc = shade(o2, r, t2, mat, depth + 1); }
  }
  if (k.metal > 0) c = add(mul(c, .40f), mul(had(rc, k.c), 1.05f * (.45f + .55f * A)));
  else {
    if (k.clear > 0) { // light goes through coloured glass and glows at the far side
      float glow = smooth(-.5f, 1, dot(v(p.x, 0, p.z), norm(v(.62f, 0, .5f)))) * 1.25f + .12f;
      c = add(mul(c, .42f), mul(k.c, glow));
    }
    c = add(mul(c, 1 - fr * k.spec), mul(rc, fr * k.spec * A));
  }
  float s = powf(fmaxf(dot(n, norm(sub(L, d))), 0), k.rough) * sh * k.spec;
  return add(c, mul(v(1, .97f, .92f), s * (k.metal > 0 ? .35f : .55f)));
}
static float tone(float x) { x *= .72f; x = (x * (2.51f * x + .03f)) / (x * (2.43f * x + .59f) + .14f); return powf(cl(x, 0, 1), 1 / 2.2f); }

int main(int argc, char **a) {
  if (argc < 6) return 1;
  int board = !strcmp(a[1], "board");
  int S = atoi(a[board ? 4 : 6]);
  unsigned char *out = calloc(S * S, 4);
  if (board) {
    int kind = atoi(a[2]), dark = atoi(a[3]);
    #pragma omp parallel for schedule(dynamic, 8)
    for (int y = 0; y < S; y++) for (int x = 0; x < S; x++) {
      V s = v(0, 0, 0);
      for (int j = 0; j < 4; j++) {
        V p = v((x + (j & 1) * .5f) / S * 9 + dark * 31, 0, (y + (j >> 1) * .5f) / S * 9 + dark * 17);
        V c = kind == 0 ? woodColour(v(p.x, .3f, p.z * 1.1f), dark) : kind == 1 ? marbleColour(mul(p, .62f), dark) : barkColour(mul(p, .55f), dark);
        s = add(s, mul(c, 1.42f));
      }
      unsigned char *q = out + 4 * (y * S + x);
      q[0] = 255 * tone(s.x / 4); q[1] = 255 * tone(s.y / 4); q[2] = 255 * tone(s.z / 4); q[3] = 255;
    }
  } else {
    SET = atoi(a[2]); VIEW = atoi(a[3]); SIDE = atoi(a[4]); KING = atoi(a[5]);
    // Parallel rays. From the seat the camera is 52 degrees above the board,
    // and the foot of the piece is a little below the middle.
    float el = VIEW ? 52 * PI / 180 : 80 * PI / 180;
    V w = v(0, -sinf(el), -cosf(el)), up = v(0, cosf(el), -sinf(el)), right = v(1, 0, 0);
    V L = norm(v(-.55f, 1.05f, -.42f));
    const int N = 4;
    #pragma omp parallel for schedule(dynamic, 4)
    for (int y = 0; y < S; y++) for (int x = 0; x < S; x++) {
      V s = v(0, 0, 0); float cover = 0, dark = 0;
      for (int j = 0; j < N * N; j++) {
        float px = ((x + (j % N + .5f) / N) / S * 2 - 1) * 1.5f, py = -((y + (j / N + .5f) / N) / S * 2 - 1) * 1.5f + (VIEW ? .54f : 0);
        V o = add(add(mul(right, px), mul(up, py)), mul(w, -8));
        float t = march(o, w, 14);
        if (t > 0) { map(add(o, mul(w, t))); V k = shade(o, w, t, mat, 0); s = add(s, v(tone(k.x), tone(k.y), tone(k.z))); cover++; continue; }
        // The board itself is not drawn, only the shadow on it.
        float g = -o.y / w.y; V p = add(o, mul(w, g));
        float far = smooth(1.5f, 1.2f, fabsf(p.x)) * smooth(VIEW ? 1.21f : 1.5f, VIEW ? 1.0f : 1.2f, p.z);
        float sh = shadow(add(p, v(0, .004f, 0)), L), A = ao(p, v(0, 1, 0));
        dark += cl(1 - (.30f + .70f * sh) * (.35f + .65f * A), 0, .62f) * far;
      }
      unsigned char *q = out + 4 * (y * S + x);
      float al = (cover + dark) / (N * N);
      if (al > 0) { q[0] = 255 * s.x / (cover + dark); q[1] = 255 * s.y / (cover + dark); q[2] = 255 * s.z / (cover + dark); }
      q[3] = 255 * al;
    }
  }
  FILE *f = fopen(a[argc - 1], "wb");
  fwrite(out, 4, S * S, f);
  fclose(f);
  return 0;
}
