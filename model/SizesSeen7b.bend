import Base
import ./Arith.bend as A
import ./SharedSize.bend as S
import ./SizesDraw.bend as D
import ./SizesLists.bend as Li

# Written by explore/sizes/pieces.py. Each {==} goes through some of the ways to stand the smelters.

def seen_7_36_2x18_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 1n}, 2n, 18n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_2x18_p_1_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{0n, 1n}, 2n, 18n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_2x18_p_1_all_2_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Next{0n, 3n}, 2n, 18n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_2x18_p_1_all_2_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Rest{3n}, 2n, 18n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_2x18_p_1_all_2_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Rest{0n}, 2n, 18n, 7n, True{}, Li.left_36())):
  D.path_join(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), 3n, 2n, 18n, 7n, True{}, Li.left_36(), seen_7_36_2x18_p_1_all_2_all_2_all_1(), seen_7_36_2x18_p_1_all_2_all_2_all_rest())

def seen_7_36_2x18_p_1_all_2_all_2() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{1n, 1n}, 2n, 18n, 7n, True{}, Li.left_36())):
  D.path_one(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n, 2n, 18n, 7n, True{}, Li.left_36(), seen_7_36_2x18_p_1_all_2_all_2_all())

def seen_7_36_2x18_p_1_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{Nat.add(1n, 1n)}, 2n, 18n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_2x18_p_1_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{0n}, 2n, 18n, 7n, True{}, Li.left_36())):
  D.path_join(D.snoc(D.snoc(Nil{}, 0n), 1n), Nat.add(1n, 1n), 2n, 18n, 7n, True{}, Li.left_36(), D.path_add(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n, 1n, 2n, 18n, 7n, True{}, Li.left_36(), seen_7_36_2x18_p_1_all_2_all_1(), seen_7_36_2x18_p_1_all_2_all_2()), seen_7_36_2x18_p_1_all_2_all_rest())

def seen_7_36_2x18_p_1_all_2() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{1n, 1n}, 2n, 18n, 7n, True{}, Li.left_36())):
  D.path_one(D.snoc(Nil{}, 0n), 1n, 2n, 18n, 7n, True{}, Li.left_36(), seen_7_36_2x18_p_1_all_2_all())

def seen_7_36_2x18_p_1_all_3() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{Nat.add(1n, 1n), 1n}, 2n, 18n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_2x18_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{Nat.add(Nat.add(1n, 1n), 1n)}, 2n, 18n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_2x18_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 2n, 18n, 7n, True{}, Li.left_36())):
  D.path_join(D.snoc(Nil{}, 0n), Nat.add(Nat.add(1n, 1n), 1n), 2n, 18n, 7n, True{}, Li.left_36(), D.path_add(D.snoc(Nil{}, 0n), Nat.add(1n, 1n), 1n, 2n, 18n, 7n, True{}, Li.left_36(), D.path_add(D.snoc(Nil{}, 0n), 1n, 1n, 2n, 18n, 7n, True{}, Li.left_36(), seen_7_36_2x18_p_1_all_1(), seen_7_36_2x18_p_1_all_2()), seen_7_36_2x18_p_1_all_3()), seen_7_36_2x18_p_1_all_rest())

def seen_7_36_2x18_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 2n, 18n, 7n, True{}, Li.left_36())):
  D.path_one(Nil{}, 0n, 2n, 18n, 7n, True{}, Li.left_36(), seen_7_36_2x18_p_1_all())

def seen_7_36_2x18_p_2_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Next{0n, 2n}, 2n, 18n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_2x18_p_2_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Rest{2n}, 2n, 18n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_2x18_p_2_all() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Rest{0n}, 2n, 18n, 7n, True{}, Li.left_36())):
  D.path_join(D.snoc(Nil{}, 1n), 2n, 2n, 18n, 7n, True{}, Li.left_36(), seen_7_36_2x18_p_2_all_1(), seen_7_36_2x18_p_2_all_rest())

def seen_7_36_2x18_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 1n}, 2n, 18n, 7n, True{}, Li.left_36())):
  D.path_one(Nil{}, 1n, 2n, 18n, 7n, True{}, Li.left_36(), seen_7_36_2x18_p_2_all())

def seen_7_36_2x18_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(1n, 1n)}, 2n, 18n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_2x18_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 2n, 18n, 7n, True{}, Li.left_36())):
  D.path_join(Nil{}, Nat.add(1n, 1n), 2n, 18n, 7n, True{}, Li.left_36(), D.path_add(Nil{}, 1n, 1n, 2n, 18n, 7n, True{}, Li.left_36(), seen_7_36_2x18_p_1(), seen_7_36_2x18_p_2()), seen_7_36_2x18_p_rest())

