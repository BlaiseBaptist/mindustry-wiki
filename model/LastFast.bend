import Base
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Machine.bend as M

# Blocks.step for the kernel behind --verdict. That one shares a computed value between the places that use it only in a law without
# arguments; with a single open variable around it computes each copy anew, and a run of four ticks is too much for it. Here the state is
# written out after each block's update, by matching on every number, item and list, and handed on as a value. What a run doesn't
# ask for (turn bits, items stored with gates) is passed on as it is and may be a variable.
# force_T(R, x, k) is k(x) with x written out, force_T_is says so. fast(n, x) is n ticks from x, fast_is says so.

def force_nat(-R: Type, n: Nat, k: @+v:Nat -> R) -> R:
  match n:
    case 0n:
      k(0n)
    case 1n+p:
      force_nat(R, p, +v => k(1n+v))

def force_nat_is(-R: Type, +n: Nat, -k: @+v:Nat -> R) -> {force_nat(R, n, k) == k(n) : R}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      force_nat_is(R, p, +v => k(1n+v))

def force_word(-R: Type, n: Nat, w: Word(n), k: @+v:Word(n) -> R) -> R:
  match n:
    case 0n:
      match w:
        case WNil{}:
          k(WNil{})
    case 1n+p:
      match w:
        case WCon{h, t}:
          match h:
            case False{}:
              force_word(R, p, t, +v => k(WCon{False{}, v}))
            case True{}:
              force_word(R, p, t, +v => k(WCon{True{}, v}))

def force_word_is(-R: Type, +n: Nat, +w: Word(n), -k: @+v:Word(n) -> R) -> {force_word(R, n, w, k) == k(w) : R}:
  match n:
    case 0n:
      match w:
        case WNil{}:
          {==}
    case 1n+p:
      match w:
        case WCon{h, +t}:
          match h:
            case False{}:
              force_word_is(R, p, t, +v => k(WCon{False{}, v}))
            case True{}:
              force_word_is(R, p, t, +v => k(WCon{True{}, v}))

def force_u32(-R: Type, x: U32, k: @+v:U32 -> R) -> R:
  match x:
    case U32{w}:
      force_word(R, 32n, w, +v => k(U32{v}))

def force_u32_is(-R: Type, +x: U32, -k: @+v:U32 -> R) -> {force_u32(R, x, k) == k(x) : R}:
  match x:
    case U32{+w}:
      force_word_is(R, 32n, w, +v => k(U32{v}))

def force_bool(-R: Type, x: Bool, k: @+v:Bool -> R) -> R:
  match x:
    case False{}:
      k(False{})
    case True{}:
      k(True{})

def force_bool_is(-R: Type, +x: Bool, -k: @+v:Bool -> R) -> {force_bool(R, x, k) == k(x) : R}:
  match x:
    case False{}:
      {==}
    case True{}:
      {==}

def force_item(-R: Type, x: M.Item, k: @+v:M.Item -> R) -> R:
  match x:
    case M.Coal{}:
      k(M.Coal{})
    case M.Sand{}:
      k(M.Sand{})
    case M.Silicon{}:
      k(M.Silicon{})

def force_item_is(-R: Type, +x: M.Item, -k: @+v:M.Item -> R) -> {force_item(R, x, k) == k(x) : R}:
  match x:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def force_held(-R: Type, x: Maybe<&2, M.Item>, k: @+v:Maybe<&2, M.Item> -> R) -> R:
  match x:
    case None{}:
      k(None{})
    case Some{a0}:
      force_item(R, a0, +v0 => k(Some{v0}))

def force_held_is(-R: Type, +x: Maybe<&2, M.Item>, -k: @+v:Maybe<&2, M.Item> -> R) -> {force_held(R, x, k) == k(x) : R}:
  match x:
    case None{}:
      {==}
    case Some{+a0}:
      force_item_is(R, a0, +v0 => k(Some{v0}))

def force_load(-R: Type, x: M.Load, k: @+v:M.Load -> R) -> R:
  match x:
    case M.Empty{}:
      k(M.Empty{})
    case M.One{a0, a1}:
      force_item(R, a0, +v0 => force_u32(R, a1, +v1 => k(M.One{v0, v1})))
    case M.Two{a0, a1, a2, a3}:
      force_item(R, a0, +v0 => force_u32(R, a1, +v1 => force_item(R, a2, +v2 => force_u32(R, a3, +v3 => k(M.Two{v0, v1, v2, v3})))))
    case M.Three{a0, a1, a2, a3, a4, a5}:
      force_item(R, a0, +v0 => force_u32(R, a1, +v1 => force_item(R, a2, +v2 => force_u32(R, a3, +v3 => force_item(R, a4, +v4 => force_u32(R, a5, +v5 => k(M.Three{v0, v1, v2, v3, v4, v5})))))))

def force_load_is(-R: Type, +x: M.Load, -k: @+v:M.Load -> R) -> {force_load(R, x, k) == k(x) : R}:
  match x:
    case M.Empty{}:
      {==}
    case M.One{+a0, +a1}:
      Equal.trans(R, force_item(R, a0, +v0 => force_u32(R, a1, +v1 => k(M.One{v0, v1}))), force_u32(R, a1, +v1 => k(M.One{a0, v1})), k(M.One{a0, a1}),
        force_item_is(R, a0, +v0 => force_u32(R, a1, +v1 => k(M.One{v0, v1}))),
        force_u32_is(R, a1, +v1 => k(M.One{a0, v1})))
    case M.Two{+a0, +a1, +a2, +a3}:
      Equal.trans(R, force_item(R, a0, +v0 => force_u32(R, a1, +v1 => force_item(R, a2, +v2 => force_u32(R, a3, +v3 => k(M.Two{v0, v1, v2, v3}))))), force_u32(R, a1, +v1 => force_item(R, a2, +v2 => force_u32(R, a3, +v3 => k(M.Two{a0, v1, v2, v3})))), k(M.Two{a0, a1, a2, a3}),
        force_item_is(R, a0, +v0 => force_u32(R, a1, +v1 => force_item(R, a2, +v2 => force_u32(R, a3, +v3 => k(M.Two{v0, v1, v2, v3}))))),
        Equal.trans(R, force_u32(R, a1, +v1 => force_item(R, a2, +v2 => force_u32(R, a3, +v3 => k(M.Two{a0, v1, v2, v3})))), force_item(R, a2, +v2 => force_u32(R, a3, +v3 => k(M.Two{a0, a1, v2, v3}))), k(M.Two{a0, a1, a2, a3}),
        force_u32_is(R, a1, +v1 => force_item(R, a2, +v2 => force_u32(R, a3, +v3 => k(M.Two{a0, v1, v2, v3})))),
        Equal.trans(R, force_item(R, a2, +v2 => force_u32(R, a3, +v3 => k(M.Two{a0, a1, v2, v3}))), force_u32(R, a3, +v3 => k(M.Two{a0, a1, a2, v3})), k(M.Two{a0, a1, a2, a3}),
        force_item_is(R, a2, +v2 => force_u32(R, a3, +v3 => k(M.Two{a0, a1, v2, v3}))),
        force_u32_is(R, a3, +v3 => k(M.Two{a0, a1, a2, v3})))))
    case M.Three{+a0, +a1, +a2, +a3, +a4, +a5}:
      Equal.trans(R, force_item(R, a0, +v0 => force_u32(R, a1, +v1 => force_item(R, a2, +v2 => force_u32(R, a3, +v3 => force_item(R, a4, +v4 => force_u32(R, a5, +v5 => k(M.Three{v0, v1, v2, v3, v4, v5}))))))), force_u32(R, a1, +v1 => force_item(R, a2, +v2 => force_u32(R, a3, +v3 => force_item(R, a4, +v4 => force_u32(R, a5, +v5 => k(M.Three{a0, v1, v2, v3, v4, v5})))))), k(M.Three{a0, a1, a2, a3, a4, a5}),
        force_item_is(R, a0, +v0 => force_u32(R, a1, +v1 => force_item(R, a2, +v2 => force_u32(R, a3, +v3 => force_item(R, a4, +v4 => force_u32(R, a5, +v5 => k(M.Three{v0, v1, v2, v3, v4, v5}))))))),
        Equal.trans(R, force_u32(R, a1, +v1 => force_item(R, a2, +v2 => force_u32(R, a3, +v3 => force_item(R, a4, +v4 => force_u32(R, a5, +v5 => k(M.Three{a0, v1, v2, v3, v4, v5})))))), force_item(R, a2, +v2 => force_u32(R, a3, +v3 => force_item(R, a4, +v4 => force_u32(R, a5, +v5 => k(M.Three{a0, a1, v2, v3, v4, v5}))))), k(M.Three{a0, a1, a2, a3, a4, a5}),
        force_u32_is(R, a1, +v1 => force_item(R, a2, +v2 => force_u32(R, a3, +v3 => force_item(R, a4, +v4 => force_u32(R, a5, +v5 => k(M.Three{a0, v1, v2, v3, v4, v5})))))),
        Equal.trans(R, force_item(R, a2, +v2 => force_u32(R, a3, +v3 => force_item(R, a4, +v4 => force_u32(R, a5, +v5 => k(M.Three{a0, a1, v2, v3, v4, v5}))))), force_u32(R, a3, +v3 => force_item(R, a4, +v4 => force_u32(R, a5, +v5 => k(M.Three{a0, a1, a2, v3, v4, v5})))), k(M.Three{a0, a1, a2, a3, a4, a5}),
        force_item_is(R, a2, +v2 => force_u32(R, a3, +v3 => force_item(R, a4, +v4 => force_u32(R, a5, +v5 => k(M.Three{a0, a1, v2, v3, v4, v5}))))),
        Equal.trans(R, force_u32(R, a3, +v3 => force_item(R, a4, +v4 => force_u32(R, a5, +v5 => k(M.Three{a0, a1, a2, v3, v4, v5})))), force_item(R, a4, +v4 => force_u32(R, a5, +v5 => k(M.Three{a0, a1, a2, a3, v4, v5}))), k(M.Three{a0, a1, a2, a3, a4, a5}),
        force_u32_is(R, a3, +v3 => force_item(R, a4, +v4 => force_u32(R, a5, +v5 => k(M.Three{a0, a1, a2, v3, v4, v5})))),
        Equal.trans(R, force_item(R, a4, +v4 => force_u32(R, a5, +v5 => k(M.Three{a0, a1, a2, a3, v4, v5}))), force_u32(R, a5, +v5 => k(M.Three{a0, a1, a2, a3, a4, v5})), k(M.Three{a0, a1, a2, a3, a4, a5}),
        force_item_is(R, a4, +v4 => force_u32(R, a5, +v5 => k(M.Three{a0, a1, a2, a3, v4, v5}))),
        force_u32_is(R, a5, +v5 => k(M.Three{a0, a1, a2, a3, a4, v5})))))))

def force_rot(-R: Type, x: Game.Rot, k: @+v:Game.Rot -> R) -> R:
  match x:
    case Game.East{}:
      k(Game.East{})
    case Game.North{}:
      k(Game.North{})
    case Game.West{}:
      k(Game.West{})
    case Game.South{}:
      k(Game.South{})

def force_rot_is(-R: Type, +x: Game.Rot, -k: @+v:Game.Rot -> R) -> {force_rot(R, x, k) == k(x) : R}:
  match x:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def force_turn(-R: Type, x: Maybe<&2, Game.Rot>, k: @+v:Maybe<&2, Game.Rot> -> R) -> R:
  match x:
    case None{}:
      k(None{})
    case Some{a0}:
      force_rot(R, a0, +v0 => k(Some{v0}))

def force_turn_is(-R: Type, +x: Maybe<&2, Game.Rot>, -k: @+v:Maybe<&2, Game.Rot> -> R) -> {force_turn(R, x, k) == k(x) : R}:
  match x:
    case None{}:
      {==}
    case Some{+a0}:
      force_rot_is(R, a0, +v0 => k(Some{v0}))

def force_pick(-R: Type, x: B.Pick, k: @+v:B.Pick -> R) -> R:
  match x:
    case B.Stay{}:
      k(B.Stay{})
    case B.Go{a0, a1}:
      force_rot(R, a0, +v0 => force_turn(R, a1, +v1 => k(B.Go{v0, v1})))

def force_pick_is(-R: Type, +x: B.Pick, -k: @+v:B.Pick -> R) -> {force_pick(R, x, k) == k(x) : R}:
  match x:
    case B.Stay{}:
      {==}
    case B.Go{+a0, +a1}:
      Equal.trans(R, force_rot(R, a0, +v0 => force_turn(R, a1, +v1 => k(B.Go{v0, v1}))), force_turn(R, a1, +v1 => k(B.Go{a0, v1})), k(B.Go{a0, a1}),
        force_rot_is(R, a0, +v0 => force_turn(R, a1, +v1 => k(B.Go{v0, v1}))),
        force_turn_is(R, a1, +v1 => k(B.Go{a0, v1})))

