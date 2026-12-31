import Base
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastBright.bend as BR
import ./LastCheck.bend as V
import ./LastCrossBoard.bend as CB
import ./LastCrossPair.bend as CP
import ./LastCrossSpot.bend as CG
import ./LastCrossTrees.bend as CT
import ./LastFits.bend as Fi
import ./LastShape.bend as N
import ./LastTreesA.bend as TA
import ./LastTreesB.bend as TB
import ./Machine.bend as M

# A board with a crossed inlet on one of the six pairs of tiles doesn't work: the trees of LastCrossTrees.

def foot_a(t: N.Ten, +h: M.Yes(CG.is_a(t))) -> {N.foot(t) == TA.foot() : +List<K.Sides>}:
  match t:
    case N.ASwap{}:
      {==}
    case N.BSwap{}:
      Empty.absurd({N.foot(N.BSwap{}) == TA.foot() : +List<K.Sides>}, M.clash(h))
    case N.CSwap{}:
      Empty.absurd({N.foot(N.CSwap{}) == TA.foot() : +List<K.Sides>}, M.clash(h))
    case N.BSpin{}:
      Empty.absurd({N.foot(N.BSpin{}) == TA.foot() : +List<K.Sides>}, M.clash(h))
    case N.ASpin{}:
      {==}
    case N.ASame{}:
      {==}
    case N.BSame{}:
      Empty.absurd({N.foot(N.BSame{}) == TA.foot() : +List<K.Sides>}, M.clash(h))
    case N.CSame{}:
      Empty.absurd({N.foot(N.CSame{}) == TA.foot() : +List<K.Sides>}, M.clash(h))
    case N.BFlip{}:
      Empty.absurd({N.foot(N.BFlip{}) == TA.foot() : +List<K.Sides>}, M.clash(h))
    case N.AFlip{}:
      {==}

def foot_b(t: N.Ten, +h: M.Yes(CG.is_b(t))) -> {N.foot(t) == TB.foot() : +List<K.Sides>}:
  match t:
    case N.ASwap{}:
      Empty.absurd({N.foot(N.ASwap{}) == TB.foot() : +List<K.Sides>}, M.clash(h))
    case N.BSwap{}:
      {==}
    case N.CSwap{}:
      Empty.absurd({N.foot(N.CSwap{}) == TB.foot() : +List<K.Sides>}, M.clash(h))
    case N.BSpin{}:
      {==}
    case N.ASpin{}:
      Empty.absurd({N.foot(N.ASpin{}) == TB.foot() : +List<K.Sides>}, M.clash(h))
    case N.ASame{}:
      Empty.absurd({N.foot(N.ASame{}) == TB.foot() : +List<K.Sides>}, M.clash(h))
    case N.BSame{}:
      {==}
    case N.CSame{}:
      Empty.absurd({N.foot(N.CSame{}) == TB.foot() : +List<K.Sides>}, M.clash(h))
    case N.BFlip{}:
      {==}
    case N.AFlip{}:
      Empty.absurd({N.foot(N.AFlip{}) == TB.foot() : +List<K.Sides>}, M.clash(h))

def lamps_a(t: N.Ten, +h: M.Yes(CG.is_a(t))) -> {BR.lamps(t) == TA.lamps() : +List<+List<Nat>>}:
  match t:
    case N.ASwap{}:
      {==}
    case N.BSwap{}:
      Empty.absurd({BR.lamps(N.BSwap{}) == TA.lamps() : +List<+List<Nat>>}, M.clash(h))
    case N.CSwap{}:
      Empty.absurd({BR.lamps(N.CSwap{}) == TA.lamps() : +List<+List<Nat>>}, M.clash(h))
    case N.BSpin{}:
      Empty.absurd({BR.lamps(N.BSpin{}) == TA.lamps() : +List<+List<Nat>>}, M.clash(h))
    case N.ASpin{}:
      {==}
    case N.ASame{}:
      {==}
    case N.BSame{}:
      Empty.absurd({BR.lamps(N.BSame{}) == TA.lamps() : +List<+List<Nat>>}, M.clash(h))
    case N.CSame{}:
      Empty.absurd({BR.lamps(N.CSame{}) == TA.lamps() : +List<+List<Nat>>}, M.clash(h))
    case N.BFlip{}:
      Empty.absurd({BR.lamps(N.BFlip{}) == TA.lamps() : +List<+List<Nat>>}, M.clash(h))
    case N.AFlip{}:
      {==}

