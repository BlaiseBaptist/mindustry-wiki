import Base
import ./Arith.bend as A
import ./SharedSize.bend as S
import ./SizesDraw.bend as D
import ./SizesLists.bend as Li

# Written by explore/sizes/pieces.py. Each {==} goes through some of the ways to stand the smelters.

def seen_7_38_2x19_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 1n}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_1_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{0n, 1n}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_1_all_2_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Next{0n, 1n}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_1_all_2_all_2_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), 1n), D.Next{0n, 3n}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_1_all_2_all_2_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), 1n), D.Rest{3n}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_1_all_2_all_2_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), 1n), D.Rest{0n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), 1n), 3n, 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_1_all_2_all_2_all_2_all_1(), seen_7_38_2x19_p_1_all_2_all_2_all_2_all_rest())

def seen_7_38_2x19_p_1_all_2_all_2_all_2() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Next{1n, 1n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_one(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), 1n, 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_1_all_2_all_2_all_2_all())

def seen_7_38_2x19_p_1_all_2_all_2_all_3() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Next{Nat.add(1n, 1n), 2n}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_1_all_2_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Rest{Nat.add(Nat.add(1n, 1n), 2n)}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_1_all_2_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Rest{0n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), Nat.add(Nat.add(1n, 1n), 2n), 2n, 19n, 7n, True{}, Nil{}, D.path_add(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), Nat.add(1n, 1n), 2n, 2n, 19n, 7n, True{}, Nil{}, D.path_add(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), 1n, 1n, 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_1_all_2_all_2_all_1(), seen_7_38_2x19_p_1_all_2_all_2_all_2()), seen_7_38_2x19_p_1_all_2_all_2_all_3()), seen_7_38_2x19_p_1_all_2_all_2_all_rest())

def seen_7_38_2x19_p_1_all_2_all_2() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{1n, 1n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_one(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n, 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_1_all_2_all_2_all())

def seen_7_38_2x19_p_1_all_2_all_3_all_1() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), Nat.add(1n, 1n)), D.Next{0n, 3n}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_1_all_2_all_3_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), Nat.add(1n, 1n)), D.Rest{3n}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_1_all_2_all_3_all() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), Nat.add(1n, 1n)), D.Rest{0n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), Nat.add(1n, 1n)), 3n, 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_1_all_2_all_3_all_1(), seen_7_38_2x19_p_1_all_2_all_3_all_rest())

def seen_7_38_2x19_p_1_all_2_all_3() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{Nat.add(1n, 1n), 1n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_one(D.snoc(D.snoc(Nil{}, 0n), 1n), Nat.add(1n, 1n), 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_1_all_2_all_3_all())

def seen_7_38_2x19_p_1_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{Nat.add(Nat.add(1n, 1n), 1n)}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_1_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{0n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(D.snoc(Nil{}, 0n), 1n), Nat.add(Nat.add(1n, 1n), 1n), 2n, 19n, 7n, True{}, Nil{}, D.path_add(D.snoc(D.snoc(Nil{}, 0n), 1n), Nat.add(1n, 1n), 1n, 2n, 19n, 7n, True{}, Nil{}, D.path_add(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n, 1n, 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_1_all_2_all_1(), seen_7_38_2x19_p_1_all_2_all_2()), seen_7_38_2x19_p_1_all_2_all_3()), seen_7_38_2x19_p_1_all_2_all_rest())

def seen_7_38_2x19_p_1_all_2() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{1n, 1n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_one(D.snoc(Nil{}, 0n), 1n, 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_1_all_2_all())

def seen_7_38_2x19_p_1_all_3_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), D.Next{0n, 1n}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_1_all_3_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), 1n), D.Next{0n, 3n}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_1_all_3_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), 1n), D.Rest{3n}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_1_all_3_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), 1n), D.Rest{0n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), 1n), 3n, 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_1_all_3_all_2_all_1(), seen_7_38_2x19_p_1_all_3_all_2_all_rest())

def seen_7_38_2x19_p_1_all_3_all_2() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), D.Next{1n, 1n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_one(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), 1n, 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_1_all_3_all_2_all())