def seen_7_36_2x18() -> D.Yes(D.box_scan(2n, 18n, 7n, True{}, Li.left_36())):
  D.path_box(2n, 18n, 7n, True{}, Li.left_36(), seen_7_36_2x18_p())

def seen_7_36_3x12_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 5n}, 3n, 12n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_3x12_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{5n}, 3n, 12n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_3x12_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 3n, 12n, 7n, True{}, Li.left_36())):
  D.path_join(Nil{}, 5n, 3n, 12n, 7n, True{}, Li.left_36(), seen_7_36_3x12_p_1(), seen_7_36_3x12_p_rest())

def seen_7_36_3x12() -> D.Yes(D.box_scan(3n, 12n, 7n, True{}, Li.left_36())):
  D.path_box(3n, 12n, 7n, True{}, Li.left_36(), seen_7_36_3x12_p())

def seen_7_36_4x9_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 1n}, 4n, 9n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_4x9_p_1_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{0n, 4n}, 4n, 9n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_4x9_p_1_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{4n}, 4n, 9n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_4x9_p_1_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{0n}, 4n, 9n, 7n, True{}, Li.left_36())):
  D.path_join(D.snoc(D.snoc(Nil{}, 0n), 1n), 4n, 4n, 9n, 7n, True{}, Li.left_36(), seen_7_36_4x9_p_1_all_2_all_1(), seen_7_36_4x9_p_1_all_2_all_rest())

def seen_7_36_4x9_p_1_all_2() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{1n, 1n}, 4n, 9n, 7n, True{}, Li.left_36())):
  D.path_one(D.snoc(Nil{}, 0n), 1n, 4n, 9n, 7n, True{}, Li.left_36(), seen_7_36_4x9_p_1_all_2_all())

def seen_7_36_4x9_p_1_all_3() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{Nat.add(1n, 1n), 3n}, 4n, 9n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_4x9_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{Nat.add(Nat.add(1n, 1n), 3n)}, 4n, 9n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_4x9_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 4n, 9n, 7n, True{}, Li.left_36())):
  D.path_join(D.snoc(Nil{}, 0n), Nat.add(Nat.add(1n, 1n), 3n), 4n, 9n, 7n, True{}, Li.left_36(), D.path_add(D.snoc(Nil{}, 0n), Nat.add(1n, 1n), 3n, 4n, 9n, 7n, True{}, Li.left_36(), D.path_add(D.snoc(Nil{}, 0n), 1n, 1n, 4n, 9n, 7n, True{}, Li.left_36(), seen_7_36_4x9_p_1_all_1(), seen_7_36_4x9_p_1_all_2()), seen_7_36_4x9_p_1_all_3()), seen_7_36_4x9_p_1_all_rest())

def seen_7_36_4x9_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 4n, 9n, 7n, True{}, Li.left_36())):
  D.path_one(Nil{}, 0n, 4n, 9n, 7n, True{}, Li.left_36(), seen_7_36_4x9_p_1_all())

def seen_7_36_4x9_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 1n}, 4n, 9n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_4x9_p_3_all_1() -> D.Yes(D.path(D.snoc(Nil{}, Nat.add(1n, 1n)), D.Next{0n, 3n}, 4n, 9n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_4x9_p_3_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, Nat.add(1n, 1n)), D.Rest{3n}, 4n, 9n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_4x9_p_3_all() -> D.Yes(D.path(D.snoc(Nil{}, Nat.add(1n, 1n)), D.Rest{0n}, 4n, 9n, 7n, True{}, Li.left_36())):
  D.path_join(D.snoc(Nil{}, Nat.add(1n, 1n)), 3n, 4n, 9n, 7n, True{}, Li.left_36(), seen_7_36_4x9_p_3_all_1(), seen_7_36_4x9_p_3_all_rest())

def seen_7_36_4x9_p_3() -> D.Yes(D.path(Nil{}, D.Next{Nat.add(1n, 1n), 1n}, 4n, 9n, 7n, True{}, Li.left_36())):
  D.path_one(Nil{}, Nat.add(1n, 1n), 4n, 9n, 7n, True{}, Li.left_36(), seen_7_36_4x9_p_3_all())

def seen_7_36_4x9_p_4() -> D.Yes(D.path(Nil{}, D.Next{Nat.add(Nat.add(1n, 1n), 1n), 3n}, 4n, 9n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_4x9_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(Nat.add(Nat.add(1n, 1n), 1n), 3n)}, 4n, 9n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_4x9_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 4n, 9n, 7n, True{}, Li.left_36())):
  D.path_join(Nil{}, Nat.add(Nat.add(Nat.add(1n, 1n), 1n), 3n), 4n, 9n, 7n, True{}, Li.left_36(), D.path_add(Nil{}, Nat.add(Nat.add(1n, 1n), 1n), 3n, 4n, 9n, 7n, True{}, Li.left_36(), D.path_add(Nil{}, Nat.add(1n, 1n), 1n, 4n, 9n, 7n, True{}, Li.left_36(), D.path_add(Nil{}, 1n, 1n, 4n, 9n, 7n, True{}, Li.left_36(), seen_7_36_4x9_p_1(), seen_7_36_4x9_p_2()), seen_7_36_4x9_p_3()), seen_7_36_4x9_p_4()), seen_7_36_4x9_p_rest())