def force_cell(-R: Type, x: B.Cell, k: @+v:B.Cell -> R) -> R:
  match x:
    case B.Belt{a0, a1, a2}:
      force_load(R, a0, +v0 => force_u32(R, a1, +v1 => force_nat(R, a2, +v2 => k(B.Belt{v0, v1, v2}))))
    case B.Smelt{a0, a1, a2, a3, a4}:
      force_nat(R, a0, +v0 => force_nat(R, a1, +v1 => force_nat(R, a2, +v2 => force_u32(R, a3, +v3 => force_nat(R, a4, +v4 => k(B.Smelt{v0, v1, v2, v3, v4}))))))
    case B.Held{a0, a1, a2, a3, a4, a5, a6}:
      force_held(R, a0, +v0 => force_nat(R, a1, +v1 => force_bool(R, a2, +v2 => force_nat(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a5, +v5 => force_nat(R, a6, +v6 => k(B.Held{v0, v1, v2, v3, v4, v5, v6}))))))))
    case B.Lanes{a0, a1, a2, a3, a4}:
      k(B.Lanes{a0, a1, a2, a3, a4})
    case B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}:
      force_nat(R, a0, +v0 => force_nat(R, a1, +v1 => force_nat(R, a2, +v2 => force_item(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a6, +v6 => force_bool(R, a7, +v7 => k(B.Stock{v0, v1, v2, v3, v4, a5, v6, v7}))))))))
    case B.Flips{a0, a1, a2, a3}:
      k(B.Flips{a0, a1, a2, a3})
    case B.Lift{a0, a1, a2}:
      k(B.Lift{a0, a1, a2})
    case B.Tray{a0, a1, a2, a3, a4, a5}:
      k(B.Tray{a0, a1, a2, a3, a4, a5})
    case B.Still{}:
      k(B.Still{})

def force_cell_is(-R: Type, +x: B.Cell, -k: @+v:B.Cell -> R) -> {force_cell(R, x, k) == k(x) : R}:
  match x:
    case B.Belt{+a0, +a1, +a2}:
      Equal.trans(R, force_load(R, a0, +v0 => force_u32(R, a1, +v1 => force_nat(R, a2, +v2 => k(B.Belt{v0, v1, v2})))), force_u32(R, a1, +v1 => force_nat(R, a2, +v2 => k(B.Belt{a0, v1, v2}))), k(B.Belt{a0, a1, a2}),
        force_load_is(R, a0, +v0 => force_u32(R, a1, +v1 => force_nat(R, a2, +v2 => k(B.Belt{v0, v1, v2})))),
        Equal.trans(R, force_u32(R, a1, +v1 => force_nat(R, a2, +v2 => k(B.Belt{a0, v1, v2}))), force_nat(R, a2, +v2 => k(B.Belt{a0, a1, v2})), k(B.Belt{a0, a1, a2}),
        force_u32_is(R, a1, +v1 => force_nat(R, a2, +v2 => k(B.Belt{a0, v1, v2}))),
        force_nat_is(R, a2, +v2 => k(B.Belt{a0, a1, v2}))))
    case B.Smelt{+a0, +a1, +a2, +a3, +a4}:
      Equal.trans(R, force_nat(R, a0, +v0 => force_nat(R, a1, +v1 => force_nat(R, a2, +v2 => force_u32(R, a3, +v3 => force_nat(R, a4, +v4 => k(B.Smelt{v0, v1, v2, v3, v4})))))), force_nat(R, a1, +v1 => force_nat(R, a2, +v2 => force_u32(R, a3, +v3 => force_nat(R, a4, +v4 => k(B.Smelt{a0, v1, v2, v3, v4}))))), k(B.Smelt{a0, a1, a2, a3, a4}),
        force_nat_is(R, a0, +v0 => force_nat(R, a1, +v1 => force_nat(R, a2, +v2 => force_u32(R, a3, +v3 => force_nat(R, a4, +v4 => k(B.Smelt{v0, v1, v2, v3, v4})))))),
        Equal.trans(R, force_nat(R, a1, +v1 => force_nat(R, a2, +v2 => force_u32(R, a3, +v3 => force_nat(R, a4, +v4 => k(B.Smelt{a0, v1, v2, v3, v4}))))), force_nat(R, a2, +v2 => force_u32(R, a3, +v3 => force_nat(R, a4, +v4 => k(B.Smelt{a0, a1, v2, v3, v4})))), k(B.Smelt{a0, a1, a2, a3, a4}),
        force_nat_is(R, a1, +v1 => force_nat(R, a2, +v2 => force_u32(R, a3, +v3 => force_nat(R, a4, +v4 => k(B.Smelt{a0, v1, v2, v3, v4}))))),
        Equal.trans(R, force_nat(R, a2, +v2 => force_u32(R, a3, +v3 => force_nat(R, a4, +v4 => k(B.Smelt{a0, a1, v2, v3, v4})))), force_u32(R, a3, +v3 => force_nat(R, a4, +v4 => k(B.Smelt{a0, a1, a2, v3, v4}))), k(B.Smelt{a0, a1, a2, a3, a4}),
        force_nat_is(R, a2, +v2 => force_u32(R, a3, +v3 => force_nat(R, a4, +v4 => k(B.Smelt{a0, a1, v2, v3, v4})))),
        Equal.trans(R, force_u32(R, a3, +v3 => force_nat(R, a4, +v4 => k(B.Smelt{a0, a1, a2, v3, v4}))), force_nat(R, a4, +v4 => k(B.Smelt{a0, a1, a2, a3, v4})), k(B.Smelt{a0, a1, a2, a3, a4}),
        force_u32_is(R, a3, +v3 => force_nat(R, a4, +v4 => k(B.Smelt{a0, a1, a2, v3, v4}))),
        force_nat_is(R, a4, +v4 => k(B.Smelt{a0, a1, a2, a3, v4}))))))
    case B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}:
      Equal.trans(R, force_held(R, a0, +v0 => force_nat(R, a1, +v1 => force_bool(R, a2, +v2 => force_nat(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a5, +v5 => force_nat(R, a6, +v6 => k(B.Held{v0, v1, v2, v3, v4, v5, v6})))))))), force_nat(R, a1, +v1 => force_bool(R, a2, +v2 => force_nat(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a5, +v5 => force_nat(R, a6, +v6 => k(B.Held{a0, v1, v2, v3, v4, v5, v6}))))))), k(B.Held{a0, a1, a2, a3, a4, a5, a6}),
        force_held_is(R, a0, +v0 => force_nat(R, a1, +v1 => force_bool(R, a2, +v2 => force_nat(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a5, +v5 => force_nat(R, a6, +v6 => k(B.Held{v0, v1, v2, v3, v4, v5, v6})))))))),
        Equal.trans(R, force_nat(R, a1, +v1 => force_bool(R, a2, +v2 => force_nat(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a5, +v5 => force_nat(R, a6, +v6 => k(B.Held{a0, v1, v2, v3, v4, v5, v6}))))))), force_bool(R, a2, +v2 => force_nat(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a5, +v5 => force_nat(R, a6, +v6 => k(B.Held{a0, a1, v2, v3, v4, v5, v6})))))), k(B.Held{a0, a1, a2, a3, a4, a5, a6}),
        force_nat_is(R, a1, +v1 => force_bool(R, a2, +v2 => force_nat(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a5, +v5 => force_nat(R, a6, +v6 => k(B.Held{a0, v1, v2, v3, v4, v5, v6}))))))),
        Equal.trans(R, force_bool(R, a2, +v2 => force_nat(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a5, +v5 => force_nat(R, a6, +v6 => k(B.Held{a0, a1, v2, v3, v4, v5, v6})))))), force_nat(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a5, +v5 => force_nat(R, a6, +v6 => k(B.Held{a0, a1, a2, v3, v4, v5, v6}))))), k(B.Held{a0, a1, a2, a3, a4, a5, a6}),
        force_bool_is(R, a2, +v2 => force_nat(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a5, +v5 => force_nat(R, a6, +v6 => k(B.Held{a0, a1, v2, v3, v4, v5, v6})))))),
        Equal.trans(R, force_nat(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a5, +v5 => force_nat(R, a6, +v6 => k(B.Held{a0, a1, a2, v3, v4, v5, v6}))))), force_nat(R, a4, +v4 => force_nat(R, a5, +v5 => force_nat(R, a6, +v6 => k(B.Held{a0, a1, a2, a3, v4, v5, v6})))), k(B.Held{a0, a1, a2, a3, a4, a5, a6}),
        force_nat_is(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a5, +v5 => force_nat(R, a6, +v6 => k(B.Held{a0, a1, a2, v3, v4, v5, v6}))))),
        Equal.trans(R, force_nat(R, a4, +v4 => force_nat(R, a5, +v5 => force_nat(R, a6, +v6 => k(B.Held{a0, a1, a2, a3, v4, v5, v6})))), force_nat(R, a5, +v5 => force_nat(R, a6, +v6 => k(B.Held{a0, a1, a2, a3, a4, v5, v6}))), k(B.Held{a0, a1, a2, a3, a4, a5, a6}),
        force_nat_is(R, a4, +v4 => force_nat(R, a5, +v5 => force_nat(R, a6, +v6 => k(B.Held{a0, a1, a2, a3, v4, v5, v6})))),
        Equal.trans(R, force_nat(R, a5, +v5 => force_nat(R, a6, +v6 => k(B.Held{a0, a1, a2, a3, a4, v5, v6}))), force_nat(R, a6, +v6 => k(B.Held{a0, a1, a2, a3, a4, a5, v6})), k(B.Held{a0, a1, a2, a3, a4, a5, a6}),
        force_nat_is(R, a5, +v5 => force_nat(R, a6, +v6 => k(B.Held{a0, a1, a2, a3, a4, v5, v6}))),
        force_nat_is(R, a6, +v6 => k(B.Held{a0, a1, a2, a3, a4, a5, v6}))))))))
    case B.Lanes{+a0, +a1, +a2, +a3, +a4}:
      {==}
    case B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}:
      Equal.trans(R, force_nat(R, a0, +v0 => force_nat(R, a1, +v1 => force_nat(R, a2, +v2 => force_item(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a6, +v6 => force_bool(R, a7, +v7 => k(B.Stock{v0, v1, v2, v3, v4, a5, v6, v7})))))))), force_nat(R, a1, +v1 => force_nat(R, a2, +v2 => force_item(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a6, +v6 => force_bool(R, a7, +v7 => k(B.Stock{a0, v1, v2, v3, v4, a5, v6, v7}))))))), k(B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}),
        force_nat_is(R, a0, +v0 => force_nat(R, a1, +v1 => force_nat(R, a2, +v2 => force_item(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a6, +v6 => force_bool(R, a7, +v7 => k(B.Stock{v0, v1, v2, v3, v4, a5, v6, v7})))))))),
        Equal.trans(R, force_nat(R, a1, +v1 => force_nat(R, a2, +v2 => force_item(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a6, +v6 => force_bool(R, a7, +v7 => k(B.Stock{a0, v1, v2, v3, v4, a5, v6, v7}))))))), force_nat(R, a2, +v2 => force_item(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a6, +v6 => force_bool(R, a7, +v7 => k(B.Stock{a0, a1, v2, v3, v4, a5, v6, v7})))))), k(B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}),
        force_nat_is(R, a1, +v1 => force_nat(R, a2, +v2 => force_item(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a6, +v6 => force_bool(R, a7, +v7 => k(B.Stock{a0, v1, v2, v3, v4, a5, v6, v7}))))))),
        Equal.trans(R, force_nat(R, a2, +v2 => force_item(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a6, +v6 => force_bool(R, a7, +v7 => k(B.Stock{a0, a1, v2, v3, v4, a5, v6, v7})))))), force_item(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a6, +v6 => force_bool(R, a7, +v7 => k(B.Stock{a0, a1, a2, v3, v4, a5, v6, v7}))))), k(B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}),
        force_nat_is(R, a2, +v2 => force_item(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a6, +v6 => force_bool(R, a7, +v7 => k(B.Stock{a0, a1, v2, v3, v4, a5, v6, v7})))))),
        Equal.trans(R, force_item(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a6, +v6 => force_bool(R, a7, +v7 => k(B.Stock{a0, a1, a2, v3, v4, a5, v6, v7}))))), force_nat(R, a4, +v4 => force_nat(R, a6, +v6 => force_bool(R, a7, +v7 => k(B.Stock{a0, a1, a2, a3, v4, a5, v6, v7})))), k(B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}),
        force_item_is(R, a3, +v3 => force_nat(R, a4, +v4 => force_nat(R, a6, +v6 => force_bool(R, a7, +v7 => k(B.Stock{a0, a1, a2, v3, v4, a5, v6, v7}))))),
        Equal.trans(R, force_nat(R, a4, +v4 => force_nat(R, a6, +v6 => force_bool(R, a7, +v7 => k(B.Stock{a0, a1, a2, a3, v4, a5, v6, v7})))), force_nat(R, a6, +v6 => force_bool(R, a7, +v7 => k(B.Stock{a0, a1, a2, a3, a4, a5, v6, v7}))), k(B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}),
        force_nat_is(R, a4, +v4 => force_nat(R, a6, +v6 => force_bool(R, a7, +v7 => k(B.Stock{a0, a1, a2, a3, v4, a5, v6, v7})))),
        Equal.trans(R, force_nat(R, a6, +v6 => force_bool(R, a7, +v7 => k(B.Stock{a0, a1, a2, a3, a4, a5, v6, v7}))), force_bool(R, a7, +v7 => k(B.Stock{a0, a1, a2, a3, a4, a5, a6, v7})), k(B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}),
        force_nat_is(R, a6, +v6 => force_bool(R, a7, +v7 => k(B.Stock{a0, a1, a2, a3, a4, a5, v6, v7}))),
        force_bool_is(R, a7, +v7 => k(B.Stock{a0, a1, a2, a3, a4, a5, a6, v7}))))))))
    case B.Flips{+a0, +a1, +a2, +a3}:
      {==}
    case B.Lift{+a0, +a1, +a2}:
      {==}
    case B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}:
      {==}
    case B.Still{}:
      {==}