def seen_7_38_2x19_p_1_all_3_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), D.Rest{Nat.add(1n, 1n)}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_1_all_3_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), D.Rest{0n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), Nat.add(1n, 1n), 2n, 19n, 7n, True{}, Nil{}, D.path_add(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), 1n, 1n, 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_1_all_3_all_1(), seen_7_38_2x19_p_1_all_3_all_2()), seen_7_38_2x19_p_1_all_3_all_rest())

def seen_7_38_2x19_p_1_all_3() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{Nat.add(1n, 1n), 1n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_one(D.snoc(Nil{}, 0n), Nat.add(1n, 1n), 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_1_all_3_all())

def seen_7_38_2x19_p_1_all_4() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{Nat.add(Nat.add(1n, 1n), 1n), 1n}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{Nat.add(Nat.add(Nat.add(1n, 1n), 1n), 1n)}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(Nil{}, 0n), Nat.add(Nat.add(Nat.add(1n, 1n), 1n), 1n), 2n, 19n, 7n, True{}, Nil{}, D.path_add(D.snoc(Nil{}, 0n), Nat.add(Nat.add(1n, 1n), 1n), 1n, 2n, 19n, 7n, True{}, Nil{}, D.path_add(D.snoc(Nil{}, 0n), Nat.add(1n, 1n), 1n, 2n, 19n, 7n, True{}, Nil{}, D.path_add(D.snoc(Nil{}, 0n), 1n, 1n, 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_1_all_1(), seen_7_38_2x19_p_1_all_2()), seen_7_38_2x19_p_1_all_3()), seen_7_38_2x19_p_1_all_4()), seen_7_38_2x19_p_1_all_rest())

def seen_7_38_2x19_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_one(Nil{}, 0n, 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_1_all())

def seen_7_38_2x19_p_2_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Next{0n, 1n}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_2_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 1n), 1n), D.Next{0n, 1n}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_2_all_2_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 1n), 1n), 1n), D.Next{0n, 3n}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_2_all_2_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 1n), 1n), 1n), D.Rest{3n}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_2_all_2_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 1n), 1n), 1n), D.Rest{0n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(D.snoc(D.snoc(Nil{}, 1n), 1n), 1n), 3n, 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_2_all_2_all_2_all_1(), seen_7_38_2x19_p_2_all_2_all_2_all_rest())

def seen_7_38_2x19_p_2_all_2_all_2() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 1n), 1n), D.Next{1n, 1n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_one(D.snoc(D.snoc(Nil{}, 1n), 1n), 1n, 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_2_all_2_all_2_all())

def seen_7_38_2x19_p_2_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 1n), 1n), D.Rest{Nat.add(1n, 1n)}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_2_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 1n), 1n), D.Rest{0n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(D.snoc(Nil{}, 1n), 1n), Nat.add(1n, 1n), 2n, 19n, 7n, True{}, Nil{}, D.path_add(D.snoc(D.snoc(Nil{}, 1n), 1n), 1n, 1n, 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_2_all_2_all_1(), seen_7_38_2x19_p_2_all_2_all_2()), seen_7_38_2x19_p_2_all_2_all_rest())

