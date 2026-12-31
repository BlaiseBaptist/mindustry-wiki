import Base
import ./Arith.bend as A
import ./SharedSize.bend as S
import ./SizesDraw.bend as D
import ./SizesLists.bend as Li

# Written by explore/sizes/pieces.py. Each {==} goes through some of the ways to stand the smelters.

def seen_6_3x9_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 3n, 9n, 6n, True{}, Nil{})):
  {==}

def seen_6_3x9() -> D.Yes(D.box_scan(3n, 9n, 6n, True{}, Nil{})):
  D.path_box(3n, 9n, 6n, True{}, Nil{}, seen_6_3x9_p())

def seen_6_9x3_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 9n, 3n, 6n, True{}, Nil{})):
  {==}

def seen_6_9x3() -> D.Yes(D.box_scan(9n, 3n, 6n, True{}, Nil{})):
  D.path_box(9n, 3n, 6n, True{}, Nil{}, seen_6_9x3_p())

def seen_6_2x14_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 2n, 14n, 6n, True{}, Nil{})):
  {==}

def seen_6_2x14() -> D.Yes(D.box_scan(2n, 14n, 6n, True{}, Nil{})):
  D.path_box(2n, 14n, 6n, True{}, Nil{}, seen_6_2x14_p())

def seen_6_4x7_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 4n, 7n, 6n, True{}, Nil{})):
  {==}

def seen_6_4x7() -> D.Yes(D.box_scan(4n, 7n, 6n, True{}, Nil{})):
  D.path_box(4n, 7n, 6n, True{}, Nil{}, seen_6_4x7_p())

def seen_6_7x4_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 7n, 4n, 6n, True{}, Nil{})):
  {==}

def seen_6_7x4() -> D.Yes(D.box_scan(7n, 4n, 6n, True{}, Nil{})):
  D.path_box(7n, 4n, 6n, True{}, Nil{}, seen_6_7x4_p())

def seen_6_14x2_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 14n, 2n, 6n, True{}, Nil{})):
  {==}

def seen_6_14x2() -> D.Yes(D.box_scan(14n, 2n, 6n, True{}, Nil{})):
  D.path_box(14n, 2n, 6n, True{}, Nil{}, seen_6_14x2_p())

def seen_6_2x15_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 2n, 15n, 6n, True{}, Nil{})):
  {==}

def seen_6_2x15_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{1n}, 2n, 15n, 6n, True{}, Nil{})):
  {==}

def seen_6_2x15_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 2n, 15n, 6n, True{}, Nil{})):
  D.path_join(Nil{}, 1n, 2n, 15n, 6n, True{}, Nil{}, seen_6_2x15_p_1(), seen_6_2x15_p_rest())

def seen_6_2x15() -> D.Yes(D.box_scan(2n, 15n, 6n, True{}, Nil{})):
  D.path_box(2n, 15n, 6n, True{}, Nil{}, seen_6_2x15_p())

def seen_6_3x10_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 3n, 10n, 6n, True{}, Nil{})):
  {==}

def seen_6_3x10() -> D.Yes(D.box_scan(3n, 10n, 6n, True{}, Nil{})):
  D.path_box(3n, 10n, 6n, True{}, Nil{}, seen_6_3x10_p())

def seen_6_5x6_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 5n, 6n, 6n, True{}, Nil{})):
  {==}

def seen_6_5x6() -> D.Yes(D.box_scan(5n, 6n, 6n, True{}, Nil{})):
  D.path_box(5n, 6n, 6n, True{}, Nil{}, seen_6_5x6_p())

def seen_6_6x5_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 6n}, 6n, 5n, 6n, True{}, Nil{})):
  {==}

def seen_6_6x5_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{6n}, 6n, 5n, 6n, True{}, Nil{})):
  {==}

