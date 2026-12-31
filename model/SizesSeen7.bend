import Base
import ./Arith.bend as A
import ./SharedSize.bend as S
import ./SizesDraw.bend as D
import ./SizesLists.bend as Li

# Written by explore/sizes/pieces.py. Each {==} goes through some of the ways to stand the smelters.

def seen_7_2x16_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 2n, 16n, 7n, True{}, Nil{})):
  {==}

def seen_7_2x16() -> D.Yes(D.box_scan(2n, 16n, 7n, True{}, Nil{})):
  D.path_box(2n, 16n, 7n, True{}, Nil{}, seen_7_2x16_p())

def seen_7_4x8_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 3n}, 4n, 8n, 7n, True{}, Nil{})):
  {==}

def seen_7_4x8_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{3n}, 4n, 8n, 7n, True{}, Nil{})):
  {==}

def seen_7_4x8_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 4n, 8n, 7n, True{}, Nil{})):
  D.path_join(Nil{}, 3n, 4n, 8n, 7n, True{}, Nil{}, seen_7_4x8_p_1(), seen_7_4x8_p_rest())

def seen_7_4x8() -> D.Yes(D.box_scan(4n, 8n, 7n, True{}, Nil{})):
  D.path_box(4n, 8n, 7n, True{}, Nil{}, seen_7_4x8_p())

def seen_7_8x4_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 4n}, 8n, 4n, 7n, True{}, Nil{})):
  {==}

def seen_7_8x4_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{4n}, 8n, 4n, 7n, True{}, Nil{})):
  {==}

def seen_7_8x4_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 8n, 4n, 7n, True{}, Nil{})):
  D.path_join(Nil{}, 4n, 8n, 4n, 7n, True{}, Nil{}, seen_7_8x4_p_1(), seen_7_8x4_p_rest())

def seen_7_8x4() -> D.Yes(D.box_scan(8n, 4n, 7n, True{}, Nil{})):
  D.path_box(8n, 4n, 7n, True{}, Nil{}, seen_7_8x4_p())

def seen_7_16x2_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 16n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_16x2() -> D.Yes(D.box_scan(16n, 2n, 7n, True{}, Nil{})):
  D.path_box(16n, 2n, 7n, True{}, Nil{}, seen_7_16x2_p())

def seen_7_3x11_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 3n, 11n, 7n, True{}, Nil{})):
  {==}

def seen_7_3x11() -> D.Yes(D.box_scan(3n, 11n, 7n, True{}, Nil{})):
  D.path_box(3n, 11n, 7n, True{}, Nil{}, seen_7_3x11_p())

def seen_7_11x3_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 11n, 3n, 7n, True{}, Nil{})):
  {==}

def seen_7_11x3() -> D.Yes(D.box_scan(11n, 3n, 7n, True{}, Nil{})):
  D.path_box(11n, 3n, 7n, True{}, Nil{}, seen_7_11x3_p())

def seen_7_2x17_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 2n}, 2n, 17n, 7n, True{}, Nil{})):
  {==}

def seen_7_2x17_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{2n}, 2n, 17n, 7n, True{}, Nil{})):
  {==}

def seen_7_2x17_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 2n, 17n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(Nil{}, 0n), 2n, 2n, 17n, 7n, True{}, Nil{}, seen_7_2x17_p_1_all_1(), seen_7_2x17_p_1_all_rest())

def seen_7_2x17_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 2n, 17n, 7n, True{}, Nil{})):
  D.path_one(Nil{}, 0n, 2n, 17n, 7n, True{}, Nil{}, seen_7_2x17_p_1_all())

def seen_7_2x17_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{1n}, 2n, 17n, 7n, True{}, Nil{})):
  {==}

def seen_7_2x17_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 2n, 17n, 7n, True{}, Nil{})):
  D.path_join(Nil{}, 1n, 2n, 17n, 7n, True{}, Nil{}, seen_7_2x17_p_1(), seen_7_2x17_p_rest())