def seen_7_38_2x19_p_2_all_2() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Next{1n, 1n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_one(D.snoc(Nil{}, 1n), 1n, 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_2_all_2_all())

def seen_7_38_2x19_p_2_all_3() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Next{Nat.add(1n, 1n), 1n}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_2_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Rest{Nat.add(Nat.add(1n, 1n), 1n)}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_2_all() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Rest{0n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(Nil{}, 1n), Nat.add(Nat.add(1n, 1n), 1n), 2n, 19n, 7n, True{}, Nil{}, D.path_add(D.snoc(Nil{}, 1n), Nat.add(1n, 1n), 1n, 2n, 19n, 7n, True{}, Nil{}, D.path_add(D.snoc(Nil{}, 1n), 1n, 1n, 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_2_all_1(), seen_7_38_2x19_p_2_all_2()), seen_7_38_2x19_p_2_all_3()), seen_7_38_2x19_p_2_all_rest())

def seen_7_38_2x19_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 1n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_one(Nil{}, 1n, 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_2_all())

def seen_7_38_2x19_p_3_all_1() -> D.Yes(D.path(D.snoc(Nil{}, Nat.add(1n, 1n)), D.Next{0n, 2n}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_3_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, Nat.add(1n, 1n)), D.Rest{2n}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p_3_all() -> D.Yes(D.path(D.snoc(Nil{}, Nat.add(1n, 1n)), D.Rest{0n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(Nil{}, Nat.add(1n, 1n)), 2n, 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_3_all_1(), seen_7_38_2x19_p_3_all_rest())

def seen_7_38_2x19_p_3() -> D.Yes(D.path(Nil{}, D.Next{Nat.add(1n, 1n), 1n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_one(Nil{}, Nat.add(1n, 1n), 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_3_all())

def seen_7_38_2x19_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(Nat.add(1n, 1n), 1n)}, 2n, 19n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_2x19_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 2n, 19n, 7n, True{}, Nil{})):
  D.path_join(Nil{}, Nat.add(Nat.add(1n, 1n), 1n), 2n, 19n, 7n, True{}, Nil{}, D.path_add(Nil{}, Nat.add(1n, 1n), 1n, 2n, 19n, 7n, True{}, Nil{}, D.path_add(Nil{}, 1n, 1n, 2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p_1(), seen_7_38_2x19_p_2()), seen_7_38_2x19_p_3()), seen_7_38_2x19_p_rest())

def seen_7_38_2x19() -> D.Yes(D.box_scan(2n, 19n, 7n, True{}, Nil{})):
  D.path_box(2n, 19n, 7n, True{}, Nil{}, seen_7_38_2x19_p())

def seen_7_38_19x2_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 1n}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_1_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{0n, 1n}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_1_all_2_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Next{0n, 1n}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_1_all_2_all_2_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), 1n), D.Next{0n, 3n}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_1_all_2_all_2_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), 1n), D.Rest{3n}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_1_all_2_all_2_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), 1n), D.Rest{0n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), 1n), 3n, 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_1_all_2_all_2_all_2_all_1(), seen_7_38_19x2_p_1_all_2_all_2_all_2_all_rest())

def seen_7_38_19x2_p_1_all_2_all_2_all_2() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Next{1n, 1n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_one(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), 1n, 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_1_all_2_all_2_all_2_all())

def seen_7_38_19x2_p_1_all_2_all_2_all_3() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Next{Nat.add(1n, 1n), 2n}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_1_all_2_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Rest{Nat.add(Nat.add(1n, 1n), 2n)}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_1_all_2_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Rest{0n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), Nat.add(Nat.add(1n, 1n), 2n), 19n, 2n, 7n, True{}, Nil{}, D.path_add(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), Nat.add(1n, 1n), 2n, 19n, 2n, 7n, True{}, Nil{}, D.path_add(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), 1n, 1n, 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_1_all_2_all_2_all_1(), seen_7_38_19x2_p_1_all_2_all_2_all_2()), seen_7_38_19x2_p_1_all_2_all_2_all_3()), seen_7_38_19x2_p_1_all_2_all_2_all_rest())

def seen_7_38_19x2_p_1_all_2_all_2() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{1n, 1n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_one(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n, 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_1_all_2_all_2_all())

def seen_7_38_19x2_p_1_all_2_all_3_all_1() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), Nat.add(1n, 1n)), D.Next{0n, 3n}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_1_all_2_all_3_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), Nat.add(1n, 1n)), D.Rest{3n}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_1_all_2_all_3_all() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), Nat.add(1n, 1n)), D.Rest{0n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), Nat.add(1n, 1n)), 3n, 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_1_all_2_all_3_all_1(), seen_7_38_19x2_p_1_all_2_all_3_all_rest())

def seen_7_38_19x2_p_1_all_2_all_3() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{Nat.add(1n, 1n), 1n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_one(D.snoc(D.snoc(Nil{}, 0n), 1n), Nat.add(1n, 1n), 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_1_all_2_all_3_all())

def seen_7_38_19x2_p_1_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{Nat.add(Nat.add(1n, 1n), 1n)}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_1_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{0n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(D.snoc(Nil{}, 0n), 1n), Nat.add(Nat.add(1n, 1n), 1n), 19n, 2n, 7n, True{}, Nil{}, D.path_add(D.snoc(D.snoc(Nil{}, 0n), 1n), Nat.add(1n, 1n), 1n, 19n, 2n, 7n, True{}, Nil{}, D.path_add(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n, 1n, 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_1_all_2_all_1(), seen_7_38_19x2_p_1_all_2_all_2()), seen_7_38_19x2_p_1_all_2_all_3()), seen_7_38_19x2_p_1_all_2_all_rest())

def seen_7_38_19x2_p_1_all_2() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{1n, 1n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_one(D.snoc(Nil{}, 0n), 1n, 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_1_all_2_all())

def seen_7_38_19x2_p_1_all_3_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), D.Next{0n, 1n}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_1_all_3_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), 1n), D.Next{0n, 3n}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_1_all_3_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), 1n), D.Rest{3n}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_1_all_3_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), 1n), D.Rest{0n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), 1n), 3n, 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_1_all_3_all_2_all_1(), seen_7_38_19x2_p_1_all_3_all_2_all_rest())