def seen_6_6x5_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 6n, 5n, 6n, True{}, Nil{})):
  D.path_join(Nil{}, 6n, 6n, 5n, 6n, True{}, Nil{}, seen_6_6x5_p_1(), seen_6_6x5_p_rest())

def seen_6_6x5() -> D.Yes(D.box_scan(6n, 5n, 6n, True{}, Nil{})):
  D.path_box(6n, 5n, 6n, True{}, Nil{}, seen_6_6x5_p())

def seen_6_10x3_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 10n, 3n, 6n, True{}, Nil{})):
  {==}

def seen_6_10x3() -> D.Yes(D.box_scan(10n, 3n, 6n, True{}, Nil{})):
  D.path_box(10n, 3n, 6n, True{}, Nil{}, seen_6_10x3_p())

def seen_6_15x2_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 15n, 2n, 6n, True{}, Nil{})):
  {==}

def seen_6_15x2_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{1n}, 15n, 2n, 6n, True{}, Nil{})):
  {==}

def seen_6_15x2_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 15n, 2n, 6n, True{}, Nil{})):
  D.path_join(Nil{}, 1n, 15n, 2n, 6n, True{}, Nil{}, seen_6_15x2_p_1(), seen_6_15x2_p_rest())

def seen_6_15x2() -> D.Yes(D.box_scan(15n, 2n, 6n, True{}, Nil{})):
  D.path_box(15n, 2n, 6n, True{}, Nil{}, seen_6_15x2_p())

def seen_6_cover() -> D.Yes(D.covered(S.cells(19n, 19n), [27n, 28n, 29n, 30n, 31n], [S.Cell{3n, 9n}, S.Cell{9n, 3n}, S.Cell{2n, 14n}, S.Cell{4n, 7n}, S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}])):
  {==}

def seen_6() -> D.Clean(19n, 6n, True{}, [27n, 28n, 29n, 30n, 31n], Nil{}):
  D.clean_from(19n, 6n, True{}, [27n, 28n, 29n, 30n, 31n], Nil{}, [S.Cell{3n, 9n}, S.Cell{9n, 3n}, S.Cell{2n, 14n}, S.Cell{4n, 7n}, S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], seen_6_cover(),
    D.add_box(3n, 9n, [S.Cell{9n, 3n}, S.Cell{2n, 14n}, S.Cell{4n, 7n}, S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 6n, True{}, Nil{}, seen_6_3x9(),
    D.add_box(9n, 3n, [S.Cell{2n, 14n}, S.Cell{4n, 7n}, S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 6n, True{}, Nil{}, seen_6_9x3(),
    D.add_box(2n, 14n, [S.Cell{4n, 7n}, S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 6n, True{}, Nil{}, seen_6_2x14(),
    D.add_box(4n, 7n, [S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 6n, True{}, Nil{}, seen_6_4x7(),
    D.add_box(7n, 4n, [S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 6n, True{}, Nil{}, seen_6_7x4(),
    D.add_box(14n, 2n, [S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 6n, True{}, Nil{}, seen_6_14x2(),
    D.add_box(2n, 15n, [S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 6n, True{}, Nil{}, seen_6_2x15(),
    D.add_box(3n, 10n, [S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 6n, True{}, Nil{}, seen_6_3x10(),
    D.add_box(5n, 6n, [S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 6n, True{}, Nil{}, seen_6_5x6(),
    D.add_box(6n, 5n, [S.Cell{10n, 3n}, S.Cell{15n, 2n}], 6n, True{}, Nil{}, seen_6_6x5(),
    D.add_box(10n, 3n, [S.Cell{15n, 2n}], 6n, True{}, Nil{}, seen_6_10x3(),
    D.add_box(15n, 2n, Nil{}, 6n, True{}, Nil{}, seen_6_15x2(),
    {==})))))))))))))

def more_6_3x9_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 3n, 9n, 7n, False{}, Nil{})):
  {==}

def more_6_3x9() -> D.Yes(D.box_scan(3n, 9n, 7n, False{}, Nil{})):
  D.path_box(3n, 9n, 7n, False{}, Nil{}, more_6_3x9_p())

def more_6_9x3_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 9n, 3n, 7n, False{}, Nil{})):
  {==}

def more_6_9x3() -> D.Yes(D.box_scan(9n, 3n, 7n, False{}, Nil{})):
  D.path_box(9n, 3n, 7n, False{}, Nil{}, more_6_9x3_p())

def more_6_2x14_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 2n, 14n, 7n, False{}, Nil{})):
  {==}

def more_6_2x14() -> D.Yes(D.box_scan(2n, 14n, 7n, False{}, Nil{})):
  D.path_box(2n, 14n, 7n, False{}, Nil{}, more_6_2x14_p())

def more_6_4x7_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 4n, 7n, 7n, False{}, Nil{})):
  {==}

def more_6_4x7() -> D.Yes(D.box_scan(4n, 7n, 7n, False{}, Nil{})):
  D.path_box(4n, 7n, 7n, False{}, Nil{}, more_6_4x7_p())

def more_6_7x4_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 7n, 4n, 7n, False{}, Nil{})):
  {==}

