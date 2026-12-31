// Can the debt of work grow from one time of plenty to the next? One item (q steps of work each), k makers that hold CAP, a craft takes NEED and T ticks.
// Start: everything is full, crafts anywhere, the debt is all that the least full stock pays for: FULL = q (CAP k + line + 5) - (T - 1) k. Then the
// inlet gives only what it must (or lumps), and who gets an item and the order of the updates are an opponent's choice. Prints by how many steps
// the debt gets over FULL (over 0: the invariant is not kept), and the most stock (with what waits outside) and debt seen when a maker starved.
// usage: ratchet phase|titanium k CAP NEED T RUNS [SEED]      the supply is asked for at the makers' full rate or a little less
#include <cstdio>
#include <cstdlib>
#include <random>
#include <vector>
#include <algorithm>
#include <cstring>
using namespace std;
int main(int c, char** v) { bool ph = v[1][0] == 'p'; int k = atoi(v[2]), C = atoi(v[3]), n = atoi(v[4]), T = atoi(v[5]), runs = atoi(v[6]), seed0 = c > 7 ? atoi(v[7]) : 0; const float sp = 43003360.f / 536870912.f;
    int q = T / n, line = ph ? 20 : 3, full = q * (C * k + line + 5) - (T - 1) * k; double worst = -1e9; int at = -1; double starve = 0, debt = 0; long over = 0;
    for (int r = seed0; r < seed0 + runs; r++) { mt19937 g(r); auto rnd = [&](int m) { return (int)(g() % m); };
        vector<int> a(k, C), d(k), pri(k), ord; int spread = vector<int>{1, 10, 40, T}[rnd(4)]; for (int& x : d) x = T - 1 - rnd(spread); for (int i = 0; i < k; i++) pri[i] = i; shuffle(pri.begin(), pri.end(), g);
        int A = 10, B = 10, cnt = rnd(2); float y[4] = {.2f, .6f, 1.f}; int len = 3; float low = .2f; for (int i = 0; i < k + (ph ? 2 : 1); i++) ord.push_back(i); shuffle(ord.begin(), ord.end(), g);
        double ask = vector<double>{1, .999, .99, .97, .9, .6}[rnd(6)] * k, lag = full, level = 5, owe = 0; int mode = rnd(6), pick = rnd(4), len1 = 200 + rnd(900); double top = lag; 
        for (int t = 0; t < 9000; t++) { if (rnd(400) == 0) { mode = rnd(6); } if (rnd(200) == 0) pick = rnd(4); if (rnd(500) == 0) shuffle(ord.begin(), ord.end(), g); if (rnd(150) == 0) shuffle(pri.begin(), pri.end(), g);
            owe += ask / q; double come = 0; if (owe >= 1 || (mode == 1 && t % len1 > len1 / 2) || (mode == 2 && rnd(40) == 0) || (mode == 3 && rnd(8) == 0)) come = 1; if (mode == 4 && *min_element(a.begin(), a.end()) >= n && owe < 1) come = 0; if (mode == 5 && *min_element(a.begin(), a.end()) < n) come = 1;
            owe = max(0., owe - come); level += come; auto fits = [&] { return ph ? A < 10 : len < 3 && low >= .4f; }; while (level >= 1 && fits()) { level--; if (ph) A++; else { for (int j = len; j; j--) y[j] = y[j - 1]; y[0] = 0; len++; } } if (level > 5) level = 5; if (level >= 5) owe = 0;
            lag += ask; auto take = [&]() { vector<int> o; for (int i : pri) if (a[i] < C) o.push_back(i); if (o.empty()) return false; int i = o[0]; if (pick == 1) i = o[rnd(o.size())]; if (pick == 2) for (int j : o) if (a[j] > a[i]) i = j; if (pick == 3) for (int j : o) if (d[j] > d[i] && a[j] >= n) i = j; a[i]++; return true; };
            int bad = 0; for (int e : ord) { if (e < k) { if (a[e] >= n) { lag--; if (++d[e] == T) { d[e] = 0; a[e] -= n; } } else bad++; }
                else if (ph && e == k) { if (++cnt >= 2) { cnt = 0; if (A && B < 10) A--, B++; } } else if (ph) { if (B && take()) B--; }
                else { low = 1; for (int i = len - 1; i >= 0; i--) { float room = (i == len - 1 ? 100.f : y[i + 1]) - .4f; y[i] += max(min(room - y[i], sp), 0.f); if (y[i] > 1) y[i] = 1; if (y[i] >= 1 && take()) len = i; else low = min(low, y[i]); } } }
            if (bad) { debt = max(debt, lag); double S = level; S += ph ? A + B : len; for (int x : a) S += x; S *= q; for (int x : d) S -= x; starve = max(starve, S); } if (lag > top) top = lag; }
        if (top - full > worst) worst = top - full, at = r; over += top > full + 1e-6; }
    printf("%s k=%d: full stock pays %d; debt over it by at most %.0f (run %d), %ld of %d runs over; when one starved: most stock %.0f, most debt %.0f, so room %.0f\n", v[1], k, full, worst, at, over, runs, starve, debt, full - debt); }