def lamps_b(t: N.Ten, +h: M.Yes(CG.is_b(t))) -> {BR.lamps(t) == TB.lamps() : +List<+List<Nat>>}:
  match t:
    case N.ASwap{}:
      Empty.absurd({BR.lamps(N.ASwap{}) == TB.lamps() : +List<+List<Nat>>}, M.clash(h))
    case N.BSwap{}:
      {==}
    case N.CSwap{}:
      Empty.absurd({BR.lamps(N.CSwap{}) == TB.lamps() : +List<+List<Nat>>}, M.clash(h))
    case N.BSpin{}:
      {==}
    case N.ASpin{}:
      Empty.absurd({BR.lamps(N.ASpin{}) == TB.lamps() : +List<+List<Nat>>}, M.clash(h))
    case N.ASame{}:
      Empty.absurd({BR.lamps(N.ASame{}) == TB.lamps() : +List<+List<Nat>>}, M.clash(h))
    case N.BSame{}:
      {==}
    case N.CSame{}:
      Empty.absurd({BR.lamps(N.CSame{}) == TB.lamps() : +List<+List<Nat>>}, M.clash(h))
    case N.BFlip{}:
      {==}
    case N.AFlip{}:
      Empty.absurd({BR.lamps(N.AFlip{}) == TB.lamps() : +List<+List<Nat>>}, M.clash(h))

def full_a(t: N.Ten, +h: M.Yes(CG.is_a(t))) -> {Fi.full(t) == TA.full() : +List<K.Mask>}:
  match t:
    case N.ASwap{}:
      {==}
    case N.BSwap{}:
      Empty.absurd({Fi.full(N.BSwap{}) == TA.full() : +List<K.Mask>}, M.clash(h))
    case N.CSwap{}:
      Empty.absurd({Fi.full(N.CSwap{}) == TA.full() : +List<K.Mask>}, M.clash(h))
    case N.BSpin{}:
      Empty.absurd({Fi.full(N.BSpin{}) == TA.full() : +List<K.Mask>}, M.clash(h))
    case N.ASpin{}:
      {==}
    case N.ASame{}:
      {==}
    case N.BSame{}:
      Empty.absurd({Fi.full(N.BSame{}) == TA.full() : +List<K.Mask>}, M.clash(h))
    case N.CSame{}:
      Empty.absurd({Fi.full(N.CSame{}) == TA.full() : +List<K.Mask>}, M.clash(h))
    case N.BFlip{}:
      Empty.absurd({Fi.full(N.BFlip{}) == TA.full() : +List<K.Mask>}, M.clash(h))
    case N.AFlip{}:
      {==}

def full_b(t: N.Ten, +h: M.Yes(CG.is_b(t))) -> {Fi.full(t) == TB.full() : +List<K.Mask>}:
  match t:
    case N.ASwap{}:
      Empty.absurd({Fi.full(N.ASwap{}) == TB.full() : +List<K.Mask>}, M.clash(h))
    case N.BSwap{}:
      {==}
    case N.CSwap{}:
      Empty.absurd({Fi.full(N.CSwap{}) == TB.full() : +List<K.Mask>}, M.clash(h))
    case N.BSpin{}:
      {==}
    case N.ASpin{}:
      Empty.absurd({Fi.full(N.ASpin{}) == TB.full() : +List<K.Mask>}, M.clash(h))
    case N.ASame{}:
      Empty.absurd({Fi.full(N.ASame{}) == TB.full() : +List<K.Mask>}, M.clash(h))
    case N.BSame{}:
      {==}
    case N.CSame{}:
      Empty.absurd({Fi.full(N.CSame{}) == TB.full() : +List<K.Mask>}, M.clash(h))
    case N.BFlip{}:
      {==}
    case N.AFlip{}:
      Empty.absurd({Fi.full(N.AFlip{}) == TB.full() : +List<K.Mask>}, M.clash(h))