def seen_7_38_19x2_p_1_all_3_all_2() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), D.Next{1n, 1n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_one(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), 1n, 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_1_all_3_all_2_all())

def seen_7_38_19x2_p_1_all_3_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), D.Rest{Nat.add(1n, 1n)}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_1_all_3_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), D.Rest{0n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), Nat.add(1n, 1n), 19n, 2n, 7n, True{}, Nil{}, D.path_add(D.snoc(D.snoc(Nil{}, 0n), Nat.add(1n, 1n)), 1n, 1n, 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_1_all_3_all_1(), seen_7_38_19x2_p_1_all_3_all_2()), seen_7_38_19x2_p_1_all_3_all_rest())

def seen_7_38_19x2_p_1_all_3() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{Nat.add(1n, 1n), 1n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_one(D.snoc(Nil{}, 0n), Nat.add(1n, 1n), 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_1_all_3_all())

def seen_7_38_19x2_p_1_all_4() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{Nat.add(Nat.add(1n, 1n), 1n), 1n}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{Nat.add(Nat.add(Nat.add(1n, 1n), 1n), 1n)}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(Nil{}, 0n), Nat.add(Nat.add(Nat.add(1n, 1n), 1n), 1n), 19n, 2n, 7n, True{}, Nil{}, D.path_add(D.snoc(Nil{}, 0n), Nat.add(Nat.add(1n, 1n), 1n), 1n, 19n, 2n, 7n, True{}, Nil{}, D.path_add(D.snoc(Nil{}, 0n), Nat.add(1n, 1n), 1n, 19n, 2n, 7n, True{}, Nil{}, D.path_add(D.snoc(Nil{}, 0n), 1n, 1n, 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_1_all_1(), seen_7_38_19x2_p_1_all_2()), seen_7_38_19x2_p_1_all_3()), seen_7_38_19x2_p_1_all_4()), seen_7_38_19x2_p_1_all_rest())

def seen_7_38_19x2_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_one(Nil{}, 0n, 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_1_all())

def seen_7_38_19x2_p_2_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Next{0n, 1n}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_2_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 1n), 1n), D.Next{0n, 1n}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_2_all_2_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 1n), 1n), 1n), D.Next{0n, 3n}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_2_all_2_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 1n), 1n), 1n), D.Rest{3n}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_2_all_2_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 1n), 1n), 1n), D.Rest{0n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(D.snoc(D.snoc(Nil{}, 1n), 1n), 1n), 3n, 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_2_all_2_all_2_all_1(), seen_7_38_19x2_p_2_all_2_all_2_all_rest())

def seen_7_38_19x2_p_2_all_2_all_2() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 1n), 1n), D.Next{1n, 1n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_one(D.snoc(D.snoc(Nil{}, 1n), 1n), 1n, 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_2_all_2_all_2_all())

def seen_7_38_19x2_p_2_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 1n), 1n), D.Rest{Nat.add(1n, 1n)}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_2_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 1n), 1n), D.Rest{0n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(D.snoc(Nil{}, 1n), 1n), Nat.add(1n, 1n), 19n, 2n, 7n, True{}, Nil{}, D.path_add(D.snoc(D.snoc(Nil{}, 1n), 1n), 1n, 1n, 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_2_all_2_all_1(), seen_7_38_19x2_p_2_all_2_all_2()), seen_7_38_19x2_p_2_all_2_all_rest())