def seen_7_2x17() -> D.Yes(D.box_scan(2n, 17n, 7n, True{}, Nil{})):
  D.path_box(2n, 17n, 7n, True{}, Nil{}, seen_7_2x17_p())

def seen_7_17x2_p_1_all_1() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Next{0n, 2n}, 17n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_17x2_p_1_all_rest() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{2n}, 17n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_17x2_p_1_all() -> D.Yes(D.path(D.snoc(Nil{}, 0n), D.Rest{0n}, 17n, 2n, 7n, True{}, Nil{})):
  D.path_join(D.snoc(Nil{}, 0n), 2n, 17n, 2n, 7n, True{}, Nil{}, seen_7_17x2_p_1_all_1(), seen_7_17x2_p_1_all_rest())

def seen_7_17x2_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 17n, 2n, 7n, True{}, Nil{})):
  D.path_one(Nil{}, 0n, 17n, 2n, 7n, True{}, Nil{}, seen_7_17x2_p_1_all())

def seen_7_17x2_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{1n}, 17n, 2n, 7n, True{}, Nil{})):
  {==}

def seen_7_17x2_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 17n, 2n, 7n, True{}, Nil{})):
  D.path_join(Nil{}, 1n, 17n, 2n, 7n, True{}, Nil{}, seen_7_17x2_p_1(), seen_7_17x2_p_rest())

def seen_7_17x2() -> D.Yes(D.box_scan(17n, 2n, 7n, True{}, Nil{})):
  D.path_box(17n, 2n, 7n, True{}, Nil{}, seen_7_17x2_p())

def seen_7_5x7_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 5n, 7n, 7n, True{}, Nil{})):
  {==}

def seen_7_5x7_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 2n}, 5n, 7n, 7n, True{}, Nil{})):
  {==}

def seen_7_5x7_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(1n, 2n)}, 5n, 7n, 7n, True{}, Nil{})):
  {==}

def seen_7_5x7_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 5n, 7n, 7n, True{}, Nil{})):
  D.path_join(Nil{}, Nat.add(1n, 2n), 5n, 7n, 7n, True{}, Nil{}, D.path_add(Nil{}, 1n, 2n, 5n, 7n, 7n, True{}, Nil{}, seen_7_5x7_p_1(), seen_7_5x7_p_2()), seen_7_5x7_p_rest())

def seen_7_5x7() -> D.Yes(D.box_scan(5n, 7n, 7n, True{}, Nil{})):
  D.path_box(5n, 7n, 7n, True{}, Nil{}, seen_7_5x7_p())

def seen_7_7x5_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 1n}, 7n, 5n, 7n, True{}, Nil{})):
  {==}

def seen_7_7x5_p_2() -> D.Yes(D.path(Nil{}, D.Next{1n, 2n}, 7n, 5n, 7n, True{}, Nil{})):
  {==}

def seen_7_7x5_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{Nat.add(1n, 2n)}, 7n, 5n, 7n, True{}, Nil{})):
  {==}

def seen_7_7x5_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 7n, 5n, 7n, True{}, Nil{})):
  D.path_join(Nil{}, Nat.add(1n, 2n), 7n, 5n, 7n, True{}, Nil{}, D.path_add(Nil{}, 1n, 2n, 7n, 5n, 7n, True{}, Nil{}, seen_7_7x5_p_1(), seen_7_7x5_p_2()), seen_7_7x5_p_rest())

def seen_7_7x5() -> D.Yes(D.box_scan(7n, 5n, 7n, True{}, Nil{})):
  D.path_box(7n, 5n, 7n, True{}, Nil{}, seen_7_7x5_p())

def seen_7_cover() -> D.Yes(D.covered(S.cells(19n, 19n), [31n, 32n, 33n, 34n, 35n], [S.Cell{2n, 16n}, S.Cell{4n, 8n}, S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}])):
  {==}

