import Base
import ./Arith.bend as A
import ./SharedSize.bend as S
import ./SizesDraw.bend as D
import ./SizesLists.bend as Li

# Written by explore/sizes/pieces.py. Each {==} goes through some of the ways to stand the smelters.

def seen_6_34_2x17_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 1n}, 2n, 17n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_2x17_p_1_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{0n, 1n}, 2n, 17n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_2x17_p_1_all_2_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Next{0n, 3n}, 2n, 17n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_2x17_p_1_all_2_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Rest{3n}, 2n, 17n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_2x17_p_1_all_2_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Rest{0n}, 2n, 17n, 6n, True{}, Li.left_34())):
  D.path_join(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), 3n, 2n, 17n, 6n, True{}, Li.left_34(), seen_6_34_2x17_p_1_all_2_all_2_all_1(), seen_6_34_2x17_p_1_all_2_all_2_all_rest())

def seen_6_34_2x17_p_1_all_2_all_2() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{1n, 1n}, 2n, 17n, 6n, True{}, Li.left_34())):
  D.path_one(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n, 2n, 17n, 6n, True{}, Li.left_34(), seen_6_34_2x17_p_1_all_2_all_2_all())

def seen_6_34_2x17_p_1_all_2_all_3() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{Nat.add(1n, 1n), 2n}, 2n, 17n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_2x17_p_1_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{Nat.add(Nat.add(1n, 1n), 2n)}, 2n, 17n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_2x17_p_1_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{0n}, 2n, 17n, 6n, True{}, Li.left_34())):
  D.path_join(D.snoc(D.snoc(Nil{}, 0n), 1n), Nat.add(Nat.add(1n, 1n), 2n), 2n, 17n, 6n, True{}, Li.left_34(), D.path_add(D.snoc(D.snoc(Nil{}, 0n), 1n), Nat.add(1n, 1n), 2n, 2n, 17n, 6n, True{}, Li.left_34(), D.path_add(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n, 1n, 2n, 17n, 6n, True{}, Li.left_34(), seen_6_34_2x17_p_1_all_2_all_1(), seen_6_34_2x17_p_1_all_2_all_2()), seen_6_34_2x17_p_1_all_2_all_3()), seen_6_34_2x17_p_1_all_2_all_rest())

def seen_6_34_2x17_p_1_all_2() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{1n, 1n}, 2n, 17n, 6n, True{}, Li.left_34())):
  D.path_one(D.snoc(Nil{}, 0n), 1n, 2n, 17n, 6n, True{}, Li.left_34(), seen_6_34_2x17_p_1_all_2_all())

def seen_6_34_2x17_p_1_all_3_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), D.Next{0n, 3n}, 2n, 17n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_2x17_p_1_all_3_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), D.Rest{3n}, 2n, 17n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_2x17_p_1_all_3_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), D.Rest{0n}, 2n, 17n, 6n, True{}, Li.left_34())):
  D.path_join(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), 3n, 2n, 17n, 6n, True{}, Li.left_34(), seen_6_34_2x17_p_1_all_3_all_1(), seen_6_34_2x17_p_1_all_3_all_rest())

def seen_6_34_2x17_p_1_all_3() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{Nat.add(1n, 1n), 1n}, 2n, 17n, 6n, True{}, Li.left_34())):
  D.path_one(D.snoc(Nil{}, 0n), Nat.add(1n, 1n), 2n, 17n, 6n, True{}, Li.left_34(), seen_6_34_2x17_p_1_all_3_all())

