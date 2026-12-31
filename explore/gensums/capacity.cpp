// Does an outlet belt sell what its makers owe? In every tick each maker works, stands still because it is full, or stands still for
// another reason (as an opponent likes). A tick asks ASK (1) of each maker that works or is full; an item that goes onto the belt pays PAY.
// Is there a loop of states that loses? Any order of updates, any way in, crafts of T or (SHORT) T - 1 ticks as often as the opponent likes.
// Belt positions are exact fractions of the speed (plain 7/200, titanium 801/10000); where the floats could fall either way, both.
// With BUSY=1 in the environment pauses only make the states to start from; after that a maker works or is full.
// ORDER=0.. also keeps one order of the updates from then on (the makers are 0.., the belt comes last; permutations in order).
// usage: capacity plain|titanium T COUNT FULL PAY WAYS SHORT [ASK]    WAYS: b, s, bs for each maker, comma between. FULL: items a maker holds at most.
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <vector>
#include <map>
#include <array>
#include <string>
#include <unordered_map>
#include <deque>
#include <algorithm>
using namespace std; typedef uint64_t u64;
int ONE, V, GAP, SIDE, MID; struct B { int len, mid, y[3], low; auto operator<=>(const B&) const = default; };
vector<B> bs; map<B, int> ids; struct E { vector<int> up, in[2]; bool must[2]; }; vector<E> nxt;
int id(const B& b) { auto [i, n] = ids.emplace(b, (int)bs.size()); if (n) bs.push_back(b); return i->second; }
void update(B b, int i, vector<int>& out) { // from the last item down; an item at exactly 1 may be a hair short of it
    if (i < 0) { for (int j = b.len; j < 3; j++) b.y[j] = 0; out.push_back(id(b)); return; }
    int room = i == b.len - 1 ? 1 << 28 : b.y[i + 1] - GAP; b.y[i] = min(ONE, b.y[i] + max(0, min(room - b.y[i], V)));
    if (b.y[i] > MID && i > 0) b.mid = i - 1;
    if (b.y[i] == ONE) { B c = b; c.len = min(c.len, i); update(c, i - 1, out); return; }
    b.low = min(b.low, b.y[i]); update(b, i - 1, out); }
bool idle = true; int T, N, FULL, PAY, SHORT, ASK, n; vector<int> way; const int M = 32;
struct S { int b, c, t[2], m[2]; };
u64 pack(const S& s) { u64 k = s.b * 5ull + s.c; for (int i = 0; i < n; i++) k = (k * T + s.t[i]) * M + s.m[i]; return k; }
S open(u64 k) { S s{}; for (int i = n - 1; i >= 0; i--) { s.m[i] = k % M; k /= M; s.t[i] = k % T; k /= T; } s.c = k % 5; s.b = k / 5; return s; }
template <class F> void hand(S s, int i, int w, F f) { bool shut = true; auto& e = nxt[s.b]; for (int d = 0; d < 2; d++) if (way[i] >> d & 1) { for (int j : e.in[d]) { S q = s; q.b = j; f(q, w + PAY, true); } if (e.must[d]) shut = false; } if (shut) f(s, w, false); }
template <class F> void end(S s, int i, int left, int w, F f) { if (!left) return f(s, w); hand(s, i, w, [&](S q, int w, bool ok) { if (!ok) q.m[i]++; end(q, i, left - 1, w, f); }); }
template <class F> void dump(S s, int i, int left, int w, F f) { if (!left || !s.m[i] || s.c) return f(s, w); hand(s, i, w, [&](S q, int w, bool ok) { if (!ok) return f(q, w); q.m[i]--; dump(q, i, left - 1, w, f); }); }
template <class F> void maker(S s, int i, int w, F f) { bool full = s.m[i] + N > FULL; if (full || idle) dump(s, i, N, full ? w - ASK : w, f); if (full) return;
    if (s.t[i] + 1 < T) { S q = s; q.t[i]++; dump(q, i, N, w - ASK, f); } if (s.t[i] + 1 == T || (SHORT && s.t[i] + 2 == T)) { S q = s; q.t[i] = 0; end(q, i, N, w - ASK, [&](S r, int w) { dump(r, i, N, w, f); }); } }