def seen_7() -> D.Clean(19n, 7n, True{}, [31n, 32n, 33n, 34n, 35n], Nil{}):
  D.clean_from(19n, 7n, True{}, [31n, 32n, 33n, 34n, 35n], Nil{}, [S.Cell{2n, 16n}, S.Cell{4n, 8n}, S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], seen_7_cover(),
    D.add_box(2n, 16n, [S.Cell{4n, 8n}, S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 7n, True{}, Nil{}, seen_7_2x16(),
    D.add_box(4n, 8n, [S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 7n, True{}, Nil{}, seen_7_4x8(),
    D.add_box(8n, 4n, [S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 7n, True{}, Nil{}, seen_7_8x4(),
    D.add_box(16n, 2n, [S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 7n, True{}, Nil{}, seen_7_16x2(),
    D.add_box(3n, 11n, [S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 7n, True{}, Nil{}, seen_7_3x11(),
    D.add_box(11n, 3n, [S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 7n, True{}, Nil{}, seen_7_11x3(),
    D.add_box(2n, 17n, [S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 7n, True{}, Nil{}, seen_7_2x17(),
    D.add_box(17n, 2n, [S.Cell{5n, 7n}, S.Cell{7n, 5n}], 7n, True{}, Nil{}, seen_7_17x2(),
    D.add_box(5n, 7n, [S.Cell{7n, 5n}], 7n, True{}, Nil{}, seen_7_5x7(),
    D.add_box(7n, 5n, Nil{}, 7n, True{}, Nil{}, seen_7_7x5(),
    {==})))))))))))

def more_7_2x16_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 2n, 16n, 8n, False{}, Nil{})):
  {==}

def more_7_2x16() -> D.Yes(D.box_scan(2n, 16n, 8n, False{}, Nil{})):
  D.path_box(2n, 16n, 8n, False{}, Nil{}, more_7_2x16_p())

def more_7_4x8_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 4n, 8n, 8n, False{}, Nil{})):
  {==}

def more_7_4x8() -> D.Yes(D.box_scan(4n, 8n, 8n, False{}, Nil{})):
  D.path_box(4n, 8n, 8n, False{}, Nil{}, more_7_4x8_p())

def more_7_8x4_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 8n, 4n, 8n, False{}, Nil{})):
  {==}

def more_7_8x4() -> D.Yes(D.box_scan(8n, 4n, 8n, False{}, Nil{})):
  D.path_box(8n, 4n, 8n, False{}, Nil{}, more_7_8x4_p())

def more_7_16x2_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 16n, 2n, 8n, False{}, Nil{})):
  {==}

def more_7_16x2() -> D.Yes(D.box_scan(16n, 2n, 8n, False{}, Nil{})):
  D.path_box(16n, 2n, 8n, False{}, Nil{}, more_7_16x2_p())

def more_7_3x11_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 3n, 11n, 8n, False{}, Nil{})):
  {==}

def more_7_3x11() -> D.Yes(D.box_scan(3n, 11n, 8n, False{}, Nil{})):
  D.path_box(3n, 11n, 8n, False{}, Nil{}, more_7_3x11_p())

def more_7_11x3_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 11n, 3n, 8n, False{}, Nil{})):
  {==}

def more_7_11x3() -> D.Yes(D.box_scan(11n, 3n, 8n, False{}, Nil{})):
  D.path_box(11n, 3n, 8n, False{}, Nil{}, more_7_11x3_p())

def more_7_2x17_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 2n, 17n, 8n, False{}, Nil{})):
  {==}

def more_7_2x17() -> D.Yes(D.box_scan(2n, 17n, 8n, False{}, Nil{})):
  D.path_box(2n, 17n, 8n, False{}, Nil{}, more_7_2x17_p())

def more_7_17x2_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 17n, 2n, 8n, False{}, Nil{})):
  {==}