def seen_7_36_4x9() -> D.Yes(D.box_scan(4n, 9n, 7n, True{}, Li.left_36())):
  D.path_box(4n, 9n, 7n, True{}, Li.left_36(), seen_7_36_4x9_p())

def seen_7_36_6x6_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 1n}, 6n, 6n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_6x6_p_1_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{0n, 1n}, 6n, 6n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_6x6_p_1_all_2_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Next{0n, 8n}, 6n, 6n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_6x6_p_1_all_2_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Rest{8n}, 6n, 6n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_6x6_p_1_all_2_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Rest{0n}, 6n, 6n, 7n, True{}, Li.left_36())):
  D.path_join(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), 8n, 6n, 6n, 7n, True{}, Li.left_36(), seen_7_36_6x6_p_1_all_2_all_2_all_1(), seen_7_36_6x6_p_1_all_2_all_2_all_rest())

def seen_7_36_6x6_p_1_all_2_all_2() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{1n, 1n}, 6n, 6n, 7n, True{}, Li.left_36())):
  D.path_one(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n, 6n, 6n, 7n, True{}, Li.left_36(), seen_7_36_6x6_p_1_all_2_all_2_all())

def seen_7_36_6x6_p_1_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{Nat.add(1n, 1n)}, 6n, 6n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_6x6_p_1_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{0n}, 6n, 6n, 7n, True{}, Li.left_36())):
  D.path_join(D.snoc(D.snoc(Nil{}, 0n), 1n), Nat.add(1n, 1n), 6n, 6n, 7n, True{}, Li.left_36(), D.path_add(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n, 1n, 6n, 6n, 7n, True{}, Li.left_36(), seen_7_36_6x6_p_1_all_2_all_1(), seen_7_36_6x6_p_1_all_2_all_2()), seen_7_36_6x6_p_1_all_2_all_rest())

def seen_7_36_6x6_p_1_all_2() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{1n, 1n}, 6n, 6n, 7n, True{}, Li.left_36())):
  D.path_one(D.snoc(Nil{}, 0n), 1n, 6n, 6n, 7n, True{}, Li.left_36(), seen_7_36_6x6_p_1_all_2_all())

def seen_7_36_6x6_p_1_all_3() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{Nat.add(1n, 1n), 4n}, 6n, 6n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_6x6_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{Nat.add(Nat.add(1n, 1n), 4n)}, 6n, 6n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_6x6_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 6n, 6n, 7n, True{}, Li.left_36())):
  D.path_join(D.snoc(Nil{}, 0n), Nat.add(Nat.add(1n, 1n), 4n), 6n, 6n, 7n, True{}, Li.left_36(), D.path_add(D.snoc(Nil{}, 0n), Nat.add(1n, 1n), 4n, 6n, 6n, 7n, True{}, Li.left_36(), D.path_add(D.snoc(Nil{}, 0n), 1n, 1n, 6n, 6n, 7n, True{}, Li.left_36(), seen_7_36_6x6_p_1_all_1(), seen_7_36_6x6_p_1_all_2()), seen_7_36_6x6_p_1_all_3()), seen_7_36_6x6_p_1_all_rest())

def seen_7_36_6x6_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 6n, 6n, 7n, True{}, Li.left_36())):
  D.path_one(Nil{}, 0n, 6n, 6n, 7n, True{}, Li.left_36(), seen_7_36_6x6_p_1_all())