def more_6_7x4() -> D.Yes(D.box_scan(7n, 4n, 7n, False{}, Nil{})):
  D.path_box(7n, 4n, 7n, False{}, Nil{}, more_6_7x4_p())

def more_6_14x2_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 14n, 2n, 7n, False{}, Nil{})):
  {==}

def more_6_14x2() -> D.Yes(D.box_scan(14n, 2n, 7n, False{}, Nil{})):
  D.path_box(14n, 2n, 7n, False{}, Nil{}, more_6_14x2_p())

def more_6_2x15_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 2n, 15n, 7n, False{}, Nil{})):
  {==}

def more_6_2x15() -> D.Yes(D.box_scan(2n, 15n, 7n, False{}, Nil{})):
  D.path_box(2n, 15n, 7n, False{}, Nil{}, more_6_2x15_p())

def more_6_3x10_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 3n, 10n, 7n, False{}, Nil{})):
  {==}

def more_6_3x10() -> D.Yes(D.box_scan(3n, 10n, 7n, False{}, Nil{})):
  D.path_box(3n, 10n, 7n, False{}, Nil{}, more_6_3x10_p())

def more_6_5x6_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 5n, 6n, 7n, False{}, Nil{})):
  {==}

def more_6_5x6() -> D.Yes(D.box_scan(5n, 6n, 7n, False{}, Nil{})):
  D.path_box(5n, 6n, 7n, False{}, Nil{}, more_6_5x6_p())

def more_6_6x5_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 6n, 5n, 7n, False{}, Nil{})):
  {==}

def more_6_6x5() -> D.Yes(D.box_scan(6n, 5n, 7n, False{}, Nil{})):
  D.path_box(6n, 5n, 7n, False{}, Nil{}, more_6_6x5_p())

def more_6_10x3_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 10n, 3n, 7n, False{}, Nil{})):
  {==}

def more_6_10x3() -> D.Yes(D.box_scan(10n, 3n, 7n, False{}, Nil{})):
  D.path_box(10n, 3n, 7n, False{}, Nil{}, more_6_10x3_p())

def more_6_15x2_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 15n, 2n, 7n, False{}, Nil{})):
  {==}

def more_6_15x2() -> D.Yes(D.box_scan(15n, 2n, 7n, False{}, Nil{})):
  D.path_box(15n, 2n, 7n, False{}, Nil{}, more_6_15x2_p())

def more_6_cover() -> D.Yes(D.covered(S.cells(19n, 19n), [27n, 28n, 29n, 30n, 31n], [S.Cell{3n, 9n}, S.Cell{9n, 3n}, S.Cell{2n, 14n}, S.Cell{4n, 7n}, S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}])):
  {==}