def force_got(-R: Type, x: Maybe<&2, B.Cell>, k: @+v:Maybe<&2, B.Cell> -> R) -> R:
  match x:
    case None{}:
      k(None{})
    case Some{c}:
      force_cell(R, c, +v => k(Some{v}))

def force_got_is(-R: Type, +x: Maybe<&2, B.Cell>, -k: @+v:Maybe<&2, B.Cell> -> R) -> {force_got(R, x, k) == k(x) : R}:
  match x:
    case None{}:
      {==}
    case Some{+c}:
      force_cell_is(R, c, +v => k(Some{v}))

def force_cells(-R: Type, x: +List<B.Cell>, k: @+v:+List<B.Cell> -> R) -> R:
  match x:
    case Nil{}:
      k(Nil{})
    case Con{a0, a1}:
      force_cell(R, a0, +v0 => force_cells(R, a1, +v1 => k(Con{v0, v1})))

def force_cells_is(-R: Type, +x: +List<B.Cell>, -k: @+v:+List<B.Cell> -> R) -> {force_cells(R, x, k) == k(x) : R}:
  match x:
    case Nil{}:
      {==}
    case Con{+a0, +a1}:
      Equal.trans(R, force_cell(R, a0, +v0 => force_cells(R, a1, +v1 => k(Con{v0, v1}))), force_cells(R, a1, +v1 => k(Con{a0, v1})), k(Con{a0, a1}),
        force_cell_is(R, a0, +v0 => force_cells(R, a1, +v1 => k(Con{v0, v1}))),
        force_cells_is(R, a1, +v1 => k(Con{a0, v1})))

def force_nats(-R: Type, x: +List<Nat>, k: @+v:+List<Nat> -> R) -> R:
  match x:
    case Nil{}:
      k(Nil{})
    case Con{a0, a1}:
      force_nat(R, a0, +v0 => force_nats(R, a1, +v1 => k(Con{v0, v1})))

def force_nats_is(-R: Type, +x: +List<Nat>, -k: @+v:+List<Nat> -> R) -> {force_nats(R, x, k) == k(x) : R}:
  match x:
    case Nil{}:
      {==}
    case Con{+a0, +a1}:
      Equal.trans(R, force_nat(R, a0, +v0 => force_nats(R, a1, +v1 => k(Con{v0, v1}))), force_nats(R, a1, +v1 => k(Con{a0, v1})), k(Con{a0, a1}),
        force_nat_is(R, a0, +v0 => force_nats(R, a1, +v1 => k(Con{v0, v1}))),
        force_nats_is(R, a1, +v1 => k(Con{a0, v1})))

def force_work(-R: Type, x: B.Work, k: @+v:B.Work -> R) -> R:
  match x:
    case B.Work{a0, a1, a2, a3, a4, a5}:
      force_cells(R, a0, +v0 => force_nats(R, a1, +v1 => force_nats(R, a2, +v2 => force_nat(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.Work{v0, v1, v2, v3, v4, v5})))))))

def force_work_is(-R: Type, +x: B.Work, -k: @+v:B.Work -> R) -> {force_work(R, x, k) == k(x) : R}:
  match x:
    case B.Work{+a0, +a1, +a2, +a3, +a4, +a5}:
      Equal.trans(R, force_cells(R, a0, +v0 => force_nats(R, a1, +v1 => force_nats(R, a2, +v2 => force_nat(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.Work{v0, v1, v2, v3, v4, v5}))))))), force_nats(R, a1, +v1 => force_nats(R, a2, +v2 => force_nat(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.Work{a0, v1, v2, v3, v4, v5})))))), k(B.Work{a0, a1, a2, a3, a4, a5}),
        force_cells_is(R, a0, +v0 => force_nats(R, a1, +v1 => force_nats(R, a2, +v2 => force_nat(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.Work{v0, v1, v2, v3, v4, v5}))))))),
        Equal.trans(R, force_nats(R, a1, +v1 => force_nats(R, a2, +v2 => force_nat(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.Work{a0, v1, v2, v3, v4, v5})))))), force_nats(R, a2, +v2 => force_nat(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.Work{a0, a1, v2, v3, v4, v5}))))), k(B.Work{a0, a1, a2, a3, a4, a5}),
        force_nats_is(R, a1, +v1 => force_nats(R, a2, +v2 => force_nat(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.Work{a0, v1, v2, v3, v4, v5})))))),
        Equal.trans(R, force_nats(R, a2, +v2 => force_nat(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.Work{a0, a1, v2, v3, v4, v5}))))), force_nat(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.Work{a0, a1, a2, v3, v4, v5})))), k(B.Work{a0, a1, a2, a3, a4, a5}),
        force_nats_is(R, a2, +v2 => force_nat(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.Work{a0, a1, v2, v3, v4, v5}))))),
        Equal.trans(R, force_nat(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.Work{a0, a1, a2, v3, v4, v5})))), force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.Work{a0, a1, a2, a3, v4, v5}))), k(B.Work{a0, a1, a2, a3, a4, a5}),
        force_nat_is(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.Work{a0, a1, a2, v3, v4, v5})))),
        Equal.trans(R, force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.Work{a0, a1, a2, a3, v4, v5}))), force_bool(R, a5, +v5 => k(B.Work{a0, a1, a2, a3, a4, v5})), k(B.Work{a0, a1, a2, a3, a4, a5}),
        force_bool_is(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.Work{a0, a1, a2, a3, v4, v5}))),
        force_bool_is(R, a5, +v5 => k(B.Work{a0, a1, a2, a3, a4, v5})))))))

def force_pour(-R: Type, x: B.Pour, k: @+v:B.Pour -> R) -> R:
  match x:
    case B.Pour{a0, a1, a2, a3}:
      force_nats(R, a0, +v0 => force_nat(R, a1, +v1 => force_nat(R, a2, +v2 => force_work(R, a3, +v3 => k(B.Pour{v0, v1, v2, v3})))))

def force_pour_is(-R: Type, +x: B.Pour, -k: @+v:B.Pour -> R) -> {force_pour(R, x, k) == k(x) : R}:
  match x:
    case B.Pour{+a0, +a1, +a2, +a3}:
      Equal.trans(R, force_nats(R, a0, +v0 => force_nat(R, a1, +v1 => force_nat(R, a2, +v2 => force_work(R, a3, +v3 => k(B.Pour{v0, v1, v2, v3}))))), force_nat(R, a1, +v1 => force_nat(R, a2, +v2 => force_work(R, a3, +v3 => k(B.Pour{a0, v1, v2, v3})))), k(B.Pour{a0, a1, a2, a3}),
        force_nats_is(R, a0, +v0 => force_nat(R, a1, +v1 => force_nat(R, a2, +v2 => force_work(R, a3, +v3 => k(B.Pour{v0, v1, v2, v3}))))),
        Equal.trans(R, force_nat(R, a1, +v1 => force_nat(R, a2, +v2 => force_work(R, a3, +v3 => k(B.Pour{a0, v1, v2, v3})))), force_nat(R, a2, +v2 => force_work(R, a3, +v3 => k(B.Pour{a0, a1, v2, v3}))), k(B.Pour{a0, a1, a2, a3}),
        force_nat_is(R, a1, +v1 => force_nat(R, a2, +v2 => force_work(R, a3, +v3 => k(B.Pour{a0, v1, v2, v3})))),
        Equal.trans(R, force_nat(R, a2, +v2 => force_work(R, a3, +v3 => k(B.Pour{a0, a1, v2, v3}))), force_work(R, a3, +v3 => k(B.Pour{a0, a1, a2, v3})), k(B.Pour{a0, a1, a2, a3}),
        force_nat_is(R, a2, +v2 => force_work(R, a3, +v3 => k(B.Pour{a0, a1, v2, v3}))),
        force_work_is(R, a3, +v3 => k(B.Pour{a0, a1, a2, v3})))))

def force_tick(-R: Type, x: B.Tick, k: @+v:B.Tick -> R) -> R:
  match x:
    case B.Tick{a0, a1, a2, a3}:
      force_bool(R, a0, +v0 => force_bool(R, a1, +v1 => force_bool(R, a2, +v2 => force_bool(R, a3, +v3 => k(B.Tick{v0, v1, v2, v3})))))

def force_tick_is(-R: Type, +x: B.Tick, -k: @+v:B.Tick -> R) -> {force_tick(R, x, k) == k(x) : R}:
  match x:
    case B.Tick{+a0, +a1, +a2, +a3}:
      Equal.trans(R, force_bool(R, a0, +v0 => force_bool(R, a1, +v1 => force_bool(R, a2, +v2 => force_bool(R, a3, +v3 => k(B.Tick{v0, v1, v2, v3}))))), force_bool(R, a1, +v1 => force_bool(R, a2, +v2 => force_bool(R, a3, +v3 => k(B.Tick{a0, v1, v2, v3})))), k(B.Tick{a0, a1, a2, a3}),
        force_bool_is(R, a0, +v0 => force_bool(R, a1, +v1 => force_bool(R, a2, +v2 => force_bool(R, a3, +v3 => k(B.Tick{v0, v1, v2, v3}))))),
        Equal.trans(R, force_bool(R, a1, +v1 => force_bool(R, a2, +v2 => force_bool(R, a3, +v3 => k(B.Tick{a0, v1, v2, v3})))), force_bool(R, a2, +v2 => force_bool(R, a3, +v3 => k(B.Tick{a0, a1, v2, v3}))), k(B.Tick{a0, a1, a2, a3}),
        force_bool_is(R, a1, +v1 => force_bool(R, a2, +v2 => force_bool(R, a3, +v3 => k(B.Tick{a0, v1, v2, v3})))),
        Equal.trans(R, force_bool(R, a2, +v2 => force_bool(R, a3, +v3 => k(B.Tick{a0, a1, v2, v3}))), force_bool(R, a3, +v3 => k(B.Tick{a0, a1, a2, v3})), k(B.Tick{a0, a1, a2, a3}),
        force_bool_is(R, a2, +v2 => force_bool(R, a3, +v3 => k(B.Tick{a0, a1, v2, v3}))),
        force_bool_is(R, a3, +v3 => k(B.Tick{a0, a1, a2, v3})))))

def force_state(-R: Type, x: B.State, k: @+v:B.State -> R) -> R:
  match x:
    case B.State{a0, a1, a2, a3, a4, a5}:
      force_cells(R, a0, +v0 => force_nats(R, a1, +v1 => force_nats(R, a2, +v2 => force_nat(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.State{v0, v1, v2, v3, v4, v5})))))))

def force_state_is(-R: Type, +x: B.State, -k: @+v:B.State -> R) -> {force_state(R, x, k) == k(x) : R}:
  match x:
    case B.State{+a0, +a1, +a2, +a3, +a4, +a5}:
      Equal.trans(R, force_cells(R, a0, +v0 => force_nats(R, a1, +v1 => force_nats(R, a2, +v2 => force_nat(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.State{v0, v1, v2, v3, v4, v5}))))))), force_nats(R, a1, +v1 => force_nats(R, a2, +v2 => force_nat(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.State{a0, v1, v2, v3, v4, v5})))))), k(B.State{a0, a1, a2, a3, a4, a5}),
        force_cells_is(R, a0, +v0 => force_nats(R, a1, +v1 => force_nats(R, a2, +v2 => force_nat(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.State{v0, v1, v2, v3, v4, v5}))))))),
        Equal.trans(R, force_nats(R, a1, +v1 => force_nats(R, a2, +v2 => force_nat(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.State{a0, v1, v2, v3, v4, v5})))))), force_nats(R, a2, +v2 => force_nat(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.State{a0, a1, v2, v3, v4, v5}))))), k(B.State{a0, a1, a2, a3, a4, a5}),
        force_nats_is(R, a1, +v1 => force_nats(R, a2, +v2 => force_nat(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.State{a0, v1, v2, v3, v4, v5})))))),
        Equal.trans(R, force_nats(R, a2, +v2 => force_nat(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.State{a0, a1, v2, v3, v4, v5}))))), force_nat(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.State{a0, a1, a2, v3, v4, v5})))), k(B.State{a0, a1, a2, a3, a4, a5}),
        force_nats_is(R, a2, +v2 => force_nat(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.State{a0, a1, v2, v3, v4, v5}))))),
        Equal.trans(R, force_nat(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.State{a0, a1, a2, v3, v4, v5})))), force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.State{a0, a1, a2, a3, v4, v5}))), k(B.State{a0, a1, a2, a3, a4, a5}),
        force_nat_is(R, a3, +v3 => force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.State{a0, a1, a2, v3, v4, v5})))),
        Equal.trans(R, force_bool(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.State{a0, a1, a2, a3, v4, v5}))), force_bool(R, a5, +v5 => k(B.State{a0, a1, a2, a3, a4, v5})), k(B.State{a0, a1, a2, a3, a4, a5}),
        force_bool_is(R, a4, +v4 => force_bool(R, a5, +v5 => k(B.State{a0, a1, a2, a3, v4, v5}))),
        force_bool_is(R, a5, +v5 => k(B.State{a0, a1, a2, a3, a4, v5})))))))

# ---- Handing over ----
# A gate's choice is used many times over, and each time it would ask the blocks around again, so it is written out first.

def picked(-R: Type, +kind: B.Valve, +ahead: Bool, +dir: Game.Rot, okf: Bool, oka: Bool, okb: Bool, +fs: B.Sides, k: @+v:B.Pick -> R) -> R:
  force_bool(R, okf, +a => force_bool(R, oka, +b => force_bool(R, okb, +c => force_pick(R, B.plan(kind, ahead, dir, a, b, c, fs), k))))

