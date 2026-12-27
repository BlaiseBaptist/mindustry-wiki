INTERIM (setup only; work in progress)

Setup:
- bend-2.0.41-linux-x64.tar.gz sha256 dd76436b...e25b: MATCHED
- lean-4.34.0-linux.tar.zst sha256 caaa9835...646b: MATCHED
- zstd was missing; installed via apt.
- `$BEND model/Runs.bend --verdict` printed: ALL PROOFS CHECK
  (the run also tried to reach bend-lang.com, which the network blocks; the verdict was unaffected)