def more_6() -> D.Clean(19n, 7n, False{}, [27n, 28n, 29n, 30n, 31n], Nil{}):
  D.clean_from(19n, 7n, False{}, [27n, 28n, 29n, 30n, 31n], Nil{}, [S.Cell{3n, 9n}, S.Cell{9n, 3n}, S.Cell{2n, 14n}, S.Cell{4n, 7n}, S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], more_6_cover(),
    D.add_box(3n, 9n, [S.Cell{9n, 3n}, S.Cell{2n, 14n}, S.Cell{4n, 7n}, S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 7n, False{}, Nil{}, more_6_3x9(),
    D.add_box(9n, 3n, [S.Cell{2n, 14n}, S.Cell{4n, 7n}, S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 7n, False{}, Nil{}, more_6_9x3(),
    D.add_box(2n, 14n, [S.Cell{4n, 7n}, S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 7n, False{}, Nil{}, more_6_2x14(),
    D.add_box(4n, 7n, [S.Cell{7n, 4n}, S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 7n, False{}, Nil{}, more_6_4x7(),
    D.add_box(7n, 4n, [S.Cell{14n, 2n}, S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 7n, False{}, Nil{}, more_6_7x4(),
    D.add_box(14n, 2n, [S.Cell{2n, 15n}, S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 7n, False{}, Nil{}, more_6_14x2(),
    D.add_box(2n, 15n, [S.Cell{3n, 10n}, S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 7n, False{}, Nil{}, more_6_2x15(),
    D.add_box(3n, 10n, [S.Cell{5n, 6n}, S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 7n, False{}, Nil{}, more_6_3x10(),
    D.add_box(5n, 6n, [S.Cell{6n, 5n}, S.Cell{10n, 3n}, S.Cell{15n, 2n}], 7n, False{}, Nil{}, more_6_5x6(),
    D.add_box(6n, 5n, [S.Cell{10n, 3n}, S.Cell{15n, 2n}], 7n, False{}, Nil{}, more_6_6x5(),
    D.add_box(10n, 3n, [S.Cell{15n, 2n}], 7n, False{}, Nil{}, more_6_10x3(),
    D.add_box(15n, 2n, Nil{}, 7n, False{}, Nil{}, more_6_15x2(),
    {==})))))))))))))

def seen_6_32_2x16_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 1n}, 2n, 16n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_2x16_p_1_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{0n, 3n}, 2n, 16n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_2x16_p_1_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{3n}, 2n, 16n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_2x16_p_1_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{0n}, 2n, 16n, 6n, True{}, Li.left_32())):
  D.path_join(D.snoc(D.snoc(Nil{}, 0n), 1n), 3n, 2n, 16n, 6n, True{}, Li.left_32(), seen_6_32_2x16_p_1_all_2_all_1(), seen_6_32_2x16_p_1_all_2_all_rest())

def seen_6_32_2x16_p_1_all_2() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{1n, 1n}, 2n, 16n, 6n, True{}, Li.left_32())):
  D.path_one(D.snoc(Nil{}, 0n), 1n, 2n, 16n, 6n, True{}, Li.left_32(), seen_6_32_2x16_p_1_all_2_all())

def seen_6_32_2x16_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{Nat.add(1n, 1n)}, 2n, 16n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_2x16_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 2n, 16n, 6n, True{}, Li.left_32())):
  D.path_join(D.snoc(Nil{}, 0n), Nat.add(1n, 1n), 2n, 16n, 6n, True{}, Li.left_32(), D.path_add(D.snoc(Nil{}, 0n), 1n, 1n, 2n, 16n, 6n, True{}, Li.left_32(), seen_6_32_2x16_p_1_all_1(), seen_6_32_2x16_p_1_all_2()), seen_6_32_2x16_p_1_all_rest())

def seen_6_32_2x16_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 2n, 16n, 6n, True{}, Li.left_32())):
  D.path_one(Nil{}, 0n, 2n, 16n, 6n, True{}, Li.left_32(), seen_6_32_2x16_p_1_all())