def seen_7_36_6x6_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 1n}, 6n, 6n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_6x6_p_3_all_1() -> D.Yes(D.path(D.snoc(Nil{}, Nat.add(1n, 1n)), D.Next{0n, 7n}, 6n, 6n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_6x6_p_3_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, Nat.add(1n, 1n)), D.Rest{7n}, 6n, 6n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_6x6_p_3_all() -> D.Yes(D.path(D.snoc(Nil{}, Nat.add(1n, 1n)), D.Rest{0n}, 6n, 6n, 7n, True{}, Li.left_36())):
  D.path_join(D.snoc(Nil{}, Nat.add(1n, 1n)), 7n, 6n, 6n, 7n, True{}, Li.left_36(), seen_7_36_6x6_p_3_all_1(), seen_7_36_6x6_p_3_all_rest())

def seen_7_36_6x6_p_3() -> D.Yes(D.path(Nil{}, D.Next{Nat.add(1n, 1n), 1n}, 6n, 6n, 7n, True{}, Li.left_36())):
  D.path_one(Nil{}, Nat.add(1n, 1n), 6n, 6n, 7n, True{}, Li.left_36(), seen_7_36_6x6_p_3_all())

def seen_7_36_6x6_p_4() -> D.Yes(D.path(Nil{}, D.Next{Nat.add(Nat.add(1n, 1n), 1n), 3n}, 6n, 6n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_6x6_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(Nat.add(Nat.add(1n, 1n), 1n), 3n)}, 6n, 6n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_6x6_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 6n, 6n, 7n, True{}, Li.left_36())):
  D.path_join(Nil{}, Nat.add(Nat.add(Nat.add(1n, 1n), 1n), 3n), 6n, 6n, 7n, True{}, Li.left_36(), D.path_add(Nil{}, Nat.add(Nat.add(1n, 1n), 1n), 3n, 6n, 6n, 7n, True{}, Li.left_36(), D.path_add(Nil{}, Nat.add(1n, 1n), 1n, 6n, 6n, 7n, True{}, Li.left_36(), D.path_add(Nil{}, 1n, 1n, 6n, 6n, 7n, True{}, Li.left_36(), seen_7_36_6x6_p_1(), seen_7_36_6x6_p_2()), seen_7_36_6x6_p_3()), seen_7_36_6x6_p_4()), seen_7_36_6x6_p_rest())

def seen_7_36_6x6() -> D.Yes(D.box_scan(6n, 6n, 7n, True{}, Li.left_36())):
  D.path_box(6n, 6n, 7n, True{}, Li.left_36(), seen_7_36_6x6_p())

def seen_7_36_9x4_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 1n}, 9n, 4n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_9x4_p_1_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{0n, 2n}, 9n, 4n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_9x4_p_1_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{2n}, 9n, 4n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_9x4_p_1_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{0n}, 9n, 4n, 7n, True{}, Li.left_36())):
  D.path_join(D.snoc(D.snoc(Nil{}, 0n), 1n), 2n, 9n, 4n, 7n, True{}, Li.left_36(), seen_7_36_9x4_p_1_all_2_all_1(), seen_7_36_9x4_p_1_all_2_all_rest())

def seen_7_36_9x4_p_1_all_2() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{1n, 1n}, 9n, 4n, 7n, True{}, Li.left_36())):
  D.path_one(D.snoc(Nil{}, 0n), 1n, 9n, 4n, 7n, True{}, Li.left_36(), seen_7_36_9x4_p_1_all_2_all())

def seen_7_36_9x4_p_1_all_3() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{Nat.add(1n, 1n), 1n}, 9n, 4n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_9x4_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{Nat.add(Nat.add(1n, 1n), 1n)}, 9n, 4n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_9x4_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 9n, 4n, 7n, True{}, Li.left_36())):
  D.path_join(D.snoc(Nil{}, 0n), Nat.add(Nat.add(1n, 1n), 1n), 9n, 4n, 7n, True{}, Li.left_36(), D.path_add(D.snoc(Nil{}, 0n), Nat.add(1n, 1n), 1n, 9n, 4n, 7n, True{}, Li.left_36(), D.path_add(D.snoc(Nil{}, 0n), 1n, 1n, 9n, 4n, 7n, True{}, Li.left_36(), seen_7_36_9x4_p_1_all_1(), seen_7_36_9x4_p_1_all_2()), seen_7_36_9x4_p_1_all_3()), seen_7_36_9x4_p_1_all_rest())

def seen_7_36_9x4_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 9n, 4n, 7n, True{}, Li.left_36())):
  D.path_one(Nil{}, 0n, 9n, 4n, 7n, True{}, Li.left_36(), seen_7_36_9x4_p_1_all())

def seen_7_36_9x4_p_2_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Next{0n, 3n}, 9n, 4n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_9x4_p_2_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Rest{3n}, 9n, 4n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_9x4_p_2_all() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Rest{0n}, 9n, 4n, 7n, True{}, Li.left_36())):
  D.path_join(D.snoc(Nil{}, 1n), 3n, 9n, 4n, 7n, True{}, Li.left_36(), seen_7_36_9x4_p_2_all_1(), seen_7_36_9x4_p_2_all_rest())

def seen_7_36_9x4_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 1n}, 9n, 4n, 7n, True{}, Li.left_36())):
  D.path_one(Nil{}, 1n, 9n, 4n, 7n, True{}, Li.left_36(), seen_7_36_9x4_p_2_all())

