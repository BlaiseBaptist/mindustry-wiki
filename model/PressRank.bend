import Base
import ./Blocks.bend as B
import ./GenBlocks.bend as G

# How an unloader sorts three neighbours, whatever order it kept them in: if one sorts
# before both others it comes first, if one sorts after both it comes last.
# Written by explore/graphite/proof/rank.py and pre.py.

type Order3 is Data:
  XYZ{}
  XZY{}
  YXZ{}
  YZX{}
  ZXY{}
  ZYX{}

def three(o: Order3, -A: Data, +x: A, +y: A, +z: A) -> +List<A>:
  match o:
    case XYZ{}:
      [x, y, z]
    case XZY{}:
      [x, z, y]
    case YXZ{}:
      [y, x, z]
    case YZX{}:
      [y, z, x]
    case ZXY{}:
      [z, x, y]
    case ZYX{}:
      [z, y, x]

def two(b: Bool, -A: Data, +x: A, +y: A) -> +List<A>:
  match b:
    case True{}:
      [y, x]
    case False{}:
      [x, y]

# p, q stand in this order: does q come first? qp: q sorts before p, pq: p before q.
def turned(ahead: Bool, qp: Bool, pq: Bool) -> Bool:
  match ahead:
    case True{}:
      qp
    case False{}:
      Bool.not(pq)

def yz_ahead(o: Order3) -> Bool:
  match o:
    case XYZ{}:
      True{}
    case XZY{}:
      False{}
    case YXZ{}:
      True{}
    case YZX{}:
      True{}
    case ZXY{}:
      False{}
    case ZYX{}:
      False{}

def xy_ahead(o: Order3) -> Bool:
  match o:
    case XYZ{}:
      True{}
    case XZY{}:
      True{}
    case YXZ{}:
      False{}
    case YZX{}:
      False{}
    case ZXY{}:
      True{}
    case ZYX{}:
      False{}


def tail_two(b: Bool, +full: Nat, +p: B.Stat, +q: B.Stat) -> {B.ins(b, q, p, Nil{}, u => G.insert(full, q, Nil{})) == two(b, B.Stat, p, q) : +List<B.Stat>}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def tail_back(b: Bool, +full: Nat, +p: B.Stat, +q: B.Stat) -> {B.ins(b, p, q, Nil{}, u => G.insert(full, p, Nil{})) == two(Bool.not(b), B.Stat, p, q) : +List<B.Stat>}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def push_two(b: Bool, +full: Nat, +p: B.Stat, +q: B.Stat, +z: B.Stat, +h: {G.before(full, q, z) == True{} : Bool}) -> {B.ins(b, q, p, [z], u => G.insert(full, q, [z])) == List.append(&2, B.Stat, two(b, B.Stat, p, q), [z]) : +List<B.Stat>}:
  match b:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Bool, G.before(full, q, z), True{}, h) : {p <> B.ins(_, q, z, Nil{}, u => G.insert(full, q, Nil{})) == [p, q, z] : +List<B.Stat>}
      {==}

def push_back(b: Bool, +full: Nat, +p: B.Stat, +q: B.Stat, +z: B.Stat, +h: {G.before(full, p, z) == True{} : Bool}) -> {B.ins(b, p, q, [z], u => G.insert(full, p, [z])) == List.append(&2, B.Stat, two(Bool.not(b), B.Stat, p, q), [z]) : +List<B.Stat>}:
  match b:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Bool, G.before(full, p, z), True{}, h) : {q <> B.ins(_, p, z, Nil{}, u => G.insert(full, p, Nil{})) == [q, p, z] : +List<B.Stat>}
      {==}

def low_first_yzx(w: Bool, +full: Nat, +x: B.Stat, +y: B.Stat, +z: B.Stat, +xy: {G.before(full, x, y) == True{} : Bool}, +yx: {G.before(full, y, x) == False{} : Bool}, +xz: {G.before(full, x, z) == True{} : Bool}, +zx: {G.before(full, z, x) == False{} : Bool}) ->
    {G.insert(full, x, B.ins(w, z, y, Nil{}, u => G.insert(full, z, Nil{}))) == x <> two(w, B.Stat, y, z) : +List<B.Stat>}:
  match w:
    case True{}:
      %Equal.sym(Bool, G.before(full, x, z), True{}, xz) : {B.ins(_, x, z, [y], u => G.insert(full, x, [y])) == x <> two(True{}, B.Stat, y, z) : +List<B.Stat>}
      {==}
    case False{}:
      %Equal.sym(Bool, G.before(full, x, y), True{}, xy) : {B.ins(_, x, y, [z], u => G.insert(full, x, [z])) == x <> two(False{}, B.Stat, y, z) : +List<B.Stat>}
      {==}