def seen_6_32_2x16_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 1n}, 2n, 16n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_2x16_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(1n, 1n)}, 2n, 16n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_2x16_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 2n, 16n, 6n, True{}, Li.left_32())):
  D.path_join(Nil{}, Nat.add(1n, 1n), 2n, 16n, 6n, True{}, Li.left_32(), D.path_add(Nil{}, 1n, 1n, 2n, 16n, 6n, True{}, Li.left_32(), seen_6_32_2x16_p_1(), seen_6_32_2x16_p_2()), seen_6_32_2x16_p_rest())

def seen_6_32_2x16() -> D.Yes(D.box_scan(2n, 16n, 6n, True{}, Li.left_32())):
  D.path_box(2n, 16n, 6n, True{}, Li.left_32(), seen_6_32_2x16_p())

def seen_6_32_4x8_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 1n}, 4n, 8n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_4x8_p_1_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{0n, 6n}, 4n, 8n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_4x8_p_1_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{6n}, 4n, 8n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_4x8_p_1_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{0n}, 4n, 8n, 6n, True{}, Li.left_32())):
  D.path_join(D.snoc(D.snoc(Nil{}, 0n), 1n), 6n, 4n, 8n, 6n, True{}, Li.left_32(), seen_6_32_4x8_p_1_all_2_all_1(), seen_6_32_4x8_p_1_all_2_all_rest())

def seen_6_32_4x8_p_1_all_2() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{1n, 1n}, 4n, 8n, 6n, True{}, Li.left_32())):
  D.path_one(D.snoc(Nil{}, 0n), 1n, 4n, 8n, 6n, True{}, Li.left_32(), seen_6_32_4x8_p_1_all_2_all())

def seen_6_32_4x8_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{Nat.add(1n, 1n)}, 4n, 8n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_4x8_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 4n, 8n, 6n, True{}, Li.left_32())):
  D.path_join(D.snoc(Nil{}, 0n), Nat.add(1n, 1n), 4n, 8n, 6n, True{}, Li.left_32(), D.path_add(D.snoc(Nil{}, 0n), 1n, 1n, 4n, 8n, 6n, True{}, Li.left_32(), seen_6_32_4x8_p_1_all_1(), seen_6_32_4x8_p_1_all_2()), seen_6_32_4x8_p_1_all_rest())

def seen_6_32_4x8_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 4n, 8n, 6n, True{}, Li.left_32())):
  D.path_one(Nil{}, 0n, 4n, 8n, 6n, True{}, Li.left_32(), seen_6_32_4x8_p_1_all())

def seen_6_32_4x8_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 1n}, 4n, 8n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_4x8_p_3() -> D.Yes(D.path(Nil{}, D.Next{Nat.add(1n, 1n), 1n}, 4n, 8n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_4x8_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(Nat.add(1n, 1n), 1n)}, 4n, 8n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_4x8_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 4n, 8n, 6n, True{}, Li.left_32())):
  D.path_join(Nil{}, Nat.add(Nat.add(1n, 1n), 1n), 4n, 8n, 6n, True{}, Li.left_32(), D.path_add(Nil{}, Nat.add(1n, 1n), 1n, 4n, 8n, 6n, True{}, Li.left_32(), D.path_add(Nil{}, 1n, 1n, 4n, 8n, 6n, True{}, Li.left_32(), seen_6_32_4x8_p_1(), seen_6_32_4x8_p_2()), seen_6_32_4x8_p_3()), seen_6_32_4x8_p_rest())

def seen_6_32_4x8() -> D.Yes(D.box_scan(4n, 8n, 6n, True{}, Li.left_32())):
  D.path_box(4n, 8n, 6n, True{}, Li.left_32(), seen_6_32_4x8_p())