def picked_is(-R: Type, +kind: B.Valve, +ahead: Bool, +dir: Game.Rot, +okf: Bool, +oka: Bool, +okb: Bool, +fs: B.Sides, -k: @+v:B.Pick -> R) ->
    {picked(R, kind, ahead, dir, okf, oka, okb, fs, k) == k(B.plan(kind, ahead, dir, okf, oka, okb, fs)) : R}:
  Equal.trans(R, picked(R, kind, ahead, dir, okf, oka, okb, fs, k), force_bool(R, oka, +b => force_bool(R, okb, +c => force_pick(R, B.plan(kind, ahead, dir, okf, b, c, fs), k))), k(B.plan(kind, ahead, dir, okf, oka, okb, fs)),
    force_bool_is(R, okf, +a => force_bool(R, oka, +b => force_bool(R, okb, +c => force_pick(R, B.plan(kind, ahead, dir, a, b, c, fs), k)))),
    Equal.trans(R, force_bool(R, oka, +b => force_bool(R, okb, +c => force_pick(R, B.plan(kind, ahead, dir, okf, b, c, fs), k))), force_bool(R, okb, +c => force_pick(R, B.plan(kind, ahead, dir, okf, oka, c, fs), k)), k(B.plan(kind, ahead, dir, okf, oka, okb, fs)),
      force_bool_is(R, oka, +b => force_bool(R, okb, +c => force_pick(R, B.plan(kind, ahead, dir, okf, b, c, fs), k))),
      Equal.trans(R, force_bool(R, okb, +c => force_pick(R, B.plan(kind, ahead, dir, okf, oka, c, fs), k)), force_pick(R, B.plan(kind, ahead, dir, okf, oka, okb, fs), k), k(B.plan(kind, ahead, dir, okf, oka, okb, fs)),
        force_bool_is(R, okb, +c => force_pick(R, B.plan(kind, ahead, dir, okf, oka, c, fs), k)), force_pick_is(R, B.plan(kind, ahead, dir, okf, oka, okb, fs), k))))

def accepts(fuel: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item) -> Bool:
  match fuel:
    case 0n:
      False{}
    case 1n+ +p:
      match part:
        case Some{B.Gate{+kind, set, +near}}:
          match cell:
            case Some{B.Flips{e, n, w2, s}}:
              Bool.not(B.third_of(f)) && picked(Bool, kind, B.straight(kind, set, item), dir, accepts(p, parts, cells, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item), accepts(p, parts, cells, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), accepts(p, parts, cells, B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}, +q => B.going(q))
            case o:
              False{}
        case o:
          B.accepts(1n+p, parts, cells, me, o, cell, dir, f, item)

def accepts_is(fuel: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item) -> {accepts(fuel, parts, cells, me, part, cell, dir, f, item) == B.accepts(fuel, parts, cells, me, part, cell, dir, f, item) : Bool}:
  match fuel:
    case 0n:
      {==}
    case 1n+ +p:
      match part:
        case Some{B.Gate{+kind, +set, +near}}:
          match cell:
            case Some{B.Flips{+e, +n, +w2, +s}}:
              %accepts_is(p, parts, cells, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item) : {accepts(1n+p, parts, cells, me, Some{B.Gate{kind, set, near}}, Some{B.Flips{e, n, w2, s}}, dir, f, item) == Bool.not(B.third_of(f)) && B.going(B.plan(kind, B.straight(kind, set, item), dir, _, B.accepts(p, parts, cells, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, cells, B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})) : Bool}
              %accepts_is(p, parts, cells, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item) : {accepts(1n+p, parts, cells, me, Some{B.Gate{kind, set, near}}, Some{B.Flips{e, n, w2, s}}, dir, f, item) == Bool.not(B.third_of(f)) && B.going(B.plan(kind, B.straight(kind, set, item), dir, accepts(p, parts, cells, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item), _, B.accepts(p, parts, cells, B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})) : Bool}
              %accepts_is(p, parts, cells, B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item) : {accepts(1n+p, parts, cells, me, Some{B.Gate{kind, set, near}}, Some{B.Flips{e, n, w2, s}}, dir, f, item) == Bool.not(B.third_of(f)) && B.going(B.plan(kind, B.straight(kind, set, item), dir, accepts(p, parts, cells, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item), accepts(p, parts, cells, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), _, B.Sides{e, n, w2, s})) : Bool}
              Equal.cong(Bool, Bool, z => Bool.not(B.third_of(f)) && z, picked(Bool, kind, B.straight(kind, set, item), dir, accepts(p, parts, cells, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item), accepts(p, parts, cells, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), accepts(p, parts, cells, B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}, +q => B.going(q)), B.going(B.plan(kind, B.straight(kind, set, item), dir, accepts(p, parts, cells, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item), accepts(p, parts, cells, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), accepts(p, parts, cells, B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})),
                picked_is(Bool, kind, B.straight(kind, set, item), dir, accepts(p, parts, cells, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cells, B.pick4(near, dir)), dir, B.onward(me, kind, f), item), accepts(p, parts, cells, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), accepts(p, parts, cells, B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}, +q => B.going(q)))
            case None{}:
              {==}
            case Some{B.Belt{a0, a1, a2}}:
              {==}
            case Some{B.Smelt{a0, a1, a2, a3, a4}}:
              {==}
            case Some{B.Held{a0, a1, a2, a3, a4, a5, a6}}:
              {==}
            case Some{B.Lanes{a0, a1, a2, a3, a4}}:
              {==}
            case Some{B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}}:
              {==}
            case Some{B.Lift{a0, a1, a2}}:
              {==}
            case Some{B.Tray{a0, a1, a2, a3, a4, a5}}:
              {==}
            case Some{B.Still{}}:
              {==}
        case None{}:
          {==}
        case Some{B.Track{a0, a1, a2, a3, a4}}:
          {==}
        case Some{B.Oven{a0, a1, a2, a3}}:
          {==}
        case Some{B.Hub{a0}}:
          {==}
        case Some{B.Cross{a0}}:
          {==}
        case Some{B.Span{a0, a1, a2, a3, a4}}:
          {==}
        case Some{B.Lifter{a0, a1, a2}}:
          {==}
        case Some{B.Stack{a0, a1, a2}}:
          {==}
        case Some{B.Sink{}}:
          {==}
        case Some{B.Fixed{}}:
          {==}

def hand(fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) -> B.Work:
  match fuel:
    case 0n:
      B.lose(w)
    case 1n+ +p:
      match part:
        case Some{B.Gate{+kind, set, +near}}:
          match cell:
            case Some{B.Flips{+e, +n, +w2, +s}}:
              picked(B.Work, kind, B.straight(kind, set, item), dir, accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}, +q => hand(p, parts, t, B.target(near, q), B.part_at(parts, B.target(near, q)), B.cell_at(B.cells_of(B.flip(me, q, B.Sides{e, n, w2, s}, w)), B.target(near, q)), B.heading(q, dir), B.onward(me, kind, f), item, B.flip(me, q, B.Sides{e, n, w2, s}, w)))
            case o:
              B.lose(w)
        case Some{B.Sink{}}:
          B.ship(item, w)
        case o:
          force_got(B.Work, B.take(o, cell, dir, f, item, B.tock_of(t)), +g => B.stored(g, B.asleep(cell), me, w))

def hand_is(fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) -> {hand(fuel, parts, t, me, part, cell, dir, f, item, w) == B.hand(fuel, parts, t, me, part, cell, dir, f, item, w) : B.Work}:
  match fuel:
    case 0n:
      {==}
    case 1n+ +p:
      match part:
        case Some{B.Gate{+kind, +set, +near}}:
          match cell:
            case Some{B.Flips{+e, +n, +w2, +s}}:
              %accepts_is(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item) : {hand(1n+p, parts, t, me, Some{B.Gate{kind, set, near}}, Some{B.Flips{e, n, w2, s}}, dir, f, item, w) == B.hand(p, parts, t, B.target(near, B.plan(kind, B.straight(kind, set, item), dir, _, B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), B.part_at(parts, B.target(near, B.plan(kind, B.straight(kind, set, item), dir, _, B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind, B.straight(kind, set, item), dir, _, B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, B.straight(kind, set, item), dir, _, B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, B.straight(kind, set, item), dir, _, B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, B.flip(me, B.plan(kind, B.straight(kind, set, item), dir, _, B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : B.Work}
              %accepts_is(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item) : {hand(1n+p, parts, t, me, Some{B.Gate{kind, set, near}}, Some{B.Flips{e, n, w2, s}}, dir, f, item, w) == B.hand(p, parts, t, B.target(near, B.plan(kind, B.straight(kind, set, item), dir, accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), _, B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})), B.part_at(parts, B.target(near, B.plan(kind, B.straight(kind, set, item), dir, accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), _, B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind, B.straight(kind, set, item), dir, accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), _, B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, B.straight(kind, set, item), dir, accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), _, B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, B.straight(kind, set, item), dir, accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), _, B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, B.flip(me, B.plan(kind, B.straight(kind, set, item), dir, accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), _, B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : B.Work}
              %accepts_is(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item) : {hand(1n+p, parts, t, me, Some{B.Gate{kind, set, near}}, Some{B.Flips{e, n, w2, s}}, dir, f, item, w) == B.hand(p, parts, t, B.target(near, B.plan(kind, B.straight(kind, set, item), dir, accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), _, B.Sides{e, n, w2, s})), B.part_at(parts, B.target(near, B.plan(kind, B.straight(kind, set, item), dir, accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), _, B.Sides{e, n, w2, s}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind, B.straight(kind, set, item), dir, accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), _, B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)), B.target(near, B.plan(kind, B.straight(kind, set, item), dir, accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), _, B.Sides{e, n, w2, s}))), B.heading(B.plan(kind, B.straight(kind, set, item), dir, accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), _, B.Sides{e, n, w2, s}), dir), B.onward(me, kind, f), item, B.flip(me, B.plan(kind, B.straight(kind, set, item), dir, accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), _, B.Sides{e, n, w2, s}), B.Sides{e, n, w2, s}, w)) : B.Work}
              +q = B.plan(kind, B.straight(kind, set, item), dir, accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s})
              Equal.trans(B.Work, hand(1n+p, parts, t, me, Some{B.Gate{kind, set, near}}, Some{B.Flips{e, n, w2, s}}, dir, f, item, w), hand(p, parts, t, B.target(near, q), B.part_at(parts, B.target(near, q)), B.cell_at(B.cells_of(B.flip(me, q, B.Sides{e, n, w2, s}, w)), B.target(near, q)), B.heading(q, dir), B.onward(me, kind, f), item, B.flip(me, q, B.Sides{e, n, w2, s}, w)), B.hand(p, parts, t, B.target(near, q), B.part_at(parts, B.target(near, q)), B.cell_at(B.cells_of(B.flip(me, q, B.Sides{e, n, w2, s}, w)), B.target(near, q)), B.heading(q, dir), B.onward(me, kind, f), item, B.flip(me, q, B.Sides{e, n, w2, s}, w)),
                picked_is(B.Work, kind, B.straight(kind, set, item), dir, accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item), accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item), accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item), B.Sides{e, n, w2, s}, +q => hand(p, parts, t, B.target(near, q), B.part_at(parts, B.target(near, q)), B.cell_at(B.cells_of(B.flip(me, q, B.Sides{e, n, w2, s}, w)), B.target(near, q)), B.heading(q, dir), B.onward(me, kind, f), item, B.flip(me, q, B.Sides{e, n, w2, s}, w))),
                hand_is(p, parts, t, B.target(near, q), B.part_at(parts, B.target(near, q)), B.cell_at(B.cells_of(B.flip(me, q, B.Sides{e, n, w2, s}, w)), B.target(near, q)), B.heading(q, dir), B.onward(me, kind, f), item, B.flip(me, q, B.Sides{e, n, w2, s}, w)))
            case None{}:
              {==}
            case Some{B.Belt{a0, a1, a2}}:
              {==}
            case Some{B.Smelt{a0, a1, a2, a3, a4}}:
              {==}
            case Some{B.Held{a0, a1, a2, a3, a4, a5, a6}}:
              {==}
            case Some{B.Lanes{a0, a1, a2, a3, a4}}:
              {==}
            case Some{B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}}:
              {==}
            case Some{B.Lift{a0, a1, a2}}:
              {==}
            case Some{B.Tray{a0, a1, a2, a3, a4, a5}}:
              {==}
            case Some{B.Still{}}:
              {==}
        case None{}:
          force_got_is(B.Work, B.take(None{}, cell, dir, f, item, B.tock_of(t)), +g => B.stored(g, B.asleep(cell), me, w))
        case Some{B.Track{+a0, +a1, +a2, +a3, +a4}}:
          force_got_is(B.Work, B.take(Some{B.Track{a0, a1, a2, a3, a4}}, cell, dir, f, item, B.tock_of(t)), +g => B.stored(g, B.asleep(cell), me, w))
        case Some{B.Oven{+a0, +a1, +a2, +a3}}:
          force_got_is(B.Work, B.take(Some{B.Oven{a0, a1, a2, a3}}, cell, dir, f, item, B.tock_of(t)), +g => B.stored(g, B.asleep(cell), me, w))
        case Some{B.Hub{+a0}}:
          force_got_is(B.Work, B.take(Some{B.Hub{a0}}, cell, dir, f, item, B.tock_of(t)), +g => B.stored(g, B.asleep(cell), me, w))
        case Some{B.Cross{+a0}}:
          force_got_is(B.Work, B.take(Some{B.Cross{a0}}, cell, dir, f, item, B.tock_of(t)), +g => B.stored(g, B.asleep(cell), me, w))
        case Some{B.Span{+a0, +a1, +a2, +a3, +a4}}:
          force_got_is(B.Work, B.take(Some{B.Span{a0, a1, a2, a3, a4}}, cell, dir, f, item, B.tock_of(t)), +g => B.stored(g, B.asleep(cell), me, w))
        case Some{B.Lifter{+a0, +a1, +a2}}:
          force_got_is(B.Work, B.take(Some{B.Lifter{a0, a1, a2}}, cell, dir, f, item, B.tock_of(t)), +g => B.stored(g, B.asleep(cell), me, w))
        case Some{B.Stack{+a0, +a1, +a2}}:
          force_got_is(B.Work, B.take(Some{B.Stack{a0, a1, a2}}, cell, dir, f, item, B.tock_of(t)), +g => B.stored(g, B.asleep(cell), me, w))
        case Some{B.Sink{}}:
          {==}
        case Some{B.Fixed{}}:
          force_got_is(B.Work, B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t)), +g => B.stored(g, B.asleep(cell), me, w))

