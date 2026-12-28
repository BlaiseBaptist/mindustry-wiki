/* Steady supply, as Law.runs and Law.keeps have it: how far the smelters fall behind.
   usage: runs seed seconds ticks mode [lift]; mode 0: request and supply anything (coal to 11, sand to 30 a second),
   1: the supply 0 to 6 % above the use in steps of a thousandth, 2: exactly the use. lift: the unloaders' speed (11).
   grew: the most behind in the second half is over that of the first half by more than 40 (one craft). */
#include "seven.h"
#include <time.h>
static uint64_t x = 88172645463325252ull;
static u32 R(u32 n) { x ^= x << 13; x ^= x >> 7; x ^= x << 17; return (x >> 16) % n; }
int main(int c, char **v) {
  x += atoll(v[1]) * 7919; double secs = atof(v[2]); int T = atoi(v[3]), mode = atoi(v[4]), speed = c > 5 ? atoi(v[5]) : 11;
  clock_t t0 = clock(); long runs = 0, grew = 0; double worst = 0, wa = 0; int wn[3] = {0};
  while ((clock() - t0) / (double)CLOCKS_PER_SEC < secs) {
    S s; int co[N][8], us[N][4]; for (int i = 0; i < N; i++) { for (int j = 0; j < 8; j++) co[i][j] = R(8); for (int j = 0; j < 4; j++) us[i][j] = R(5); }
    start(&s, R(2)); luck(&s, co, us); s.lu = s.full == ONE ? (u32)(2097152. * speed / 11 + .5) : speed;
    /* rates in 1 / 10000 of an item a second; at most 10.5 coal */
    int a = R(3) ? 1 + R(105000) : 105000, n0 = a, n1 = 2 * a;
    if (mode == 0) { n0 = a + R(110000 - a + 1); n1 = 2 * a + R(300000 - 2 * a + 1); }
    if (mode == 1) { n0 = a + (long)a * R(61) / 1000; n1 = 2 * a + 2l * a * R(61) / 1000; if (n0 > 110000) n0 = 110000; }
    s.num[0] = n0; s.num[1] = n1; s.unit[0] = s.unit[1] = 600000;
    double L = 40. * a / 600000, D = 0, half = 0, most = 0;
    for (int t = 0; t < T; t++) { tick(&s, -1, -1); D += L - s.work; if (D < 0) D = 0; if (D > most) most = D; if (t == T / 2) half = most; if (s.lost || s.wrong) { puts("FAULT"); return 1; } }
    runs++; if (most > half + 40) { grew++; if (grew < 4) printf(" grew: request %d supply %d %d of 10000: %.0f, then %.0f\n", a, n0, n1, half, most); }
    if (most > worst) { worst = most; wn[0] = a; wn[1] = n0; wn[2] = n1; }
  }
  printf("mode %d, unloaders %d a second: %ld runs of %d ticks, grew %ld, most behind %.0f (request %d supply %d %d)\n", mode, speed, runs, T, grew, worst, wn[0], wn[1], wn[2]);
}
