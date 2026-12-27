# Interim report: claude/bend-best (setup only)

- Downloads: bend-2.0.41-linux-x64.tar.gz and lean-4.34.0-linux.tar.zst.
- Checksums: both matched exactly:
  - dd76436bd4f9fca944ca3a9afe5c4bfeb1d0049ec82186f174da470ffb73e25b  bend-2.0.41-linux-x64.tar.gz
  - caaa98356098c85dc0fcbbd28e1ec66f39eb6551829972b752ff20e1286b646b  lean-4.34.0-linux.tar.zst
- `$BEND model/Runs.bend --verdict` printed: `ALL PROOFS CHECK` (about 37 s).
- Note: during the check, bend tried to reach bend-lang.com, and the sandbox's network blocked it. The verdict was unaffected.
- Work on model/Best.bend has not started yet.
