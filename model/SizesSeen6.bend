import Base
import ./Arith.bend as A
import ./SharedSize.bend as S
import ./SizesDraw.bend as D
import ./SizesLists.bend as Li

# Written by explore/sizes/pieces.py. Each {==} goes through some of the ways to stand the smelters.

def seen_6_3x9() -> D.Yes(D.box_scan(3n, 9n, 6n, True{}, Nil{})):
  {==}

def seen_6_9x3() -> D.Yes(D.box_scan(9n, 3n, 6n, True{}, Nil{})):
  {==}

def seen_6_2x14() -> D.Yes(D.box_scan(2n, 14n, 6n, True{}, Nil{})):
  {==}

def seen_6_4x7() -> D.Yes(D.box_scan(4n, 7n, 6n, True{}, Nil{})):
  {==}

def seen_6_7x4() -> D.Yes(D.box_scan(7n, 4n, 6n, True{}, Nil{})):
  {==}

def seen_6_14x2() -> D.Yes(D.box_scan(14n, 2n, 6n, True{}, Nil{})):
  {==}

def seen_6_2x15_1() -> D.Yes(D.starts(1n, S.cells(A.pred(2n), A.pred(15n)), 6n, True{}, 2n, 15n, Nil{})):
  {==}

def seen_6_2x15_rest() -> D.Yes(D.scan(D.drop(1n, S.cells(A.pred(2n), A.pred(15n))), 6n, True{}, 2n, 15n, Nil{}, Nil{})):
  {==}

def seen_6_2x15() -> D.Yes(D.box_scan(2n, 15n, 6n, True{}, Nil{})):
  D.box_first(1n, 2n, 15n, 6n, True{}, Nil{}, seen_6_2x15_1(), seen_6_2x15_rest())

def seen_6_3x10() -> D.Yes(D.box_scan(3n, 10n, 6n, True{}, Nil{})):
  {==}

def seen_6_5x6() -> D.Yes(D.box_scan(5n, 6n, 6n, True{}, Nil{})):
  {==}

def seen_6_6x5_1() -> D.Yes(D.starts(6n, S.cells(A.pred(6n), A.pred(5n)), 6n, True{}, 6n, 5n, Nil{})):
  {==}

def seen_6_6x5_rest() -> D.Yes(D.scan(D.drop(6n, S.cells(A.pred(6n), A.pred(5n))), 6n, True{}, 6n, 5n, Nil{}, Nil{})):
  {==}

def seen_6_6x5() -> D.Yes(D.box_scan(6n, 5n, 6n, True{}, Nil{})):
  D.box_first(6n, 6n, 5n, 6n, True{}, Nil{}, seen_6_6x5_1(), seen_6_6x5_rest())

def seen_6_10x3() -> D.Yes(D.box_scan(10n, 3n, 6n, True{}, Nil{})):
  {==}

def seen_6_15x2_1() -> D.Yes(D.starts(1n, S.cells(A.pred(15n), A.pred(2n)), 6n, True{}, 15n, 2n, Nil{})):
  {==}

def seen_6_15x2_rest() -> D.Yes(D.scan(D.drop(1n, S.cells(A.pred(15n), A.pred(2n))), 6n, True{}, 15n, 2n, Nil{}, Nil{})):
  {==}

def seen_6_15x2() -> D.Yes(D.box_scan(15n, 2n, 6n, True{}, Nil{})):
  D.box_first(1n, 15n, 2n, 6n, True{}, Nil{}, seen_6_15x2_1(), seen_6_15x2_rest())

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

def more_6_3x9() -> D.Yes(D.box_scan(3n, 9n, 7n, False{}, Nil{})):
  {==}

def more_6_9x3() -> D.Yes(D.box_scan(9n, 3n, 7n, False{}, Nil{})):
  {==}

def more_6_2x14() -> D.Yes(D.box_scan(2n, 14n, 7n, False{}, Nil{})):
  {==}