def seen_7_38_19x2_p_2_all_2() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Next{1n, 1n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_one(D.snoc(Nil{}, 1n), 1n, 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_2_all_2_all())

def seen_7_38_19x2_p_2_all_3() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Next{Nat.add(1n, 1n), 1n}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_2_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Rest{Nat.add(Nat.add(1n, 1n), 1n)}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_2_all() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Rest{0n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(Nil{}, 1n), Nat.add(Nat.add(1n, 1n), 1n), 19n, 2n, 7n, True{}, Nil{}, D.path_add(D.snoc(Nil{}, 1n), Nat.add(1n, 1n), 1n, 19n, 2n, 7n, True{}, Nil{}, D.path_add(D.snoc(Nil{}, 1n), 1n, 1n, 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_2_all_1(), seen_7_38_19x2_p_2_all_2()), seen_7_38_19x2_p_2_all_3()), seen_7_38_19x2_p_2_all_rest())

def seen_7_38_19x2_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 1n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_one(Nil{}, 1n, 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_2_all())

def seen_7_38_19x2_p_3_all_1() -> D.Yes(D.path(D.snoc(Nil{}, Nat.add(1n, 1n)), D.Next{0n, 2n}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_3_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, Nat.add(1n, 1n)), D.Rest{2n}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p_3_all() -> D.Yes(D.path(D.snoc(Nil{}, Nat.add(1n, 1n)), D.Rest{0n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(Nil{}, Nat.add(1n, 1n)), 2n, 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_3_all_1(), seen_7_38_19x2_p_3_all_rest())

def seen_7_38_19x2_p_3() -> D.Yes(D.path(Nil{}, D.Next{Nat.add(1n, 1n), 1n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_one(Nil{}, Nat.add(1n, 1n), 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_3_all())

def seen_7_38_19x2_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(Nat.add(1n, 1n), 1n)}, 19n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_19x2_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 19n, 2n, 7n, True{}, Nil{})):
  D.path_join(Nil{}, Nat.add(Nat.add(1n, 1n), 1n), 19n, 2n, 7n, True{}, Nil{}, D.path_add(Nil{}, Nat.add(1n, 1n), 1n, 19n, 2n, 7n, True{}, Nil{}, D.path_add(Nil{}, 1n, 1n, 19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p_1(), seen_7_38_19x2_p_2()), seen_7_38_19x2_p_3()), seen_7_38_19x2_p_rest())

def seen_7_38_19x2() -> D.Yes(D.box_scan(19n, 2n, 7n, True{}, Nil{})):
  D.path_box(19n, 2n, 7n, True{}, Nil{}, seen_7_38_19x2_p())

def seen_7_38_3x13_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 3n, 13n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_3x13_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 1n}, 3n, 13n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_3x13_p_3() -> D.Yes(D.path(Nil{}, D.Next{Nat.add(1n, 1n), 5n}, 3n, 13n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_3x13_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(Nat.add(1n, 1n), 5n)}, 3n, 13n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_3x13_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 3n, 13n, 7n, True{}, Nil{})):
  D.path_join(Nil{}, Nat.add(Nat.add(1n, 1n), 5n), 3n, 13n, 7n, True{}, Nil{}, D.path_add(Nil{}, Nat.add(1n, 1n), 5n, 3n, 13n, 7n, True{}, Nil{}, D.path_add(Nil{}, 1n, 1n, 3n, 13n, 7n, True{}, Nil{}, seen_7_38_3x13_p_1(), seen_7_38_3x13_p_2()), seen_7_38_3x13_p_3()), seen_7_38_3x13_p_rest())

def seen_7_38_3x13() -> D.Yes(D.box_scan(3n, 13n, 7n, True{}, Nil{})):
  D.path_box(3n, 13n, 7n, True{}, Nil{}, seen_7_38_3x13_p())

def seen_7_38_13x3_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 6n}, 13n, 3n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_13x3_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{6n}, 13n, 3n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_13x3_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 13n, 3n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(Nil{}, 0n), 6n, 13n, 3n, 7n, True{}, Nil{}, seen_7_38_13x3_p_1_all_1(), seen_7_38_13x3_p_1_all_rest())

def seen_7_38_13x3_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 13n, 3n, 7n, True{}, Nil{})):
  D.path_one(Nil{}, 0n, 13n, 3n, 7n, True{}, Nil{}, seen_7_38_13x3_p_1_all())