def seen_6_32_8x4_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 1n}, 8n, 4n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_8x4_p_1_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{0n, 12n}, 8n, 4n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_8x4_p_1_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{12n}, 8n, 4n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_8x4_p_1_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{0n}, 8n, 4n, 6n, True{}, Li.left_32())):
  D.path_join(D.snoc(D.snoc(Nil{}, 0n), 1n), 12n, 8n, 4n, 6n, True{}, Li.left_32(), seen_6_32_8x4_p_1_all_2_all_1(), seen_6_32_8x4_p_1_all_2_all_rest())

def seen_6_32_8x4_p_1_all_2() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{1n, 1n}, 8n, 4n, 6n, True{}, Li.left_32())):
  D.path_one(D.snoc(Nil{}, 0n), 1n, 8n, 4n, 6n, True{}, Li.left_32(), seen_6_32_8x4_p_1_all_2_all())

def seen_6_32_8x4_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{Nat.add(1n, 1n)}, 8n, 4n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_8x4_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 8n, 4n, 6n, True{}, Li.left_32())):
  D.path_join(D.snoc(Nil{}, 0n), Nat.add(1n, 1n), 8n, 4n, 6n, True{}, Li.left_32(), D.path_add(D.snoc(Nil{}, 0n), 1n, 1n, 8n, 4n, 6n, True{}, Li.left_32(), seen_6_32_8x4_p_1_all_1(), seen_6_32_8x4_p_1_all_2()), seen_6_32_8x4_p_1_all_rest())

def seen_6_32_8x4_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 8n, 4n, 6n, True{}, Li.left_32())):
  D.path_one(Nil{}, 0n, 8n, 4n, 6n, True{}, Li.left_32(), seen_6_32_8x4_p_1_all())

def seen_6_32_8x4_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 1n}, 8n, 4n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_8x4_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(1n, 1n)}, 8n, 4n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_8x4_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 8n, 4n, 6n, True{}, Li.left_32())):
  D.path_join(Nil{}, Nat.add(1n, 1n), 8n, 4n, 6n, True{}, Li.left_32(), D.path_add(Nil{}, 1n, 1n, 8n, 4n, 6n, True{}, Li.left_32(), seen_6_32_8x4_p_1(), seen_6_32_8x4_p_2()), seen_6_32_8x4_p_rest())

def seen_6_32_8x4() -> D.Yes(D.box_scan(8n, 4n, 6n, True{}, Li.left_32())):
  D.path_box(8n, 4n, 6n, True{}, Li.left_32(), seen_6_32_8x4_p())

def seen_6_32_16x2_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 1n}, 16n, 2n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_16x2_p_1_all_2_all_1() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Next{0n, 3n}, 16n, 2n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_16x2_p_1_all_2_all_rest() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{3n}, 16n, 2n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_16x2_p_1_all_2_all() -> D.Yes(D.path(D.snoc(D.snoc(Nil{}, 0n), 1n), D.Rest{0n}, 16n, 2n, 6n, True{}, Li.left_32())):
  D.path_join(D.snoc(D.snoc(Nil{}, 0n), 1n), 3n, 16n, 2n, 6n, True{}, Li.left_32(), seen_6_32_16x2_p_1_all_2_all_1(), seen_6_32_16x2_p_1_all_2_all_rest())

def seen_6_32_16x2_p_1_all_2() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{1n, 1n}, 16n, 2n, 6n, True{}, Li.left_32())):
  D.path_one(D.snoc(Nil{}, 0n), 1n, 16n, 2n, 6n, True{}, Li.left_32(), seen_6_32_16x2_p_1_all_2_all())