def seen_6_34_2x17_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{Nat.add(Nat.add(1n, 1n), 1n)}, 2n, 17n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_2x17_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 2n, 17n, 6n, True{}, Li.left_34())):
  D.path_join(D.snoc(Nil{}, 0n), Nat.add(Nat.add(1n, 1n), 1n), 2n, 17n, 6n, True{}, Li.left_34(), D.path_add(D.snoc(Nil{}, 0n), Nat.add(1n, 1n), 1n, 2n, 17n, 6n, True{}, Li.left_34(), D.path_add(D.snoc(Nil{}, 0n), 1n, 1n, 2n, 17n, 6n, True{}, Li.left_34(), seen_6_34_2x17_p_1_all_1(), seen_6_34_2x17_p_1_all_2()), seen_6_34_2x17_p_1_all_3()), seen_6_34_2x17_p_1_all_rest())

def seen_6_34_2x17_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 2n, 17n, 6n, True{}, Li.left_34())):
  D.path_one(Nil{}, 0n, 2n, 17n, 6n, True{}, Li.left_34(), seen_6_34_2x17_p_1_all())

def seen_6_34_2x17_p_2_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Next{0n, 1n}, 2n, 17n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_2x17_p_2_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 1n), 1n), D.Next{0n, 3n}, 2n, 17n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_2x17_p_2_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 1n), 1n), D.Rest{3n}, 2n, 17n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_2x17_p_2_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 1n), 1n), D.Rest{0n}, 2n, 17n, 6n, True{}, Li.left_34())):
  D.path_join(D.snoc(D.snoc(Nil{}, 1n), 1n), 3n, 2n, 17n, 6n, True{}, Li.left_34(), seen_6_34_2x17_p_2_all_2_all_1(), seen_6_34_2x17_p_2_all_2_all_rest())

def seen_6_34_2x17_p_2_all_2() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Next{1n, 1n}, 2n, 17n, 6n, True{}, Li.left_34())):
  D.path_one(D.snoc(Nil{}, 1n), 1n, 2n, 17n, 6n, True{}, Li.left_34(), seen_6_34_2x17_p_2_all_2_all())

def seen_6_34_2x17_p_2_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Rest{Nat.add(1n, 1n)}, 2n, 17n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_2x17_p_2_all() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Rest{0n}, 2n, 17n, 6n, True{}, Li.left_34())):
  D.path_join(D.snoc(Nil{}, 1n), Nat.add(1n, 1n), 2n, 17n, 6n, True{}, Li.left_34(), D.path_add(D.snoc(Nil{}, 1n), 1n, 1n, 2n, 17n, 6n, True{}, Li.left_34(), seen_6_34_2x17_p_2_all_1(), seen_6_34_2x17_p_2_all_2()), seen_6_34_2x17_p_2_all_rest())

def seen_6_34_2x17_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 1n}, 2n, 17n, 6n, True{}, Li.left_34())):
  D.path_one(Nil{}, 1n, 2n, 17n, 6n, True{}, Li.left_34(), seen_6_34_2x17_p_2_all())

def seen_6_34_2x17_p_3() -> D.Yes(D.path(Nil{}, D.Next{Nat.add(1n, 1n), 1n}, 2n, 17n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_2x17_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(Nat.add(1n, 1n), 1n)}, 2n, 17n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_2x17_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 2n, 17n, 6n, True{}, Li.left_34())):
  D.path_join(Nil{}, Nat.add(Nat.add(1n, 1n), 1n), 2n, 17n, 6n, True{}, Li.left_34(), D.path_add(Nil{}, Nat.add(1n, 1n), 1n, 2n, 17n, 6n, True{}, Li.left_34(), D.path_add(Nil{}, 1n, 1n, 2n, 17n, 6n, True{}, Li.left_34(), seen_6_34_2x17_p_1(), seen_6_34_2x17_p_2()), seen_6_34_2x17_p_3()), seen_6_34_2x17_p_rest())

def seen_6_34_2x17() -> D.Yes(D.box_scan(2n, 17n, 6n, True{}, Li.left_34())):
  D.path_box(2n, 17n, 6n, True{}, Li.left_34(), seen_6_34_2x17_p())

