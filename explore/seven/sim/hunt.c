/* The invariant of INVARIANT.md against runs that are looked for: hill climbing over the supply (any amounts at any
   time, from nothing to all the inlets carry), the luck, the update order and the timing, for the least room in each condition.
   usage: hunt seed seconds [name=value ...]; w pf cf sf are the invariant's numbers, lift is the unloaders' speed (11),
   near=1 keeps the supply a little above the use. Prints the least room of each condition; below 0 is a failure. */
#include "seven.h"
#include <time.h>
#include <math.h>
static uint64_t x = 88172645463325252ull;
static u32 R(u32 n) { x ^= x << 13; x ^= x >> 7; x ^= x << 17; return (x >> 16) % n; }
static double W = .7, PF = 300, CF = 2600, SF = 1290; static int SPEED = 11, NEAR = 0, NOP = 0;
enum { NC = 5, SEG = 24 };
static const char *NAME[NC] = {"coal at its cap: Ec - cf", "sand at its cap: Es - sf", "idle for coal: cf - Ec", "idle for sand: room under a mark", "P falls short: others are low enough by"};
typedef struct { int co[N][8], us[N][4], ord[22], fl, len[SEG], sup[SEG][2], num; } G;
static double prog(S *s, int i) { return (double)s->o[i].p / s->gain; }
static double mx(double a, double b) { return a > b ? a : b; }
static double mi(double a, double b) { return a < b ? a : b; }
static S worst[NC]; static double least[NC]; static int wt[NC];
static void show(S *s) { for (int q = 0; q < 7; q++) printf(" %c %d/%d", "ABCDEFG"[q], s->o[OV[q]].it[1], s->o[OV[q]].it[0]); printf(" belt %d sand on the way %d+%d\n", s->b[18].n, s->s11, s->s19); }
static double totals(S *s, double *Ec, double *Es) {
  *Ec = 40. * s->b[18].n + 40. * s->lev[0] / s->unit[0]; *Es = 20. * (s->s11 + s->s19) + 20. * s->lev[1] / s->unit[1];
  for (int q = 0; q < 7; q++) { Oven *o = &s->o[OV[q]]; double p = prog(s, OV[q]); *Ec += 40 * o->it[1] - p; *Es += 20 * o->it[0] - p; }
  return 20 * (s->o[1].it[0] + W * (s->o[0].it[0] + s->o[12].it[0])) - prog(s, 1) - W * (prog(s, 0) + prog(s, 12))
    + 20. * s->l[9].timer / s->lf - 20 * (1 - W) * s->l[8].timer / s->lf;
}
static void rnd_seg(G *g, int i) {
  g->len[i] = 1 + R((int[]){10, 60, 300, 1500}[R(4)]);
  for (int f = 0; f < 2; f++) { int use = f ? 21000 : 10500, top = f ? 30000 : 11000, m = R(4); g->sup[i][f] = NEAR ? use + R(m ? 20 : 500) : m == 0 ? 0 : m == 1 ? top : m == 2 ? use : R(top + 1); }
}
static void rnd(G *g) {
  for (int i = 0; i < N; i++) { for (int j = 0; j < 8; j++) g->co[i][j] = R(8); for (int j = 0; j < 4; j++) g->us[i][j] = R(5); }
  memcpy(g->ord, ORDER, sizeof ORDER); if (R(2)) for (int i = 21; i > 0; i--) { int j = R(i + 1), t = g->ord[i]; g->ord[i] = g->ord[j]; g->ord[j] = t; }
  g->fl = R(2); for (int i = 0; i < SEG; i++) rnd_seg(g, i);
}
static void run(G *g, double *room) {
  S s; start(&s, g->fl); luck(&s, g->co, g->us); memcpy(s.todo, g->ord, sizeof ORDER); s.unit[0] = s.unit[1] = 60000;
  s.lu = g->fl ? (u32)(2097152. * SPEED / 11 + .5) : SPEED; double P0 = 0; for (int c = 0; c < NC; c++) room[c] = 1e9;
  for (int i = 0, t = 0; i < SEG; i++) for (int k = 0; k < g->len[i]; k++, t++) {
    s.num[0] = g->sup[i][0]; s.num[1] = g->sup[i][1]; tick(&s, -1, -1);
    double Ec, Es, P = totals(&s, &Ec, &Es), r[NC]; for (int c = 0; c < NC; c++) r[c] = 1e9;
    if (s.lev[0] == 5 * s.unit[0]) r[0] = Ec - CF; if (s.lev[1] == 5 * s.unit[1]) r[1] = Es - SF;
    double low = mx(CF - Ec, SF - Es), under = NOP ? low : mx(low, PF - P);
    for (int q = 0; q < 7; q++) { Oven *o = &s.o[OV[q]]; if (o->worked || t < 1) continue; if (o->it[1] < 1) r[2] = CF - Ec; else if (o->it[0] < 2) r[3] = mi(r[3], under); }
    if (t && P < PF && mi(P, PF) - mi(P0, PF) < 7 - s.work - .02) r[4] = low - (PF - P);
    P0 = P; if (s.lost || s.wrong) { puts("FAULT"); exit(1); }
    for (int c = 0; c < 5; c++) if (r[c] < room[c]) { room[c] = r[c]; if (r[c] < least[c]) { least[c] = r[c]; worst[c] = s; wt[c] = t; } }
  }
}
int main(int c, char **v) {
  x += atoll(v[1]) * 7919; double secs = atof(v[2]);
  for (int i = 3; i < c; i++) { double a = atof(strchr(v[i], '=') + 1); if (v[i][0] == 'w') W = a; else if (v[i][0] == 'p') PF = a; else if (v[i][0] == 'c') CF = a; else if (v[i][0] == 's') SF = a; else if (v[i][0] == 'l') SPEED = a; else if (v[i][0] == 'n' && v[i][1] == 'e') NEAR = a; else NOP = a; }
  for (int k = 0; k < NC; k++) least[k] = 1e9; clock_t t0 = clock(); long runs = 0;
  while ((clock() - t0) / (double)CLOCKS_PER_SEC < secs) {
    G g; rnd(&g); double r[NC], q[NC]; run(&g, r); runs++; int goal = R(5), dry = 0;
    while (dry < 60 && (clock() - t0) / (double)CLOCKS_PER_SEC < secs) {
      G h = g; int n = 1 + R(3); while (n--) { int m = R(8); if (m < 5) rnd_seg(&h, R(SEG)); else if (m == 5) h.len[R(SEG)] = 1 + R(40); else if (m == 6) { int i = R(N); for (int j = 0; j < 8; j++) h.co[i][j] = R(8); for (int j = 0; j < 4; j++) h.us[i][j] = R(5); } else { int i = R(22), j = R(22), y = h.ord[i]; h.ord[i] = h.ord[j]; h.ord[j] = y; } }
      run(&h, q); runs++; if (q[goal] <= r[goal]) { dry = q[goal] < r[goal] ? 0 : dry + 1; g = h; memcpy(r, q, sizeof r); } else dry++;
    }
  }
  printf("w %.2f pf %.0f cf %.0f sf %.0f unloaders %d/s near %d, %ld runs\n", W, PF, CF, SF, SPEED, NEAR, runs);
  for (int k = 0; k < 5; k++) { printf(" %s %.0f%s tick %d work %d", NAME[k], least[k], least[k] < 0 ? " FAILS" : "", wt[k], worst[k].work); if (least[k] < 1e8) show(&worst[k]); else puts(" never"); }
}