def seen_6_32_16x2_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{Nat.add(1n, 1n)}, 16n, 2n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_16x2_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 16n, 2n, 6n, True{}, Li.left_32())):
  D.path_join(D.snoc(Nil{}, 0n), Nat.add(1n, 1n), 16n, 2n, 6n, True{}, Li.left_32(), D.path_add(D.snoc(Nil{}, 0n), 1n, 1n, 16n, 2n, 6n, True{}, Li.left_32(), seen_6_32_16x2_p_1_all_1(), seen_6_32_16x2_p_1_all_2()), seen_6_32_16x2_p_1_all_rest())

def seen_6_32_16x2_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 16n, 2n, 6n, True{}, Li.left_32())):
  D.path_one(Nil{}, 0n, 16n, 2n, 6n, True{}, Li.left_32(), seen_6_32_16x2_p_1_all())

def seen_6_32_16x2_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 1n}, 16n, 2n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_16x2_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(1n, 1n)}, 16n, 2n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_16x2_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 16n, 2n, 6n, True{}, Li.left_32())):
  D.path_join(Nil{}, Nat.add(1n, 1n), 16n, 2n, 6n, True{}, Li.left_32(), D.path_add(Nil{}, 1n, 1n, 16n, 2n, 6n, True{}, Li.left_32(), seen_6_32_16x2_p_1(), seen_6_32_16x2_p_2()), seen_6_32_16x2_p_rest())

def seen_6_32_16x2() -> D.Yes(D.box_scan(16n, 2n, 6n, True{}, Li.left_32())):
  D.path_box(16n, 2n, 6n, True{}, Li.left_32(), seen_6_32_16x2_p())

def seen_6_32_3x11_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 3n, 11n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_3x11() -> D.Yes(D.box_scan(3n, 11n, 6n, True{}, Li.left_32())):
  D.path_box(3n, 11n, 6n, True{}, Li.left_32(), seen_6_32_3x11_p())

def seen_6_32_11x3_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 6n}, 11n, 3n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_11x3_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{6n}, 11n, 3n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_11x3_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 11n, 3n, 6n, True{}, Li.left_32())):
  D.path_join(Nil{}, 6n, 11n, 3n, 6n, True{}, Li.left_32(), seen_6_32_11x3_p_1(), seen_6_32_11x3_p_rest())

def seen_6_32_11x3() -> D.Yes(D.box_scan(11n, 3n, 6n, True{}, Li.left_32())):
  D.path_box(11n, 3n, 6n, True{}, Li.left_32(), seen_6_32_11x3_p())

def seen_6_32_cover() -> D.Yes(D.covered(S.cells(19n, 19n), [32n, 33n], [S.Cell{2n, 16n}, S.Cell{4n, 8n}, S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}])):
  {==}

def seen_6_32() -> D.Clean(19n, 6n, True{}, [32n, 33n], Li.left_32()):
  D.clean_from(19n, 6n, True{}, [32n, 33n], Li.left_32(), [S.Cell{2n, 16n}, S.Cell{4n, 8n}, S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}], seen_6_32_cover(),
    D.add_box(2n, 16n, [S.Cell{4n, 8n}, S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}], 6n, True{}, Li.left_32(), seen_6_32_2x16(),
    D.add_box(4n, 8n, [S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}], 6n, True{}, Li.left_32(), seen_6_32_4x8(),
    D.add_box(8n, 4n, [S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}], 6n, True{}, Li.left_32(), seen_6_32_8x4(),
    D.add_box(16n, 2n, [S.Cell{3n, 11n}, S.Cell{11n, 3n}], 6n, True{}, Li.left_32(), seen_6_32_16x2(),
    D.add_box(3n, 11n, [S.Cell{11n, 3n}], 6n, True{}, Li.left_32(), seen_6_32_3x11(),
    D.add_box(11n, 3n, Nil{}, 6n, True{}, Li.left_32(), seen_6_32_11x3(),
    {==})))))))

def more_6_32_2x16_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 2n, 16n, 7n, False{}, Nil{})):
  {==}