def seen_6_34_17x2_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 1n}, 17n, 2n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_17x2_p_1_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{0n, 1n}, 17n, 2n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_17x2_p_1_all_2_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Next{0n, 3n}, 17n, 2n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_17x2_p_1_all_2_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Rest{3n}, 17n, 2n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_17x2_p_1_all_2_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Rest{0n}, 17n, 2n, 6n, True{}, Li.left_34())):
  D.path_join(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), 3n, 17n, 2n, 6n, True{}, Li.left_34(), seen_6_34_17x2_p_1_all_2_all_2_all_1(), seen_6_34_17x2_p_1_all_2_all_2_all_rest())

def seen_6_34_17x2_p_1_all_2_all_2() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{1n, 1n}, 17n, 2n, 6n, True{}, Li.left_34())):
  D.path_one(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n, 17n, 2n, 6n, True{}, Li.left_34(), seen_6_34_17x2_p_1_all_2_all_2_all())

def seen_6_34_17x2_p_1_all_2_all_3() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{Nat.add(1n, 1n), 2n}, 17n, 2n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_17x2_p_1_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{Nat.add(Nat.add(1n, 1n), 2n)}, 17n, 2n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_17x2_p_1_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{0n}, 17n, 2n, 6n, True{}, Li.left_34())):
  D.path_join(D.snoc(D.snoc(Nil{}, 0n), 1n), Nat.add(Nat.add(1n, 1n), 2n), 17n, 2n, 6n, True{}, Li.left_34(), D.path_add(D.snoc(D.snoc(Nil{}, 0n), 1n), Nat.add(1n, 1n), 2n, 17n, 2n, 6n, True{}, Li.left_34(), D.path_add(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n, 1n, 17n, 2n, 6n, True{}, Li.left_34(), seen_6_34_17x2_p_1_all_2_all_1(), seen_6_34_17x2_p_1_all_2_all_2()), seen_6_34_17x2_p_1_all_2_all_3()), seen_6_34_17x2_p_1_all_2_all_rest())

def seen_6_34_17x2_p_1_all_2() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{1n, 1n}, 17n, 2n, 6n, True{}, Li.left_34())):
  D.path_one(D.snoc(Nil{}, 0n), 1n, 17n, 2n, 6n, True{}, Li.left_34(), seen_6_34_17x2_p_1_all_2_all())

def seen_6_34_17x2_p_1_all_3_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), D.Next{0n, 3n}, 17n, 2n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_17x2_p_1_all_3_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), D.Rest{3n}, 17n, 2n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_17x2_p_1_all_3_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), D.Rest{0n}, 17n, 2n, 6n, True{}, Li.left_34())):
  D.path_join(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), 3n, 17n, 2n, 6n, True{}, Li.left_34(), seen_6_34_17x2_p_1_all_3_all_1(), seen_6_34_17x2_p_1_all_3_all_rest())

def seen_6_34_17x2_p_1_all_3() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{Nat.add(1n, 1n), 1n}, 17n, 2n, 6n, True{}, Li.left_34())):
  D.path_one(D.snoc(Nil{}, 0n), Nat.add(1n, 1n), 17n, 2n, 6n, True{}, Li.left_34(), seen_6_34_17x2_p_1_all_3_all())

def seen_6_34_17x2_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{Nat.add(Nat.add(1n, 1n), 1n)}, 17n, 2n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_17x2_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 17n, 2n, 6n, True{}, Li.left_34())):
  D.path_join(D.snoc(Nil{}, 0n), Nat.add(Nat.add(1n, 1n), 1n), 17n, 2n, 6n, True{}, Li.left_34(), D.path_add(D.snoc(Nil{}, 0n), Nat.add(1n, 1n), 1n, 17n, 2n, 6n, True{}, Li.left_34(), D.path_add(D.snoc(Nil{}, 0n), 1n, 1n, 17n, 2n, 6n, True{}, Li.left_34(), seen_6_34_17x2_p_1_all_1(), seen_6_34_17x2_p_1_all_2()), seen_6_34_17x2_p_1_all_3()), seen_6_34_17x2_p_1_all_rest())