def seen_7_36_9x4_p_3() -> D.Yes(D.path(Nil{}, D.Next{Nat.add(1n, 1n), 1n}, 9n, 4n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_9x4_p_4() -> D.Yes(D.path(Nil{}, D.Next{Nat.add(Nat.add(1n, 1n), 1n), 10n}, 9n, 4n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_9x4_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(Nat.add(Nat.add(1n, 1n), 1n), 10n)}, 9n, 4n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_9x4_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 9n, 4n, 7n, True{}, Li.left_36())):
  D.path_join(Nil{}, Nat.add(Nat.add(Nat.add(1n, 1n), 1n), 10n), 9n, 4n, 7n, True{}, Li.left_36(), D.path_add(Nil{}, Nat.add(Nat.add(1n, 1n), 1n), 10n, 9n, 4n, 7n, True{}, Li.left_36(), D.path_add(Nil{}, Nat.add(1n, 1n), 1n, 9n, 4n, 7n, True{}, Li.left_36(), D.path_add(Nil{}, 1n, 1n, 9n, 4n, 7n, True{}, Li.left_36(), seen_7_36_9x4_p_1(), seen_7_36_9x4_p_2()), seen_7_36_9x4_p_3()), seen_7_36_9x4_p_4()), seen_7_36_9x4_p_rest())

def seen_7_36_9x4() -> D.Yes(D.box_scan(9n, 4n, 7n, True{}, Li.left_36())):
  D.path_box(9n, 4n, 7n, True{}, Li.left_36(), seen_7_36_9x4_p())

def seen_7_36_12x3_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 2n}, 12n, 3n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_12x3_p_2() -> D.Yes(D.path(Nil{}, D.Next{2n, 5n}, 12n, 3n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_12x3_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(2n, 5n)}, 12n, 3n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_12x3_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 12n, 3n, 7n, True{}, Li.left_36())):
  D.path_join(Nil{}, Nat.add(2n, 5n), 12n, 3n, 7n, True{}, Li.left_36(), D.path_add(Nil{}, 2n, 5n, 12n, 3n, 7n, True{}, Li.left_36(), seen_7_36_12x3_p_1(), seen_7_36_12x3_p_2()), seen_7_36_12x3_p_rest())

def seen_7_36_12x3() -> D.Yes(D.box_scan(12n, 3n, 7n, True{}, Li.left_36())):
  D.path_box(12n, 3n, 7n, True{}, Li.left_36(), seen_7_36_12x3_p())

def seen_7_36_18x2_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 1n}, 18n, 2n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_18x2_p_1_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{0n, 1n}, 18n, 2n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_18x2_p_1_all_2_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Next{0n, 3n}, 18n, 2n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_18x2_p_1_all_2_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Rest{3n}, 18n, 2n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_18x2_p_1_all_2_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), D.Rest{0n}, 18n, 2n, 7n, True{}, Li.left_36())):
  D.path_join(D.snoc(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n), 3n, 18n, 2n, 7n, True{}, Li.left_36(), seen_7_36_18x2_p_1_all_2_all_2_all_1(), seen_7_36_18x2_p_1_all_2_all_2_all_rest())

def seen_7_36_18x2_p_1_all_2_all_2() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{1n, 1n}, 18n, 2n, 7n, True{}, Li.left_36())):
  D.path_one(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n, 18n, 2n, 7n, True{}, Li.left_36(), seen_7_36_18x2_p_1_all_2_all_2_all())

def seen_7_36_18x2_p_1_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{Nat.add(1n, 1n)}, 18n, 2n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_18x2_p_1_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{0n}, 18n, 2n, 7n, True{}, Li.left_36())):
  D.path_join(D.snoc(D.snoc(Nil{}, 0n), 1n), Nat.add(1n, 1n), 18n, 2n, 7n, True{}, Li.left_36(), D.path_add(D.snoc(D.snoc(Nil{}, 0n), 1n), 1n, 1n, 18n, 2n, 7n, True{}, Li.left_36(), seen_7_36_18x2_p_1_all_2_all_1(), seen_7_36_18x2_p_1_all_2_all_2()), seen_7_36_18x2_p_1_all_2_all_rest())

def seen_7_36_18x2_p_1_all_2() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{1n, 1n}, 18n, 2n, 7n, True{}, Li.left_36())):
  D.path_one(D.snoc(Nil{}, 0n), 1n, 18n, 2n, 7n, True{}, Li.left_36(), seen_7_36_18x2_p_1_all_2_all())

def seen_7_36_18x2_p_1_all_3() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{Nat.add(1n, 1n), 1n}, 18n, 2n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_18x2_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{Nat.add(Nat.add(1n, 1n), 1n)}, 18n, 2n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_18x2_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 18n, 2n, 7n, True{}, Li.left_36())):
  D.path_join(D.snoc(Nil{}, 0n), Nat.add(Nat.add(1n, 1n), 1n), 18n, 2n, 7n, True{}, Li.left_36(), D.path_add(D.snoc(Nil{}, 0n), Nat.add(1n, 1n), 1n, 18n, 2n, 7n, True{}, Li.left_36(), D.path_add(D.snoc(Nil{}, 0n), 1n, 1n, 18n, 2n, 7n, True{}, Li.left_36(), seen_7_36_18x2_p_1_all_1(), seen_7_36_18x2_p_1_all_2()), seen_7_36_18x2_p_1_all_3()), seen_7_36_18x2_p_1_all_rest())

