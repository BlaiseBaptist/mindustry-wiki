import Base
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./PasteGame.bend as G

# If nothing of the file is dropped, what stands is the file with its nodes' new
# links. Said of any tiles, so that the kernel need not unfold a whole print.
def stands_is(+order: +List<Nat>, +ties: +List<Nat>, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +e: {Pl.settled(Pl.survivors(ts)) == ts : +List<B.Tile>}) ->
    {G.stands(order, ties, B.Layout{w, h, ts}) == B.Layout{w, h, G.rewired(ts, 0n, ts, G.links_made(order, ties, ts))} : B.Layout}:
  %Equal.sym(+List<B.Tile>, Pl.settled(Pl.survivors(ts)), ts, e) : {B.Layout{w, h, G.relinked(order, ties, _)} == B.Layout{w, h, G.relinked(order, ties, ts)} : B.Layout}
  {==}