def seen_6_34_17x2_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 17n, 2n, 6n, True{}, Li.left_34())):
  D.path_one(Nil{}, 0n, 17n, 2n, 6n, True{}, Li.left_34(), seen_6_34_17x2_p_1_all())

def seen_6_34_17x2_p_2_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Next{0n, 1n}, 17n, 2n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_17x2_p_2_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 1n), 1n), D.Next{0n, 3n}, 17n, 2n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_17x2_p_2_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 1n), 1n), D.Rest{3n}, 17n, 2n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_17x2_p_2_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 1n), 1n), D.Rest{0n}, 17n, 2n, 6n, True{}, Li.left_34())):
  D.path_join(D.snoc(D.snoc(Nil{}, 1n), 1n), 3n, 17n, 2n, 6n, True{}, Li.left_34(), seen_6_34_17x2_p_2_all_2_all_1(), seen_6_34_17x2_p_2_all_2_all_rest())

def seen_6_34_17x2_p_2_all_2() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Next{1n, 1n}, 17n, 2n, 6n, True{}, Li.left_34())):
  D.path_one(D.snoc(Nil{}, 1n), 1n, 17n, 2n, 6n, True{}, Li.left_34(), seen_6_34_17x2_p_2_all_2_all())

def seen_6_34_17x2_p_2_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Rest{Nat.add(1n, 1n)}, 17n, 2n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_17x2_p_2_all() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Rest{0n}, 17n, 2n, 6n, True{}, Li.left_34())):
  D.path_join(D.snoc(Nil{}, 1n), Nat.add(1n, 1n), 17n, 2n, 6n, True{}, Li.left_34(), D.path_add(D.snoc(Nil{}, 1n), 1n, 1n, 17n, 2n, 6n, True{}, Li.left_34(), seen_6_34_17x2_p_2_all_1(), seen_6_34_17x2_p_2_all_2()), seen_6_34_17x2_p_2_all_rest())

def seen_6_34_17x2_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 1n}, 17n, 2n, 6n, True{}, Li.left_34())):
  D.path_one(Nil{}, 1n, 17n, 2n, 6n, True{}, Li.left_34(), seen_6_34_17x2_p_2_all())

def seen_6_34_17x2_p_3() -> D.Yes(D.path(Nil{}, D.Next{Nat.add(1n, 1n), 1n}, 17n, 2n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_17x2_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(Nat.add(1n, 1n), 1n)}, 17n, 2n, 6n, True{}, Li.left_34())):
  {==}

def seen_6_34_17x2_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 17n, 2n, 6n, True{}, Li.left_34())):
  D.path_join(Nil{}, Nat.add(Nat.add(1n, 1n), 1n), 17n, 2n, 6n, True{}, Li.left_34(), D.path_add(Nil{}, Nat.add(1n, 1n), 1n, 17n, 2n, 6n, True{}, Li.left_34(), D.path_add(Nil{}, 1n, 1n, 17n, 2n, 6n, True{}, Li.left_34(), seen_6_34_17x2_p_1(), seen_6_34_17x2_p_2()), seen_6_34_17x2_p_3()), seen_6_34_17x2_p_rest())

def seen_6_34_17x2() -> D.Yes(D.box_scan(17n, 2n, 6n, True{}, Li.left_34())):
  D.path_box(17n, 2n, 6n, True{}, Li.left_34(), seen_6_34_17x2_p())

def seen_6_34_cover() -> D.Yes(D.covered(S.cells(19n, 19n), [34n], [S.Cell{2n, 17n}, S.Cell{17n, 2n}])):
  {==}

