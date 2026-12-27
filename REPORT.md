# Feeds: Best.Seed for every feed that fits (interim, not finished)

Setup: bend 2.0.41 and lean 4.34.0 sha256 matched (lean resumed with curl -C -
after a reset). `$BEND model/Runs.bend --verdict`: ALL PROOFS CHECK.

## Proved so far (each file: `$BEND <file> --verdict` printed ALL PROOFS CHECK)

model/Feeds.bend reduces Best.Seed() to one fact about a single copy:

    def live(cn: Nat, cp: Nat, sn: Nat, sp: Nat) -> M.Live
    def Core() -> Type:
      @cn:Nat -> @cp:Nat -> @sn:Nat -> @sp:Nat -> @a:Nat -> @d:Nat ->
        Best.Yes(Nat.is_le(Nat.mul(a, 1n+cp), Nat.mul(cn, d))) ->
        Best.Yes(Nat.is_le(Nat.mul(Nat.mul(2n, a), 1n+sp), Nat.mul(sn, d))) ->
        Best.Yes(Nat.is_le(Nat.mul(40n, a), d)) ->
        C.sustained(~M.Live, ~M.step, ~M.silicon, a, d, live(cn, cp, sn, sp))
    def seed_of(core: Core()) -> Best.Seed()

model/FeedsTick.bend: start of the tick bridge (a belt feeding the smelter
touches only cell 0: roll0 and the move/exit lemmas under it).

## Missing

Core itself (the throughput of one copy at any rate). Best.Seed() is not yet
proved without the Core argument. No law of type Best.Seed() exists yet.
