# Seed: interim report (setup only, work in progress)

- Downloads: bend-2.0.41-linux-x64.tar.gz and lean-4.34.0-linux.tar.zst both
  matched the given sha256 checksums (dd76436b... and caaa9835...).
- zstd was missing; installed from apt (zstd 1.5.5) to unpack Lean.
- `$BEND model/Runs.bend --verdict` printed: ALL PROOFS CHECK (about 35 s).
- Note: bend tries to reach bend-lang.com (blocked by the sandbox proxy); the
  check succeeded anyway.

model/Seed.bend and tests/model/seed.bend are not written yet.