def more_6_4x7() -> D.Yes(D.box_scan(4n, 7n, 7n, False{}, Nil{})):
  {==}

def more_6_7x4() -> D.Yes(D.box_scan(7n, 4n, 7n, False{}, Nil{})):
  {==}

def more_6_14x2() -> D.Yes(D.box_scan(14n, 2n, 7n, False{}, Nil{})):
  {==}

def more_6_2x15() -> D.Yes(D.box_scan(2n, 15n, 7n, False{}, Nil{})):
  {==}

def more_6_3x10() -> D.Yes(D.box_scan(3n, 10n, 7n, False{}, Nil{})):
  {==}

def more_6_5x6() -> D.Yes(D.box_scan(5n, 6n, 7n, False{}, Nil{})):
  {==}

def more_6_6x5() -> D.Yes(D.box_scan(6n, 5n, 7n, False{}, Nil{})):
  {==}

def more_6_10x3() -> D.Yes(D.box_scan(10n, 3n, 7n, False{}, Nil{})):
  {==}

def more_6_15x2() -> D.Yes(D.box_scan(15n, 2n, 7n, False{}, Nil{})):
  {==}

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

def seen_6_32_2x16_1_1() -> D.Yes(D.next_ways(0n, 2n, S.cells(A.pred(2n), A.pred(16n)), 6n, True{}, 2n, 16n, Li.left_32())):
  {==}

def seen_6_32_2x16_1_rest() -> D.Yes(D.next_rest(2n, S.cells(A.pred(2n), A.pred(16n)), 6n, True{}, 2n, 16n, Li.left_32())):
  {==}

def seen_6_32_2x16_1() -> D.Yes(D.starts(1n, S.cells(A.pred(2n), A.pred(16n)), 6n, True{}, 2n, 16n, Li.left_32())):
  D.next_join(2n, S.cells(A.pred(2n), A.pred(16n)), 6n, True{}, 2n, 16n, Li.left_32(), seen_6_32_2x16_1_1(), seen_6_32_2x16_1_rest())

def seen_6_32_2x16_2() -> D.Yes(D.starts(1n, D.drop(1n, S.cells(A.pred(2n), A.pred(16n))), 6n, True{}, 2n, 16n, Li.left_32())):
  {==}

def seen_6_32_2x16_rest() -> D.Yes(D.scan(D.drop(1n, D.drop(1n, S.cells(A.pred(2n), A.pred(16n)))), 6n, True{}, 2n, 16n, Li.left_32(), Nil{})):
  {==}

def seen_6_32_2x16() -> D.Yes(D.box_scan(2n, 16n, 6n, True{}, Li.left_32())):
  D.box_first(1n, 2n, 16n, 6n, True{}, Li.left_32(), seen_6_32_2x16_1(), D.first_join(1n, D.drop(1n, S.cells(A.pred(2n), A.pred(16n))), 6n, True{}, 2n, 16n, Li.left_32(), seen_6_32_2x16_2(), seen_6_32_2x16_rest()))

def seen_6_32_4x8_1_1() -> D.Yes(D.next_ways(0n, 2n, S.cells(A.pred(4n), A.pred(8n)), 6n, True{}, 4n, 8n, Li.left_32())):
  {==}

def seen_6_32_4x8_1_rest() -> D.Yes(D.next_rest(2n, S.cells(A.pred(4n), A.pred(8n)), 6n, True{}, 4n, 8n, Li.left_32())):
  {==}

def seen_6_32_4x8_1() -> D.Yes(D.starts(1n, S.cells(A.pred(4n), A.pred(8n)), 6n, True{}, 4n, 8n, Li.left_32())):
  D.next_join(2n, S.cells(A.pred(4n), A.pred(8n)), 6n, True{}, 4n, 8n, Li.left_32(), seen_6_32_4x8_1_1(), seen_6_32_4x8_1_rest())

