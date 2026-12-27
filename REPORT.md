# Review of the Bend proofs (interim, in progress)

Setup:
- sha256 of bend-2.0.41-linux-x64.tar.gz and lean-4.34.0-linux.tar.zst both matched the given values.
- `$BEND model/Runs.bend --verdict` printed `ALL PROOFS CHECK` (about 38 s).
- During that run the binary tried to reach bend-lang.com:443, which this sandbox blocks; the verdict was still printed.

Review findings follow in the final version.
