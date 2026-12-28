/* cases on stdin: float cn cd sn sd ticks, 28*8 codes, 28*4 counters. The state after every tick as JSON. */
#include "seven.h"
int main() {
  S s; int fl, a, b, c, d, t, co[N][8], us[N][4];
  while (scanf("%d %d %d %d %d %d", &fl, &a, &b, &c, &d, &t) == 6) {
    for (int i = 0; i < N; i++) for (int k = 0; k < 8; k++) if (!scanf("%d", &co[i][k])) return 1;
    for (int i = 0; i < N; i++) for (int k = 0; k < 4; k++) if (!scanf("%d", &us[i][k])) return 1;
    start(&s, fl); luck(&s, co, us); s.num[0] = a; s.unit[0] = 60 * b; s.num[1] = c; s.unit[1] = 60 * d;
    while (t--) {
      tick(&s, -1, -1); printf("[[");
      for (int q = 0; q < 7; q++) { Oven *o = &s.o[OV[q]]; printf("%s[%d,%d,%d,%u,%d]", q ? "," : "", o->it[COAL], o->it[SAND], o->made, o->p, o->turn); }
      printf("],[");
      for (int q = 0; q < 6; q++) { Belt *w = &s.b[BE[q]]; printf("%s[[", q ? "," : ""); for (int k = 0; k < w->n; k++) printf("%s[\"%c\",%u]", k ? "," : "", "sci"[w->item[k]], w->y[k]); printf("],%u,%d]", w->low, w->nap); }
      printf("],[");
      for (int q = 0; q < 5; q++) printf("%s[%d,%d,%d,%d]", q ? "," : "", s.f[GA[q]][0], s.f[GA[q]][1], s.f[GA[q]][2], s.f[GA[q]][3]);
      printf("],[");
      for (int q = 0; q < 4; q++) { Lift *l = &s.l[LI[q]]; printf("%s[%u,\"%c\",[", q ? "," : "", l->timer, "sci"[l->last]); for (int k = 0; k < 4; k++) printf("%s[%d,%d]", k ? "," : "", l->to[k], l->used[k]); printf("]]"); }
      printf("],[[%d,0,0,\"s\",%d,0,false],[%d,0,0,\"%c\",0,%d,%s]],[", s.s11, s.turn11, s.s19, "sci"[s.take19], s.count19, s.had19 ? "true" : "false");
      for (int q = 0; q < s.nt; q++) printf("%s%d", q ? "," : "", s.todo[q]);
      printf("],[%d,%d],%d,%s]\n", s.lev[0], s.lev[1], s.clock, s.lost || s.wrong ? "true" : "false");
    }
  }
}