def seen_6_32_4x8_2() -> D.Yes(D.starts(1n, D.drop(1n, S.cells(A.pred(4n), A.pred(8n))), 6n, True{}, 4n, 8n, Li.left_32())):
  {==}

def seen_6_32_4x8_3() -> D.Yes(D.starts(1n, D.drop(1n, D.drop(1n, S.cells(A.pred(4n), A.pred(8n)))), 6n, True{}, 4n, 8n, Li.left_32())):
  {==}

def seen_6_32_4x8_rest() -> D.Yes(D.scan(D.drop(1n, D.drop(1n, D.drop(1n, S.cells(A.pred(4n), A.pred(8n))))), 6n, True{}, 4n, 8n, Li.left_32(), Nil{})):
  {==}

def seen_6_32_4x8() -> D.Yes(D.box_scan(4n, 8n, 6n, True{}, Li.left_32())):
  D.box_first(1n, 4n, 8n, 6n, True{}, Li.left_32(), seen_6_32_4x8_1(), D.first_join(1n, D.drop(1n, S.cells(A.pred(4n), A.pred(8n))), 6n, True{}, 4n, 8n, Li.left_32(), seen_6_32_4x8_2(), D.first_join(1n, D.drop(1n, D.drop(1n, S.cells(A.pred(4n), A.pred(8n)))), 6n, True{}, 4n, 8n, Li.left_32(), seen_6_32_4x8_3(), seen_6_32_4x8_rest())))

def seen_6_32_8x4_1_1() -> D.Yes(D.next_ways(0n, 2n, S.cells(A.pred(8n), A.pred(4n)), 6n, True{}, 8n, 4n, Li.left_32())):
  {==}

def seen_6_32_8x4_1_rest() -> D.Yes(D.next_rest(2n, S.cells(A.pred(8n), A.pred(4n)), 6n, True{}, 8n, 4n, Li.left_32())):
  {==}

def seen_6_32_8x4_1() -> D.Yes(D.starts(1n, S.cells(A.pred(8n), A.pred(4n)), 6n, True{}, 8n, 4n, Li.left_32())):
  D.next_join(2n, S.cells(A.pred(8n), A.pred(4n)), 6n, True{}, 8n, 4n, Li.left_32(), seen_6_32_8x4_1_1(), seen_6_32_8x4_1_rest())

def seen_6_32_8x4_2() -> D.Yes(D.starts(1n, D.drop(1n, S.cells(A.pred(8n), A.pred(4n))), 6n, True{}, 8n, 4n, Li.left_32())):
  {==}

def seen_6_32_8x4_rest() -> D.Yes(D.scan(D.drop(1n, D.drop(1n, S.cells(A.pred(8n), A.pred(4n)))), 6n, True{}, 8n, 4n, Li.left_32(), Nil{})):
  {==}

def seen_6_32_8x4() -> D.Yes(D.box_scan(8n, 4n, 6n, True{}, Li.left_32())):
  D.box_first(1n, 8n, 4n, 6n, True{}, Li.left_32(), seen_6_32_8x4_1(), D.first_join(1n, D.drop(1n, S.cells(A.pred(8n), A.pred(4n))), 6n, True{}, 8n, 4n, Li.left_32(), seen_6_32_8x4_2(), seen_6_32_8x4_rest()))

def seen_6_32_16x2_1_1() -> D.Yes(D.next_ways(0n, 2n, S.cells(A.pred(16n), A.pred(2n)), 6n, True{}, 16n, 2n, Li.left_32())):
  {==}

def seen_6_32_16x2_1_rest() -> D.Yes(D.next_rest(2n, S.cells(A.pred(16n), A.pred(2n)), 6n, True{}, 16n, 2n, Li.left_32())):
  {==}

def seen_6_32_16x2_1() -> D.Yes(D.starts(1n, S.cells(A.pred(16n), A.pred(2n)), 6n, True{}, 16n, 2n, Li.left_32())):
  D.next_join(2n, S.cells(A.pred(16n), A.pred(2n)), 6n, True{}, 16n, 2n, Li.left_32(), seen_6_32_16x2_1_1(), seen_6_32_16x2_1_rest())