def low_first_zyx(w: Bool, +full: Nat, +x: B.Stat, +y: B.Stat, +z: B.Stat, +xy: {G.before(full, x, y) == True{} : Bool}, +yx: {G.before(full, y, x) == False{} : Bool}, +xz: {G.before(full, x, z) == True{} : Bool}, +zx: {G.before(full, z, x) == False{} : Bool}) ->
    {G.insert(full, x, B.ins(w, y, z, Nil{}, u => G.insert(full, y, Nil{}))) == x <> two(Bool.not(w), B.Stat, y, z) : +List<B.Stat>}:
  match w:
    case True{}:
      %Equal.sym(Bool, G.before(full, x, y), True{}, xy) : {B.ins(_, x, y, [z], u => G.insert(full, x, [z])) == x <> two(Bool.not(True{}), B.Stat, y, z) : +List<B.Stat>}
      {==}
    case False{}:
      %Equal.sym(Bool, G.before(full, x, z), True{}, xz) : {B.ins(_, x, z, [y], u => G.insert(full, x, [y])) == x <> two(Bool.not(False{}), B.Stat, y, z) : +List<B.Stat>}
      {==}

def high_last_xyz(w: Bool, +full: Nat, +x: B.Stat, +y: B.Stat, +z: B.Stat, +xz: {G.before(full, x, z) == True{} : Bool}, +zx: {G.before(full, z, x) == False{} : Bool}, +yz: {G.before(full, y, z) == True{} : Bool}, +zy: {G.before(full, z, y) == False{} : Bool}) ->
    {G.insert(full, z, B.ins(w, y, x, Nil{}, u => G.insert(full, y, Nil{}))) == List.append(&2, B.Stat, two(w, B.Stat, x, y), [z]) : +List<B.Stat>}:
  match w:
    case True{}:
      %Equal.sym(Bool, G.before(full, z, y), False{}, zy) : {B.ins(_, z, y, [x], u => G.insert(full, z, [x])) == List.append(&2, B.Stat, two(True{}, B.Stat, x, y), [z]) : +List<B.Stat>}
      %Equal.sym(Bool, G.before(full, z, x), False{}, zx) : {y <> B.ins(_, z, x, Nil{}, u => G.insert(full, z, Nil{})) == List.append(&2, B.Stat, two(True{}, B.Stat, x, y), [z]) : +List<B.Stat>}
      {==}
    case False{}:
      %Equal.sym(Bool, G.before(full, z, x), False{}, zx) : {B.ins(_, z, x, [y], u => G.insert(full, z, [y])) == List.append(&2, B.Stat, two(False{}, B.Stat, x, y), [z]) : +List<B.Stat>}
      %Equal.sym(Bool, G.before(full, z, y), False{}, zy) : {x <> B.ins(_, z, y, Nil{}, u => G.insert(full, z, Nil{})) == List.append(&2, B.Stat, two(False{}, B.Stat, x, y), [z]) : +List<B.Stat>}
      {==}

def high_last_yxz(w: Bool, +full: Nat, +x: B.Stat, +y: B.Stat, +z: B.Stat, +xz: {G.before(full, x, z) == True{} : Bool}, +zx: {G.before(full, z, x) == False{} : Bool}, +yz: {G.before(full, y, z) == True{} : Bool}, +zy: {G.before(full, z, y) == False{} : Bool}) ->
    {G.insert(full, z, B.ins(w, x, y, Nil{}, u => G.insert(full, x, Nil{}))) == List.append(&2, B.Stat, two(Bool.not(w), B.Stat, x, y), [z]) : +List<B.Stat>}:
  match w:
    case True{}:
      %Equal.sym(Bool, G.before(full, z, x), False{}, zx) : {B.ins(_, z, x, [y], u => G.insert(full, z, [y])) == List.append(&2, B.Stat, two(Bool.not(True{}), B.Stat, x, y), [z]) : +List<B.Stat>}
      %Equal.sym(Bool, G.before(full, z, y), False{}, zy) : {x <> B.ins(_, z, y, Nil{}, u => G.insert(full, z, Nil{})) == List.append(&2, B.Stat, two(Bool.not(True{}), B.Stat, x, y), [z]) : +List<B.Stat>}
      {==}
    case False{}:
      %Equal.sym(Bool, G.before(full, z, y), False{}, zy) : {B.ins(_, z, y, [x], u => G.insert(full, z, [x])) == List.append(&2, B.Stat, two(Bool.not(False{}), B.Stat, x, y), [z]) : +List<B.Stat>}
      %Equal.sym(Bool, G.before(full, z, x), False{}, zx) : {y <> B.ins(_, z, x, Nil{}, u => G.insert(full, z, Nil{})) == List.append(&2, B.Stat, two(Bool.not(False{}), B.Stat, x, y), [z]) : +List<B.Stat>}
      {==}