def seen_7_38_13x3_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 1n}, 13n, 3n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_13x3_p_3() -> D.Yes(D.path(Nil{}, D.Next{Nat.add(1n, 1n), 1n}, 13n, 3n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_13x3_p_4() -> D.Yes(D.path(Nil{}, D.Next{Nat.add(Nat.add(1n, 1n), 1n), 2n}, 13n, 3n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_13x3_p_5() -> D.Yes(D.path(Nil{}, D.Next{Nat.add(Nat.add(Nat.add(1n, 1n), 1n), 2n), 4n}, 13n, 3n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_13x3_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(Nat.add(Nat.add(Nat.add(1n, 1n), 1n), 2n), 4n)}, 13n, 3n, 7n, True{}, Nil{})):
  {==}

def seen_7_38_13x3_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 13n, 3n, 7n, True{}, Nil{})):
  D.path_join(Nil{}, Nat.add(Nat.add(Nat.add(Nat.add(1n, 1n), 1n), 2n), 4n), 13n, 3n, 7n, True{}, Nil{}, D.path_add(Nil{}, Nat.add(Nat.add(Nat.add(1n, 1n), 1n), 2n), 4n, 13n, 3n, 7n, True{}, Nil{}, D.path_add(Nil{}, Nat.add(Nat.add(1n, 1n), 1n), 2n, 13n, 3n, 7n, True{}, Nil{}, D.path_add(Nil{}, Nat.add(1n, 1n), 1n, 13n, 3n, 7n, True{}, Nil{}, D.path_add(Nil{}, 1n, 1n, 13n, 3n, 7n, True{}, Nil{}, seen_7_38_13x3_p_1(), seen_7_38_13x3_p_2()), seen_7_38_13x3_p_3()), seen_7_38_13x3_p_4()), seen_7_38_13x3_p_5()), seen_7_38_13x3_p_rest())

def seen_7_38_13x3() -> D.Yes(D.box_scan(13n, 3n, 7n, True{}, Nil{})):
  D.path_box(13n, 3n, 7n, True{}, Nil{}, seen_7_38_13x3_p())

def seen_7_38_cover() -> D.Yes(D.covered(S.cells(19n, 19n), [37n, 38n, 39n], [S.Cell{2n, 19n}, S.Cell{19n, 2n}, S.Cell{3n, 13n}, S.Cell{13n, 3n}])):
  {==}

def seen_7_38() -> D.Clean(19n, 7n, True{}, [37n, 38n, 39n], Nil{}):
  D.clean_from(19n, 7n, True{}, [37n, 38n, 39n], Nil{}, [S.Cell{2n, 19n}, S.Cell{19n, 2n}, S.Cell{3n, 13n}, S.Cell{13n, 3n}], seen_7_38_cover(),
    D.add_box(2n, 19n, [S.Cell{19n, 2n}, S.Cell{3n, 13n}, S.Cell{13n, 3n}], 7n, True{}, Nil{}, seen_7_38_2x19(),
    D.add_box(19n, 2n, [S.Cell{3n, 13n}, S.Cell{13n, 3n}], 7n, True{}, Nil{}, seen_7_38_19x2(),
    D.add_box(3n, 13n, [S.Cell{13n, 3n}], 7n, True{}, Nil{}, seen_7_38_3x13(),
    D.add_box(13n, 3n, Nil{}, 7n, True{}, Nil{}, seen_7_38_13x3(),
    {==})))))

def more_7_38_2x19_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 1n}, 2n, 19n, 8n, False{}, Nil{})):
  {==}

def more_7_38_2x19_p_1_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{0n, 2n}, 2n, 19n, 8n, False{}, Nil{})):
  {==}

def more_7_38_2x19_p_1_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{2n}, 2n, 19n, 8n, False{}, Nil{})):
  {==}

def more_7_38_2x19_p_1_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{0n}, 2n, 19n, 8n, False{}, Nil{})):
  D.path_join(D.snoc(D.snoc(Nil{}, 0n), 1n), 2n, 2n, 19n, 8n, False{}, Nil{}, more_7_38_2x19_p_1_all_2_all_1(), more_7_38_2x19_p_1_all_2_all_rest())

def more_7_38_2x19_p_1_all_2() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{1n, 1n}, 2n, 19n, 8n, False{}, Nil{})):
  D.path_one(D.snoc(Nil{}, 0n), 1n, 2n, 19n, 8n, False{}, Nil{}, more_7_38_2x19_p_1_all_2_all())

def more_7_38_2x19_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{Nat.add(1n, 1n)}, 2n, 19n, 8n, False{}, Nil{})):
  {==}