def seen_6_34() -> D.Clean(19n, 6n, True{}, [34n], Li.left_34()):
  D.clean_from(19n, 6n, True{}, [34n], Li.left_34(), [S.Cell{2n, 17n}, S.Cell{17n, 2n}], seen_6_34_cover(),
    D.add_box(2n, 17n, [S.Cell{17n, 2n}], 6n, True{}, Li.left_34(), seen_6_34_2x17(),
    D.add_box(17n, 2n, Nil{}, 6n, True{}, Li.left_34(), seen_6_34_17x2(),
    {==})))

def more_6_34_2x17_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 2n}, 2n, 17n, 7n, False{}, Li.more_34())):
  {==}

def more_6_34_2x17_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{2n}, 2n, 17n, 7n, False{}, Li.more_34())):
  {==}

def more_6_34_2x17_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 2n, 17n, 7n, False{}, Li.more_34())):
  D.path_join(D.snoc(Nil{}, 0n), 2n, 2n, 17n, 7n, False{}, Li.more_34(), more_6_34_2x17_p_1_all_1(), more_6_34_2x17_p_1_all_rest())

def more_6_34_2x17_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 2n, 17n, 7n, False{}, Li.more_34())):
  D.path_one(Nil{}, 0n, 2n, 17n, 7n, False{}, Li.more_34(), more_6_34_2x17_p_1_all())

def more_6_34_2x17_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{1n}, 2n, 17n, 7n, False{}, Li.more_34())):
  {==}

def more_6_34_2x17_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 2n, 17n, 7n, False{}, Li.more_34())):
  D.path_join(Nil{}, 1n, 2n, 17n, 7n, False{}, Li.more_34(), more_6_34_2x17_p_1(), more_6_34_2x17_p_rest())

def more_6_34_2x17() -> D.Yes(D.box_scan(2n, 17n, 7n, False{}, Li.more_34())):
  D.path_box(2n, 17n, 7n, False{}, Li.more_34(), more_6_34_2x17_p())

def more_6_34_17x2_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 2n}, 17n, 2n, 7n, False{}, Li.more_34())):
  {==}

def more_6_34_17x2_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{2n}, 17n, 2n, 7n, False{}, Li.more_34())):
  {==}

def more_6_34_17x2_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 17n, 2n, 7n, False{}, Li.more_34())):
  D.path_join(D.snoc(Nil{}, 0n), 2n, 17n, 2n, 7n, False{}, Li.more_34(), more_6_34_17x2_p_1_all_1(), more_6_34_17x2_p_1_all_rest())

def more_6_34_17x2_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 17n, 2n, 7n, False{}, Li.more_34())):
  D.path_one(Nil{}, 0n, 17n, 2n, 7n, False{}, Li.more_34(), more_6_34_17x2_p_1_all())

def more_6_34_17x2_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{1n}, 17n, 2n, 7n, False{}, Li.more_34())):
  {==}

def more_6_34_17x2_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 17n, 2n, 7n, False{}, Li.more_34())):
  D.path_join(Nil{}, 1n, 17n, 2n, 7n, False{}, Li.more_34(), more_6_34_17x2_p_1(), more_6_34_17x2_p_rest())

def more_6_34_17x2() -> D.Yes(D.box_scan(17n, 2n, 7n, False{}, Li.more_34())):
  D.path_box(17n, 2n, 7n, False{}, Li.more_34(), more_6_34_17x2_p())

def more_6_34_cover() -> D.Yes(D.covered(S.cells(19n, 19n), [34n], [S.Cell{2n, 17n}, S.Cell{17n, 2n}])):
  {==}

def more_6_34() -> D.Clean(19n, 7n, False{}, [34n], Li.more_34()):
  D.clean_from(19n, 7n, False{}, [34n], Li.more_34(), [S.Cell{2n, 17n}, S.Cell{17n, 2n}], more_6_34_cover(),
    D.add_box(2n, 17n, [S.Cell{17n, 2n}], 7n, False{}, Li.more_34(), more_6_34_2x17(),
    D.add_box(17n, 2n, Nil{}, 7n, False{}, Li.more_34(), more_6_34_17x2(),
    {==})))