def low_first(o: Order3, +full: Nat, +x: B.Stat, +y: B.Stat, +z: B.Stat, +xy: {G.before(full, x, y) == True{} : Bool}, +yx: {G.before(full, y, x) == False{} : Bool}, +xz: {G.before(full, x, z) == True{} : Bool}, +zx: {G.before(full, z, x) == False{} : Bool}) ->
    {G.sort(full, three(o, B.Stat, x, y, z), Nil{}) == x <> two(turned(yz_ahead(o), G.before(full, z, y), G.before(full, y, z)), B.Stat, y, z) : +List<B.Stat>}:
  match o:
    case XYZ{}:
      %Equal.sym(Bool, G.before(full, y, x), False{}, yx) : {G.insert(full, z, B.ins(_, y, x, Nil{}, u => G.insert(full, y, Nil{}))) == x <> two(turned(yz_ahead(XYZ{}), G.before(full, z, y), G.before(full, y, z)), B.Stat, y, z) : +List<B.Stat>}
      %Equal.sym(Bool, G.before(full, z, x), False{}, zx) : {B.ins(_, z, x, [y], u => G.insert(full, z, [y])) == x <> two(turned(yz_ahead(XYZ{}), G.before(full, z, y), G.before(full, y, z)), B.Stat, y, z) : +List<B.Stat>}
      Equal.cong(+List<B.Stat>, +List<B.Stat>, w => x <> w, B.ins(G.before(full, z, y), z, y, Nil{}, u => G.insert(full, z, Nil{})), two(G.before(full, z, y), B.Stat, y, z), tail_two(G.before(full, z, y), full, y, z))
    case XZY{}:
      %Equal.sym(Bool, G.before(full, z, x), False{}, zx) : {G.insert(full, y, B.ins(_, z, x, Nil{}, u => G.insert(full, z, Nil{}))) == x <> two(turned(yz_ahead(XZY{}), G.before(full, z, y), G.before(full, y, z)), B.Stat, y, z) : +List<B.Stat>}
      %Equal.sym(Bool, G.before(full, y, x), False{}, yx) : {B.ins(_, y, x, [z], u => G.insert(full, y, [z])) == x <> two(turned(yz_ahead(XZY{}), G.before(full, z, y), G.before(full, y, z)), B.Stat, y, z) : +List<B.Stat>}
      Equal.cong(+List<B.Stat>, +List<B.Stat>, w => x <> w, B.ins(G.before(full, y, z), y, z, Nil{}, u => G.insert(full, y, Nil{})), two(Bool.not(G.before(full, y, z)), B.Stat, y, z), tail_back(G.before(full, y, z), full, y, z))
    case YXZ{}:
      %Equal.sym(Bool, G.before(full, x, y), True{}, xy) : {G.insert(full, z, B.ins(_, x, y, Nil{}, u => G.insert(full, x, Nil{}))) == x <> two(turned(yz_ahead(YXZ{}), G.before(full, z, y), G.before(full, y, z)), B.Stat, y, z) : +List<B.Stat>}
      %Equal.sym(Bool, G.before(full, z, x), False{}, zx) : {B.ins(_, z, x, [y], u => G.insert(full, z, [y])) == x <> two(turned(yz_ahead(YXZ{}), G.before(full, z, y), G.before(full, y, z)), B.Stat, y, z) : +List<B.Stat>}
      Equal.cong(+List<B.Stat>, +List<B.Stat>, w => x <> w, B.ins(G.before(full, z, y), z, y, Nil{}, u => G.insert(full, z, Nil{})), two(G.before(full, z, y), B.Stat, y, z), tail_two(G.before(full, z, y), full, y, z))
    case YZX{}:
      low_first_yzx(G.before(full, z, y), full, x, y, z, xy, yx, xz, zx)
    case ZXY{}:
      %Equal.sym(Bool, G.before(full, x, z), True{}, xz) : {G.insert(full, y, B.ins(_, x, z, Nil{}, u => G.insert(full, x, Nil{}))) == x <> two(turned(yz_ahead(ZXY{}), G.before(full, z, y), G.before(full, y, z)), B.Stat, y, z) : +List<B.Stat>}
      %Equal.sym(Bool, G.before(full, y, x), False{}, yx) : {B.ins(_, y, x, [z], u => G.insert(full, y, [z])) == x <> two(turned(yz_ahead(ZXY{}), G.before(full, z, y), G.before(full, y, z)), B.Stat, y, z) : +List<B.Stat>}
      Equal.cong(+List<B.Stat>, +List<B.Stat>, w => x <> w, B.ins(G.before(full, y, z), y, z, Nil{}, u => G.insert(full, y, Nil{})), two(Bool.not(G.before(full, y, z)), B.Stat, y, z), tail_back(G.before(full, y, z), full, y, z))
    case ZYX{}:
      low_first_zyx(G.before(full, y, z), full, x, y, z, xy, yx, xz, zx)