def seen_6_32_16x2_2() -> D.Yes(D.starts(1n, D.drop(1n, S.cells(A.pred(16n), A.pred(2n))), 6n, True{}, 16n, 2n, Li.left_32())):
  {==}

def seen_6_32_16x2_rest() -> D.Yes(D.scan(D.drop(1n, D.drop(1n, S.cells(A.pred(16n), A.pred(2n)))), 6n, True{}, 16n, 2n, Li.left_32(), Nil{})):
  {==}

def seen_6_32_16x2() -> D.Yes(D.box_scan(16n, 2n, 6n, True{}, Li.left_32())):
  D.box_first(1n, 16n, 2n, 6n, True{}, Li.left_32(), seen_6_32_16x2_1(), D.first_join(1n, D.drop(1n, S.cells(A.pred(16n), A.pred(2n))), 6n, True{}, 16n, 2n, Li.left_32(), seen_6_32_16x2_2(), seen_6_32_16x2_rest()))

def seen_6_32_3x11() -> D.Yes(D.box_scan(3n, 11n, 6n, True{}, Li.left_32())):
  {==}

def seen_6_32_11x3_1() -> D.Yes(D.starts(6n, S.cells(A.pred(11n), A.pred(3n)), 6n, True{}, 11n, 3n, Li.left_32())):
  {==}

def seen_6_32_11x3_rest() -> D.Yes(D.scan(D.drop(6n, S.cells(A.pred(11n), A.pred(3n))), 6n, True{}, 11n, 3n, Li.left_32(), Nil{})):
  {==}

def seen_6_32_11x3() -> D.Yes(D.box_scan(11n, 3n, 6n, True{}, Li.left_32())):
  D.box_first(6n, 11n, 3n, 6n, True{}, Li.left_32(), seen_6_32_11x3_1(), seen_6_32_11x3_rest())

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

def more_6_32_2x16() -> D.Yes(D.box_scan(2n, 16n, 7n, False{}, Nil{})):
  {==}

def more_6_32_4x8_1() -> D.Yes(D.starts(3n, S.cells(A.pred(4n), A.pred(8n)), 7n, False{}, 4n, 8n, Nil{})):
  {==}

def more_6_32_4x8_rest() -> D.Yes(D.scan(D.drop(3n, S.cells(A.pred(4n), A.pred(8n))), 7n, False{}, 4n, 8n, Nil{}, Nil{})):
  {==}

def more_6_32_4x8() -> D.Yes(D.box_scan(4n, 8n, 7n, False{}, Nil{})):
  D.box_first(3n, 4n, 8n, 7n, False{}, Nil{}, more_6_32_4x8_1(), more_6_32_4x8_rest())

def more_6_32_8x4_1() -> D.Yes(D.starts(4n, S.cells(A.pred(8n), A.pred(4n)), 7n, False{}, 8n, 4n, Nil{})):
  {==}

def more_6_32_8x4_rest() -> D.Yes(D.scan(D.drop(4n, S.cells(A.pred(8n), A.pred(4n))), 7n, False{}, 8n, 4n, Nil{}, Nil{})):
  {==}

def more_6_32_8x4() -> D.Yes(D.box_scan(8n, 4n, 7n, False{}, Nil{})):
  D.box_first(4n, 8n, 4n, 7n, False{}, Nil{}, more_6_32_8x4_1(), more_6_32_8x4_rest())

def more_6_32_16x2() -> D.Yes(D.box_scan(16n, 2n, 7n, False{}, Nil{})):
  {==}

def more_6_32_3x11() -> D.Yes(D.box_scan(3n, 11n, 7n, False{}, Nil{})):
  {==}

def more_6_32_11x3() -> D.Yes(D.box_scan(11n, 3n, 7n, False{}, Nil{})):
  {==}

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