def sent(ok: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) -> Maybe<&2, B.Work>:
  match ok:
    case True{}:
      Some{hand(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w)}
    case False{}:
      None{}

def sent_is(ok: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) -> {sent(ok, parts, t, to, dir, f, item, w) == B.sent(ok, parts, t, to, dir, f, item, w) : Maybe<&2, B.Work>}:
  match ok:
    case True{}:
      Equal.cong(B.Work, Maybe<&2, B.Work>, z => Some{z}, hand(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w), B.hand(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w), hand_is(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w))
    case False{}:
      {==}

def give(+parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) -> Maybe<&2, B.Work>:
  sent(accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item), parts, t, to, dir, f, item, w)

def give_is(+parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) -> {give(parts, t, to, dir, f, item, w) == B.give(parts, t, to, dir, f, item, w) : Maybe<&2, B.Work>}:
  %accepts_is(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item) : {give(parts, t, to, dir, f, item, w) == B.sent(_, parts, t, to, dir, f, item, w) : Maybe<&2, B.Work>}
  sent_is(accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item), parts, t, to, dir, f, item, w)

def leaves(end: Bool, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +item: M.Item, +w: B.Work) -> Maybe<&2, B.Work>:
  match end:
    case True{}:
      match ln:
        case B.Lane{me, front, rot}:
          give(parts, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, item, w)
    case False{}:
      None{}

def leaves_is(end: Bool, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +item: M.Item, +w: B.Work) -> {leaves(end, parts, t, ln, item, w) == B.exits(end, parts, t, ln, item, w) : Maybe<&2, B.Work>}:
  match end:
    case True{}:
      match ln:
        case B.Lane{+me, +front, +rot}:
          give_is(parts, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, item, w)
    case False{}:
      {==}

def leave(+p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +item: M.Item, +w: B.Work) -> Maybe<&2, B.Work>:
  leaves(U32.is_le(M.one(), p), parts, t, ln, item, w)

def leave_is(+p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +item: M.Item, +w: B.Work) -> {leave(p, parts, t, ln, item, w) == B.leave(p, parts, t, ln, item, w) : Maybe<&2, B.Work>}:
  leaves_is(U32.is_le(M.one(), p), parts, t, ln, item, w)