def more_7_38_2x19_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 2n, 19n, 8n, False{}, Nil{})):
  D.path_join(D.snoc(Nil{}, 0n), Nat.add(1n, 1n), 2n, 19n, 8n, False{}, Nil{}, D.path_add(D.snoc(Nil{}, 0n), 1n, 1n, 2n, 19n, 8n, False{}, Nil{}, more_7_38_2x19_p_1_all_1(), more_7_38_2x19_p_1_all_2()), more_7_38_2x19_p_1_all_rest())

def more_7_38_2x19_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 2n, 19n, 8n, False{}, Nil{})):
  D.path_one(Nil{}, 0n, 2n, 19n, 8n, False{}, Nil{}, more_7_38_2x19_p_1_all())

def more_7_38_2x19_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 1n}, 2n, 19n, 8n, False{}, Nil{})):
  {==}

def more_7_38_2x19_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(1n, 1n)}, 2n, 19n, 8n, False{}, Nil{})):
  {==}

def more_7_38_2x19_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 2n, 19n, 8n, False{}, Nil{})):
  D.path_join(Nil{}, Nat.add(1n, 1n), 2n, 19n, 8n, False{}, Nil{}, D.path_add(Nil{}, 1n, 1n, 2n, 19n, 8n, False{}, Nil{}, more_7_38_2x19_p_1(), more_7_38_2x19_p_2()), more_7_38_2x19_p_rest())

def more_7_38_2x19() -> D.Yes(D.box_scan(2n, 19n, 8n, False{}, Nil{})):
  D.path_box(2n, 19n, 8n, False{}, Nil{}, more_7_38_2x19_p())

def more_7_38_19x2_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 1n}, 19n, 2n, 8n, False{}, Nil{})):
  {==}

def more_7_38_19x2_p_1_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{0n, 2n}, 19n, 2n, 8n, False{}, Nil{})):
  {==}

def more_7_38_19x2_p_1_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{2n}, 19n, 2n, 8n, False{}, Nil{})):
  {==}

def more_7_38_19x2_p_1_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{0n}, 19n, 2n, 8n, False{}, Nil{})):
  D.path_join(D.snoc(D.snoc(Nil{}, 0n), 1n), 2n, 19n, 2n, 8n, False{}, Nil{}, more_7_38_19x2_p_1_all_2_all_1(), more_7_38_19x2_p_1_all_2_all_rest())

def more_7_38_19x2_p_1_all_2() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{1n, 1n}, 19n, 2n, 8n, False{}, Nil{})):
  D.path_one(D.snoc(Nil{}, 0n), 1n, 19n, 2n, 8n, False{}, Nil{}, more_7_38_19x2_p_1_all_2_all())

def more_7_38_19x2_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{Nat.add(1n, 1n)}, 19n, 2n, 8n, False{}, Nil{})):
  {==}

def more_7_38_19x2_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 19n, 2n, 8n, False{}, Nil{})):
  D.path_join(D.snoc(Nil{}, 0n), Nat.add(1n, 1n), 19n, 2n, 8n, False{}, Nil{}, D.path_add(D.snoc(Nil{}, 0n), 1n, 1n, 19n, 2n, 8n, False{}, Nil{}, more_7_38_19x2_p_1_all_1(), more_7_38_19x2_p_1_all_2()), more_7_38_19x2_p_1_all_rest())

def more_7_38_19x2_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 19n, 2n, 8n, False{}, Nil{})):
  D.path_one(Nil{}, 0n, 19n, 2n, 8n, False{}, Nil{}, more_7_38_19x2_p_1_all())

def more_7_38_19x2_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 1n}, 19n, 2n, 8n, False{}, Nil{})):
  {==}

def more_7_38_19x2_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(1n, 1n)}, 19n, 2n, 8n, False{}, Nil{})):
  {==}

def more_7_38_19x2_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 19n, 2n, 8n, False{}, Nil{})):
  D.path_join(Nil{}, Nat.add(1n, 1n), 19n, 2n, 8n, False{}, Nil{}, D.path_add(Nil{}, 1n, 1n, 19n, 2n, 8n, False{}, Nil{}, more_7_38_19x2_p_1(), more_7_38_19x2_p_2()), more_7_38_19x2_p_rest())

