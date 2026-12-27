FINISHED (stopped early on request: the area-free result is not needed downstream)

# model/Wide.bend: Msch.generate_all without `small`

Tools: bend 2.0.41 and lean 4.34.0, both sha256 MATCHED. zstd installed with apt.
Verdicts I saw on the final commit:
- `$BEND model/Wide.bend --verdict` printed `ALL PROOFS CHECK` (about 5 s)
- `$BEND model/Runs.bend --verdict` printed `ALL PROOFS CHECK`
- `$BEND model/Msch.bend --verdict` printed `ALL PROOFS CHECK` (unchanged file)

No existing file was edited. `tests/model/wide.bend` was NOT created: the stop
request came before it. The concrete instance is `Wide.nothing` in Wide.bend.
It instantiates `generate_all` with Msch's idle model. A broken copy of Wide.bend
(wrong `~norm`, or a wrong proof in `idle_search`) prints SOME PROOFS FAIL, so
the instantiation really is checked.

## Public signatures (Wide.bend)
- `def wvalid(+l: Game.Layout) -> Bool`: filled, separate, at most 128*128 tiles
  (`S.few`), links as a file holds them (`all_aims`), and every tile within 2^16
  of the lowest tile on each axis (`near`). The header is not limited.
- `def wnorm(+l: Game.Layout) -> Game.Layout` = `clamp(M.norm(l))`: the header
  is cut to `min(span, 128)`.
- `def wnormal(+l) -> Bool` = `wvalid(l) && wtight(l) && M.neat(tiles, tiles)`.
- `def wfits(+l) -> Bool`, `def wencode(l) -> +List<U32>`: the encoder stores
  each coordinate minus `mid` = ceil(max/2), so every coordinate fits a short.
- `law wround: for +l; for +ok: Yes(wfits(l)); {M.seen(wencode(l)) == Some{l} : M.Print()}`
- `law placed_wide: for +x; for e: Lift.placed(Game.Layout, M.decode, l => M.some_block(l), x);
   Lift.placed(Game.Layout, M.seen, l => wvalid(l), x)`
- `law wgenerate` is Lift.generate for these forms, with conclusion
  Opt.result over `placed(M.seen, wvalid)`.
- `law generate_all: ~R ~runs ~keep ~search +r +area +cost positive start` has
  the same conclusion as `Msch.generate_all`: rivals are every file that
  decodes and holds a block. `small` is gone.
- `def nothing(+area, +cost, positive, start) -> M.Real(Unit, Unit{}, M.idle)`

## How the template arguments change
- `~keep: @r @l @n -> Yes(wvalid(l)) -> runs(r,l,n) -> runs(r, wnorm(l), n)`.
  Before, this was `M.valid` and `M.norm`. On a layout whose tight box fits 128,
  `wnorm` is `M.norm` up to the header (`min(span,128) = span`). On longer
  layouts this is a new obligation for the model.
- `~search` decides `Lift.found(..., wnormal, wvalid, ...)` in place of
  `normal` and `valid`.
- `start` is `Lift.possible` over `wvalid` in place of `M.valid`.

## Route chosen: (a)
Decoded positions are signed shorts plus a common shift (`band`). So any two
tiles of a file lie within 2^16 of each other, and every decodable file with a
block builds a `wvalid` layout (`placed_wide`). No case for long rivals is
needed. I rejected route (b) (a long rival never beats a shorter answer): it is
false in general. Route (c) was not needed.

## Gaps and assumptions
- No `@unsafe`, no holes and no assumed lemmas.
- `wvalid` does not contain `M.valid`. A seed's node links must each be a
  short away (`all_aims`), and its tiles must lie within 2^16 of each other.
  I did not prove `M.valid(l) -> wvalid(l)`. It holds on layouts that Msch's
  normal form reaches, but it is not stated here.
- I did not prove the converse of `wfits` (that `wencode` is exactly what the
  game writes for long layouts).
- Not done because of the stop: `tests/model/wide.bend`, and an instance with a
  real factory model. The request says a print longer than 128 on a side fails
  Machine.trial, so the final proof will not depend on this file.