def move1(+a: M.Item, +p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> B.Moved:
  B.one.go(leave(p, parts, t, ln, a, w), a, p, w)

def move1_is(+a: M.Item, +p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {move1(a, p, parts, t, ln, w) == B.move1(a, p, parts, t, ln, w) : B.Moved}:
  Equal.cong(Maybe<&2, B.Work>, B.Moved, z => B.one.go(z, a, p, w), leave(p, parts, t, ln, a, w), B.leave(p, parts, t, ln, a, w), leave_is(p, parts, t, ln, a, w))

# ---- Belts and smelters ----
# They use a position many times over in one update (the least of two, rounded), so these are written out on the way as well.

def via(-R: Type, +x: U32, -k: @+v:U32 -> R, -z: R, e: {k(x) == z : R}) -> {force_u32(R, x, k) == z : R}:
  Equal.trans(R, force_u32(R, x, k), k(x), z, force_u32_is(R, x, k), e)

# Machine.rounded with its bounds written out: there they are products, worked out anew for each number.
def near(+s: U32, half: U32, bit: U32, mask: U32) -> U32:
  ((s + M.tie(half, U32.is_zero((s .&. bit : U32))) : U32) .&. mask : U32)

def round7(+s: U32) -> U32:
  near(s, 128, 256, 4294967040)

def round6(b: Bool, +s: U32) -> U32:
  match b:
    case True{}:
      near(s, 64, 128, 4294967168)
    case False{}:
      round7(s)

def round6_is(b: Bool, +s: U32) -> {round6(b, s) == M.rounded.go(1n, s, 64, b) : U32}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def round5(b: Bool, +s: U32) -> U32:
  match b:
    case True{}:
      near(s, 32, 64, 4294967232)
    case False{}:
      round6(U32.is_lt(s, 2147483648), s)

def round5_is(b: Bool, +s: U32) -> {round5(b, s) == M.rounded.go(2n, s, 32, b) : U32}:
  match b:
    case True{}:
      {==}
    case False{}:
      round6_is(U32.is_lt(s, 2147483648), s)

def round4(b: Bool, +s: U32) -> U32:
  match b:
    case True{}:
      near(s, 16, 32, 4294967264)
    case False{}:
      round5(U32.is_lt(s, 1073741824), s)

def round4_is(b: Bool, +s: U32) -> {round4(b, s) == M.rounded.go(3n, s, 16, b) : U32}:
  match b:
    case True{}:
      {==}
    case False{}:
      round5_is(U32.is_lt(s, 1073741824), s)

def round3(b: Bool, +s: U32) -> U32:
  match b:
    case True{}:
      near(s, 8, 16, 4294967280)
    case False{}:
      round4(U32.is_lt(s, 536870912), s)

def round3_is(b: Bool, +s: U32) -> {round3(b, s) == M.rounded.go(4n, s, 8, b) : U32}:
  match b:
    case True{}:
      {==}
    case False{}:
      round4_is(U32.is_lt(s, 536870912), s)

def round2(b: Bool, +s: U32) -> U32:
  match b:
    case True{}:
      near(s, 4, 8, 4294967288)
    case False{}:
      round3(U32.is_lt(s, 268435456), s)

def round2_is(b: Bool, +s: U32) -> {round2(b, s) == M.rounded.go(5n, s, 4, b) : U32}:
  match b:
    case True{}:
      {==}
    case False{}:
      round3_is(U32.is_lt(s, 268435456), s)

def round1(b: Bool, +s: U32) -> U32:
  match b:
    case True{}:
      near(s, 2, 4, 4294967292)
    case False{}:
      round2(U32.is_lt(s, 134217728), s)

def round1_is(b: Bool, +s: U32) -> {round1(b, s) == M.rounded.go(6n, s, 2, b) : U32}:
  match b:
    case True{}:
      {==}
    case False{}:
      round2_is(U32.is_lt(s, 134217728), s)

def round0(b: Bool, +s: U32) -> U32:
  match b:
    case True{}:
      near(s, 1, 2, 4294967294)
    case False{}:
      round1(U32.is_lt(s, 67108864), s)

def round0_is(b: Bool, +s: U32) -> {round0(b, s) == M.rounded.go(7n, s, 1, b) : U32}:
  match b:
    case True{}:
      {==}
    case False{}:
      round1_is(U32.is_lt(s, 67108864), s)

def round.if(+s: U32, b: Bool) -> U32:
  match b:
    case True{}:
      s
    case False{}:
      round0(U32.is_lt(s, 33554432), s)

def round.if_is(+s: U32, b: Bool) -> {round.if(s, b) == M.rounded.if(s, b) : U32}:
  match b:
    case True{}:
      {==}
    case False{}:
      round0_is(U32.is_lt(s, 33554432), s)

def round(+s: U32) -> U32:
  round.if(s, U32.is_lt(s, 16777216))

def round_is(+s: U32) -> {round(s) == M.rounded(s) : U32}:
  round.if_is(s, U32.is_lt(s, 16777216))

def above(+a: U32, +b: U32) -> U32:
  M.pick(U32.is_lt(b, a), round((a - b : U32)), 0)

def above_is(+a: U32, +b: U32) -> {above(a, b) == M.above(a, b) : U32}:
  Equal.cong(U32, U32, z => M.pick(U32.is_lt(b, a), z, 0), round((a - b : U32)), M.rounded((a - b : U32)), round_is((a - b : U32)))

def via_by(-R: Type, +x: U32, +y: U32, -k: @+v:U32 -> R, -z: R, +q: {x == y : U32}, e: {k(y) == z : R}) -> {force_u32(R, x, k) == z : R}:
  %Equal.sym(U32, x, y, q) : {force_u32(R, _, k) == z : R}
  via(R, y, k, z, e)

def limit(aligned: Bool, +front: Maybe<&2, Nat>, +cells: +List<B.Cell>) -> U32:
  match aligned:
    case True{}:
      force_u32(U32, above(M.gap(), B.low_of(B.cell_at(cells, front))), +v => force_u32(U32, (M.one() - v : U32), +s => round(s)))
    case False{}:
      M.one()

def limit_is(aligned: Bool, +front: Maybe<&2, Nat>, +cells: +List<B.Cell>) -> {limit(aligned, front, cells) == B.limit(aligned, front, cells) : U32}:
  match aligned:
    case True{}:
      +l = B.low_of(B.cell_at(cells, front))
      +a = M.above(M.gap(), l)
      via_by(U32, above(M.gap(), l), a, +v => force_u32(U32, (M.one() - v : U32), +s => round(s)), M.rounded((M.one() - a : U32)), above_is(M.gap(), l),
        via(U32, (M.one() - a : U32), +s => round(s), M.rounded((M.one() - a : U32)), round_is((M.one() - a : U32))))
    case False{}:
      {==}

def lead(-R: Type, +p: U32, +speed: U32, +lim: U32, k: @+v:U32 -> R) -> R:
  force_u32(R, (p + speed : U32), +s => force_u32(R, round(s), +r => force_u32(R, M.lower(r, lim), +l => force_u32(R, M.within(l), k))))

def lead_is(-R: Type, +p: U32, +speed: U32, +lim: U32, -k: @+v:U32 -> R) -> {lead(R, p, speed, lim, k) == k(M.lead(p, speed, lim)) : R}:
  via(R, (p + speed : U32), +s => force_u32(R, round(s), +r => force_u32(R, M.lower(r, lim), +l => force_u32(R, M.within(l), k))), k(M.lead(p, speed, lim)),
    via_by(R, round((p + speed : U32)), M.rounded((p + speed : U32)), +r => force_u32(R, M.lower(r, lim), +l => force_u32(R, M.within(l), k)), k(M.lead(p, speed, lim)), round_is((p + speed : U32)),
    via(R, M.lower(M.rounded((p + speed : U32)), lim), +l => force_u32(R, M.within(l), k), k(M.lead(p, speed, lim)),
    force_u32_is(R, M.within(M.lower(M.rounded((p + speed : U32)), lim)), k))))

def follow(-R: Type, +q: U32, +p: U32, +speed: U32, +lim: U32, k: @+v:U32 -> R) -> R:
  force_u32(R, above(p, M.gap()), +d => force_u32(R, above(d, q), +e => force_u32(R, M.lower(e, speed), +f => force_u32(R, (q + f : U32), +s => force_u32(R, round(s), +r => force_u32(R, M.lower(r, lim), +l => force_u32(R, M.within(l), k)))))))

def follow_is(-R: Type, +q: U32, +p: U32, +speed: U32, +lim: U32, -k: @+v:U32 -> R) -> {follow(R, q, p, speed, lim, k) == k(M.follow(q, p, speed, lim)) : R}:
  via_by(R, above(p, M.gap()), M.above(p, M.gap()), +d => force_u32(R, above(d, q), +e => force_u32(R, M.lower(e, speed), +f => force_u32(R, (q + f : U32), +s => force_u32(R, round(s), +r => force_u32(R, M.lower(r, lim), +l => force_u32(R, M.within(l), k)))))), k(M.follow(q, p, speed, lim)), above_is(p, M.gap()),
    via_by(R, above(M.above(p, M.gap()), q), M.above(M.above(p, M.gap()), q), +e => force_u32(R, M.lower(e, speed), +f => force_u32(R, (q + f : U32), +s => force_u32(R, round(s), +r => force_u32(R, M.lower(r, lim), +l => force_u32(R, M.within(l), k))))), k(M.follow(q, p, speed, lim)), above_is(M.above(p, M.gap()), q),
    via(R, M.lower(M.above(M.above(p, M.gap()), q), speed), +f => force_u32(R, (q + f : U32), +s => force_u32(R, round(s), +r => force_u32(R, M.lower(r, lim), +l => force_u32(R, M.within(l), k)))), k(M.follow(q, p, speed, lim)),
    via(R, (q + M.lower(M.above(M.above(p, M.gap()), q), speed) : U32), +s => force_u32(R, round(s), +r => force_u32(R, M.lower(r, lim), +l => force_u32(R, M.within(l), k))), k(M.follow(q, p, speed, lim)),
    via_by(R, round((q + M.lower(M.above(M.above(p, M.gap()), q), speed) : U32)), M.rounded((q + M.lower(M.above(M.above(p, M.gap()), q), speed) : U32)), +r => force_u32(R, M.lower(r, lim), +l => force_u32(R, M.within(l), k)), k(M.follow(q, p, speed, lim)), round_is((q + M.lower(M.above(M.above(p, M.gap()), q), speed) : U32)),
    via(R, M.lower(M.rounded((q + M.lower(M.above(M.above(p, M.gap()), q), speed) : U32)), lim), +l => force_u32(R, M.within(l), k), k(M.follow(q, p, speed, lim)),
    force_u32_is(R, M.within(M.lower(M.rounded((q + M.lower(M.above(M.above(p, M.gap()), q), speed) : U32)), lim)), k)))))))

def two(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> B.Moved:
  match gone:
    case Some{+v}:
      lead(B.Moved, q, speed, lim, +q1 => move1(b, q1, parts, t, ln, v))
    case None{}:
      follow(B.Moved, q, p, speed, lim, +q1 => force_u32(B.Moved, M.lower(p, q1), +l => B.Moved{B.Belt{M.Two{a, p, b, q1}, l, 0n}, w}))

def two_is(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) ->
    {two(gone, a, p, b, q, speed, lim, parts, t, ln, w) == B.two.go(gone, a, p, b, q, speed, lim, parts, t, ln, w) : B.Moved}:
  match gone:
    case Some{+v}:
      +q2 = M.lead(q, speed, lim)
      Equal.trans(B.Moved, lead(B.Moved, q, speed, lim, +q1 => move1(b, q1, parts, t, ln, v)), move1(b, q2, parts, t, ln, v), B.move1(b, q2, parts, t, ln, v),
        lead_is(B.Moved, q, speed, lim, +q1 => move1(b, q1, parts, t, ln, v)), move1_is(b, q2, parts, t, ln, v))
    case None{}:
      +q2 = M.follow(q, p, speed, lim)
      Equal.trans(B.Moved, two(None{}, a, p, b, q, speed, lim, parts, t, ln, w), force_u32(B.Moved, M.lower(p, q2), +l => B.Moved{B.Belt{M.Two{a, p, b, q2}, l, 0n}, w}), B.two.go(None{}, a, p, b, q, speed, lim, parts, t, ln, w),
        follow_is(B.Moved, q, p, speed, lim, +q1 => force_u32(B.Moved, M.lower(p, q1), +l => B.Moved{B.Belt{M.Two{a, p, b, q1}, l, 0n}, w})),
        force_u32_is(B.Moved, M.lower(p, q2), +l => B.Moved{B.Belt{M.Two{a, p, b, q2}, l, 0n}, w}))

def move2(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> B.Moved:
  two(leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w)

def move2_is(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {move2(a, p, b, q, speed, lim, parts, t, ln, w) == B.move2(a, p, b, q, speed, lim, parts, t, ln, w) : B.Moved}:
  %leave_is(p, parts, t, ln, a, w) : {move2(a, p, b, q, speed, lim, parts, t, ln, w) == B.two.go(_, a, p, b, q, speed, lim, parts, t, ln, w) : B.Moved}
  two_is(leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w)

def least(+p: U32, +q: U32, +r: U32, k: @+v:U32 -> B.Moved) -> B.Moved:
  force_u32(B.Moved, M.lower(p, q), +l => force_u32(B.Moved, M.lower(l, r), k))

def three(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> B.Moved:
  match gone:
    case Some{+v}:
      lead(B.Moved, q, speed, lim, +q1 => move2(b, q1, c, r, speed, lim, parts, t, ln, v))
    case None{}:
      follow(B.Moved, q, p, speed, lim, +q1 => follow(B.Moved, r, q1, speed, lim, +r1 => least(p, q1, r1, +l => B.Moved{B.Belt{M.Three{a, p, b, q1, c, r1}, l, 0n}, w})))

def three_is(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) ->
    {three(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w) == B.three.go(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w) : B.Moved}:
  match gone:
    case Some{+v}:
      +q2 = M.lead(q, speed, lim)
      Equal.trans(B.Moved, lead(B.Moved, q, speed, lim, +q1 => move2(b, q1, c, r, speed, lim, parts, t, ln, v)), move2(b, q2, c, r, speed, lim, parts, t, ln, v), B.move2(b, q2, c, r, speed, lim, parts, t, ln, v),
        lead_is(B.Moved, q, speed, lim, +q1 => move2(b, q1, c, r, speed, lim, parts, t, ln, v)), move2_is(b, q2, c, r, speed, lim, parts, t, ln, v))
    case None{}:
      +q2 = M.follow(q, p, speed, lim)
      +r2 = M.follow(r, q2, speed, lim)
      +l1 = M.lower(p, q2)
      +z = {B.Moved{B.Belt{M.Three{a, p, b, q2, c, r2}, M.lower(l1, r2), 0n}, w} : B.Moved}
      Equal.trans(B.Moved, three(None{}, a, p, b, q, c, r, speed, lim, parts, t, ln, w), follow(B.Moved, r, q2, speed, lim, +r1 => least(p, q2, r1, +l => B.Moved{B.Belt{M.Three{a, p, b, q2, c, r1}, l, 0n}, w})), z,
        follow_is(B.Moved, q, p, speed, lim, +q1 => follow(B.Moved, r, q1, speed, lim, +r1 => least(p, q1, r1, +l => B.Moved{B.Belt{M.Three{a, p, b, q1, c, r1}, l, 0n}, w}))),
        Equal.trans(B.Moved, follow(B.Moved, r, q2, speed, lim, +r1 => least(p, q2, r1, +l => B.Moved{B.Belt{M.Three{a, p, b, q2, c, r1}, l, 0n}, w})), least(p, q2, r2, +l => B.Moved{B.Belt{M.Three{a, p, b, q2, c, r2}, l, 0n}, w}), z,
          follow_is(B.Moved, r, q2, speed, lim, +r1 => least(p, q2, r1, +l => B.Moved{B.Belt{M.Three{a, p, b, q2, c, r1}, l, 0n}, w})),
          via(B.Moved, l1, +l => force_u32(B.Moved, M.lower(l, r2), +l => B.Moved{B.Belt{M.Three{a, p, b, q2, c, r2}, l, 0n}, w}), z,
            force_u32_is(B.Moved, M.lower(l1, r2), +l => B.Moved{B.Belt{M.Three{a, p, b, q2, c, r2}, l, 0n}, w}))))

def move3(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> B.Moved:
  three(leave(p, parts, t, ln, a, w), a, p, b, q, c, r, speed, lim, parts, t, ln, w)

def move3_is(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w) == B.move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w) : B.Moved}:
  %leave_is(p, parts, t, ln, a, w) : {move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w) == B.three.go(_, a, p, b, q, c, r, speed, lim, parts, t, ln, w) : B.Moved}
  three_is(leave(p, parts, t, ln, a, w), a, p, b, q, c, r, speed, lim, parts, t, ln, w)

def roll(load: M.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> B.Moved:
  match load:
    case M.Empty{}:
      B.roll(M.Empty{}, nap, speed, lim, parts, t, ln, w)
    case M.One{+a, +p}:
      lead(B.Moved, p, speed, lim, +p1 => move1(a, p1, parts, t, ln, w))
    case M.Two{+a, +p, +b, +q}:
      lead(B.Moved, p, speed, lim, +p1 => move2(a, p1, b, q, speed, lim, parts, t, ln, w))
    case M.Three{+a, +p, +b, +q, +c, +r}:
      lead(B.Moved, p, speed, lim, +p1 => move3(a, p1, b, q, c, r, speed, lim, parts, t, ln, w))

def roll_is(load: M.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {roll(load, nap, speed, lim, parts, t, ln, w) == B.roll(load, nap, speed, lim, parts, t, ln, w) : B.Moved}:
  match load:
    case M.Empty{}:
      {==}
    case M.One{+a, +p}:
      +p2 = M.lead(p, speed, lim)
      Equal.trans(B.Moved, lead(B.Moved, p, speed, lim, +p1 => move1(a, p1, parts, t, ln, w)), move1(a, p2, parts, t, ln, w), B.move1(a, p2, parts, t, ln, w),
        lead_is(B.Moved, p, speed, lim, +p1 => move1(a, p1, parts, t, ln, w)), move1_is(a, p2, parts, t, ln, w))
    case M.Two{+a, +p, +b, +q}:
      +p2 = M.lead(p, speed, lim)
      Equal.trans(B.Moved, roll(M.Two{a, p, b, q}, nap, speed, lim, parts, t, ln, w), move2(a, p2, b, q, speed, lim, parts, t, ln, w), B.move2(a, p2, b, q, speed, lim, parts, t, ln, w),
        lead_is(B.Moved, p, speed, lim, +p1 => move2(a, p1, b, q, speed, lim, parts, t, ln, w)), move2_is(a, p2, b, q, speed, lim, parts, t, ln, w))
    case M.Three{+a, +p, +b, +q, +c, +r}:
      +p2 = M.lead(p, speed, lim)
      Equal.trans(B.Moved, roll(M.Three{a, p, b, q, c, r}, nap, speed, lim, parts, t, ln, w), move3(a, p2, b, q, c, r, speed, lim, parts, t, ln, w), B.move3(a, p2, b, q, c, r, speed, lim, parts, t, ln, w),
        lead_is(B.Moved, p, speed, lim, +p1 => move3(a, p1, b, q, c, r, speed, lim, parts, t, ln, w)), move3_is(a, p2, b, q, c, r, speed, lim, parts, t, ln, w))

# ---- The blocks that hand over: Blocks' functions with hand from above ----

def emit(got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +f: B.From, +w: B.Work) -> Maybe<&2, B.Sent>:
  match got:
    case None{}:
      None{}
    case Some{B.Found{k, +to, +dir, +item}}:
      Some{B.Sent{1n+k, item, hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, f, item, w)}}

def emit_is(got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +f: B.From, +w: B.Work) -> {emit(got, parts, t, f, w) == B.emit(got, parts, t, f, w) : Maybe<&2, B.Sent>}:
  match got:
    case None{}:
      {==}
    case Some{B.Found{+k, +to, +dir, +item}}:
      Equal.cong(B.Work, Maybe<&2, B.Sent>, z => Some{B.Sent{1n+k, item, z}}, hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, f, item, w), B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, f, item, w), hand_is(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, f, item, w))

def unload(+parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: B.Offer, +w: B.Work) -> Maybe<&2, B.Sent>:
  emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w)

def unload_is(+parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: B.Offer, +w: B.Work) -> {unload(parts, t, me, near, turn, o, w) == B.unload(parts, t, me, near, turn, o, w) : Maybe<&2, B.Sent>}:
  emit_is(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w)

def heat(unfinished: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +full: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) -> B.Moved:
  match unfinished:
    case True{}:
      B.heat(True{}, coal, sand, made, progress, full, turn, parts, t, me, near, w)
    case False{}:
      B.crafted(unload(parts, t, me, near, turn, B.silicon_only(), w), coal, sand, made, M.within((progress - full : U32)), turn, w)

def heat_is(unfinished: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +full: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) -> {heat(unfinished, coal, sand, made, progress, full, turn, parts, t, me, near, w) == B.heat(unfinished, coal, sand, made, progress, full, turn, parts, t, me, near, w) : B.Moved}:
  match unfinished:
    case True{}:
      {==}
    case False{}:
      Equal.cong(Maybe<&2, B.Sent>, B.Moved, z => B.crafted(z, coal, sand, made, M.within((progress - full : U32)), turn, w), unload(parts, t, me, near, turn, B.silicon_only(), w), B.unload(parts, t, me, near, turn, B.silicon_only(), w), unload_is(parts, t, me, near, turn, B.silicon_only(), w))

def cook(ready: Bool, coal: Nat, sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) -> B.Moved:
  match ready coal sand:
    case True{} 1n+ +c 2n+ +s:
      force_u32(B.Moved, round((progress + gain : U32)), +p => heat(U32.is_lt(p, full), c, s, made, p, full, turn, parts, t, me, near, w))
    case r c s:
      B.cook(r, c, s, made, progress, turn, gain, full, parts, t, me, near, w)

def cook_is(ready: Bool, coal: Nat, sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) -> {cook(ready, coal, sand, made, progress, turn, gain, full, parts, t, me, near, w) == B.cook(ready, coal, sand, made, progress, turn, gain, full, parts, t, me, near, w) : B.Moved}:
  match ready coal sand:
    case True{} 1n+ +c 2n+ +s:
      +p = M.rounded((progress + gain : U32))
      via_by(B.Moved, round((progress + gain : U32)), p, +p => heat(U32.is_lt(p, full), c, s, made, p, full, turn, parts, t, me, near, w), B.heat(U32.is_lt(p, full), c, s, made, p, full, turn, parts, t, me, near, w), round_is((progress + gain : U32)), heat_is(U32.is_lt(p, full), c, s, made, p, full, turn, parts, t, me, near, w))
    case True{} 1n+c 1n:
      {==}
    case True{} 1n+c 0n:
      {==}
    case True{} 0n s:
      {==}
    case False{} c s:
      {==}

def dump(fire: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, r: B.Moved) -> B.Moved:
  match fire:
    case False{}:
      r
    case True{}:
      match r:
        case B.Moved{B.Smelt{coal, sand, 1n+made, progress, +turn}, +w}:
          B.dumped(unload(parts, t, me, near, turn, B.silicon_only(), w), coal, sand, made, progress, turn, w)
        case B.Moved{c, w}:
          B.Moved{c, w}

def dump_is(fire: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, r: B.Moved) -> {dump(fire, parts, t, me, near, r) == B.dump(fire, parts, t, me, near, r) : B.Moved}:
  match fire:
    case False{}:
      {==}
    case True{}:
      match r:
        case B.Moved{B.Smelt{+coal, +sand, 1n+ +made, +progress, +turn}, +w}:
          Equal.cong(Maybe<&2, B.Sent>, B.Moved, z => B.dumped(z, coal, sand, made, progress, turn, w), unload(parts, t, me, near, turn, B.silicon_only(), w), B.unload(parts, t, me, near, turn, B.silicon_only(), w), unload_is(parts, t, me, near, turn, B.silicon_only(), w))
        case B.Moved{B.Smelt{coal, sand, 0n, progress, turn}, w}:
          {==}
        case B.Moved{B.Belt{a0, a1, a2}, w}:
          {==}
        case B.Moved{B.Held{a0, a1, a2, a3, a4, a5, a6}, w}:
          {==}
        case B.Moved{B.Lanes{a0, a1, a2, a3, a4}, w}:
          {==}
        case B.Moved{B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}, w}:
          {==}
        case B.Moved{B.Lift{a0, a1, a2}, w}:
          {==}
        case B.Moved{B.Tray{a0, a1, a2, a3, a4, a5}, w}:
          {==}
        case B.Moved{B.Still{}, w}:
          {==}
        case B.Moved{B.Flips{a0, a1, a2, a3}, w}:
          {==}

def hub_send(go: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +k: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> B.Moved:
  match go:
    case True{}:
      B.Moved{B.emptied(item, 1n+k, sand, coal, silicon), hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w)}
    case False{}:
      B.Moved{B.Held{Some{item}, from, gate, age, sand, coal, silicon}, w}

def hub_send_is(go: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +k: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> {hub_send(go, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w) == B.hub_send(go, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w) : B.Moved}:
  match go:
    case True{}:
      Equal.cong(B.Work, B.Moved, z => B.Moved{B.emptied(item, 1n+k, sand, coal, silicon), z}, hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w), B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w), hand_is(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w))
    case False{}:
      {==}

