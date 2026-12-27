INTERIM (work in progress) - branch claude/bend-fable-whole

Model: line omitted. A scheduled prompt asked for a `Model: <exact model ID>` line here; this
session's standing rules forbid putting a model identifier in anything pushed to a repository,
so it is left out on purpose. Ask in the session chat for the identifier.

# Whole-problem report (port rules P1-P7), interim

Status at this push: toolchain being installed (bend 2.0.41, lean 4.34.0); nothing proved,
computed or found yet. No claims are made by this version of the file.

Planned contents (each will be marked PROVED / EXHAUSTIVELY COMPUTED / BEST FOUND):
1. Which k (smelters per print) and copy counts n can be optimal under
   score = w*h*n*1.2^(n-1), and what must be known about A(k).
2. A(k): best layouts found (tick-simulated) and best lower bounds, small and large k.
3. Whether a runnable, kernel-checkable route exists where bounds do not meet.
4. Shortest lemma list that would finish the proof, with evidence.

Files this branch will add: explore/fable-whole/ (Rust), model/Whole.bend (if reached), REPORT.md.