def more_6_32_2x16() -> D.Yes(D.box_scan(2n, 16n, 7n, False{}, Nil{})):
  D.path_box(2n, 16n, 7n, False{}, Nil{}, more_6_32_2x16_p())

def more_6_32_4x8_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 3n}, 4n, 8n, 7n, False{}, Nil{})):
  {==}

def more_6_32_4x8_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{3n}, 4n, 8n, 7n, False{}, Nil{})):
  {==}

def more_6_32_4x8_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 4n, 8n, 7n, False{}, Nil{})):
  D.path_join(Nil{}, 3n, 4n, 8n, 7n, False{}, Nil{}, more_6_32_4x8_p_1(), more_6_32_4x8_p_rest())

def more_6_32_4x8() -> D.Yes(D.box_scan(4n, 8n, 7n, False{}, Nil{})):
  D.path_box(4n, 8n, 7n, False{}, Nil{}, more_6_32_4x8_p())

def more_6_32_8x4_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 4n}, 8n, 4n, 7n, False{}, Nil{})):
  {==}

def more_6_32_8x4_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{4n}, 8n, 4n, 7n, False{}, Nil{})):
  {==}

def more_6_32_8x4_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 8n, 4n, 7n, False{}, Nil{})):
  D.path_join(Nil{}, 4n, 8n, 4n, 7n, False{}, Nil{}, more_6_32_8x4_p_1(), more_6_32_8x4_p_rest())

def more_6_32_8x4() -> D.Yes(D.box_scan(8n, 4n, 7n, False{}, Nil{})):
  D.path_box(8n, 4n, 7n, False{}, Nil{}, more_6_32_8x4_p())

def more_6_32_16x2_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 16n, 2n, 7n, False{}, Nil{})):
  {==}

def more_6_32_16x2() -> D.Yes(D.box_scan(16n, 2n, 7n, False{}, Nil{})):
  D.path_box(16n, 2n, 7n, False{}, Nil{}, more_6_32_16x2_p())

def more_6_32_3x11_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 3n, 11n, 7n, False{}, Nil{})):
  {==}

def more_6_32_3x11() -> D.Yes(D.box_scan(3n, 11n, 7n, False{}, Nil{})):
  D.path_box(3n, 11n, 7n, False{}, Nil{}, more_6_32_3x11_p())

def more_6_32_11x3_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 11n, 3n, 7n, False{}, Nil{})):
  {==}

def more_6_32_11x3() -> D.Yes(D.box_scan(11n, 3n, 7n, False{}, Nil{})):
  D.path_box(11n, 3n, 7n, False{}, Nil{}, more_6_32_11x3_p())

def more_6_32_cover() -> D.Yes(D.covered(S.cells(19n, 19n), [32n, 33n], [S.Cell{2n, 16n}, S.Cell{4n, 8n}, S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}])):
  {==}

def more_6_32() -> D.Clean(19n, 7n, False{}, [32n, 33n], Nil{}):
  D.clean_from(19n, 7n, False{}, [32n, 33n], Nil{}, [S.Cell{2n, 16n}, S.Cell{4n, 8n}, S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}], more_6_32_cover(),
    D.add_box(2n, 16n, [S.Cell{4n, 8n}, S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}], 7n, False{}, Nil{}, more_6_32_2x16(),
    D.add_box(4n, 8n, [S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}], 7n, False{}, Nil{}, more_6_32_4x8(),
    D.add_box(8n, 4n, [S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}], 7n, False{}, Nil{}, more_6_32_8x4(),
    D.add_box(16n, 2n, [S.Cell{3n, 11n}, S.Cell{11n, 3n}], 7n, False{}, Nil{}, more_6_32_16x2(),
    D.add_box(3n, 11n, [S.Cell{11n, 3n}], 7n, False{}, Nil{}, more_6_32_3x11(),
    D.add_box(11n, 3n, Nil{}, 7n, False{}, Nil{}, more_6_32_11x3(),
    {==})))))))
