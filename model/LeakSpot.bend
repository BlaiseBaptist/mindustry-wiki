# Where a raw item on the outlet belt is after each of its 29 steps to the end, one
# step at a time: the kernel runs out of fuel when it does them all at once.
import ./Machine.bend as M
import ./LeakTurn.bend as N

def next_spot(+p: Nat, +c: U32, +d: U32, +e: {N.spot(p) == c : U32}, +s: {M.lead(c, 18790482, M.one()) == d : U32}) -> {N.spot(1n+p) == d : U32}:
  Equal.trans(U32, N.spot(1n+p), M.lead(c, 18790482, M.one()), d, Equal.cong(U32, U32, x => M.lead(x, 18790482, M.one()), N.spot(p), c, e), s)

def spot_0() -> {N.spot(0n) == 0 : U32}:
  {==}

def step_1() -> {M.lead(0, 18790482, M.one()) == 18790482 : U32}:
  {==}

def spot_1() -> {N.spot(1n) == 18790482 : U32}:
  next_spot(0n, 0, 18790482, spot_0(), step_1())

def step_2() -> {M.lead(18790482, 18790482, M.one()) == 37580964 : U32}:
  {==}

def spot_2() -> {N.spot(2n) == 37580964 : U32}:
  next_spot(1n, 18790482, 37580964, spot_1(), step_2())

def step_3() -> {M.lead(37580964, 18790482, M.one()) == 56371448 : U32}:
  {==}

def spot_3() -> {N.spot(3n) == 56371448 : U32}:
  next_spot(2n, 37580964, 56371448, spot_2(), step_3())

def step_4() -> {M.lead(56371448, 18790482, M.one()) == 75161928 : U32}:
  {==}

def spot_4() -> {N.spot(4n) == 75161928 : U32}:
  next_spot(3n, 56371448, 75161928, spot_3(), step_4())

def step_5() -> {M.lead(75161928, 18790482, M.one()) == 93952408 : U32}:
  {==}

def spot_5() -> {N.spot(5n) == 93952408 : U32}:
  next_spot(4n, 75161928, 93952408, spot_4(), step_5())

def step_6() -> {M.lead(93952408, 18790482, M.one()) == 112742888 : U32}:
  {==}

def spot_6() -> {N.spot(6n) == 112742888 : U32}:
  next_spot(5n, 93952408, 112742888, spot_5(), step_6())

def step_7() -> {M.lead(112742888, 18790482, M.one()) == 131533368 : U32}:
  {==}

def spot_7() -> {N.spot(7n) == 131533368 : U32}:
  next_spot(6n, 112742888, 131533368, spot_6(), step_7())

def step_8() -> {M.lead(131533368, 18790482, M.one()) == 150323856 : U32}:
  {==}

def spot_8() -> {N.spot(8n) == 150323856 : U32}:
  next_spot(7n, 131533368, 150323856, spot_7(), step_8())

def step_9() -> {M.lead(150323856, 18790482, M.one()) == 169114336 : U32}:
  {==}

def spot_9() -> {N.spot(9n) == 169114336 : U32}:
  next_spot(8n, 150323856, 169114336, spot_8(), step_9())

def step_10() -> {M.lead(169114336, 18790482, M.one()) == 187904816 : U32}:
  {==}

def spot_10() -> {N.spot(10n) == 187904816 : U32}:
  next_spot(9n, 169114336, 187904816, spot_9(), step_10())

def step_11() -> {M.lead(187904816, 18790482, M.one()) == 206695296 : U32}:
  {==}

def spot_11() -> {N.spot(11n) == 206695296 : U32}:
  next_spot(10n, 187904816, 206695296, spot_10(), step_11())

def step_12() -> {M.lead(206695296, 18790482, M.one()) == 225485776 : U32}:
  {==}

def spot_12() -> {N.spot(12n) == 225485776 : U32}:
  next_spot(11n, 206695296, 225485776, spot_11(), step_12())

def step_13() -> {M.lead(225485776, 18790482, M.one()) == 244276256 : U32}:
  {==}

def spot_13() -> {N.spot(13n) == 244276256 : U32}:
  next_spot(12n, 225485776, 244276256, spot_12(), step_13())

def step_14() -> {M.lead(244276256, 18790482, M.one()) == 263066736 : U32}:
  {==}

