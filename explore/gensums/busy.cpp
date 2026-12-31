// Random runs of one outlet: pauses at random for a while, then every maker works or is full. How far does it fall behind, and does it go on?
// The game's floats for the belt and (half of the runs) the crafts; one fixed order of the updates. usage: busy SPEED T COUNT FULL WAYS RATE RUNS TICKS
// RATE: items a second asked of the outlet. Belt as explore/sim2.
#include <cstdio>
#include <cstdlib>
#include <random>
#include <string>
#include <vector>
#include <algorithm>
using namespace std;
int main(int a, char** v) { float sp = (v[1][0] == 'p' ? 18790482.f : 43003360.f) / 536870912.f; int T = atoi(v[2]), N = atoi(v[3]), C = atoi(v[4]); vector<int> way(1, 0); for (char c : string(v[5])) if (c == ',') way.push_back(0); else way.back() |= c == 'b' ? 1 : 2;
    double rate = atof(v[6]); int runs = atoi(v[7]), ticks = atoi(v[8]), n = way.size(); double worst = 0, slow = 1e9; int most = 0, bad = 0;
    for (int r = 0; r < runs; r++) { mt19937 g(r); auto rnd = [&](int k) { return (int)(g() % k); }; bool fl = r & 1; float y[4]; int len = 0, mid = 0; float low = 1; vector<int> made(n), turn(n), step(n), ord; vector<float> prog(n); for (int i = 0; i <= n; i++) ord.push_back(i); shuffle(ord.begin(), ord.end(), g);
        long in = 0; auto give = [&](int i) { for (int k = 0; k < 2; k++) { int s = (turn[i] + k) % 2; if (way[i] >> s & 1 && len < 3 && (s ? low > .7f : low >= .4f)) { int at = s ? mid : 0; for (int j = len; j > at; j--) y[j] = y[j - 1]; y[at] = s ? .5f : 0; len++; turn[i] = s + 1; in++; return true; } } return false; };
        for (int& m : made) m = rnd(C - N + 1); int warm = rnd(900), hard = rnd(4), clock = rnd(5); double debt = 0, top = 0, early = 0; 
        for (int t = 0; t < warm + ticks; t++) { clock = (clock + 1) % 5; long b4 = in; for (int e : ord) { if (e == n) { low = 1; mid = 0; for (int i = len - 1; i >= 0; i--) { float room = (i == len - 1 ? 100.f : y[i + 1]) - .4f; y[i] += max(min(room - y[i], sp), 0.f); if (y[i] > 1) y[i] = 1; if (y[i] > .5f && i > 0) mid = i - 1; if (y[i] >= 1) len = min(len, i); else low = min(low, y[i]); } continue; }
                bool stop = t < warm && (hard == 0 ? rnd(2) : hard == 1 ? rnd(30) == 0 : hard == 2 ? (t / 7 + e) % 5 == 0 : (t / 97 + e) % 2);
                if (!stop && made[e] + N <= C) { bool end; if (fl) { prog[e] += 1.f / T; end = prog[e] >= 1; if (end) prog[e] = prog[e] - 1; } else end = ++step[e] == T; if (end) { step[e] = 0; for (int k = 0; k < N; k++) made[e] += !give(e); } }
                if (clock == 0) for (int k = 0; k < N && made[e]; k++) { if (!give(e)) break; made[e]--; } }
            for (int m : made) most = max(most, m); if (t < warm) continue; debt += rate / 60 - (in - b4); top = max(top, debt); if (t == warm + ticks / 2) early = top; }
        worst = max(worst, top); slow = min(slow, rate - (debt) * 60 / ticks); bad += top > early + .001; }
    printf("%d runs of %d ticks: behind by at most %.2f items, least rate %.4f of %g, still falling in the second half %d, most waiting %d\n", runs, ticks, worst, slow, rate, bad, most); }