def seen_7_36_18x2_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 18n, 2n, 7n, True{}, Li.left_36())):
  D.path_one(Nil{}, 0n, 18n, 2n, 7n, True{}, Li.left_36(), seen_7_36_18x2_p_1_all())

def seen_7_36_18x2_p_2_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Next{0n, 2n}, 18n, 2n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_18x2_p_2_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Rest{2n}, 18n, 2n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_18x2_p_2_all() -> D.Yes(D.path(D.snoc(Nil{}, 1n), D.Rest{0n}, 18n, 2n, 7n, True{}, Li.left_36())):
  D.path_join(D.snoc(Nil{}, 1n), 2n, 18n, 2n, 7n, True{}, Li.left_36(), seen_7_36_18x2_p_2_all_1(), seen_7_36_18x2_p_2_all_rest())

def seen_7_36_18x2_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 1n}, 18n, 2n, 7n, True{}, Li.left_36())):
  D.path_one(Nil{}, 1n, 18n, 2n, 7n, True{}, Li.left_36(), seen_7_36_18x2_p_2_all())

def seen_7_36_18x2_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(1n, 1n)}, 18n, 2n, 7n, True{}, Li.left_36())):
  {==}

def seen_7_36_18x2_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 18n, 2n, 7n, True{}, Li.left_36())):
  D.path_join(Nil{}, Nat.add(1n, 1n), 18n, 2n, 7n, True{}, Li.left_36(), D.path_add(Nil{}, 1n, 1n, 18n, 2n, 7n, True{}, Li.left_36(), seen_7_36_18x2_p_1(), seen_7_36_18x2_p_2()), seen_7_36_18x2_p_rest())

def seen_7_36_18x2() -> D.Yes(D.box_scan(18n, 2n, 7n, True{}, Li.left_36())):
  D.path_box(18n, 2n, 7n, True{}, Li.left_36(), seen_7_36_18x2_p())

def seen_7_36_cover() -> D.Yes(D.covered(S.cells(19n, 19n), [36n], [S.Cell{2n, 18n}, S.Cell{3n, 12n}, S.Cell{4n, 9n}, S.Cell{6n, 6n}, S.Cell{9n, 4n}, S.Cell{12n, 3n}, S.Cell{18n, 2n}])):
  {==}

def seen_7_36() -> D.Clean(19n, 7n, True{}, [36n], Li.left_36()):
  D.clean_from(19n, 7n, True{}, [36n], Li.left_36(), [S.Cell{2n, 18n}, S.Cell{3n, 12n}, S.Cell{4n, 9n}, S.Cell{6n, 6n}, S.Cell{9n, 4n}, S.Cell{12n, 3n}, S.Cell{18n, 2n}], seen_7_36_cover(),
    D.add_box(2n, 18n, [S.Cell{3n, 12n}, S.Cell{4n, 9n}, S.Cell{6n, 6n}, S.Cell{9n, 4n}, S.Cell{12n, 3n}, S.Cell{18n, 2n}], 7n, True{}, Li.left_36(), seen_7_36_2x18(),
    D.add_box(3n, 12n, [S.Cell{4n, 9n}, S.Cell{6n, 6n}, S.Cell{9n, 4n}, S.Cell{12n, 3n}, S.Cell{18n, 2n}], 7n, True{}, Li.left_36(), seen_7_36_3x12(),
    D.add_box(4n, 9n, [S.Cell{6n, 6n}, S.Cell{9n, 4n}, S.Cell{12n, 3n}, S.Cell{18n, 2n}], 7n, True{}, Li.left_36(), seen_7_36_4x9(),
    D.add_box(6n, 6n, [S.Cell{9n, 4n}, S.Cell{12n, 3n}, S.Cell{18n, 2n}], 7n, True{}, Li.left_36(), seen_7_36_6x6(),
    D.add_box(9n, 4n, [S.Cell{12n, 3n}, S.Cell{18n, 2n}], 7n, True{}, Li.left_36(), seen_7_36_9x4(),
    D.add_box(12n, 3n, [S.Cell{18n, 2n}], 7n, True{}, Li.left_36(), seen_7_36_12x3(),
    D.add_box(18n, 2n, Nil{}, 7n, True{}, Li.left_36(), seen_7_36_18x2(),
    {==}))))))))

def more_7_36_2x18_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 2n, 18n, 8n, False{}, Nil{})):
  {==}