def hub_go(got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +w: B.Work) -> B.Moved:
  match got:
    case None{}:
      B.Moved{B.Held{Some{item}, from, gate, age, sand, coal, silicon}, w}
    case Some{B.Found{+k, +to, +dir, it}}:
      hub_send(Nat.is_le(8n, age) || Bool.not(B.slow(List.get(&2, B.Part, parts, to))), parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)

def hub_go_is(got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +w: B.Work) -> {hub_go(got, parts, t, me, item, from, gate, age, sand, coal, silicon, w) == B.hub_go(got, parts, t, me, item, from, gate, age, sand, coal, silicon, w) : B.Moved}:
  match got:
    case None{}:
      {==}
    case Some{B.Found{+k, +to, +dir, +it}}:
      hub_send_is(Nat.is_le(8n, age) || Bool.not(B.slow(List.get(&2, B.Part, parts, to))), parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)

def hub(held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) -> B.Moved:
  match held:
    case None{}:
      B.Moved{B.Held{None{}, from, gate, age, sand, coal, silicon}, w}
    case Some{+i}:
      hub_go(B.scan(near, B.cycle(i, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(i, B.skip_if(gate, from))), parts, t, me, i, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, w)

def hub_is(held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) -> {hub(held, from, gate, age, sand, coal, silicon, parts, t, me, near, w) == B.hub(held, from, gate, age, sand, coal, silicon, parts, t, me, near, w) : B.Moved}:
  match held:
    case None{}:
      {==}
    case Some{+i}:
      hub_go_is(B.scan(near, B.cycle(i, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(i, B.skip_if(gate, from))), parts, t, me, i, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, w)

def phase_sent(tk: B.Taken, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> B.Moved:
  match tk:
    case B.Taken{item, sand, coal, silicon, take}:
      match item:
        case None{}:
          B.Moved{B.Stock{sand, coal, silicon, take, turn, Nil{}, count, True{}}, w}
        case Some{+i}:
          B.phase_back(give(parts, t, Some{to}, dir, B.linked(me), i, w), i, sand, coal, silicon, take, turn, count, w)

def phase_sent_is(tk: B.Taken, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> {phase_sent(tk, count, turn, parts, t, me, to, dir, w) == B.phase_sent(tk, count, turn, parts, t, me, to, dir, w) : B.Moved}:
  match tk:
    case B.Taken{item, +sand, +coal, +silicon, +take}:
      match item:
        case None{}:
          {==}
        case Some{+i}:
          Equal.cong(Maybe<&2, B.Work>, B.Moved, z => B.phase_back(z, i, sand, coal, silicon, take, turn, count, w), give(parts, t, Some{to}, dir, B.linked(me), i, w), B.give(parts, t, Some{to}, dir, B.linked(me), i, w), give_is(parts, t, Some{to}, dir, B.linked(me), i, w))

def phase_go(now: Bool, +count: Nat, +take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> B.Moved:
  match now:
    case False{}:
      B.Moved{B.Stock{sand, coal, silicon, take, turn, Nil{}, count, True{}}, w}
    case True{}:
      phase_sent(B.take3(take, sand, coal, silicon), Nat.sub(count, 2n), turn, parts, t, me, to, dir, w)

def phase_go_is(now: Bool, +count: Nat, +take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> {phase_go(now, count, take, sand, coal, silicon, turn, parts, t, me, to, dir, w) == B.phase_go(now, count, take, sand, coal, silicon, turn, parts, t, me, to, dir, w) : B.Moved}:
  match now:
    case False{}:
      {==}
    case True{}:
      phase_sent_is(B.take3(take, sand, coal, silicon), Nat.sub(count, 2n), turn, parts, t, me, to, dir, w)

def span(to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> B.Moved:
  match to:
    case None{}:
      B.out_go(emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w), sand, coal, silicon, take, turn, buffer, count, w)
    case Some{B.Way{+k, +d}}:
      match phase:
        case False{}:
          B.span(Some{B.Way{k, d}}, False{}, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w)
        case True{}:
          phase_go(Nat.is_le(2n, Nat.add(count, M.ones(B.warm_of(t) && (powered && had)))), Nat.add(count, M.ones(B.warm_of(t) && (powered && had))), take, sand, coal, silicon, turn, parts, t, me, k, d, w)

def span_is(to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w) == B.span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w) : B.Moved}:
  match to:
    case None{}:
      Equal.cong(Maybe<&2, B.Sent>, B.Moved, z => B.out_go(z, sand, coal, silicon, take, turn, buffer, count, w), emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w), B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w), emit_is(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w))
    case Some{B.Way{+k, +d}}:
      match phase:
        case False{}:
          {==}
        case True{}:
          phase_go_is(Nat.is_le(2n, Nat.add(count, M.ones(B.warm_of(t) && (powered && had)))), Nat.add(count, M.ones(B.warm_of(t) && (powered && had))), take, sand, coal, silicon, turn, parts, t, me, k, d, w)

# An empty belt doesn't ask how far its items may go.
def rolled(load: M.Load, +aligned: Bool, +front: Maybe<&2, Nat>, +nap: Nat, +speed: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> B.Moved:
  match load:
    case M.Empty{}:
      B.roll(M.Empty{}, nap, speed, B.limit(aligned, front, B.cells_of(w)), parts, t, ln, w)
    case o:
      force_u32(B.Moved, limit(aligned, front, B.cells_of(w)), +lim => roll(o, nap, speed, lim, parts, t, ln, w))

def rolled_is(load: M.Load, +aligned: Bool, +front: Maybe<&2, Nat>, +nap: Nat, +speed: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {rolled(load, aligned, front, nap, speed, parts, t, ln, w) == B.roll(load, nap, speed, B.limit(aligned, front, B.cells_of(w)), parts, t, ln, w) : B.Moved}:
  match load:
    case M.Empty{}:
      {==}
    case M.One{+a, +p}:
      +l = B.limit(aligned, front, B.cells_of(w))
      via_by(B.Moved, limit(aligned, front, B.cells_of(w)), l, +lim => roll(M.One{a, p}, nap, speed, lim, parts, t, ln, w), B.roll(M.One{a, p}, nap, speed, l, parts, t, ln, w), limit_is(aligned, front, B.cells_of(w)), roll_is(M.One{a, p}, nap, speed, l, parts, t, ln, w))
    case M.Two{+a, +p, +b, +q}:
      +l = B.limit(aligned, front, B.cells_of(w))
      via_by(B.Moved, limit(aligned, front, B.cells_of(w)), l, +lim => roll(M.Two{a, p, b, q}, nap, speed, lim, parts, t, ln, w), B.roll(M.Two{a, p, b, q}, nap, speed, l, parts, t, ln, w), limit_is(aligned, front, B.cells_of(w)), roll_is(M.Two{a, p, b, q}, nap, speed, l, parts, t, ln, w))
    case M.Three{+a, +p, +b, +q, +c, +r}:
      +l = B.limit(aligned, front, B.cells_of(w))
      via_by(B.Moved, limit(aligned, front, B.cells_of(w)), l, +lim => roll(M.Three{a, p, b, q, c, r}, nap, speed, lim, parts, t, ln, w), B.roll(M.Three{a, p, b, q, c, r}, nap, speed, l, parts, t, ln, w), limit_is(aligned, front, B.cells_of(w)), roll_is(M.Three{a, p, b, q, c, r}, nap, speed, l, parts, t, ln, w))

# Blocks.update with the functions above.
def update(part: Maybe<&2, B.Part>, +c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) -> B.Moved:
  match part:
    case Some{B.Track{+speed, armored, +rot, +front, +aligned}}:
      match c:
        case B.Belt{+load, low, +nap}:
          rolled(load, aligned, front, nap, speed, parts, t, B.Lane{i, front, rot}, w)
        case o:
          B.Moved{o, w}
    case Some{B.Oven{+powered, +gain, +full, +near}}:
      match c:
        case B.Smelt{+coal, +sand, +made, +progress, +turn}:
          dump(B.fire_of(t), parts, t, i, near, cook(powered && (B.warm_of(t) && Nat.is_lt(made, 10n)), coal, sand, made, progress, turn, gain, full, parts, t, i, near, w))
        case o:
          B.Moved{o, w}
    case Some{B.Hub{+near}}:
      match c:
        case B.Held{held, +from, +gate, +age, +sand, +coal, +silicon}:
          hub(held, from, gate, age, sand, coal, silicon, parts, t, i, near, w)
        case o:
          B.Moved{o, w}
    case Some{B.Span{phase, +powered, to, +open, +near}}:
      match c:
        case B.Stock{+sand, +coal, +silicon, +take, +turn, +buffer, +count, +had}:
          span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, i, w)
        case o:
          B.Moved{o, w}
    case o:
      B.update(o, c, parts, t, i, w)

def update_is(part: Maybe<&2, B.Part>, +c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) ->
    {update(part, c, parts, t, i, w) == B.update(part, c, parts, t, i, w) : B.Moved}:
  match part:
    case Some{B.Track{+speed, +armored, +rot, +front, +aligned}}:
      match c:
        case B.Belt{+load, +low, +nap}:
          rolled_is(load, aligned, front, nap, speed, parts, t, B.Lane{i, front, rot}, w)
        case B.Smelt{a0, a1, a2, a3, a4}:
          {==}
        case B.Held{a0, a1, a2, a3, a4, a5, a6}:
          {==}
        case B.Lanes{a0, a1, a2, a3, a4}:
          {==}
        case B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}:
          {==}
        case B.Flips{a0, a1, a2, a3}:
          {==}
        case B.Lift{a0, a1, a2}:
          {==}
        case B.Tray{a0, a1, a2, a3, a4, a5}:
          {==}
        case B.Still{}:
          {==}
    case None{}:
      {==}
    case Some{B.Oven{+powered, +gain, +full, +near}}:
      match c:
        case B.Smelt{+coal, +sand, +made, +progress, +turn}:
          Equal.trans(B.Moved, dump(B.fire_of(t), parts, t, i, near, cook(powered && (B.warm_of(t) && Nat.is_lt(made, 10n)), coal, sand, made, progress, turn, gain, full, parts, t, i, near, w)), B.dump(B.fire_of(t), parts, t, i, near, cook(powered && (B.warm_of(t) && Nat.is_lt(made, 10n)), coal, sand, made, progress, turn, gain, full, parts, t, i, near, w)), B.dump(B.fire_of(t), parts, t, i, near, B.cook(powered && (B.warm_of(t) && Nat.is_lt(made, 10n)), coal, sand, made, progress, turn, gain, full, parts, t, i, near, w)),
            dump_is(B.fire_of(t), parts, t, i, near, cook(powered && (B.warm_of(t) && Nat.is_lt(made, 10n)), coal, sand, made, progress, turn, gain, full, parts, t, i, near, w)), Equal.cong(B.Moved, B.Moved, z => B.dump(B.fire_of(t), parts, t, i, near, z), cook(powered && (B.warm_of(t) && Nat.is_lt(made, 10n)), coal, sand, made, progress, turn, gain, full, parts, t, i, near, w), B.cook(powered && (B.warm_of(t) && Nat.is_lt(made, 10n)), coal, sand, made, progress, turn, gain, full, parts, t, i, near, w), cook_is(powered && (B.warm_of(t) && Nat.is_lt(made, 10n)), coal, sand, made, progress, turn, gain, full, parts, t, i, near, w)))
        case B.Belt{a0, a1, a2}:
          {==}
        case B.Held{a0, a1, a2, a3, a4, a5, a6}:
          {==}
        case B.Lanes{a0, a1, a2, a3, a4}:
          {==}
        case B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}:
          {==}
        case B.Lift{a0, a1, a2}:
          {==}
        case B.Tray{a0, a1, a2, a3, a4, a5}:
          {==}
        case B.Still{}:
          {==}
        case B.Flips{a0, a1, a2, a3}:
          {==}
    case Some{B.Hub{+near}}:
      match c:
        case B.Held{held, +from, +gate, +age, +sand, +coal, +silicon}:
          hub_is(held, from, gate, age, sand, coal, silicon, parts, t, i, near, w)
        case B.Belt{a0, a1, a2}:
          {==}
        case B.Smelt{a0, a1, a2, a3, a4}:
          {==}
        case B.Lanes{a0, a1, a2, a3, a4}:
          {==}
        case B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}:
          {==}
        case B.Lift{a0, a1, a2}:
          {==}
        case B.Tray{a0, a1, a2, a3, a4, a5}:
          {==}
        case B.Still{}:
          {==}
        case B.Flips{a0, a1, a2, a3}:
          {==}
    case Some{B.Cross{a0}}:
      {==}
    case Some{B.Span{phase, +powered, to, +open, +near}}:
      match c:
        case B.Stock{+sand, +coal, +silicon, +take, +turn, +buffer, +count, +had}:
          span_is(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, i, w)
        case B.Belt{a0, a1, a2}:
          {==}
        case B.Smelt{a0, a1, a2, a3, a4}:
          {==}
        case B.Held{a0, a1, a2, a3, a4, a5, a6}:
          {==}
        case B.Lanes{a0, a1, a2, a3, a4}:
          {==}
        case B.Lift{a0, a1, a2}:
          {==}
        case B.Tray{a0, a1, a2, a3, a4, a5}:
          {==}
        case B.Still{}:
          {==}
        case B.Flips{a0, a1, a2, a3}:
          {==}
    case Some{B.Gate{a0, a1, a2}}:
      {==}
    case Some{B.Lifter{a0, a1, a2}}:
      {==}
    case Some{B.Stack{a0, a1, a2}}:
      {==}
    case Some{B.Sink{}}:
      {==}
    case Some{B.Fixed{}}:
      {==}