def more_7_17x2() -> D.Yes(D.box_scan(17n, 2n, 8n, False{}, Nil{})):
  D.path_box(17n, 2n, 8n, False{}, Nil{}, more_7_17x2_p())

def more_7_5x7_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 2n}, 5n, 7n, 8n, False{}, Nil{})):
  {==}

def more_7_5x7_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{2n}, 5n, 7n, 8n, False{}, Nil{})):
  {==}

def more_7_5x7_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 5n, 7n, 8n, False{}, Nil{})):
  D.path_join(Nil{}, 2n, 5n, 7n, 8n, False{}, Nil{}, more_7_5x7_p_1(), more_7_5x7_p_rest())

def more_7_5x7() -> D.Yes(D.box_scan(5n, 7n, 8n, False{}, Nil{})):
  D.path_box(5n, 7n, 8n, False{}, Nil{}, more_7_5x7_p())

def more_7_7x5_p_1() -> D.Yes(D.path(Nil{}, D.Next{0n, 2n}, 7n, 5n, 8n, False{}, Nil{})):
  {==}

def more_7_7x5_p_rest() -> D.Yes(D.path(Nil{}, D.Rest{2n}, 7n, 5n, 8n, False{}, Nil{})):
  {==}

def more_7_7x5_p() -> D.Yes(D.path(Nil{}, D.Rest{0n}, 7n, 5n, 8n, False{}, Nil{})):
  D.path_join(Nil{}, 2n, 7n, 5n, 8n, False{}, Nil{}, more_7_7x5_p_1(), more_7_7x5_p_rest())

def more_7_7x5() -> D.Yes(D.box_scan(7n, 5n, 8n, False{}, Nil{})):
  D.path_box(7n, 5n, 8n, False{}, Nil{}, more_7_7x5_p())

def more_7_cover() -> D.Yes(D.covered(S.cells(19n, 19n), [31n, 32n, 33n, 34n, 35n], [S.Cell{2n, 16n}, S.Cell{4n, 8n}, S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}])):
  {==}

def more_7() -> D.Clean(19n, 8n, False{}, [31n, 32n, 33n, 34n, 35n], Nil{}):
  D.clean_from(19n, 8n, False{}, [31n, 32n, 33n, 34n, 35n], Nil{}, [S.Cell{2n, 16n}, S.Cell{4n, 8n}, S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], more_7_cover(),
    D.add_box(2n, 16n, [S.Cell{4n, 8n}, S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 8n, False{}, Nil{}, more_7_2x16(),
    D.add_box(4n, 8n, [S.Cell{8n, 4n}, S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 8n, False{}, Nil{}, more_7_4x8(),
    D.add_box(8n, 4n, [S.Cell{16n, 2n}, S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 8n, False{}, Nil{}, more_7_8x4(),
    D.add_box(16n, 2n, [S.Cell{3n, 11n}, S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 8n, False{}, Nil{}, more_7_16x2(),
    D.add_box(3n, 11n, [S.Cell{11n, 3n}, S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 8n, False{}, Nil{}, more_7_3x11(),
    D.add_box(11n, 3n, [S.Cell{2n, 17n}, S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 8n, False{}, Nil{}, more_7_11x3(),
    D.add_box(2n, 17n, [S.Cell{17n, 2n}, S.Cell{5n, 7n}, S.Cell{7n, 5n}], 8n, False{}, Nil{}, more_7_2x17(),
    D.add_box(17n, 2n, [S.Cell{5n, 7n}, S.Cell{7n, 5n}], 8n, False{}, Nil{}, more_7_17x2(),
    D.add_box(5n, 7n, [S.Cell{7n, 5n}], 8n, False{}, Nil{}, more_7_5x7(),
    D.add_box(7n, 5n, Nil{}, 8n, False{}, Nil{}, more_7_7x5(),
    {==})))))))))))