def spot_14() -> {N.spot(14n) == 263066736 : U32}:
  next_spot(13n, 244276256, 263066736, spot_13(), step_14())

def step_15() -> {M.lead(263066736, 18790482, M.one()) == 281857216 : U32}:
  {==}

def spot_15() -> {N.spot(15n) == 281857216 : U32}:
  next_spot(14n, 263066736, 281857216, spot_14(), step_15())

def step_16() -> {M.lead(281857216, 18790482, M.one()) == 300647712 : U32}:
  {==}

def spot_16() -> {N.spot(16n) == 300647712 : U32}:
  next_spot(15n, 281857216, 300647712, spot_15(), step_16())

def step_17() -> {M.lead(300647712, 18790482, M.one()) == 319438208 : U32}:
  {==}

def spot_17() -> {N.spot(17n) == 319438208 : U32}:
  next_spot(16n, 300647712, 319438208, spot_16(), step_17())

def step_18() -> {M.lead(319438208, 18790482, M.one()) == 338228704 : U32}:
  {==}

def spot_18() -> {N.spot(18n) == 338228704 : U32}:
  next_spot(17n, 319438208, 338228704, spot_17(), step_18())

def step_19() -> {M.lead(338228704, 18790482, M.one()) == 357019200 : U32}:
  {==}

def spot_19() -> {N.spot(19n) == 357019200 : U32}:
  next_spot(18n, 338228704, 357019200, spot_18(), step_19())

def step_20() -> {M.lead(357019200, 18790482, M.one()) == 375809696 : U32}:
  {==}

def spot_20() -> {N.spot(20n) == 375809696 : U32}:
  next_spot(19n, 357019200, 375809696, spot_19(), step_20())

def step_21() -> {M.lead(375809696, 18790482, M.one()) == 394600192 : U32}:
  {==}

def spot_21() -> {N.spot(21n) == 394600192 : U32}:
  next_spot(20n, 375809696, 394600192, spot_20(), step_21())

def step_22() -> {M.lead(394600192, 18790482, M.one()) == 413390688 : U32}:
  {==}

def spot_22() -> {N.spot(22n) == 413390688 : U32}:
  next_spot(21n, 394600192, 413390688, spot_21(), step_22())

def step_23() -> {M.lead(413390688, 18790482, M.one()) == 432181184 : U32}:
  {==}

def spot_23() -> {N.spot(23n) == 432181184 : U32}:
  next_spot(22n, 413390688, 432181184, spot_22(), step_23())

def step_24() -> {M.lead(432181184, 18790482, M.one()) == 450971680 : U32}:
  {==}

def spot_24() -> {N.spot(24n) == 450971680 : U32}:
  next_spot(23n, 432181184, 450971680, spot_23(), step_24())

def step_25() -> {M.lead(450971680, 18790482, M.one()) == 469762176 : U32}:
  {==}

def spot_25() -> {N.spot(25n) == 469762176 : U32}:
  next_spot(24n, 450971680, 469762176, spot_24(), step_25())

def step_26() -> {M.lead(469762176, 18790482, M.one()) == 488552672 : U32}:
  {==}

def spot_26() -> {N.spot(26n) == 488552672 : U32}:
  next_spot(25n, 469762176, 488552672, spot_25(), step_26())

def step_27() -> {M.lead(488552672, 18790482, M.one()) == 507343168 : U32}:
  {==}

def spot_27() -> {N.spot(27n) == 507343168 : U32}:
  next_spot(26n, 488552672, 507343168, spot_26(), step_27())

def step_28() -> {M.lead(507343168, 18790482, M.one()) == 526133664 : U32}:
  {==}

def spot_28() -> {N.spot(28n) == 526133664 : U32}:
  next_spot(27n, 507343168, 526133664, spot_27(), step_28())

def step_29() -> {M.lead(526133664, 18790482, M.one()) == 536870912 : U32}:
  {==}

def spot_29() -> {N.spot(29n) == 536870912 : U32}:
  next_spot(28n, 526133664, 536870912, spot_28(), step_29())

def over_one() -> {U32.is_le(M.one(), 536870912) == True{} : Bool}:
  {==}

def across() -> {U32.is_le(M.one(), N.spot(29n)) == True{} : Bool}:
  %Equal.sym(U32, N.spot(29n), 536870912, spot_29()) : {U32.is_le(M.one(), _) == True{} : Bool}
  over_one()