int fixed[3], rank_ = -1; // once chosen, the order of the updates (a busy belt never sleeps, so nothing changes it)
template <class F> void rest(S s, int left, int w, F f) { if (!left) return f(s, w); int only = rank_ < 0 ? -1 : fixed[n + 1 - __builtin_popcount(left)]; for (int e = 0; e <= n; e++) if (left >> e & 1 && (only < 0 || e == only)) { if (e == n) for (int j : nxt[s.b].up) { S q = s; q.b = j; rest(q, left & ~(1 << e), w, f); } else maker(s, e, w, [&](S q, int w) { rest(q, left & ~(1 << e), w, f); }); } }
int main(int a, char** v) { bool plain = v[1][0] == 'p'; if (plain) ONE = 200, V = 7; else ONE = 10000, V = 801; GAP = ONE / 5 * 2; MID = ONE / 2; SIDE = ONE / 10 * 7;
    T = atoi(v[2]); N = atoi(v[3]); FULL = atoi(v[4]); PAY = atoi(v[5]); string w = v[6]; SHORT = atoi(v[7]); ASK = a > 8 ? atoi(v[8]) : 1; int cur = 0; for (char c : w + ",") if (c == ',') { way.push_back(cur); cur = 0; } else cur |= c == 'b' ? 1 : 2; n = way.size(); int any = 0; for (int x : way) any |= x;
    B e{}; e.low = ONE; id(e); for (size_t i = 0; i < bs.size(); i++) { B b = bs[i]; E r; { B c = b; c.low = ONE; c.mid = 0; update(c, b.len - 1, r.up); }
        for (int d = 0; d < 2; d++) { int lim = d ? SIDE : GAP; bool may = (any >> d & 1) && b.len < 3 && b.low >= lim; r.must[d] = may && (d ? b.low > lim : b.low >= lim) && (b.low != lim); if (may) { B c = b; int at = d ? b.mid : 0; for (int j = b.len; j > at; j--) c.y[j] = c.y[j - 1]; c.y[at] = d ? MID : 0; c.len++; r.in[d].push_back(id(c)); } } nxt.push_back(r); }
    struct C { int v; bool in; u64 from; }; unordered_map<u64, C> best; deque<u64> q; for (int c = 0; c < 5; c++) { u64 k = pack(S{0, c, {}, {}}); best[k] = {0, true, 0}; q.push_back(k); } int low = 0, most = 0; u64 lowest = 0; long work = 0; int floor = -atoi(getenv("FLOOR") ? getenv("FLOOR") : "40") * T * n * ASK;
    if (getenv("BUSY")) { // every state that pauses can lead to, then no more pauses
        while (!q.empty()) { u64 k = q.front(); q.pop_front(); S s = open(k); s.c = (s.c + 1) % 5; rest(s, (1 << (n + 1)) - 1, 0, [&](S t, int) { u64 j = pack(t); if (best.emplace(j, C{0, true, 0}).second) q.push_back(j); }); }
        for (auto& [k, c] : best) q.push_back(k); idle = false; if (getenv("ORDER")) { rank_ = atoi(getenv("ORDER")); for (int i = 0; i <= n; i++) fixed[i] = i; for (int i = 0; i < rank_; i++) next_permutation(fixed, fixed + n + 1); } fprintf(stderr, "%zu states to start from\n", best.size()); }
    while (!q.empty()) { u64 k = q.front(); q.pop_front(); auto& me = best[k]; me.in = false; int x = me.v; work++; S s = open(k); s.c = (s.c + 1) % 5; bool bad = false;
        rest(s, (1 << (n + 1)) - 1, x, [&](S t, int w) { for (int i = 0; i < n; i++) most = max(most, t.m[i]); u64 j = pack(t); auto [it, fresh] = best.emplace(j, C{w, true, k}); if (fresh) q.push_back(j); else { if (it->second.v <= w) return; it->second.v = w; it->second.from = k; if (!it->second.in) { it->second.in = true; q.push_back(j); } } if (w < low) { low = w; lowest = j; if (w < floor) bad = true; } });
        if (work % 2000000 == 0) { // a loop in the ways the worst values came from is a loop that loses
            unordered_map<u64, int> at; vector<u64> path; u64 j = lowest; while (j && !at.count(j)) { at[j] = path.size(); path.push_back(j); j = best[j].from; }
            if (j) { size_t f = at[j], len = path.size() - f; printf("%zu belts: LOSES. A loop of %zu ticks", bs.size(), len); reverse(path.begin() + f, path.end()); string s1;
                for (size_t i = f; i < path.size(); i++) { S x = open(path[i]); char buf[200]; int l = sprintf(buf, "  clock %d belt", x.c); auto& b = bs[x.b]; for (int k = 0; k < b.len; k++) l += sprintf(buf + l, " %d", b.y[k]); for (int k = 0; k < n; k++) l += sprintf(buf + l, "; step %d holds %d", x.t[k], x.m[k]); s1 += buf; s1 += "\n"; }
                printf("\n%s", s1.c_str()); return 1; } }
        if (work % 10000000 == 0) fprintf(stderr, "%ld steps, %zu states, low %d, %zu waiting\n", work, best.size(), low, q.size());
        if (bad && getenv("TRACE")) { u64 j = k; for (int i = 0; i < atoi(getenv("TRACE")); i++) { S s = open(j); auto& b = bs[s.b]; printf("%d  clock %d  belt", best[j].v, s.c); for (int l = 0; l < b.len; l++) printf(" %d", b.y[l]); printf(" low %d  ", b.low); for (int i = 0; i < n; i++) printf(" step %d holds %d;", s.t[i], s.m[i]); puts(""); j = best[j].from; } }
        if (bad) { printf("%zu belts: LOSES without end (below %d after %ld steps, %zu states)\n", bs.size(), floor, work, best.size()); return 1; } }
    printf("%zu belts, %zu states, %ld steps: never behind by more than %d; most waiting %d\n", bs.size(), best.size(), work, -low, most); }