def high_last(o: Order3, +full: Nat, +x: B.Stat, +y: B.Stat, +z: B.Stat, +xz: {G.before(full, x, z) == True{} : Bool}, +zx: {G.before(full, z, x) == False{} : Bool}, +yz: {G.before(full, y, z) == True{} : Bool}, +zy: {G.before(full, z, y) == False{} : Bool}) ->
    {G.sort(full, three(o, B.Stat, x, y, z), Nil{}) == List.append(&2, B.Stat, two(turned(xy_ahead(o), G.before(full, y, x), G.before(full, x, y)), B.Stat, x, y), [z]) : +List<B.Stat>}:
  match o:
    case XYZ{}:
      high_last_xyz(G.before(full, y, x), full, x, y, z, xz, zx, yz, zy)
    case XZY{}:
      %Equal.sym(Bool, G.before(full, z, x), False{}, zx) : {G.insert(full, y, B.ins(_, z, x, Nil{}, u => G.insert(full, z, Nil{}))) == List.append(&2, B.Stat, two(turned(xy_ahead(XZY{}), G.before(full, y, x), G.before(full, x, y)), B.Stat, x, y), [z]) : +List<B.Stat>}
      push_two(G.before(full, y, x), full, x, y, z, yz)
    case YXZ{}:
      high_last_yxz(G.before(full, x, y), full, x, y, z, xz, zx, yz, zy)
    case YZX{}:
      %Equal.sym(Bool, G.before(full, z, y), False{}, zy) : {G.insert(full, x, B.ins(_, z, y, Nil{}, u => G.insert(full, z, Nil{}))) == List.append(&2, B.Stat, two(turned(xy_ahead(YZX{}), G.before(full, y, x), G.before(full, x, y)), B.Stat, x, y), [z]) : +List<B.Stat>}
      push_back(G.before(full, x, y), full, x, y, z, xz)
    case ZXY{}:
      %Equal.sym(Bool, G.before(full, x, z), True{}, xz) : {G.insert(full, y, B.ins(_, x, z, Nil{}, u => G.insert(full, x, Nil{}))) == List.append(&2, B.Stat, two(turned(xy_ahead(ZXY{}), G.before(full, y, x), G.before(full, x, y)), B.Stat, x, y), [z]) : +List<B.Stat>}
      push_two(G.before(full, y, x), full, x, y, z, yz)
    case ZYX{}:
      %Equal.sym(Bool, G.before(full, y, z), True{}, yz) : {G.insert(full, x, B.ins(_, y, z, Nil{}, u => G.insert(full, y, Nil{}))) == List.append(&2, B.Stat, two(turned(xy_ahead(ZYX{}), G.before(full, y, x), G.before(full, x, y)), B.Stat, x, y), [z]) : +List<B.Stat>}
      push_back(G.before(full, x, y), full, x, y, z, xz)

