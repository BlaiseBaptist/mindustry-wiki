/* A short machine of the 8x5 print (for exploring; not a proof). One tick is B.step of model/Blocks.bend; compare.py
   checks the whole state against the compiled model, tick for tick.
   Smelters: A 0, B 1, C 4, D 5, E 12, F 14, G 16. Coal: belt 18 into underflow gate 3. Sand: phase conveyor 19 to 11.
   Unloaders: 8 (B to A, E), 9 (sand: B, D, F), 15 (D, F, G), 17 (silicon of F, G). */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
typedef uint32_t u32;
#define ONE 536870912u
#define GAP 214748368u
#define N 28
enum { SAND, COAL, SIL };
enum { DE, DN, DW, DS };
static const int OV[7] = {0, 1, 4, 5, 12, 14, 16};
static const int LI[4] = {8, 9, 15, 17};
static const int GA[5] = {2, 3, 6, 7, 10};
static const int BE[6] = {18, 20, 21, 22, 23, 24};
typedef struct { int it[3]; int made; u32 p; int turn; int worked; } Oven;     /* it: sand, coal */
typedef struct { int n; int item[3]; u32 y[3]; u32 low; int nap; u32 v; } Belt;
typedef struct { u32 timer; int last; int np; int to[4], dir[4], used[4]; } Lift;
typedef struct { int n, to[10], dir[10]; } Near;
typedef struct {
  Oven o[N]; Belt b[N]; Lift l[N]; int f[N][4]; int s11, turn11; int s19, take19, count19, had19;
  Near near[N];
  int todo[40], nt, done[40], nd; int lev[2]; int num[2], unit[2]; int clock, warm, lost, wrong;
  u32 gain, full, lu, lf; int sold, taken[2], work; int loose;
} S;
static u32 nearest(u32 s, u32 half) { u32 tie = (s & (2 * half)) == 0 ? half - 1 : half; return (s + tie) & ~(2 * half - 1); }
static u32 rounded(u32 s) {
  if (s < 16777216u) return s;
  int n = 7; u32 half = 1; int fits = s < 33554432u;
  while (n > 0 && !fits) { fits = s < half * 67108864u; half *= 2; n--; }
  return nearest(s, half);
}
static u32 above(u32 a, u32 b) { return b < a ? rounded(a - b) : 0; }
static u32 mn(u32 a, u32 b) { return a < b ? a : b; }
static int takes(S *s, int me, int dir, int item, int depth);
static int is_oven(int i) { return i == 0 || i == 1 || i == 4 || i == 5 || i == 12 || i == 14 || i == 16; }
static const int NB[5][4] = {{3, 5, 1, 20}, {4, 5, 2, 18}, {7, 12, 21, 0}, {8, 12, 6, 0}, {11, 16, 5, 4}};
static int gate(int i) { for (int k = 0; k < 5; k++) if (GA[k] == i) return k; return -1; }
/* direction to go, or -1; flip: the bit to toggle, or -1. depth: gates passed so far */
static int plan(S *s, int g, int dir, int item, int depth, int *flip) {
  int k = gate(g), l = (dir + 1) % 4, r = (dir + 3) % 4, bk = (dir + 2) % 4; *flip = -1;
#define OK(d) takes(s, NB[k][d], d, item, depth + 1)
  if (g == 3) {
    int a = OK(l), b = OK(r);
    if (a && b) { *flip = bk; return s->f[g][bk] ? r : l; }
    if (a) return l; if (b) return r; return OK(dir) ? dir : -1;
  }
  int set = g == 6 ? SIL : g == 10 ? SAND : COAL;
  if (item == set) return OK(dir) ? dir : -1;
  int a = OK(r), b = OK(l);
  if (a && b) { *flip = dir; return s->f[g][dir] ? l : r; }
  return a ? r : b ? l : -1;
}
static const int ROT[N] = {[18] = DN, [20] = DS, [21] = DW, [22] = DN, [23] = DN, [24] = DW};
static int takes(S *s, int i, int dir, int item, int depth) {
  if (is_oven(i)) return item != SIL && s->o[i].it[item] < 10;
  if (gate(i) >= 0) { int fl; return depth < 2 && plan(s, i, dir, item, depth, &fl) >= 0; }
  if (i == 18 || (i >= 20 && i <= 24)) return ROT[i] == dir && s->b[i].n < 3 && s->b[i].low >= GAP;
  return 0;                                     /* 8 9 13 15 17: no; 11, 19: only their feeds, below */
}
static void hand(S *s, int i, int dir, int item, int depth) {
  if (is_oven(i)) { s->o[i].it[item]++; return; }
  if (gate(i) >= 0) {
    int fl, d = plan(s, i, dir, item, depth, &fl);
    if (d < 0) { s->lost = 1; return; }
    if (fl >= 0) s->f[i][fl] ^= 1;
    hand(s, NB[gate(i)][d], d, item, depth + 1); return;
  }
  Belt *b = &s->b[i]; b->item[b->n] = item; b->y[b->n++] = 0;
  if (b->nap == 60) s->todo[s->nt++] = i;        /* todo is a queue; see tick */
  b->nap = 0;
}
static int scan(S *s, int i, int turn, int item) {
  Near *w = &s->near[i];
  for (int k = turn; k < w->n; k++) if (takes(s, w->to[k], w->dir[k], item, 0)) return k;
  for (int k = 0; k < w->n && k < turn; k++) if (takes(s, w->to[k], w->dir[k], item, 0)) return k;
  return -1;
}
static int out(S *s, int i) {
  int k = scan(s, i, s->o[i].turn, SIL); if (k < 0) return 0;
  s->o[i].turn = k + 1; hand(s, s->near[i].to[k], s->near[i].dir[k], SIL, 0); return 1;
}
static void cook(S *s, int i, int fire) {
  Oven *o = &s->o[i]; o->worked = 0;
  if (s->warm && o->made < 10 && o->it[COAL] >= 1 && o->it[SAND] >= 2) {
    o->worked = 1; s->work++;
    u32 p = rounded(o->p + s->gain);
    if (p < s->full) o->p = mn(p, ONE);
    else { o->it[COAL]--; o->it[SAND] -= 2; o->p = mn(p - s->full, ONE); if (!out(s, i)) o->made++; }
  }
  if (fire && o->made >= 1 && out(s, i)) o->made--;
}
static int leave(S *s, int i, int item) {
  if (i == 18) { if (!takes(s, 3, DN, item, 0)) return 0; hand(s, 3, DN, item, 0); return 1; }
  if (item == SIL) s->sold++; else s->wrong = 1;
  return 1;
}
static int roll(S *s, int i) {                    /* 1: fell asleep */
  Belt *b = &s->b[i];
  if (!b->n) { b->low = ONE; if (b->nap < 60) b->nap++; return b->nap == 60; }
  b->nap = 0;
  u32 p = mn(rounded(b->y[0] + b->v), ONE);
  while (p >= ONE && leave(s, i, b->item[0])) {
    b->n--; for (int k = 0; k < b->n; k++) b->item[k] = b->item[k + 1], b->y[k] = b->y[k + 1];
    if (!b->n) { b->low = ONE; return 0; }
    p = mn(rounded(b->y[0] + b->v), ONE);
  }
  b->y[0] = p; u32 low = p;
  for (int k = 1; k < b->n; k++) {
    u32 q = b->y[k]; q = mn(rounded(q + mn(above(above(p, GAP), q), b->v)), ONE); b->y[k] = q; p = q; low = mn(low, q);
  }
  b->low = low; return 0;
}
static int load(S *s, int i, int item) {
  if (is_oven(i)) return 3 * (item == SIL ? s->o[i].made : s->o[i].it[item]);
  if (i == 22) { int c = 0; for (int k = 0; k < s->b[i].n; k++) c += s->b[i].item[k] == item; return 10 * c; }
  return 0;
}
static int gives(S *s, int i, int item) { return is_oven(i) && load(s, i, item) > 0; }
static void lift(S *s, int i) {
  Lift *l = &s->l[i]; u32 now = l->timer + s->lu;
  if (now < s->lf) { l->timer = now; return; }
  int set = i == 8 || i == 15 ? -1 : i == 9 ? SAND : SIL, item = -1, tk[4], gv[4], ld[4], n = l->np;
  for (int c = 1; c <= 3; c++) {
    int it = set >= 0 ? set : (l->last + c) % 3, ok = 0;
    for (int k = 0; k < n; k++) { ld[k] = load(s, l->to[k], it); gv[k] = gives(s, l->to[k], it); tk[k] = takes(s, l->to[k], l->dir[k], it, 0); }
    for (int a = 0; a < n; a++) for (int b = 0; b < n; b++) ok |= a != b && gv[a] && tk[b];
    if (ok) { item = it; break; }
    if (set >= 0) break;
  }
  if (item < 0) { l->timer = mn(now, s->lf); return; }
  int ord[4], m = 0;
#define KEY(k) (62 * (gv[k] && !tk[k]) + 31 * (gv[k] || !tk[k]) + ld[k])
  for (int k = 0; k < n; k++) {
    int j = m; for (int q = 0; q < m; q++) { int e = ord[q]; if (KEY(k) < KEY(e) || (KEY(k) == KEY(e) && l->used[e] < l->used[k])) { j = q; break; } }
    for (int q = m; q > j; q--) ord[q] = ord[q - 1]; ord[j] = k; m++;
  }
  int to = -1, fr = -1; for (int q = 0; q < n; q++) { if (tk[ord[q]] && to < 0) to = ord[q]; if (gv[ord[q]]) fr = ord[q]; }
  int used[4]; for (int k = 0; k < n; k++) used[k] = l->used[k] + 1;
  if (to >= 0 && fr >= 0 && (ld[fr] != ld[to] || !tk[fr])) {
    hand(s, l->to[to], l->dir[to], item, 0);
    Oven *o = &s->o[l->to[fr]]; if (item == SIL) o->made--; else o->it[item]--;
    used[to] = used[fr] = 0; l->timer = now - s->lf;
  } else l->timer = mn(now, s->lf);
  l->last = item; Lift c = *l;
  for (int q = 0; q < n; q++) { l->to[q] = c.to[ord[q]]; l->dir[q] = c.dir[ord[q]]; int u = 0; for (int k = 0; k < n; k++) u += used[k] < used[ord[q]]; l->used[q] = u; }
}
static void bridge(S *s) {
  if (s->warm && s->had19) s->count19++;
  s->had19 = 1;
  if (s->count19 < 2) return;
  s->count19 -= 2;
  if (s->s19 > 0) { s->take19 = COAL; if (s->s11 < 10) { s->s19--; s->s11++; } }
}
static void end11(S *s) {
  if (!s->s11) return;
  int k = scan(s, 11, s->turn11, SAND); if (k < 0) return;
  s->turn11 = k + 1; s->s11--; hand(s, s->near[11].to[k], s->near[11].dir[k], SAND, 0);
}
/* place: how many items each feed may place at most this tick (for free feeding), or -1 for the rates */
static void tick(S *s, int c, int d) {
  int now = s->clock >= 19 ? 0 : s->clock + 1; s->sold = 0; s->work = 0; s->taken[0] = s->taken[1] = 0;
  s->nd = 0;
  for (int f = 0; f < 2; f++) {
    int lim = f ? d : c, lv = s->lev[f] + s->num[f], u = s->unit[f];
    for (int r = 0; r < 6; r++) {
      if (lim < 0 ? lv < u : r >= lim) continue;
      if (f == 0) { if (!takes(s, 18, DN, COAL, 0)) continue; hand(s, 18, DN, COAL, 0); }
      else { if (s->s19 >= 10) continue; s->s19++; }
      lv -= u; s->taken[f]++;
    }
    s->lev[f] = lim < 0 ? (lv < 5 * u ? lv : 5 * u) : 0;
  }
  int h = 0, fuel = 4 * N;
  while (h < s->nt) {
    if (!fuel--) { s->lost = 1; break; }
    int i = s->todo[h++], asleep = 0;
    if (h > 12) { memmove(s->todo, s->todo + h, (s->nt - h) * sizeof(int)); s->nt -= h; h = 0; }
    if (is_oven(i)) cook(s, i, now % 5 == 0);
    else if (i == 8 || i == 9 || i == 15 || i == 17) lift(s, i);
    else if (i == 11) end11(s); else if (i == 19) bridge(s);
    else if (i >= 25) ; else asleep = roll(s, i);
    if (asleep) { if (s->nt > h) s->todo[--h] = s->todo[--s->nt]; }
    else s->done[s->nd++] = i;
  }
  memcpy(s->todo, s->done, s->nd * sizeof(int)); s->nt = s->nd; s->clock = now; s->warm = 1;
}
static const int ORDER[22] = {0, 1, 4, 5, 8, 9, 11, 12, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27};
static void near_set(S *s, int i, int n, const int *w) { s->near[i].n = n; for (int k = 0; k < n; k++) s->near[i].to[k] = w[2 * k], s->near[i].dir[k] = w[2 * k + 1]; }
static void start(S *s, int flt) {
  memset(s, 0, sizeof *s);
  static const int a0[] = {1, DE, 6, DN, 7, DN}, a1[] = {0, DW, 2, DE, 5, DE, 8, DN, 9, DN}, a4[] = {3, DW, 5, DW, 10, DN, 11, DN},
    a5[] = {1, DW, 2, DS, 3, DS, 4, DE, 9, DW, 10, DE, 14, DN, 15, DN}, a12[] = {6, DS, 7, DS, 13, DE}, a14[] = {5, DS, 9, DS, 13, DW, 15, DE, 17, DE},
    a16[] = {10, DS, 11, DS, 15, DW, 17, DW}, a11[] = {4, DS, 10, DW, 16, DN};
  near_set(s, 0, 3, a0); near_set(s, 1, 5, a1); near_set(s, 4, 4, a4); near_set(s, 5, 8, a5); near_set(s, 12, 3, a12); near_set(s, 14, 5, a14);
  near_set(s, 16, 4, a16); near_set(s, 11, 3, a11);
  static const int l8[] = {1, DS, 7, DW, 9, DE, 13, DN}, l9[] = {1, DS, 5, DE, 8, DW, 14, DN}, l15[] = {5, DS, 14, DW, 16, DE, 17, DN}, l17[] = {14, DW, 15, DS, 16, DE, 22, DN};
  near_set(s, 8, 4, l8); near_set(s, 9, 4, l9); near_set(s, 15, 4, l15); near_set(s, 17, 4, l17);
  for (int q = 0; q < 4; q++) { Lift *l = &s->l[LI[q]]; l->np = 4; l->last = SIL; }
  for (int q = 0; q < 6; q++) { s->b[BE[q]].low = ONE; s->b[BE[q]].v = BE[q] == 18 ? 43003360u : 18790482u; }
  memcpy(s->todo, ORDER, sizeof ORDER); s->nt = 22; s->unit[0] = s->unit[1] = 60;
  s->gain = flt ? 13421773u : 1; s->full = flt ? ONE : 40; s->lu = flt ? 2097152u : 11; s->lf = flt ? 11439011u : 60;
}
static void permute(Near *w, const int *codes, int nc) {
  Near r = *w; int m = 0;
  for (int c = 0; c < nc && r.n; c++) {
    int k = codes[c] < r.n - 1 ? codes[c] : r.n - 1; w->to[m] = r.to[k]; w->dir[m++] = r.dir[k];
    for (int j = k; j + 1 < r.n; j++) r.to[j] = r.to[j + 1], r.dir[j] = r.dir[j + 1]; r.n--;
  }
  for (int k = 0; k < r.n; k++) w->to[m] = r.to[k], w->dir[m++] = r.dir[k];
}
/* luck: 8 codes and 4 counters for every block */
static void luck(S *s, int codes[N][8], int used[N][4]) {
  for (int i = 0; i < N; i++) if (s->near[i].n) permute(&s->near[i], codes[i], 8);
  for (int q = 0; q < 4; q++) {
    int i = LI[q]; Lift *l = &s->l[i];
    for (int k = 0; k < 4; k++) { l->to[k] = s->near[i].to[k]; l->dir[k] = s->near[i].dir[k]; l->used[k] = 0; for (int j = 0; j < 4; j++) l->used[k] += used[i][j] < used[i][k]; }
  }
}