def six_no(k: CG.Six, i: K.Item, +t: N.Ten, +vs: +List<V.View>, +rw: M.Yes(K.raw(i)), +ft: M.Yes(CG.fits(k, t)), +en: M.Yes(V.tile(vs, CG.first(k), K.Ends{})), +ri: M.Yes(V.rim(vs, CG.other(k), CG.side(k), K.Of{i})), +fit: V.Fits(vs, Fi.full(t)), w: CB.Fine(N.foot(t), vs, i), +lit: M.Yes(V.bright(BR.lamps(t), V.single(vs), 4n)), +one: M.Yes(Nat.is_le(V.inlets(vs, i), 1n))) -> Empty:
  match k i:
    case CG.A45{} K.Coal{}:
      CB.sound(CT.a45c(), TA.foot(), TA.lamps(), CB.start(TA.full(), 4n, 5n, Game.East{}, K.Coal{}), K.Coal{}, vs, CB.begins(TA.full(), vs, 4n, 5n, Game.East{}, K.Coal{}, (%full_a(t, ft) : V.Fits(vs, _)
        fit), en, ri, one), CT.a45c_ok(), (%foot_a(t, ft) : CB.Fine(_, vs, K.Coal{})
          w), (%lamps_a(t, ft) : M.Yes(V.bright(_, V.single(vs), 4n))
            lit))
    case CG.A45{} K.Sand{}:
      CB.sound(CT.a45s(), TA.foot(), TA.lamps(), CB.start(TA.full(), 4n, 5n, Game.East{}, K.Sand{}), K.Sand{}, vs, CB.begins(TA.full(), vs, 4n, 5n, Game.East{}, K.Sand{}, (%full_a(t, ft) : V.Fits(vs, _)
        fit), en, ri, one), CT.a45s_ok(), (%foot_a(t, ft) : CB.Fine(_, vs, K.Sand{})
          w), (%lamps_a(t, ft) : M.Yes(V.bright(_, V.single(vs), 4n))
            lit))
    case CG.A45{} K.Sil{}:
      M.clash(rw)
    case CG.A54{} K.Coal{}:
      CB.sound(CT.a54c(), TA.foot(), TA.lamps(), CB.start(TA.full(), 5n, 4n, Game.East{}, K.Coal{}), K.Coal{}, vs, CB.begins(TA.full(), vs, 5n, 4n, Game.East{}, K.Coal{}, (%full_a(t, ft) : V.Fits(vs, _)
        fit), en, ri, one), CT.a54c_ok(), (%foot_a(t, ft) : CB.Fine(_, vs, K.Coal{})
          w), (%lamps_a(t, ft) : M.Yes(V.bright(_, V.single(vs), 4n))
            lit))
    case CG.A54{} K.Sand{}:
      CB.sound(CT.a54s(), TA.foot(), TA.lamps(), CB.start(TA.full(), 5n, 4n, Game.East{}, K.Sand{}), K.Sand{}, vs, CB.begins(TA.full(), vs, 5n, 4n, Game.East{}, K.Sand{}, (%full_a(t, ft) : V.Fits(vs, _)
        fit), en, ri, one), CT.a54s_ok(), (%foot_a(t, ft) : CB.Fine(_, vs, K.Sand{})
          w), (%lamps_a(t, ft) : M.Yes(V.bright(_, V.single(vs), 4n))
            lit))
    case CG.A54{} K.Sil{}:
      M.clash(rw)
    case CG.B24{} K.Coal{}:
      CB.sound(CT.b24c(), TB.foot(), TB.lamps(), CB.start(TB.full(), 2n, 4n, Game.South{}, K.Coal{}), K.Coal{}, vs, CB.begins(TB.full(), vs, 2n, 4n, Game.South{}, K.Coal{}, (%full_b(t, ft) : V.Fits(vs, _)
        fit), en, ri, one), CT.b24c_ok(), (%foot_b(t, ft) : CB.Fine(_, vs, K.Coal{})
          w), (%lamps_b(t, ft) : M.Yes(V.bright(_, V.single(vs), 4n))
            lit))
    case CG.B24{} K.Sand{}:
      CB.sound(CT.b24s(), TB.foot(), TB.lamps(), CB.start(TB.full(), 2n, 4n, Game.South{}, K.Sand{}), K.Sand{}, vs, CB.begins(TB.full(), vs, 2n, 4n, Game.South{}, K.Sand{}, (%full_b(t, ft) : V.Fits(vs, _)
        fit), en, ri, one), CT.b24s_ok(), (%foot_b(t, ft) : CB.Fine(_, vs, K.Sand{})
          w), (%lamps_b(t, ft) : M.Yes(V.bright(_, V.single(vs), 4n))
            lit))
    case CG.B24{} K.Sil{}:
      M.clash(rw)
    case CG.B42{} K.Coal{}:
      CB.sound(CT.b42c(), TB.foot(), TB.lamps(), CB.start(TB.full(), 4n, 2n, Game.South{}, K.Coal{}), K.Coal{}, vs, CB.begins(TB.full(), vs, 4n, 2n, Game.South{}, K.Coal{}, (%full_b(t, ft) : V.Fits(vs, _)
        fit), en, ri, one), CT.b42c_ok(), (%foot_b(t, ft) : CB.Fine(_, vs, K.Coal{})
          w), (%lamps_b(t, ft) : M.Yes(V.bright(_, V.single(vs), 4n))
            lit))
    case CG.B42{} K.Sand{}:
      CB.sound(CT.b42s(), TB.foot(), TB.lamps(), CB.start(TB.full(), 4n, 2n, Game.South{}, K.Sand{}), K.Sand{}, vs, CB.begins(TB.full(), vs, 4n, 2n, Game.South{}, K.Sand{}, (%full_b(t, ft) : V.Fits(vs, _)
        fit), en, ri, one), CT.b42s_ok(), (%foot_b(t, ft) : CB.Fine(_, vs, K.Sand{})
          w), (%lamps_b(t, ft) : M.Yes(V.bright(_, V.single(vs), 4n))
            lit))
    case CG.B42{} K.Sil{}:
      M.clash(rw)
    case CG.B35{} K.Coal{}:
      CB.sound(CT.b35c(), TB.foot(), TB.lamps(), CB.start(TB.full(), 3n, 5n, Game.North{}, K.Coal{}), K.Coal{}, vs, CB.begins(TB.full(), vs, 3n, 5n, Game.North{}, K.Coal{}, (%full_b(t, ft) : V.Fits(vs, _)
        fit), en, ri, one), CT.b35c_ok(), (%foot_b(t, ft) : CB.Fine(_, vs, K.Coal{})
          w), (%lamps_b(t, ft) : M.Yes(V.bright(_, V.single(vs), 4n))
            lit))
    case CG.B35{} K.Sand{}:
      CB.sound(CT.b35s(), TB.foot(), TB.lamps(), CB.start(TB.full(), 3n, 5n, Game.North{}, K.Sand{}), K.Sand{}, vs, CB.begins(TB.full(), vs, 3n, 5n, Game.North{}, K.Sand{}, (%full_b(t, ft) : V.Fits(vs, _)
        fit), en, ri, one), CT.b35s_ok(), (%foot_b(t, ft) : CB.Fine(_, vs, K.Sand{})
          w), (%lamps_b(t, ft) : M.Yes(V.bright(_, V.single(vs), 4n))
            lit))
    case CG.B35{} K.Sil{}:
      M.clash(rw)
    case CG.B53{} K.Coal{}:
      CB.sound(CT.b53c(), TB.foot(), TB.lamps(), CB.start(TB.full(), 5n, 3n, Game.North{}, K.Coal{}), K.Coal{}, vs, CB.begins(TB.full(), vs, 5n, 3n, Game.North{}, K.Coal{}, (%full_b(t, ft) : V.Fits(vs, _)
        fit), en, ri, one), CT.b53c_ok(), (%foot_b(t, ft) : CB.Fine(_, vs, K.Coal{})
          w), (%lamps_b(t, ft) : M.Yes(V.bright(_, V.single(vs), 4n))
            lit))
    case CG.B53{} K.Sand{}:
      CB.sound(CT.b53s(), TB.foot(), TB.lamps(), CB.start(TB.full(), 5n, 3n, Game.North{}, K.Sand{}), K.Sand{}, vs, CB.begins(TB.full(), vs, 5n, 3n, Game.North{}, K.Sand{}, (%full_b(t, ft) : V.Fits(vs, _)
        fit), en, ri, one), CT.b53s_ok(), (%foot_b(t, ft) : CB.Fine(_, vs, K.Sand{})
          w), (%lamps_b(t, ft) : M.Yes(V.bright(_, V.single(vs), 4n))
            lit))
    case CG.B53{} K.Sil{}:
      M.clash(rw)

def shut(+t: N.Ten, +vs: +List<V.View>, +i: K.Item, +rw: M.Yes(K.raw(i)), x: CP.OnPair(t, vs, i), +fit: V.Fits(vs, Fi.full(t)), w: CB.Fine(N.foot(t), vs, i), +lit: M.Yes(V.bright(BR.lamps(t), V.single(vs), 4n)), +one: M.Yes(Nat.is_le(V.inlets(vs, i), 1n))) -> Empty:
  (+k, x1) = x
  (+ft, x2) = x1
  (+en, ri) = x2
  six_no(k, i, t, vs, rw, ft, en, ri, fit, w, lit, one)