def more_7_36_2x18_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{1n}, 2n, 18n, 8n, False{}, Nil{})):
  {==}

def more_7_36_2x18_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 2n, 18n, 8n, False{}, Nil{})):
  D.path_join(Nil{}, 1n, 2n, 18n, 8n, False{}, Nil{}, more_7_36_2x18_p_1(), more_7_36_2x18_p_rest())

def more_7_36_2x18() -> D.Yes(D.box_scan(2n, 18n, 8n, False{}, Nil{})):
  D.path_box(2n, 18n, 8n, False{}, Nil{}, more_7_36_2x18_p())

def more_7_36_3x12_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 3n, 12n, 8n, False{}, Nil{})):
  {==}

def more_7_36_3x12() -> D.Yes(D.box_scan(3n, 12n, 8n, False{}, Nil{})):
  D.path_box(3n, 12n, 8n, False{}, Nil{}, more_7_36_3x12_p())

def more_7_36_4x9_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 8n}, 4n, 9n, 8n, False{}, Nil{})):
  {==}

def more_7_36_4x9_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{8n}, 4n, 9n, 8n, False{}, Nil{})):
  {==}

def more_7_36_4x9_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 4n, 9n, 8n, False{}, Nil{})):
  D.path_join(D.snoc(Nil{}, 0n), 8n, 4n, 9n, 8n, False{}, Nil{}, more_7_36_4x9_p_1_all_1(), more_7_36_4x9_p_1_all_rest())

def more_7_36_4x9_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 4n, 9n, 8n, False{}, Nil{})):
  D.path_one(Nil{}, 0n, 4n, 9n, 8n, False{}, Nil{}, more_7_36_4x9_p_1_all())

def more_7_36_4x9_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 2n}, 4n, 9n, 8n, False{}, Nil{})):
  {==}

def more_7_36_4x9_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(1n, 2n)}, 4n, 9n, 8n, False{}, Nil{})):
  {==}

def more_7_36_4x9_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 4n, 9n, 8n, False{}, Nil{})):
  D.path_join(Nil{}, Nat.add(1n, 2n), 4n, 9n, 8n, False{}, Nil{}, D.path_add(Nil{}, 1n, 2n, 4n, 9n, 8n, False{}, Nil{}, more_7_36_4x9_p_1(), more_7_36_4x9_p_2()), more_7_36_4x9_p_rest())

def more_7_36_4x9() -> D.Yes(D.box_scan(4n, 9n, 8n, False{}, Nil{})):
  D.path_box(4n, 9n, 8n, False{}, Nil{}, more_7_36_4x9_p())

def more_7_36_6x6_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 6n}, 6n, 6n, 8n, False{}, Nil{})):
  {==}

def more_7_36_6x6_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{6n}, 6n, 6n, 8n, False{}, Nil{})):
  {==}

def more_7_36_6x6_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 6n, 6n, 8n, False{}, Nil{})):
  D.path_join(D.snoc(Nil{}, 0n), 6n, 6n, 6n, 8n, False{}, Nil{}, more_7_36_6x6_p_1_all_1(), more_7_36_6x6_p_1_all_rest())

def more_7_36_6x6_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 6n, 6n, 8n, False{}, Nil{})):
  D.path_one(Nil{}, 0n, 6n, 6n, 8n, False{}, Nil{}, more_7_36_6x6_p_1_all())

def more_7_36_6x6_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 2n}, 6n, 6n, 8n, False{}, Nil{})):
  {==}

def more_7_36_6x6_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(1n, 2n)}, 6n, 6n, 8n, False{}, Nil{})):
  {==}

def more_7_36_6x6_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 6n, 6n, 8n, False{}, Nil{})):
  D.path_join(Nil{}, Nat.add(1n, 2n), 6n, 6n, 8n, False{}, Nil{}, D.path_add(Nil{}, 1n, 2n, 6n, 6n, 8n, False{}, Nil{}, more_7_36_6x6_p_1(), more_7_36_6x6_p_2()), more_7_36_6x6_p_rest())

def more_7_36_6x6() -> D.Yes(D.box_scan(6n, 6n, 8n, False{}, Nil{})):
  D.path_box(6n, 6n, 8n, False{}, Nil{}, more_7_36_6x6_p())

def more_7_36_9x4_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 14n}, 9n, 4n, 8n, False{}, Nil{})):
  {==}

def more_7_36_9x4_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{14n}, 9n, 4n, 8n, False{}, Nil{})):
  {==}

def more_7_36_9x4_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 9n, 4n, 8n, False{}, Nil{})):
  D.path_join(D.snoc(Nil{}, 0n), 14n, 9n, 4n, 8n, False{}, Nil{}, more_7_36_9x4_p_1_all_1(), more_7_36_9x4_p_1_all_rest())