def more_7_38_19x2() -> D.Yes(D.box_scan(19n, 2n, 8n, False{}, Nil{})):
  D.path_box(19n, 2n, 8n, False{}, Nil{}, more_7_38_19x2_p())

def more_7_38_3x13_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 2n}, 3n, 13n, 8n, False{}, Nil{})):
  {==}

def more_7_38_3x13_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{2n}, 3n, 13n, 8n, False{}, Nil{})):
  {==}

def more_7_38_3x13_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 3n, 13n, 8n, False{}, Nil{})):
  D.path_join(Nil{}, 2n, 3n, 13n, 8n, False{}, Nil{}, more_7_38_3x13_p_1(), more_7_38_3x13_p_rest())

def more_7_38_3x13() -> D.Yes(D.box_scan(3n, 13n, 8n, False{}, Nil{})):
  D.path_box(3n, 13n, 8n, False{}, Nil{}, more_7_38_3x13_p())

def more_7_38_13x3_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 10n}, 13n, 3n, 8n, False{}, Nil{})):
  {==}

def more_7_38_13x3_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{10n}, 13n, 3n, 8n, False{}, Nil{})):
  {==}

def more_7_38_13x3_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 13n, 3n, 8n, False{}, Nil{})):
  D.path_join(D.snoc(Nil{}, 0n), 10n, 13n, 3n, 8n, False{}, Nil{}, more_7_38_13x3_p_1_all_1(), more_7_38_13x3_p_1_all_rest())

def more_7_38_13x3_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 13n, 3n, 8n, False{}, Nil{})):
  D.path_one(Nil{}, 0n, 13n, 3n, 8n, False{}, Nil{}, more_7_38_13x3_p_1_all())

def more_7_38_13x3_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 2n}, 13n, 3n, 8n, False{}, Nil{})):
  {==}

def more_7_38_13x3_p_3() -> D.Yes(D.path(Nil{}, D.Next{Nat.add(1n, 2n), 3n}, 13n, 3n, 8n, False{}, Nil{})):
  {==}

def more_7_38_13x3_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(Nat.add(1n, 2n), 3n)}, 13n, 3n, 8n, False{}, Nil{})):
  {==}

def more_7_38_13x3_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 13n, 3n, 8n, False{}, Nil{})):
  D.path_join(Nil{}, Nat.add(Nat.add(1n, 2n), 3n), 13n, 3n, 8n, False{}, Nil{}, D.path_add(Nil{}, Nat.add(1n, 2n), 3n, 13n, 3n, 8n, False{}, Nil{}, D.path_add(Nil{}, 1n, 2n, 13n, 3n, 8n, False{}, Nil{}, more_7_38_13x3_p_1(), more_7_38_13x3_p_2()), more_7_38_13x3_p_3()), more_7_38_13x3_p_rest())

def more_7_38_13x3() -> D.Yes(D.box_scan(13n, 3n, 8n, False{}, Nil{})):
  D.path_box(13n, 3n, 8n, False{}, Nil{}, more_7_38_13x3_p())

def more_7_38_cover() -> D.Yes(D.covered(S.cells(19n, 19n), [37n, 38n, 39n], [S.Cell{2n, 19n}, S.Cell{19n, 2n}, S.Cell{3n, 13n}, S.Cell{13n, 3n}])):
  {==}

def more_7_38() -> D.Clean(19n, 8n, False{}, [37n, 38n, 39n], Nil{}):
  D.clean_from(19n, 8n, False{}, [37n, 38n, 39n], Nil{}, [S.Cell{2n, 19n}, S.Cell{19n, 2n}, S.Cell{3n, 13n}, S.Cell{13n, 3n}], more_7_38_cover(),
    D.add_box(2n, 19n, [S.Cell{19n, 2n}, S.Cell{3n, 13n}, S.Cell{13n, 3n}], 8n, False{}, Nil{}, more_7_38_2x19(),
    D.add_box(19n, 2n, [S.Cell{3n, 13n}, S.Cell{13n, 3n}], 8n, False{}, Nil{}, more_7_38_19x2(),
    D.add_box(3n, 13n, [S.Cell{13n, 3n}], 8n, False{}, Nil{}, more_7_38_3x13(),
    D.add_box(13n, 3n, Nil{}, 8n, False{}, Nil{}, more_7_38_13x3(),
    {==})))))