def settled(+i: Nat, r: B.Moved) -> B.Work:
  match r:
    case B.Moved{c, +w}:
      force_cell(B.Work, c, +v => B.settle(i, B.Moved{v, w}))

def settled_is(+i: Nat, r: B.Moved) -> {settled(i, r) == B.settle(i, r) : B.Work}:
  match r:
    case B.Moved{+c, +w}:
      force_cell_is(B.Work, c, +v => B.settle(i, B.Moved{v, w}))

def visit(cell: Maybe<&2, B.Cell>, part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) -> B.Work:
  match cell:
    case None{}:
      B.visit(None{}, part, parts, t, i, w)
    case Some{c}:
      settled(i, update(part, c, parts, t, i, w))

def visit_is(cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) ->
    {visit(cell, part, parts, t, i, w) == B.visit(cell, part, parts, t, i, w) : B.Work}:
  match cell:
    case None{}:
      {==}
    case Some{+c}:
      %update_is(part, c, parts, t, i, w) : {settled(i, update(part, c, parts, t, i, w)) == B.settle(i, _) : B.Work}
      settled_is(i, update(part, c, parts, t, i, w))

# ---- The work after one update ----
# The cells that changed are written out already; here only the lists are.

def force_row(-R: Type, x: +List<B.Cell>, k: @+v:+List<B.Cell> -> R) -> R:
  match x:
    case Nil{}:
      k(Nil{})
    case Con{a, r}:
      force_row(R, r, +v => k(a <> v))

def force_row_is(-R: Type, x: +List<B.Cell>, -k: @+v:+List<B.Cell> -> R) -> {force_row(R, x, k) == k(x) : R}:
  match x:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      force_row_is(R, r, +v => k(a <> v))

def force_spine(-R: Type, x: +List<Nat>, k: @+v:+List<Nat> -> R) -> R:
  match x:
    case Nil{}:
      k(Nil{})
    case Con{a, r}:
      force_spine(R, r, +v => k(a <> v))

def force_spine_is(-R: Type, x: +List<Nat>, -k: @+v:+List<Nat> -> R) -> {force_spine(R, x, k) == k(x) : R}:
  match x:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      force_spine_is(R, r, +v => k(a <> v))

def force_touched(-R: Type, w: B.Work, k: @+v:B.Work -> R) -> R:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      force_row(R, cells, +c => force_spine(R, todo, +t => force_bool(R, wrong, +a => force_bool(R, lost, +b => k(B.Work{c, done, t, sold, a, b})))))

def force_touched_is(-R: Type, w: B.Work, -k: @+v:B.Work -> R) -> {force_touched(R, w, k) == k(w) : R}:
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      Equal.trans(R, force_touched(R, B.Work{cells, done, todo, sold, wrong, lost}, k),
        force_spine(R, todo, +t => force_bool(R, wrong, +a => force_bool(R, lost, +b => k(B.Work{cells, done, t, sold, a, b})))), k(B.Work{cells, done, todo, sold, wrong, lost}),
        force_row_is(R, cells, +c => force_spine(R, todo, +t => force_bool(R, wrong, +a => force_bool(R, lost, +b => k(B.Work{c, done, t, sold, a, b}))))),
        Equal.trans(R, force_spine(R, todo, +t => force_bool(R, wrong, +a => force_bool(R, lost, +b => k(B.Work{cells, done, t, sold, a, b})))),
          force_bool(R, wrong, +a => force_bool(R, lost, +b => k(B.Work{cells, done, todo, sold, a, b}))), k(B.Work{cells, done, todo, sold, wrong, lost}),
          force_spine_is(R, todo, +t => force_bool(R, wrong, +a => force_bool(R, lost, +b => k(B.Work{cells, done, t, sold, a, b})))),
          Equal.trans(R, force_bool(R, wrong, +a => force_bool(R, lost, +b => k(B.Work{cells, done, todo, sold, a, b}))), force_bool(R, lost, +b => k(B.Work{cells, done, todo, sold, wrong, b})), k(B.Work{cells, done, todo, sold, wrong, lost}),
            force_bool_is(R, wrong, +a => force_bool(R, lost, +b => k(B.Work{cells, done, todo, sold, a, b}))), force_bool_is(R, lost, +b => k(B.Work{cells, done, todo, sold, wrong, b})))))

# Blocks.run with the work written out after each update.
def run(fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, w: B.Work) -> B.Work:
  match fuel:
    case 0n:
      B.run(0n, parts, t, w)
    case 1n+f:
      match w:
        case B.Work{cells, done, Nil{}, sold, wrong, lost}:
          B.Work{cells, done, Nil{}, sold, wrong, lost}
        case B.Work{+cells, done, Con{+i, rest}, sold, wrong, lost}:
          force_touched(B.Work, visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i,
            B.Work{cells, done, rest, sold, wrong, lost}), +v => run(f, parts, t, v))

def run_is(fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +w: B.Work) -> {run(fuel, parts, t, w) == B.run(fuel, parts, t, w) : B.Work}:
  match fuel:
    case 0n:
      {==}
    case 1n+ +f:
      match w:
        case B.Work{cells, done, Nil{}, sold, wrong, lost}:
          {==}
        case B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
          +c = List.get(&2, B.Cell, cells, i)
          +p = List.get(&2, B.Part, parts, i)
          +x = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
          %visit_is(c, p, parts, t, i, x) : {run(1n+f, parts, t, B.Work{cells, done, i <> rest, sold, wrong, lost}) == B.run(f, parts, t, _) : B.Work}
          +u = visit(c, p, parts, t, i, x)
          Equal.trans(B.Work, force_touched(B.Work, u, +v => run(f, parts, t, v)), run(f, parts, t, u), B.run(f, parts, t, u),
            force_touched_is(B.Work, u, +v => run(f, parts, t, v)), run_is(f, parts, t, u))

def ran(+parts: +List<B.Part>, +t: B.Tick, p: B.Pour) -> B.Pour:
  match p:
    case B.Pour{levels, coal, sand, w}:
      B.Pour{levels, coal, sand, run(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, t, w)}

def ran_is(+parts: +List<B.Part>, +t: B.Tick, p: B.Pour) -> {ran(parts, t, p) == B.ran(parts, t, p) : B.Pour}:
  match p:
    case B.Pour{+levels, +coal, +sand, +w}:
      +n = Nat.mul(4n, List.length(&2, B.Part, parts))
      Equal.cong(B.Work, B.Pour, z => B.Pour{levels, coal, sand, z}, run(n, parts, t, w), B.run(n, parts, t, w), run_is(n, parts, t, w))

def state_of(r: B.After) -> B.State:
  match r:
    case B.After{s, report}:
      s

# What the feeds place at the start of a tick, and the end of the tick.
def placed(+parts: +List<B.Part>, +feeds: +List<B.Feed>, +s: B.State, +t: B.Tick) -> B.Pour:
  match s:
    case B.State{cells, order, +levels, clock, warm, fault}:
      B.pour(feeds, parts, t, levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}})

def tick_at(s: B.State) -> B.Tick:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      B.tick_of(B.later(clock), warm)

def ended(+s: B.State, p: B.Pour) -> B.State:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      state_of(B.close(p, B.later(clock), fault))

# The state after n ticks.
def fast(n: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +s: B.State) -> B.State:
  match n:
    case 0n:
      s
    case 1n+m:
      force_tick(B.State, tick_at(s), +t => force_pour(B.State, placed(parts, feeds, s, t), +p =>
        force_state(B.State, ended(s, ran(parts, t, p)), +v => fast(m, parts, feeds, v))))

def after_is(m: B.Plant, r: B.After) -> {B.after(m, r) == B.Live{m, state_of(r)} : B.Live}:
  match r:
    case B.After{s, report}:
      {==}

def step_is(+parts: +List<B.Part>, +feeds: +List<B.Feed>, +s: B.State) ->
    {B.step(B.Live{B.Plant{parts, feeds}, s}) == B.Live{B.Plant{parts, feeds}, ended(s, B.ran(parts, tick_at(s), placed(parts, feeds, s, tick_at(s))))} : B.Live}:
  match s:
    case B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      after_is(B.Plant{parts, feeds}, B.tick(B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}))

def day_is(+n: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +s: B.State) ->
    {fast(1n+n, parts, feeds, s) == fast(n, parts, feeds, ended(s, B.ran(parts, tick_at(s), placed(parts, feeds, s, tick_at(s))))) : B.State}:
  +t = tick_at(s)
  +p = placed(parts, feeds, s, t)
  +e = ended(s, ran(parts, t, p))
  %Equal.sym(B.State, fast(1n+n, parts, feeds, s), force_pour(B.State, p, +p => force_state(B.State, ended(s, ran(parts, t, p)), +v => fast(n, parts, feeds, v))),
    force_tick_is(B.State, t, +t => force_pour(B.State, placed(parts, feeds, s, t), +p => force_state(B.State, ended(s, ran(parts, t, p)), +v => fast(n, parts, feeds, v))))
    ) : {_ == fast(n, parts, feeds, ended(s, B.ran(parts, t, p))) : B.State}
  %Equal.sym(B.State, force_pour(B.State, p, +p => force_state(B.State, ended(s, ran(parts, t, p)), +v => fast(n, parts, feeds, v))), force_state(B.State, e, +v => fast(n, parts, feeds, v)),
    force_pour_is(B.State, p, +p => force_state(B.State, ended(s, ran(parts, t, p)), +v => fast(n, parts, feeds, v)))) : {_ == fast(n, parts, feeds, ended(s, B.ran(parts, t, p))) : B.State}
  %Equal.sym(B.State, force_state(B.State, e, +v => fast(n, parts, feeds, v)), fast(n, parts, feeds, e),
    force_state_is(B.State, e, +v => fast(n, parts, feeds, v))) : {_ == fast(n, parts, feeds, ended(s, B.ran(parts, t, p))) : B.State}
  %ran_is(parts, t, p) : {fast(n, parts, feeds, e) == fast(n, parts, feeds, ended(s, _)) : B.State}
  {==}

law fast_is:
  for n: Nat
  for +parts: +List<B.Part>
  for +feeds: +List<B.Feed>
  for +s: B.State
  {C.run(~B.Live, ~B.step, n, B.Live{B.Plant{parts, feeds}, s}) == B.Live{B.Plant{parts, feeds}, fast(n, parts, feeds, s)} : B.Live}

def fast_is(n, parts, feeds, s):
  match n:
    case 0n:
      {==}
    case 1n+ +m:
      +pl = {B.Plant{parts, feeds} : B.Plant}
      +y = ended(s, B.ran(parts, tick_at(s), placed(parts, feeds, s, tick_at(s))))
      %Equal.sym(B.State, fast(1n+m, parts, feeds, s), fast(m, parts, feeds, y), day_is(m, parts, feeds, s)) : {C.run(~B.Live, ~B.step, m, B.step(B.Live{pl, s})) == B.Live{pl, _} : B.Live}
      %Equal.sym(B.Live, B.step(B.Live{pl, s}), B.Live{pl, y}, step_is(parts, feeds, s)) : {C.run(~B.Live, ~B.step, m, _) == B.Live{pl, fast(m, parts, feeds, y)} : B.Live}
      fast_is(m, parts, feeds, y)