def more_7_36_9x4_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 9n, 4n, 8n, False{}, Nil{})):
  D.path_one(Nil{}, 0n, 9n, 4n, 8n, False{}, Nil{}, more_7_36_9x4_p_1_all())

def more_7_36_9x4_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 3n}, 9n, 4n, 8n, False{}, Nil{})):
  {==}

def more_7_36_9x4_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(1n, 3n)}, 9n, 4n, 8n, False{}, Nil{})):
  {==}

def more_7_36_9x4_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 9n, 4n, 8n, False{}, Nil{})):
  D.path_join(Nil{}, Nat.add(1n, 3n), 9n, 4n, 8n, False{}, Nil{}, D.path_add(Nil{}, 1n, 3n, 9n, 4n, 8n, False{}, Nil{}, more_7_36_9x4_p_1(), more_7_36_9x4_p_2()), more_7_36_9x4_p_rest())

def more_7_36_9x4() -> D.Yes(D.box_scan(9n, 4n, 8n, False{}, Nil{})):
  D.path_box(9n, 4n, 8n, False{}, Nil{}, more_7_36_9x4_p())

def more_7_36_12x3_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 3n}, 12n, 3n, 8n, False{}, Nil{})):
  {==}

def more_7_36_12x3_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{3n}, 12n, 3n, 8n, False{}, Nil{})):
  {==}

def more_7_36_12x3_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 12n, 3n, 8n, False{}, Nil{})):
  D.path_join(Nil{}, 3n, 12n, 3n, 8n, False{}, Nil{}, more_7_36_12x3_p_1(), more_7_36_12x3_p_rest())

def more_7_36_12x3() -> D.Yes(D.box_scan(12n, 3n, 8n, False{}, Nil{})):
  D.path_box(12n, 3n, 8n, False{}, Nil{}, more_7_36_12x3_p())

def more_7_36_18x2_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 18n, 2n, 8n, False{}, Nil{})):
  {==}

def more_7_36_18x2_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{1n}, 18n, 2n, 8n, False{}, Nil{})):
  {==}

def more_7_36_18x2_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 18n, 2n, 8n, False{}, Nil{})):
  D.path_join(Nil{}, 1n, 18n, 2n, 8n, False{}, Nil{}, more_7_36_18x2_p_1(), more_7_36_18x2_p_rest())

def more_7_36_18x2() -> D.Yes(D.box_scan(18n, 2n, 8n, False{}, Nil{})):
  D.path_box(18n, 2n, 8n, False{}, Nil{}, more_7_36_18x2_p())

def more_7_36_cover() -> D.Yes(D.covered(S.cells(19n, 19n), [36n], [S.Cell{2n, 18n}, S.Cell{3n, 12n}, S.Cell{4n, 9n}, S.Cell{6n, 6n}, S.Cell{9n, 4n}, S.Cell{12n, 3n}, S.Cell{18n, 2n}])):
  {==}

def more_7_36() -> D.Clean(19n, 8n, False{}, [36n], Nil{}):
  D.clean_from(19n, 8n, False{}, [36n], Nil{}, [S.Cell{2n, 18n}, S.Cell{3n, 12n}, S.Cell{4n, 9n}, S.Cell{6n, 6n}, S.Cell{9n, 4n}, S.Cell{12n, 3n}, S.Cell{18n, 2n}], more_7_36_cover(),
    D.add_box(2n, 18n, [S.Cell{3n, 12n}, S.Cell{4n, 9n}, S.Cell{6n, 6n}, S.Cell{9n, 4n}, S.Cell{12n, 3n}, S.Cell{18n, 2n}], 8n, False{}, Nil{}, more_7_36_2x18(),
    D.add_box(3n, 12n, [S.Cell{4n, 9n}, S.Cell{6n, 6n}, S.Cell{9n, 4n}, S.Cell{12n, 3n}, S.Cell{18n, 2n}], 8n, False{}, Nil{}, more_7_36_3x12(),
    D.add_box(4n, 9n, [S.Cell{6n, 6n}, S.Cell{9n, 4n}, S.Cell{12n, 3n}, S.Cell{18n, 2n}], 8n, False{}, Nil{}, more_7_36_4x9(),
    D.add_box(6n, 6n, [S.Cell{9n, 4n}, S.Cell{12n, 3n}, S.Cell{18n, 2n}], 8n, False{}, Nil{}, more_7_36_6x6(),
    D.add_box(9n, 4n, [S.Cell{12n, 3n}, S.Cell{18n, 2n}], 8n, False{}, Nil{}, more_7_36_9x4(),
    D.add_box(12n, 3n, [S.Cell{18n, 2n}], 8n, False{}, Nil{}, more_7_36_12x3(),
    D.add_box(18n, 2n, Nil{}, 8n, False{}, Nil{}, more_7_36_18x2(),
    {==}))))))))
