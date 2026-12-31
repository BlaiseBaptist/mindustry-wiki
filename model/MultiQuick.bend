import Base
import ./Machine.bend as M
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta

# Every state of a titanium belt, with a count of visits: 0 only if it takes another
# item from behind, one less after each visit if nothing stops it, and at most 5 more
# after an item (MultiQuickUp.bend). Not the least number of visits: that can rise by 15.
# Written by explore/multi/gen_quick.py from the generator of PyraBelt.bend. The kernel checks the list.

def rows_join(xs: +List<Ta.Row>, +ys: +List<Ta.Row>, +rs: +List<Ta.Page>, +sp: U32, +most: Nat, +jam: Bool, +h: M.Yes(Ta.all_fine(xs, rs, sp, most, jam)), +i: M.Yes(Ta.all_fine(ys, rs, sp, most, jam))) ->
    M.Yes(Ta.all_fine(List.append(&2, Ta.Row, xs, ys), rs, sp, most, jam)):
  match xs:
    case Nil{}:
      i
    case Con{+r, +t}:
      Ta.both(Ta.fine(r, rs, sp, most, jam), Ta.all_fine(List.append(&2, Ta.Row, t, ys), rs, sp, most, jam),
        M.left(Ta.fine(r, rs, sp, most, jam), Ta.all_fine(t, rs, sp, most, jam), h),
        rows_join(t, ys, rs, sp, most, jam, M.right(Ta.fine(r, rs, sp, most, jam), Ta.all_fine(t, rs, sp, most, jam), h), i))

def swift_0_0() -> +List<Ta.Row>:
  [Ta.Row{Li.P0{}, 536870912, 0n, Ta.Ix{0n, 0n}, Ta.Ix{0n, 0n}, Ta.Ix{0n, 1n}},
    Ta.Row{Li.P1{0}, 536870912, 5n, Ta.Ix{0n, 2n}, Ta.Ix{0n, 2n}, Ta.Ix{0n, 34n}},
    Ta.Row{Li.P1{43003360}, 43003360, 4n, Ta.Ix{0n, 3n}, Ta.Ix{0n, 3n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{86006720}, 86006720, 3n, Ta.Ix{0n, 4n}, Ta.Ix{0n, 4n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{129010080}, 129010080, 2n, Ta.Ix{0n, 5n}, Ta.Ix{0n, 5n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{172013440}, 172013440, 1n, Ta.Ix{0n, 6n}, Ta.Ix{0n, 6n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P1{215016800}, 215016800, 0n, Ta.Ix{0n, 7n}, Ta.Ix{0n, 7n}, Ta.Ix{0n, 39n}},
    Ta.Row{Li.P1{258020160}, 258020160, 0n, Ta.Ix{0n, 8n}, Ta.Ix{0n, 8n}, Ta.Ix{1n, 1n}}]

def swift_0_1() -> +List<Ta.Row>:
  [Ta.Row{Li.P1{301023520}, 301023520, 0n, Ta.Ix{0n, 10n}, Ta.Ix{0n, 10n}, Ta.Ix{1n, 4n}},
    Ta.Row{Li.P1{322391008}, 322391008, 0n, Ta.Ix{0n, 14n}, Ta.Ix{0n, 14n}, Ta.Ix{1n, 8n}},
    Ta.Row{Li.P1{344026880}, 344026880, 0n, Ta.Ix{0n, 15n}, Ta.Ix{0n, 15n}, Ta.Ix{1n, 11n}},
    Ta.Row{Li.P1{344295328}, 344295328, 0n, Ta.Ix{0n, 16n}, Ta.Ix{0n, 16n}, Ta.Ix{1n, 16n}},
    Ta.Row{Li.P1{344563744}, 344563744, 0n, Ta.Ix{0n, 17n}, Ta.Ix{0n, 17n}, Ta.Ix{1n, 21n}},
    Ta.Row{Li.P1{365125920}, 365125920, 0n, Ta.Ix{0n, 18n}, Ta.Ix{0n, 18n}, Ta.Ix{1n, 25n}},
    Ta.Row{Li.P1{365394368}, 365394368, 0n, Ta.Ix{0n, 19n}, Ta.Ix{0n, 19n}, Ta.Ix{1n, 30n}},
    Ta.Row{Li.P1{387030240}, 387030240, 0n, Ta.Ix{0n, 20n}, Ta.Ix{0n, 20n}, Ta.Ix{1n, 34n}}]

def swift_0_2() -> +List<Ta.Row>:
  [Ta.Row{Li.P1{387298688}, 387298688, 0n, Ta.Ix{0n, 21n}, Ta.Ix{0n, 21n}, Ta.Ix{2n, 0n}},
    Ta.Row{Li.P1{387567104}, 387567104, 0n, Ta.Ix{0n, 22n}, Ta.Ix{0n, 22n}, Ta.Ix{2n, 6n}},
    Ta.Row{Li.P1{408129280}, 408129280, 0n, Ta.Ix{0n, 23n}, Ta.Ix{0n, 23n}, Ta.Ix{2n, 11n}},
    Ta.Row{Li.P1{408397728}, 408397728, 0n, Ta.Ix{0n, 24n}, Ta.Ix{0n, 24n}, Ta.Ix{2n, 17n}},
    Ta.Row{Li.P1{430033600}, 430033600, 0n, Ta.Ix{0n, 25n}, Ta.Ix{0n, 25n}, Ta.Ix{2n, 22n}},
    Ta.Row{Li.P1{430302048}, 430302048, 0n, Ta.Ix{0n, 26n}, Ta.Ix{0n, 26n}, Ta.Ix{2n, 29n}},
    Ta.Row{Li.P1{430570464}, 430570464, 0n, Ta.Ix{0n, 27n}, Ta.Ix{0n, 27n}, Ta.Ix{2n, 36n}},
    Ta.Row{Li.P1{451132640}, 451132640, 0n, Ta.Ix{0n, 28n}, Ta.Ix{0n, 28n}, Ta.Ix{3n, 2n}}]

def swift_0_3() -> +List<Ta.Row>:
  [Ta.Row{Li.P1{451401088}, 451401088, 0n, Ta.Ix{0n, 29n}, Ta.Ix{0n, 29n}, Ta.Ix{3n, 9n}},
    Ta.Row{Li.P1{473036960}, 473036960, 0n, Ta.Ix{0n, 30n}, Ta.Ix{0n, 30n}, Ta.Ix{3n, 15n}},
    Ta.Row{Li.P1{473305408}, 473305408, 0n, Ta.Ix{0n, 31n}, Ta.Ix{0n, 31n}, Ta.Ix{3n, 23n}},
    Ta.Row{Li.P1{473573824}, 473573824, 0n, Ta.Ix{0n, 32n}, Ta.Ix{0n, 32n}, Ta.Ix{3n, 31n}},
    Ta.Row{Li.P1{494136000}, 494136000, 0n, Ta.Ix{0n, 0n}, Ta.Ix{0n, 33n}, Ta.Ix{3n, 38n}},
    Ta.Row{Li.P1{494404448}, 494404448, 0n, Ta.Ix{0n, 0n}, Ta.Ix{0n, 33n}, Ta.Ix{4n, 6n}},
    Ta.Row{Li.P1{516040320}, 516040320, 0n, Ta.Ix{0n, 0n}, Ta.Ix{0n, 33n}, Ta.Ix{4n, 13n}},
    Ta.Row{Li.P1{516308768}, 516308768, 0n, Ta.Ix{0n, 0n}, Ta.Ix{0n, 33n}, Ta.Ix{4n, 22n}}]

def swift_0_4() -> +List<Ta.Row>:
  [Ta.Row{Li.P1{516577184}, 516577184, 0n, Ta.Ix{0n, 0n}, Ta.Ix{0n, 33n}, Ta.Ix{4n, 31n}},
    Ta.Row{Li.P1{536870912}, 536870912, 0n, Ta.Ix{0n, 0n}, Ta.Ix{0n, 33n}, Ta.Ix{4n, 39n}},
    Ta.Row{Li.P2{0, 0}, 536870912, 10n, Ta.Ix{0n, 35n}, Ta.Ix{0n, 35n}, Ta.Ix{5n, 8n}},
    Ta.Row{Li.P2{43003360, 0}, 0, 9n, Ta.Ix{0n, 36n}, Ta.Ix{0n, 36n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{86006720, 0}, 0, 8n, Ta.Ix{0n, 37n}, Ta.Ix{0n, 37n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{129010080, 0}, 0, 7n, Ta.Ix{0n, 38n}, Ta.Ix{0n, 38n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{172013440, 0}, 0, 6n, Ta.Ix{1n, 0n}, Ta.Ix{1n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{215016800, 0}, 215016800, 5n, Ta.Ix{1n, 2n}, Ta.Ix{1n, 2n}, Ta.Ix{5n, 13n}}]

def swift_0() -> Ta.Page:
  Ta.Page{List.append(&2, Ta.Row, swift_0_0(), List.append(&2, Ta.Row, swift_0_1(), List.append(&2, Ta.Row, swift_0_2(), List.append(&2, Ta.Row, swift_0_3(), swift_0_4()))))}

def swift_1_0() -> +List<Ta.Row>:
  [Ta.Row{Li.P2{215016800, 268432}, 268432, 5n, Ta.Ix{1n, 3n}, Ta.Ix{1n, 3n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{258020160, 0}, 258020160, 5n, Ta.Ix{1n, 5n}, Ta.Ix{1n, 5n}, Ta.Ix{5n, 15n}},
    Ta.Row{Li.P2{258020160, 43003360}, 43003360, 4n, Ta.Ix{1n, 6n}, Ta.Ix{1n, 6n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{258020160, 43271792}, 43271792, 4n, Ta.Ix{1n, 7n}, Ta.Ix{1n, 7n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{301023520, 0}, 301023520, 5n, Ta.Ix{1n, 12n}, Ta.Ix{1n, 12n}, Ta.Ix{5n, 18n}},
    Ta.Row{Li.P2{301023520, 43003360}, 43003360, 4n, Ta.Ix{1n, 13n}, Ta.Ix{1n, 13n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{301023520, 86006720}, 86006720, 3n, Ta.Ix{1n, 14n}, Ta.Ix{1n, 14n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{301023520, 86275152}, 86275152, 3n, Ta.Ix{1n, 15n}, Ta.Ix{1n, 15n}, Ta.Ix{0n, 0n}}]

def swift_1_1() -> +List<Ta.Row>:
  [Ta.Row{Li.P2{322391008, 0}, 322391008, 5n, Ta.Ix{1n, 31n}, Ta.Ix{1n, 31n}, Ta.Ix{5n, 22n}},
    Ta.Row{Li.P2{322391008, 43003360}, 43003360, 4n, Ta.Ix{1n, 32n}, Ta.Ix{1n, 32n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{322391008, 86006720}, 86006720, 3n, Ta.Ix{1n, 33n}, Ta.Ix{1n, 33n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{344026880, 0}, 344026880, 5n, Ta.Ix{1n, 35n}, Ta.Ix{1n, 35n}, Ta.Ix{5n, 23n}},
    Ta.Row{Li.P2{344026880, 43003360}, 43003360, 4n, Ta.Ix{1n, 36n}, Ta.Ix{1n, 36n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{344026880, 86006720}, 86006720, 3n, Ta.Ix{1n, 37n}, Ta.Ix{1n, 37n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{344026880, 129010080}, 129010080, 2n, Ta.Ix{1n, 38n}, Ta.Ix{1n, 38n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{344026880, 129278512}, 129278512, 2n, Ta.Ix{1n, 39n}, Ta.Ix{1n, 39n}, Ta.Ix{0n, 0n}}]

def swift_1_2() -> +List<Ta.Row>:
  [Ta.Row{Li.P2{344295328, 0}, 344295328, 5n, Ta.Ix{2n, 1n}, Ta.Ix{2n, 1n}, Ta.Ix{5n, 28n}},
    Ta.Row{Li.P2{344295328, 43003360}, 43003360, 4n, Ta.Ix{2n, 2n}, Ta.Ix{2n, 2n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{344295328, 86006720}, 86006720, 3n, Ta.Ix{2n, 3n}, Ta.Ix{2n, 3n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{344295328, 129010080}, 129010080, 2n, Ta.Ix{2n, 4n}, Ta.Ix{2n, 4n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{344295328, 129546944}, 129546944, 2n, Ta.Ix{2n, 5n}, Ta.Ix{2n, 5n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{344563744, 0}, 344563744, 5n, Ta.Ix{2n, 7n}, Ta.Ix{2n, 7n}, Ta.Ix{5n, 29n}},
    Ta.Row{Li.P2{344563744, 43003360}, 43003360, 4n, Ta.Ix{2n, 8n}, Ta.Ix{2n, 8n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{344563744, 86006720}, 86006720, 3n, Ta.Ix{2n, 9n}, Ta.Ix{2n, 9n}, Ta.Ix{0n, 0n}}]

def swift_1_3() -> +List<Ta.Row>:
  [Ta.Row{Li.P2{344563744, 129010080}, 129010080, 2n, Ta.Ix{2n, 10n}, Ta.Ix{2n, 10n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{365125920, 0}, 365125920, 5n, Ta.Ix{2n, 12n}, Ta.Ix{2n, 12n}, Ta.Ix{5n, 30n}},
    Ta.Row{Li.P2{365125920, 43003360}, 43003360, 4n, Ta.Ix{2n, 13n}, Ta.Ix{2n, 13n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{365125920, 86006720}, 86006720, 3n, Ta.Ix{2n, 14n}, Ta.Ix{2n, 14n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{365125920, 129010080}, 129010080, 2n, Ta.Ix{2n, 15n}, Ta.Ix{2n, 15n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{365125920, 150377552}, 150377552, 2n, Ta.Ix{2n, 16n}, Ta.Ix{2n, 16n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{365394368, 0}, 365394368, 5n, Ta.Ix{2n, 18n}, Ta.Ix{2n, 18n}, Ta.Ix{5n, 31n}},
    Ta.Row{Li.P2{365394368, 43003360}, 43003360, 4n, Ta.Ix{2n, 19n}, Ta.Ix{2n, 19n}, Ta.Ix{0n, 0n}}]

def swift_1_4() -> +List<Ta.Row>:
  [Ta.Row{Li.P2{365394368, 86006720}, 86006720, 3n, Ta.Ix{2n, 20n}, Ta.Ix{2n, 20n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{365394368, 129010080}, 129010080, 2n, Ta.Ix{2n, 21n}, Ta.Ix{2n, 21n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{387030240, 0}, 387030240, 5n, Ta.Ix{2n, 23n}, Ta.Ix{2n, 23n}, Ta.Ix{5n, 33n}},
    Ta.Row{Li.P2{387030240, 43003360}, 43003360, 4n, Ta.Ix{2n, 24n}, Ta.Ix{2n, 24n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{387030240, 86006720}, 86006720, 3n, Ta.Ix{2n, 25n}, Ta.Ix{2n, 25n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{387030240, 129010080}, 129010080, 2n, Ta.Ix{2n, 26n}, Ta.Ix{2n, 26n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{387030240, 172013440}, 172013440, 1n, Ta.Ix{2n, 27n}, Ta.Ix{2n, 27n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{387030240, 172281872}, 172281872, 1n, Ta.Ix{2n, 28n}, Ta.Ix{2n, 28n}, Ta.Ix{0n, 0n}}]

def swift_1() -> Ta.Page:
  Ta.Page{List.append(&2, Ta.Row, swift_1_0(), List.append(&2, Ta.Row, swift_1_1(), List.append(&2, Ta.Row, swift_1_2(), List.append(&2, Ta.Row, swift_1_3(), swift_1_4()))))}

def swift_2_0() -> +List<Ta.Row>:
  [Ta.Row{Li.P2{387298688, 0}, 387298688, 5n, Ta.Ix{2n, 30n}, Ta.Ix{2n, 30n}, Ta.Ix{5n, 39n}},
    Ta.Row{Li.P2{387298688, 43003360}, 43003360, 4n, Ta.Ix{2n, 31n}, Ta.Ix{2n, 31n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{387298688, 86006720}, 86006720, 3n, Ta.Ix{2n, 32n}, Ta.Ix{2n, 32n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{387298688, 129010080}, 129010080, 2n, Ta.Ix{2n, 33n}, Ta.Ix{2n, 33n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{387298688, 172013440}, 172013440, 1n, Ta.Ix{2n, 34n}, Ta.Ix{2n, 34n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{387298688, 172550304}, 172550304, 1n, Ta.Ix{2n, 35n}, Ta.Ix{2n, 35n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{387567104, 0}, 387567104, 5n, Ta.Ix{2n, 37n}, Ta.Ix{2n, 37n}, Ta.Ix{6n, 1n}},
    Ta.Row{Li.P2{387567104, 43003360}, 43003360, 4n, Ta.Ix{2n, 38n}, Ta.Ix{2n, 38n}, Ta.Ix{0n, 0n}}]

def swift_2_1() -> +List<Ta.Row>:
  [Ta.Row{Li.P2{387567104, 86006720}, 86006720, 3n, Ta.Ix{2n, 39n}, Ta.Ix{2n, 39n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{387567104, 129010080}, 129010080, 2n, Ta.Ix{3n, 0n}, Ta.Ix{3n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{387567104, 172013440}, 172013440, 1n, Ta.Ix{3n, 1n}, Ta.Ix{3n, 1n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{408129280, 0}, 408129280, 5n, Ta.Ix{3n, 3n}, Ta.Ix{3n, 3n}, Ta.Ix{6n, 3n}},
    Ta.Row{Li.P2{408129280, 43003360}, 43003360, 4n, Ta.Ix{3n, 4n}, Ta.Ix{3n, 4n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{408129280, 86006720}, 86006720, 3n, Ta.Ix{3n, 5n}, Ta.Ix{3n, 5n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{408129280, 129010080}, 129010080, 2n, Ta.Ix{3n, 6n}, Ta.Ix{3n, 6n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{408129280, 172013440}, 172013440, 1n, Ta.Ix{3n, 7n}, Ta.Ix{3n, 7n}, Ta.Ix{0n, 0n}}]

def swift_2_2() -> +List<Ta.Row>:
  [Ta.Row{Li.P2{408129280, 193380912}, 193380912, 1n, Ta.Ix{3n, 8n}, Ta.Ix{3n, 8n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{408397728, 0}, 408397728, 5n, Ta.Ix{3n, 10n}, Ta.Ix{3n, 10n}, Ta.Ix{6n, 5n}},
    Ta.Row{Li.P2{408397728, 43003360}, 43003360, 4n, Ta.Ix{3n, 11n}, Ta.Ix{3n, 11n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{408397728, 86006720}, 86006720, 3n, Ta.Ix{3n, 12n}, Ta.Ix{3n, 12n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{408397728, 129010080}, 129010080, 2n, Ta.Ix{3n, 13n}, Ta.Ix{3n, 13n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{408397728, 172013440}, 172013440, 1n, Ta.Ix{3n, 14n}, Ta.Ix{3n, 14n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{430033600, 0}, 430033600, 5n, Ta.Ix{3n, 16n}, Ta.Ix{3n, 16n}, Ta.Ix{6n, 8n}},
    Ta.Row{Li.P2{430033600, 43003360}, 43003360, 4n, Ta.Ix{3n, 17n}, Ta.Ix{3n, 17n}, Ta.Ix{0n, 0n}}]

def swift_2_3() -> +List<Ta.Row>:
  [Ta.Row{Li.P2{430033600, 86006720}, 86006720, 3n, Ta.Ix{3n, 18n}, Ta.Ix{3n, 18n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{430033600, 129010080}, 129010080, 2n, Ta.Ix{3n, 19n}, Ta.Ix{3n, 19n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{430033600, 172013440}, 172013440, 1n, Ta.Ix{3n, 20n}, Ta.Ix{3n, 20n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{430033600, 215016800}, 215016800, 0n, Ta.Ix{3n, 21n}, Ta.Ix{3n, 21n}, Ta.Ix{6n, 13n}},
    Ta.Row{Li.P2{430033600, 215285232}, 215285232, 0n, Ta.Ix{3n, 22n}, Ta.Ix{3n, 22n}, Ta.Ix{6n, 15n}},
    Ta.Row{Li.P2{430302048, 0}, 430302048, 5n, Ta.Ix{3n, 24n}, Ta.Ix{3n, 24n}, Ta.Ix{6n, 17n}},
    Ta.Row{Li.P2{430302048, 43003360}, 43003360, 4n, Ta.Ix{3n, 25n}, Ta.Ix{3n, 25n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{430302048, 86006720}, 86006720, 3n, Ta.Ix{3n, 26n}, Ta.Ix{3n, 26n}, Ta.Ix{0n, 0n}}]

def swift_2_4() -> +List<Ta.Row>:
  [Ta.Row{Li.P2{430302048, 129010080}, 129010080, 2n, Ta.Ix{3n, 27n}, Ta.Ix{3n, 27n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{430302048, 172013440}, 172013440, 1n, Ta.Ix{3n, 28n}, Ta.Ix{3n, 28n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{430302048, 215016800}, 215016800, 0n, Ta.Ix{3n, 29n}, Ta.Ix{3n, 29n}, Ta.Ix{6n, 20n}},
    Ta.Row{Li.P2{430302048, 215553664}, 215553664, 0n, Ta.Ix{3n, 30n}, Ta.Ix{3n, 30n}, Ta.Ix{6n, 21n}},
    Ta.Row{Li.P2{430570464, 0}, 430570464, 5n, Ta.Ix{3n, 32n}, Ta.Ix{3n, 32n}, Ta.Ix{6n, 22n}},
    Ta.Row{Li.P2{430570464, 43003360}, 43003360, 4n, Ta.Ix{3n, 33n}, Ta.Ix{3n, 33n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{430570464, 86006720}, 86006720, 3n, Ta.Ix{3n, 34n}, Ta.Ix{3n, 34n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{430570464, 129010080}, 129010080, 2n, Ta.Ix{3n, 35n}, Ta.Ix{3n, 35n}, Ta.Ix{0n, 0n}}]

def swift_2() -> Ta.Page:
  Ta.Page{List.append(&2, Ta.Row, swift_2_0(), List.append(&2, Ta.Row, swift_2_1(), List.append(&2, Ta.Row, swift_2_2(), List.append(&2, Ta.Row, swift_2_3(), swift_2_4()))))}

def swift_3_0() -> +List<Ta.Row>:
  [Ta.Row{Li.P2{430570464, 172013440}, 172013440, 1n, Ta.Ix{3n, 36n}, Ta.Ix{3n, 36n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{430570464, 215016800}, 215016800, 0n, Ta.Ix{3n, 37n}, Ta.Ix{3n, 37n}, Ta.Ix{6n, 25n}},
    Ta.Row{Li.P2{451132640, 0}, 451132640, 5n, Ta.Ix{3n, 39n}, Ta.Ix{3n, 39n}, Ta.Ix{6n, 26n}},
    Ta.Row{Li.P2{451132640, 43003360}, 43003360, 4n, Ta.Ix{4n, 0n}, Ta.Ix{4n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{451132640, 86006720}, 86006720, 3n, Ta.Ix{4n, 1n}, Ta.Ix{4n, 1n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{451132640, 129010080}, 129010080, 2n, Ta.Ix{4n, 2n}, Ta.Ix{4n, 2n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{451132640, 172013440}, 172013440, 1n, Ta.Ix{4n, 3n}, Ta.Ix{4n, 3n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{451132640, 215016800}, 215016800, 0n, Ta.Ix{4n, 4n}, Ta.Ix{4n, 4n}, Ta.Ix{6n, 29n}}]

def swift_3_1() -> +List<Ta.Row>:
  [Ta.Row{Li.P2{451132640, 236384272}, 236384272, 0n, Ta.Ix{4n, 5n}, Ta.Ix{4n, 5n}, Ta.Ix{6n, 30n}},
    Ta.Row{Li.P2{451401088, 0}, 451401088, 5n, Ta.Ix{4n, 7n}, Ta.Ix{4n, 7n}, Ta.Ix{6n, 31n}},
    Ta.Row{Li.P2{451401088, 43003360}, 43003360, 4n, Ta.Ix{4n, 8n}, Ta.Ix{4n, 8n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{451401088, 86006720}, 86006720, 3n, Ta.Ix{4n, 9n}, Ta.Ix{4n, 9n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{451401088, 129010080}, 129010080, 2n, Ta.Ix{4n, 10n}, Ta.Ix{4n, 10n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{451401088, 172013440}, 172013440, 1n, Ta.Ix{4n, 11n}, Ta.Ix{4n, 11n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{451401088, 215016800}, 215016800, 0n, Ta.Ix{4n, 12n}, Ta.Ix{4n, 12n}, Ta.Ix{6n, 35n}},
    Ta.Row{Li.P2{473036960, 0}, 473036960, 5n, Ta.Ix{4n, 14n}, Ta.Ix{4n, 14n}, Ta.Ix{6n, 36n}}]

def swift_3_2() -> +List<Ta.Row>:
  [Ta.Row{Li.P2{473036960, 43003360}, 43003360, 4n, Ta.Ix{4n, 15n}, Ta.Ix{4n, 15n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{473036960, 86006720}, 86006720, 3n, Ta.Ix{4n, 16n}, Ta.Ix{4n, 16n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{473036960, 129010080}, 129010080, 2n, Ta.Ix{4n, 17n}, Ta.Ix{4n, 17n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{473036960, 172013440}, 172013440, 1n, Ta.Ix{4n, 18n}, Ta.Ix{4n, 18n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{473036960, 215016800}, 215016800, 0n, Ta.Ix{4n, 19n}, Ta.Ix{4n, 19n}, Ta.Ix{7n, 1n}},
    Ta.Row{Li.P2{473036960, 258020160}, 258020160, 0n, Ta.Ix{4n, 20n}, Ta.Ix{4n, 20n}, Ta.Ix{7n, 3n}},
    Ta.Row{Li.P2{473036960, 258288592}, 258288592, 0n, Ta.Ix{4n, 21n}, Ta.Ix{4n, 21n}, Ta.Ix{7n, 6n}},
    Ta.Row{Li.P2{473305408, 0}, 473305408, 5n, Ta.Ix{4n, 23n}, Ta.Ix{4n, 23n}, Ta.Ix{7n, 9n}}]

def swift_3_3() -> +List<Ta.Row>:
  [Ta.Row{Li.P2{473305408, 43003360}, 43003360, 4n, Ta.Ix{4n, 24n}, Ta.Ix{4n, 24n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{473305408, 86006720}, 86006720, 3n, Ta.Ix{4n, 25n}, Ta.Ix{4n, 25n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{473305408, 129010080}, 129010080, 2n, Ta.Ix{4n, 26n}, Ta.Ix{4n, 26n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{473305408, 172013440}, 172013440, 1n, Ta.Ix{4n, 27n}, Ta.Ix{4n, 27n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{473305408, 215016800}, 215016800, 0n, Ta.Ix{4n, 28n}, Ta.Ix{4n, 28n}, Ta.Ix{7n, 13n}},
    Ta.Row{Li.P2{473305408, 258020160}, 258020160, 0n, Ta.Ix{4n, 29n}, Ta.Ix{4n, 29n}, Ta.Ix{7n, 14n}},
    Ta.Row{Li.P2{473305408, 258557024}, 258557024, 0n, Ta.Ix{4n, 30n}, Ta.Ix{4n, 30n}, Ta.Ix{7n, 16n}},
    Ta.Row{Li.P2{473573824, 0}, 473573824, 5n, Ta.Ix{4n, 32n}, Ta.Ix{4n, 32n}, Ta.Ix{7n, 18n}}]

def swift_3_4() -> +List<Ta.Row>:
  [Ta.Row{Li.P2{473573824, 43003360}, 43003360, 4n, Ta.Ix{4n, 33n}, Ta.Ix{4n, 33n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{473573824, 86006720}, 86006720, 3n, Ta.Ix{4n, 34n}, Ta.Ix{4n, 34n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{473573824, 129010080}, 129010080, 2n, Ta.Ix{4n, 35n}, Ta.Ix{4n, 35n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{473573824, 172013440}, 172013440, 1n, Ta.Ix{4n, 36n}, Ta.Ix{4n, 36n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{473573824, 215016800}, 215016800, 0n, Ta.Ix{4n, 37n}, Ta.Ix{4n, 37n}, Ta.Ix{7n, 22n}},
    Ta.Row{Li.P2{473573824, 258020160}, 258020160, 0n, Ta.Ix{4n, 38n}, Ta.Ix{4n, 38n}, Ta.Ix{7n, 23n}},
    Ta.Row{Li.P2{494136000, 0}, 494136000, 5n, Ta.Ix{0n, 2n}, Ta.Ix{5n, 0n}, Ta.Ix{7n, 25n}},
    Ta.Row{Li.P2{494136000, 43003360}, 43003360, 4n, Ta.Ix{0n, 3n}, Ta.Ix{5n, 1n}, Ta.Ix{0n, 0n}}]

def swift_3() -> Ta.Page:
  Ta.Page{List.append(&2, Ta.Row, swift_3_0(), List.append(&2, Ta.Row, swift_3_1(), List.append(&2, Ta.Row, swift_3_2(), List.append(&2, Ta.Row, swift_3_3(), swift_3_4()))))}

def swift_4_0() -> +List<Ta.Row>:
  [Ta.Row{Li.P2{494136000, 86006720}, 86006720, 3n, Ta.Ix{0n, 4n}, Ta.Ix{5n, 2n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{494136000, 129010080}, 129010080, 2n, Ta.Ix{0n, 5n}, Ta.Ix{5n, 3n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{494136000, 172013440}, 172013440, 1n, Ta.Ix{0n, 6n}, Ta.Ix{5n, 4n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{494136000, 215016800}, 215016800, 0n, Ta.Ix{0n, 7n}, Ta.Ix{5n, 5n}, Ta.Ix{7n, 29n}},
    Ta.Row{Li.P2{494136000, 258020160}, 258020160, 0n, Ta.Ix{0n, 8n}, Ta.Ix{5n, 6n}, Ta.Ix{7n, 30n}},
    Ta.Row{Li.P2{494136000, 279387648}, 279387648, 0n, Ta.Ix{0n, 9n}, Ta.Ix{5n, 7n}, Ta.Ix{7n, 32n}},
    Ta.Row{Li.P2{494404448, 0}, 494404448, 5n, Ta.Ix{0n, 2n}, Ta.Ix{5n, 0n}, Ta.Ix{7n, 34n}},
    Ta.Row{Li.P2{494404448, 43003360}, 43003360, 4n, Ta.Ix{0n, 3n}, Ta.Ix{5n, 1n}, Ta.Ix{0n, 0n}}]

def swift_4_1() -> +List<Ta.Row>:
  [Ta.Row{Li.P2{494404448, 86006720}, 86006720, 3n, Ta.Ix{0n, 4n}, Ta.Ix{5n, 2n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{494404448, 129010080}, 129010080, 2n, Ta.Ix{0n, 5n}, Ta.Ix{5n, 3n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{494404448, 172013440}, 172013440, 1n, Ta.Ix{0n, 6n}, Ta.Ix{5n, 4n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{494404448, 215016800}, 215016800, 0n, Ta.Ix{0n, 7n}, Ta.Ix{5n, 5n}, Ta.Ix{7n, 39n}},
    Ta.Row{Li.P2{494404448, 258020160}, 258020160, 0n, Ta.Ix{0n, 8n}, Ta.Ix{5n, 6n}, Ta.Ix{8n, 0n}},
    Ta.Row{Li.P2{516040320, 0}, 516040320, 5n, Ta.Ix{0n, 2n}, Ta.Ix{5n, 0n}, Ta.Ix{8n, 2n}},
    Ta.Row{Li.P2{516040320, 43003360}, 43003360, 4n, Ta.Ix{0n, 3n}, Ta.Ix{5n, 1n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{516040320, 86006720}, 86006720, 3n, Ta.Ix{0n, 4n}, Ta.Ix{5n, 2n}, Ta.Ix{0n, 0n}}]

def swift_4_2() -> +List<Ta.Row>:
  [Ta.Row{Li.P2{516040320, 129010080}, 129010080, 2n, Ta.Ix{0n, 5n}, Ta.Ix{5n, 3n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{516040320, 172013440}, 172013440, 1n, Ta.Ix{0n, 6n}, Ta.Ix{5n, 4n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{516040320, 215016800}, 215016800, 0n, Ta.Ix{0n, 7n}, Ta.Ix{5n, 5n}, Ta.Ix{8n, 7n}},
    Ta.Row{Li.P2{516040320, 258020160}, 258020160, 0n, Ta.Ix{0n, 8n}, Ta.Ix{5n, 6n}, Ta.Ix{8n, 9n}},
    Ta.Row{Li.P2{516040320, 301023520}, 301023520, 0n, Ta.Ix{0n, 10n}, Ta.Ix{5n, 7n}, Ta.Ix{8n, 12n}},
    Ta.Row{Li.P2{516040320, 301291968}, 301291968, 0n, Ta.Ix{0n, 11n}, Ta.Ix{5n, 7n}, Ta.Ix{8n, 16n}},
    Ta.Row{Li.P2{516308768, 0}, 516308768, 5n, Ta.Ix{0n, 2n}, Ta.Ix{5n, 0n}, Ta.Ix{8n, 20n}},
    Ta.Row{Li.P2{516308768, 43003360}, 43003360, 4n, Ta.Ix{0n, 3n}, Ta.Ix{5n, 1n}, Ta.Ix{0n, 0n}}]

def swift_4_3() -> +List<Ta.Row>:
  [Ta.Row{Li.P2{516308768, 86006720}, 86006720, 3n, Ta.Ix{0n, 4n}, Ta.Ix{5n, 2n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{516308768, 129010080}, 129010080, 2n, Ta.Ix{0n, 5n}, Ta.Ix{5n, 3n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{516308768, 172013440}, 172013440, 1n, Ta.Ix{0n, 6n}, Ta.Ix{5n, 4n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{516308768, 215016800}, 215016800, 0n, Ta.Ix{0n, 7n}, Ta.Ix{5n, 5n}, Ta.Ix{8n, 25n}},
    Ta.Row{Li.P2{516308768, 258020160}, 258020160, 0n, Ta.Ix{0n, 8n}, Ta.Ix{5n, 6n}, Ta.Ix{8n, 26n}},
    Ta.Row{Li.P2{516308768, 301023520}, 301023520, 0n, Ta.Ix{0n, 10n}, Ta.Ix{5n, 7n}, Ta.Ix{8n, 28n}},
    Ta.Row{Li.P2{516308768, 301560384}, 301560384, 0n, Ta.Ix{0n, 12n}, Ta.Ix{5n, 7n}, Ta.Ix{8n, 31n}},
    Ta.Row{Li.P2{516577184, 0}, 516577184, 5n, Ta.Ix{0n, 2n}, Ta.Ix{5n, 0n}, Ta.Ix{8n, 34n}}]

def swift_4_4() -> +List<Ta.Row>:
  [Ta.Row{Li.P2{516577184, 43003360}, 43003360, 4n, Ta.Ix{0n, 3n}, Ta.Ix{5n, 1n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{516577184, 86006720}, 86006720, 3n, Ta.Ix{0n, 4n}, Ta.Ix{5n, 2n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{516577184, 129010080}, 129010080, 2n, Ta.Ix{0n, 5n}, Ta.Ix{5n, 3n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{516577184, 172013440}, 172013440, 1n, Ta.Ix{0n, 6n}, Ta.Ix{5n, 4n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{516577184, 215016800}, 215016800, 0n, Ta.Ix{0n, 7n}, Ta.Ix{5n, 5n}, Ta.Ix{8n, 39n}},
    Ta.Row{Li.P2{516577184, 258020160}, 258020160, 0n, Ta.Ix{0n, 8n}, Ta.Ix{5n, 6n}, Ta.Ix{9n, 0n}},
    Ta.Row{Li.P2{516577184, 301023520}, 301023520, 0n, Ta.Ix{0n, 10n}, Ta.Ix{5n, 7n}, Ta.Ix{9n, 2n}},
    Ta.Row{Li.P2{536870912, 0}, 536870912, 5n, Ta.Ix{0n, 2n}, Ta.Ix{5n, 0n}, Ta.Ix{9n, 5n}}]

def swift_4() -> Ta.Page:
  Ta.Page{List.append(&2, Ta.Row, swift_4_0(), List.append(&2, Ta.Row, swift_4_1(), List.append(&2, Ta.Row, swift_4_2(), List.append(&2, Ta.Row, swift_4_3(), swift_4_4()))))}

def swift_5_0() -> +List<Ta.Row>:
  [Ta.Row{Li.P2{536870912, 43003360}, 43003360, 4n, Ta.Ix{0n, 3n}, Ta.Ix{5n, 1n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{536870912, 86006720}, 86006720, 3n, Ta.Ix{0n, 4n}, Ta.Ix{5n, 2n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{536870912, 129010080}, 129010080, 2n, Ta.Ix{0n, 5n}, Ta.Ix{5n, 3n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{536870912, 172013440}, 172013440, 1n, Ta.Ix{0n, 6n}, Ta.Ix{5n, 4n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P2{536870912, 215016800}, 215016800, 0n, Ta.Ix{0n, 7n}, Ta.Ix{5n, 5n}, Ta.Ix{9n, 10n}},
    Ta.Row{Li.P2{536870912, 258020160}, 258020160, 0n, Ta.Ix{0n, 8n}, Ta.Ix{5n, 6n}, Ta.Ix{9n, 12n}},
    Ta.Row{Li.P2{536870912, 301023520}, 301023520, 0n, Ta.Ix{0n, 10n}, Ta.Ix{5n, 7n}, Ta.Ix{9n, 15n}},
    Ta.Row{Li.P2{536870912, 322122560}, 322122560, 0n, Ta.Ix{0n, 13n}, Ta.Ix{5n, 7n}, Ta.Ix{9n, 19n}}]

def swift_5_1() -> +List<Ta.Row>:
  [Ta.Row{Li.P3{0, 0, 0}, 536870912, 15n, Ta.Ix{5n, 9n}, Ta.Ix{5n, 9n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{43003360, 0, 0}, 0, 14n, Ta.Ix{5n, 10n}, Ta.Ix{5n, 10n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{86006720, 0, 0}, 0, 13n, Ta.Ix{5n, 11n}, Ta.Ix{5n, 11n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{129010080, 0, 0}, 0, 12n, Ta.Ix{5n, 12n}, Ta.Ix{5n, 12n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{172013440, 0, 0}, 0, 11n, Ta.Ix{5n, 14n}, Ta.Ix{5n, 14n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{215016800, 0, 0}, 215016800, 10n, Ta.Ix{5n, 16n}, Ta.Ix{5n, 16n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{215016800, 268432, 0}, 0, 10n, Ta.Ix{5n, 17n}, Ta.Ix{5n, 17n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{258020160, 0, 0}, 258020160, 10n, Ta.Ix{5n, 19n}, Ta.Ix{5n, 19n}, Ta.Ix{0n, 0n}}]

def swift_5_2() -> +List<Ta.Row>:
  [Ta.Row{Li.P3{258020160, 43003360, 0}, 0, 9n, Ta.Ix{5n, 20n}, Ta.Ix{5n, 20n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{258020160, 43271792, 0}, 0, 9n, Ta.Ix{5n, 21n}, Ta.Ix{5n, 21n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{301023520, 0, 0}, 301023520, 10n, Ta.Ix{5n, 24n}, Ta.Ix{5n, 24n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{301023520, 43003360, 0}, 0, 9n, Ta.Ix{5n, 25n}, Ta.Ix{5n, 25n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{301023520, 86006720, 0}, 0, 8n, Ta.Ix{5n, 26n}, Ta.Ix{5n, 26n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{301023520, 86275152, 0}, 0, 8n, Ta.Ix{5n, 27n}, Ta.Ix{5n, 27n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{322391008, 0, 0}, 322391008, 10n, Ta.Ix{5n, 32n}, Ta.Ix{5n, 32n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{344026880, 0, 0}, 344026880, 10n, Ta.Ix{5n, 34n}, Ta.Ix{5n, 34n}, Ta.Ix{0n, 0n}}]

def swift_5_3() -> +List<Ta.Row>:
  [Ta.Row{Li.P3{344026880, 43003360, 0}, 0, 9n, Ta.Ix{5n, 35n}, Ta.Ix{5n, 35n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{344026880, 86006720, 0}, 0, 8n, Ta.Ix{5n, 36n}, Ta.Ix{5n, 36n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{344026880, 129010080, 0}, 0, 7n, Ta.Ix{5n, 37n}, Ta.Ix{5n, 37n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{344026880, 129278512, 0}, 0, 7n, Ta.Ix{5n, 38n}, Ta.Ix{5n, 38n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{344295328, 0, 0}, 344295328, 10n, Ta.Ix{6n, 0n}, Ta.Ix{6n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{344563744, 0, 0}, 344563744, 10n, Ta.Ix{6n, 2n}, Ta.Ix{6n, 2n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{365125920, 0, 0}, 365125920, 10n, Ta.Ix{6n, 4n}, Ta.Ix{6n, 4n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{365394368, 0, 0}, 365394368, 10n, Ta.Ix{6n, 6n}, Ta.Ix{6n, 6n}, Ta.Ix{0n, 0n}}]

def swift_5_4() -> +List<Ta.Row>:
  [Ta.Row{Li.P3{365394368, 43003360, 0}, 0, 9n, Ta.Ix{6n, 7n}, Ta.Ix{6n, 7n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{387030240, 0, 0}, 387030240, 10n, Ta.Ix{6n, 9n}, Ta.Ix{6n, 9n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{387030240, 43003360, 0}, 0, 9n, Ta.Ix{6n, 10n}, Ta.Ix{6n, 10n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{387030240, 86006720, 0}, 0, 8n, Ta.Ix{6n, 11n}, Ta.Ix{6n, 11n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{387030240, 129010080, 0}, 0, 7n, Ta.Ix{6n, 12n}, Ta.Ix{6n, 12n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{387030240, 172013440, 0}, 0, 6n, Ta.Ix{6n, 14n}, Ta.Ix{6n, 14n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{387030240, 172281872, 0}, 0, 6n, Ta.Ix{6n, 16n}, Ta.Ix{6n, 16n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{387298688, 0, 0}, 387298688, 10n, Ta.Ix{6n, 18n}, Ta.Ix{6n, 18n}, Ta.Ix{0n, 0n}}]

def swift_5() -> Ta.Page:
  Ta.Page{List.append(&2, Ta.Row, swift_5_0(), List.append(&2, Ta.Row, swift_5_1(), List.append(&2, Ta.Row, swift_5_2(), List.append(&2, Ta.Row, swift_5_3(), swift_5_4()))))}

def swift_6_0() -> +List<Ta.Row>:
  [Ta.Row{Li.P3{387298688, 43003360, 0}, 0, 9n, Ta.Ix{6n, 19n}, Ta.Ix{6n, 19n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{387567104, 0, 0}, 387567104, 10n, Ta.Ix{6n, 23n}, Ta.Ix{6n, 23n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{387567104, 43003360, 0}, 0, 9n, Ta.Ix{6n, 24n}, Ta.Ix{6n, 24n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{408129280, 0, 0}, 408129280, 10n, Ta.Ix{6n, 27n}, Ta.Ix{6n, 27n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{408129280, 43003360, 0}, 0, 9n, Ta.Ix{6n, 28n}, Ta.Ix{6n, 28n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{408397728, 0, 0}, 408397728, 10n, Ta.Ix{6n, 32n}, Ta.Ix{6n, 32n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{408397728, 43003360, 0}, 0, 9n, Ta.Ix{6n, 33n}, Ta.Ix{6n, 33n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{408397728, 86006720, 0}, 0, 8n, Ta.Ix{6n, 34n}, Ta.Ix{6n, 34n}, Ta.Ix{0n, 0n}}]

def swift_6_1() -> +List<Ta.Row>:
  [Ta.Row{Li.P3{430033600, 0, 0}, 430033600, 10n, Ta.Ix{6n, 37n}, Ta.Ix{6n, 37n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{430033600, 43003360, 0}, 0, 9n, Ta.Ix{6n, 38n}, Ta.Ix{6n, 38n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{430033600, 86006720, 0}, 0, 8n, Ta.Ix{6n, 39n}, Ta.Ix{6n, 39n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{430033600, 129010080, 0}, 0, 7n, Ta.Ix{7n, 0n}, Ta.Ix{7n, 0n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{430033600, 172013440, 0}, 0, 6n, Ta.Ix{7n, 2n}, Ta.Ix{7n, 2n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{430033600, 215016800, 0}, 215016800, 5n, Ta.Ix{7n, 4n}, Ta.Ix{7n, 4n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{430033600, 215016800, 268432}, 268432, 5n, Ta.Ix{7n, 5n}, Ta.Ix{7n, 5n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{430033600, 215285232, 0}, 215285232, 5n, Ta.Ix{7n, 7n}, Ta.Ix{7n, 7n}, Ta.Ix{0n, 0n}}]

def swift_6_2() -> +List<Ta.Row>:
  [Ta.Row{Li.P3{430033600, 215285232, 536864}, 536864, 5n, Ta.Ix{7n, 8n}, Ta.Ix{7n, 8n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{430302048, 0, 0}, 430302048, 10n, Ta.Ix{7n, 10n}, Ta.Ix{7n, 10n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{430302048, 43003360, 0}, 0, 9n, Ta.Ix{7n, 11n}, Ta.Ix{7n, 11n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{430302048, 86006720, 0}, 0, 8n, Ta.Ix{7n, 12n}, Ta.Ix{7n, 12n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{430302048, 215016800, 0}, 215016800, 5n, Ta.Ix{7n, 15n}, Ta.Ix{7n, 15n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{430302048, 215553664, 0}, 215553664, 5n, Ta.Ix{7n, 17n}, Ta.Ix{7n, 17n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{430570464, 0, 0}, 430570464, 10n, Ta.Ix{7n, 19n}, Ta.Ix{7n, 19n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{430570464, 43003360, 0}, 0, 9n, Ta.Ix{7n, 20n}, Ta.Ix{7n, 20n}, Ta.Ix{0n, 0n}}]

def swift_6_3() -> +List<Ta.Row>:
  [Ta.Row{Li.P3{430570464, 86006720, 0}, 0, 8n, Ta.Ix{7n, 21n}, Ta.Ix{7n, 21n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{430570464, 215016800, 0}, 215016800, 5n, Ta.Ix{7n, 24n}, Ta.Ix{7n, 24n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{451132640, 0, 0}, 451132640, 10n, Ta.Ix{7n, 26n}, Ta.Ix{7n, 26n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{451132640, 43003360, 0}, 0, 9n, Ta.Ix{7n, 27n}, Ta.Ix{7n, 27n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{451132640, 86006720, 0}, 0, 8n, Ta.Ix{7n, 28n}, Ta.Ix{7n, 28n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{451132640, 215016800, 0}, 215016800, 5n, Ta.Ix{7n, 31n}, Ta.Ix{7n, 31n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{451132640, 236384272, 0}, 236384272, 5n, Ta.Ix{7n, 33n}, Ta.Ix{7n, 33n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{451401088, 0, 0}, 451401088, 10n, Ta.Ix{7n, 35n}, Ta.Ix{7n, 35n}, Ta.Ix{0n, 0n}}]

def swift_6_4() -> +List<Ta.Row>:
  [Ta.Row{Li.P3{451401088, 43003360, 0}, 0, 9n, Ta.Ix{7n, 36n}, Ta.Ix{7n, 36n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{451401088, 86006720, 0}, 0, 8n, Ta.Ix{7n, 37n}, Ta.Ix{7n, 37n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{451401088, 129010080, 0}, 0, 7n, Ta.Ix{7n, 38n}, Ta.Ix{7n, 38n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{451401088, 215016800, 0}, 215016800, 5n, Ta.Ix{8n, 1n}, Ta.Ix{8n, 1n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473036960, 0, 0}, 473036960, 10n, Ta.Ix{8n, 3n}, Ta.Ix{8n, 3n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473036960, 43003360, 0}, 0, 9n, Ta.Ix{8n, 4n}, Ta.Ix{8n, 4n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473036960, 86006720, 0}, 0, 8n, Ta.Ix{8n, 5n}, Ta.Ix{8n, 5n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473036960, 129010080, 0}, 0, 7n, Ta.Ix{8n, 6n}, Ta.Ix{8n, 6n}, Ta.Ix{0n, 0n}}]

def swift_6() -> Ta.Page:
  Ta.Page{List.append(&2, Ta.Row, swift_6_0(), List.append(&2, Ta.Row, swift_6_1(), List.append(&2, Ta.Row, swift_6_2(), List.append(&2, Ta.Row, swift_6_3(), swift_6_4()))))}

def swift_7_0() -> +List<Ta.Row>:
  [Ta.Row{Li.P3{473036960, 172013440, 0}, 0, 6n, Ta.Ix{8n, 8n}, Ta.Ix{8n, 8n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473036960, 215016800, 0}, 215016800, 5n, Ta.Ix{8n, 10n}, Ta.Ix{8n, 10n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473036960, 215016800, 268432}, 268432, 5n, Ta.Ix{8n, 11n}, Ta.Ix{8n, 11n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473036960, 258020160, 0}, 258020160, 5n, Ta.Ix{8n, 13n}, Ta.Ix{8n, 13n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473036960, 258020160, 43003360}, 43003360, 4n, Ta.Ix{8n, 14n}, Ta.Ix{8n, 14n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473036960, 258020160, 43271792}, 43271792, 4n, Ta.Ix{8n, 15n}, Ta.Ix{8n, 15n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473036960, 258288592, 0}, 258288592, 5n, Ta.Ix{8n, 17n}, Ta.Ix{8n, 17n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473036960, 258288592, 43003360}, 43003360, 4n, Ta.Ix{8n, 18n}, Ta.Ix{8n, 18n}, Ta.Ix{0n, 0n}}]

def swift_7_1() -> +List<Ta.Row>:
  [Ta.Row{Li.P3{473036960, 258288592, 43540224}, 43540224, 4n, Ta.Ix{8n, 19n}, Ta.Ix{8n, 19n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473305408, 0, 0}, 473305408, 10n, Ta.Ix{8n, 21n}, Ta.Ix{8n, 21n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473305408, 43003360, 0}, 0, 9n, Ta.Ix{8n, 22n}, Ta.Ix{8n, 22n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473305408, 86006720, 0}, 0, 8n, Ta.Ix{8n, 23n}, Ta.Ix{8n, 23n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473305408, 129010080, 0}, 0, 7n, Ta.Ix{8n, 24n}, Ta.Ix{8n, 24n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473305408, 215016800, 0}, 215016800, 5n, Ta.Ix{8n, 27n}, Ta.Ix{8n, 27n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473305408, 258020160, 0}, 258020160, 5n, Ta.Ix{8n, 29n}, Ta.Ix{8n, 29n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473305408, 258020160, 43003360}, 43003360, 4n, Ta.Ix{8n, 30n}, Ta.Ix{8n, 30n}, Ta.Ix{0n, 0n}}]

def swift_7_2() -> +List<Ta.Row>:
  [Ta.Row{Li.P3{473305408, 258557024, 0}, 258557024, 5n, Ta.Ix{8n, 32n}, Ta.Ix{8n, 32n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473305408, 258557024, 43003360}, 43003360, 4n, Ta.Ix{8n, 33n}, Ta.Ix{8n, 33n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473573824, 0, 0}, 473573824, 10n, Ta.Ix{8n, 35n}, Ta.Ix{8n, 35n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473573824, 43003360, 0}, 0, 9n, Ta.Ix{8n, 36n}, Ta.Ix{8n, 36n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473573824, 86006720, 0}, 0, 8n, Ta.Ix{8n, 37n}, Ta.Ix{8n, 37n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473573824, 129010080, 0}, 0, 7n, Ta.Ix{8n, 38n}, Ta.Ix{8n, 38n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473573824, 215016800, 0}, 215016800, 5n, Ta.Ix{9n, 1n}, Ta.Ix{9n, 1n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{473573824, 258020160, 0}, 258020160, 5n, Ta.Ix{9n, 3n}, Ta.Ix{9n, 3n}, Ta.Ix{0n, 0n}}]

def swift_7_3() -> +List<Ta.Row>:
  [Ta.Row{Li.P3{473573824, 258020160, 43003360}, 43003360, 4n, Ta.Ix{9n, 4n}, Ta.Ix{9n, 4n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{494136000, 0, 0}, 494136000, 10n, Ta.Ix{0n, 35n}, Ta.Ix{9n, 6n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{494136000, 43003360, 0}, 0, 9n, Ta.Ix{0n, 36n}, Ta.Ix{9n, 7n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{494136000, 86006720, 0}, 0, 8n, Ta.Ix{0n, 37n}, Ta.Ix{9n, 8n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{494136000, 129010080, 0}, 0, 7n, Ta.Ix{0n, 38n}, Ta.Ix{9n, 9n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{494136000, 215016800, 0}, 215016800, 5n, Ta.Ix{1n, 2n}, Ta.Ix{9n, 13n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{494136000, 258020160, 0}, 258020160, 5n, Ta.Ix{1n, 5n}, Ta.Ix{9n, 16n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{494136000, 258020160, 43003360}, 43003360, 4n, Ta.Ix{1n, 6n}, Ta.Ix{9n, 17n}, Ta.Ix{0n, 0n}}]

def swift_7_4() -> +List<Ta.Row>:
  [Ta.Row{Li.P3{494136000, 279387648, 0}, 279387648, 5n, Ta.Ix{1n, 9n}, Ta.Ix{9n, 20n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{494136000, 279387648, 43003360}, 43003360, 4n, Ta.Ix{1n, 10n}, Ta.Ix{9n, 21n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{494404448, 0, 0}, 494404448, 10n, Ta.Ix{0n, 35n}, Ta.Ix{9n, 6n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{494404448, 43003360, 0}, 0, 9n, Ta.Ix{0n, 36n}, Ta.Ix{9n, 7n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{494404448, 86006720, 0}, 0, 8n, Ta.Ix{0n, 37n}, Ta.Ix{9n, 8n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{494404448, 129010080, 0}, 0, 7n, Ta.Ix{0n, 38n}, Ta.Ix{9n, 9n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{494404448, 172013440, 0}, 0, 6n, Ta.Ix{1n, 0n}, Ta.Ix{9n, 11n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{494404448, 215016800, 0}, 215016800, 5n, Ta.Ix{1n, 2n}, Ta.Ix{9n, 13n}, Ta.Ix{0n, 0n}}]

def swift_7() -> Ta.Page:
  Ta.Page{List.append(&2, Ta.Row, swift_7_0(), List.append(&2, Ta.Row, swift_7_1(), List.append(&2, Ta.Row, swift_7_2(), List.append(&2, Ta.Row, swift_7_3(), swift_7_4()))))}

def swift_8_0() -> +List<Ta.Row>:
  [Ta.Row{Li.P3{494404448, 258020160, 0}, 258020160, 5n, Ta.Ix{1n, 5n}, Ta.Ix{9n, 16n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{494404448, 258020160, 43003360}, 43003360, 4n, Ta.Ix{1n, 6n}, Ta.Ix{9n, 17n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516040320, 0, 0}, 516040320, 10n, Ta.Ix{0n, 35n}, Ta.Ix{9n, 6n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516040320, 43003360, 0}, 0, 9n, Ta.Ix{0n, 36n}, Ta.Ix{9n, 7n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516040320, 86006720, 0}, 0, 8n, Ta.Ix{0n, 37n}, Ta.Ix{9n, 8n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516040320, 129010080, 0}, 0, 7n, Ta.Ix{0n, 38n}, Ta.Ix{9n, 9n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516040320, 172013440, 0}, 0, 6n, Ta.Ix{1n, 0n}, Ta.Ix{9n, 11n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516040320, 215016800, 0}, 215016800, 5n, Ta.Ix{1n, 2n}, Ta.Ix{9n, 13n}, Ta.Ix{0n, 0n}}]

def swift_8_1() -> +List<Ta.Row>:
  [Ta.Row{Li.P3{516040320, 215016800, 268432}, 268432, 5n, Ta.Ix{1n, 3n}, Ta.Ix{9n, 14n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516040320, 258020160, 0}, 258020160, 5n, Ta.Ix{1n, 5n}, Ta.Ix{9n, 16n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516040320, 258020160, 43003360}, 43003360, 4n, Ta.Ix{1n, 6n}, Ta.Ix{9n, 17n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516040320, 258020160, 43271792}, 43271792, 4n, Ta.Ix{1n, 7n}, Ta.Ix{9n, 18n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516040320, 301023520, 0}, 301023520, 5n, Ta.Ix{1n, 12n}, Ta.Ix{9n, 20n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516040320, 301023520, 43003360}, 43003360, 4n, Ta.Ix{1n, 13n}, Ta.Ix{9n, 21n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516040320, 301023520, 86006720}, 86006720, 3n, Ta.Ix{1n, 14n}, Ta.Ix{9n, 22n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516040320, 301023520, 86275152}, 86275152, 3n, Ta.Ix{1n, 15n}, Ta.Ix{9n, 22n}, Ta.Ix{0n, 0n}}]

def swift_8_2() -> +List<Ta.Row>:
  [Ta.Row{Li.P3{516040320, 301291968, 0}, 301291968, 5n, Ta.Ix{1n, 17n}, Ta.Ix{9n, 20n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516040320, 301291968, 43003360}, 43003360, 4n, Ta.Ix{1n, 18n}, Ta.Ix{9n, 21n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516040320, 301291968, 86006720}, 86006720, 3n, Ta.Ix{1n, 19n}, Ta.Ix{9n, 22n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516040320, 301291968, 86543584}, 86543584, 3n, Ta.Ix{1n, 20n}, Ta.Ix{9n, 22n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516308768, 0, 0}, 516308768, 10n, Ta.Ix{0n, 35n}, Ta.Ix{9n, 6n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516308768, 43003360, 0}, 0, 9n, Ta.Ix{0n, 36n}, Ta.Ix{9n, 7n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516308768, 86006720, 0}, 0, 8n, Ta.Ix{0n, 37n}, Ta.Ix{9n, 8n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516308768, 129010080, 0}, 0, 7n, Ta.Ix{0n, 38n}, Ta.Ix{9n, 9n}, Ta.Ix{0n, 0n}}]

def swift_8_3() -> +List<Ta.Row>:
  [Ta.Row{Li.P3{516308768, 172013440, 0}, 0, 6n, Ta.Ix{1n, 0n}, Ta.Ix{9n, 11n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516308768, 215016800, 0}, 215016800, 5n, Ta.Ix{1n, 2n}, Ta.Ix{9n, 13n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516308768, 258020160, 0}, 258020160, 5n, Ta.Ix{1n, 5n}, Ta.Ix{9n, 16n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516308768, 258020160, 43003360}, 43003360, 4n, Ta.Ix{1n, 6n}, Ta.Ix{9n, 17n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516308768, 301023520, 0}, 301023520, 5n, Ta.Ix{1n, 12n}, Ta.Ix{9n, 20n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516308768, 301023520, 43003360}, 43003360, 4n, Ta.Ix{1n, 13n}, Ta.Ix{9n, 21n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516308768, 301023520, 86006720}, 86006720, 3n, Ta.Ix{1n, 14n}, Ta.Ix{9n, 22n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516308768, 301560384, 0}, 301560384, 5n, Ta.Ix{1n, 22n}, Ta.Ix{9n, 20n}, Ta.Ix{0n, 0n}}]

def swift_8_4() -> +List<Ta.Row>:
  [Ta.Row{Li.P3{516308768, 301560384, 43003360}, 43003360, 4n, Ta.Ix{1n, 23n}, Ta.Ix{9n, 21n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516308768, 301560384, 86006720}, 86006720, 3n, Ta.Ix{1n, 24n}, Ta.Ix{9n, 22n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516577184, 0, 0}, 516577184, 10n, Ta.Ix{0n, 35n}, Ta.Ix{9n, 6n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516577184, 43003360, 0}, 0, 9n, Ta.Ix{0n, 36n}, Ta.Ix{9n, 7n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516577184, 86006720, 0}, 0, 8n, Ta.Ix{0n, 37n}, Ta.Ix{9n, 8n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516577184, 129010080, 0}, 0, 7n, Ta.Ix{0n, 38n}, Ta.Ix{9n, 9n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516577184, 172013440, 0}, 0, 6n, Ta.Ix{1n, 0n}, Ta.Ix{9n, 11n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516577184, 215016800, 0}, 215016800, 5n, Ta.Ix{1n, 2n}, Ta.Ix{9n, 13n}, Ta.Ix{0n, 0n}}]

def swift_8() -> Ta.Page:
  Ta.Page{List.append(&2, Ta.Row, swift_8_0(), List.append(&2, Ta.Row, swift_8_1(), List.append(&2, Ta.Row, swift_8_2(), List.append(&2, Ta.Row, swift_8_3(), swift_8_4()))))}

def swift_9_0() -> +List<Ta.Row>:
  [Ta.Row{Li.P3{516577184, 258020160, 0}, 258020160, 5n, Ta.Ix{1n, 5n}, Ta.Ix{9n, 16n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516577184, 258020160, 43003360}, 43003360, 4n, Ta.Ix{1n, 6n}, Ta.Ix{9n, 17n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516577184, 301023520, 0}, 301023520, 5n, Ta.Ix{1n, 12n}, Ta.Ix{9n, 20n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516577184, 301023520, 43003360}, 43003360, 4n, Ta.Ix{1n, 13n}, Ta.Ix{9n, 21n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{516577184, 301023520, 86006720}, 86006720, 3n, Ta.Ix{1n, 14n}, Ta.Ix{9n, 22n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{536870912, 0, 0}, 536870912, 10n, Ta.Ix{0n, 35n}, Ta.Ix{9n, 6n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{536870912, 43003360, 0}, 0, 9n, Ta.Ix{0n, 36n}, Ta.Ix{9n, 7n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{536870912, 86006720, 0}, 0, 8n, Ta.Ix{0n, 37n}, Ta.Ix{9n, 8n}, Ta.Ix{0n, 0n}}]

def swift_9_1() -> +List<Ta.Row>:
  [Ta.Row{Li.P3{536870912, 129010080, 0}, 0, 7n, Ta.Ix{0n, 38n}, Ta.Ix{9n, 9n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{536870912, 172013440, 0}, 0, 6n, Ta.Ix{1n, 0n}, Ta.Ix{9n, 11n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{536870912, 215016800, 0}, 215016800, 5n, Ta.Ix{1n, 2n}, Ta.Ix{9n, 13n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{536870912, 215016800, 268432}, 268432, 5n, Ta.Ix{1n, 3n}, Ta.Ix{9n, 14n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{536870912, 258020160, 0}, 258020160, 5n, Ta.Ix{1n, 5n}, Ta.Ix{9n, 16n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{536870912, 258020160, 43003360}, 43003360, 4n, Ta.Ix{1n, 6n}, Ta.Ix{9n, 17n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{536870912, 258020160, 43271792}, 43271792, 4n, Ta.Ix{1n, 7n}, Ta.Ix{9n, 18n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{536870912, 301023520, 0}, 301023520, 5n, Ta.Ix{1n, 12n}, Ta.Ix{9n, 20n}, Ta.Ix{0n, 0n}}]

def swift_9_2() -> +List<Ta.Row>:
  [Ta.Row{Li.P3{536870912, 301023520, 43003360}, 43003360, 4n, Ta.Ix{1n, 13n}, Ta.Ix{9n, 21n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{536870912, 301023520, 86006720}, 86006720, 3n, Ta.Ix{1n, 14n}, Ta.Ix{9n, 22n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{536870912, 301023520, 86275152}, 86275152, 3n, Ta.Ix{1n, 15n}, Ta.Ix{9n, 22n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{536870912, 322122560, 0}, 322122560, 5n, Ta.Ix{1n, 26n}, Ta.Ix{9n, 20n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{536870912, 322122560, 43003360}, 43003360, 4n, Ta.Ix{1n, 27n}, Ta.Ix{9n, 21n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{536870912, 322122560, 86006720}, 86006720, 3n, Ta.Ix{1n, 28n}, Ta.Ix{9n, 22n}, Ta.Ix{0n, 0n}},
    Ta.Row{Li.P3{536870912, 322122560, 107374192}, 107374192, 3n, Ta.Ix{1n, 29n}, Ta.Ix{9n, 22n}, Ta.Ix{0n, 0n}}]

def swift_9() -> Ta.Page:
  Ta.Page{List.append(&2, Ta.Row, swift_9_0(), List.append(&2, Ta.Row, swift_9_1(), swift_9_2()))}

def swift() -> +List<Ta.Page>:
  [swift_0(), swift_1(), swift_2(), swift_3(), swift_4(), swift_5(), swift_6(), swift_7(), swift_8(), swift_9()]

def swift_ok_0_0() -> M.Yes(Ta.all_fine(swift_0_0(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_0_1() -> M.Yes(Ta.all_fine(swift_0_1(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_0_2() -> M.Yes(Ta.all_fine(swift_0_2(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_0_3() -> M.Yes(Ta.all_fine(swift_0_3(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_0_4() -> M.Yes(Ta.all_fine(swift_0_4(), swift(), 43003360, 15n, True{})):
  {==}

def swift_page5(+c0: +List<Ta.Row>, +c1: +List<Ta.Row>, +c2: +List<Ta.Row>, +c3: +List<Ta.Row>, +c4: +List<Ta.Row>, +p: Ta.Page, +rs: +List<Ta.Page>, +sp: U32, +most: Nat, +jam: Bool, +e: {Ta.Page{List.append(&2, Ta.Row, c0, List.append(&2, Ta.Row, c1, List.append(&2, Ta.Row, c2, List.append(&2, Ta.Row, c3, c4))))} == p : Ta.Page}, +h0: M.Yes(Ta.all_fine(c0, rs, sp, most, jam)), +h1: M.Yes(Ta.all_fine(c1, rs, sp, most, jam)), +h2: M.Yes(Ta.all_fine(c2, rs, sp, most, jam)), +h3: M.Yes(Ta.all_fine(c3, rs, sp, most, jam)), +h4: M.Yes(Ta.all_fine(c4, rs, sp, most, jam))) -> M.Yes(Ta.page_fine(p, rs, sp, most, jam)):
  %e : M.Yes(Ta.page_fine(_, rs, sp, most, jam))
  rows_join(c0, List.append(&2, Ta.Row, c1, List.append(&2, Ta.Row, c2, List.append(&2, Ta.Row, c3, c4))), rs, sp, most, jam, h0, rows_join(c1, List.append(&2, Ta.Row, c2, List.append(&2, Ta.Row, c3, c4)), rs, sp, most, jam, h1, rows_join(c2, List.append(&2, Ta.Row, c3, c4), rs, sp, most, jam, h2, rows_join(c3, c4, rs, sp, most, jam, h3, h4))))

def swift_ok_0() -> M.Yes(Ta.page_fine(swift_0(), swift(), 43003360, 15n, True{})):
  swift_page5(swift_0_0(), swift_0_1(), swift_0_2(), swift_0_3(), swift_0_4(), swift_0(), swift(), 43003360, 15n, True{}, {==}, swift_ok_0_0(), swift_ok_0_1(), swift_ok_0_2(), swift_ok_0_3(), swift_ok_0_4())

def swift_ok_1_0() -> M.Yes(Ta.all_fine(swift_1_0(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_1_1() -> M.Yes(Ta.all_fine(swift_1_1(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_1_2() -> M.Yes(Ta.all_fine(swift_1_2(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_1_3() -> M.Yes(Ta.all_fine(swift_1_3(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_1_4() -> M.Yes(Ta.all_fine(swift_1_4(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_1() -> M.Yes(Ta.page_fine(swift_1(), swift(), 43003360, 15n, True{})):
  swift_page5(swift_1_0(), swift_1_1(), swift_1_2(), swift_1_3(), swift_1_4(), swift_1(), swift(), 43003360, 15n, True{}, {==}, swift_ok_1_0(), swift_ok_1_1(), swift_ok_1_2(), swift_ok_1_3(), swift_ok_1_4())

def swift_ok_2_0() -> M.Yes(Ta.all_fine(swift_2_0(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_2_1() -> M.Yes(Ta.all_fine(swift_2_1(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_2_2() -> M.Yes(Ta.all_fine(swift_2_2(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_2_3() -> M.Yes(Ta.all_fine(swift_2_3(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_2_4() -> M.Yes(Ta.all_fine(swift_2_4(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_2() -> M.Yes(Ta.page_fine(swift_2(), swift(), 43003360, 15n, True{})):
  swift_page5(swift_2_0(), swift_2_1(), swift_2_2(), swift_2_3(), swift_2_4(), swift_2(), swift(), 43003360, 15n, True{}, {==}, swift_ok_2_0(), swift_ok_2_1(), swift_ok_2_2(), swift_ok_2_3(), swift_ok_2_4())

def swift_ok_3_0() -> M.Yes(Ta.all_fine(swift_3_0(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_3_1() -> M.Yes(Ta.all_fine(swift_3_1(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_3_2() -> M.Yes(Ta.all_fine(swift_3_2(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_3_3() -> M.Yes(Ta.all_fine(swift_3_3(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_3_4() -> M.Yes(Ta.all_fine(swift_3_4(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_3() -> M.Yes(Ta.page_fine(swift_3(), swift(), 43003360, 15n, True{})):
  swift_page5(swift_3_0(), swift_3_1(), swift_3_2(), swift_3_3(), swift_3_4(), swift_3(), swift(), 43003360, 15n, True{}, {==}, swift_ok_3_0(), swift_ok_3_1(), swift_ok_3_2(), swift_ok_3_3(), swift_ok_3_4())

def swift_ok_4_0() -> M.Yes(Ta.all_fine(swift_4_0(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_4_1() -> M.Yes(Ta.all_fine(swift_4_1(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_4_2() -> M.Yes(Ta.all_fine(swift_4_2(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_4_3() -> M.Yes(Ta.all_fine(swift_4_3(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_4_4() -> M.Yes(Ta.all_fine(swift_4_4(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_4() -> M.Yes(Ta.page_fine(swift_4(), swift(), 43003360, 15n, True{})):
  swift_page5(swift_4_0(), swift_4_1(), swift_4_2(), swift_4_3(), swift_4_4(), swift_4(), swift(), 43003360, 15n, True{}, {==}, swift_ok_4_0(), swift_ok_4_1(), swift_ok_4_2(), swift_ok_4_3(), swift_ok_4_4())

def swift_ok_5_0() -> M.Yes(Ta.all_fine(swift_5_0(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_5_1() -> M.Yes(Ta.all_fine(swift_5_1(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_5_2() -> M.Yes(Ta.all_fine(swift_5_2(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_5_3() -> M.Yes(Ta.all_fine(swift_5_3(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_5_4() -> M.Yes(Ta.all_fine(swift_5_4(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_5() -> M.Yes(Ta.page_fine(swift_5(), swift(), 43003360, 15n, True{})):
  swift_page5(swift_5_0(), swift_5_1(), swift_5_2(), swift_5_3(), swift_5_4(), swift_5(), swift(), 43003360, 15n, True{}, {==}, swift_ok_5_0(), swift_ok_5_1(), swift_ok_5_2(), swift_ok_5_3(), swift_ok_5_4())

def swift_ok_6_0() -> M.Yes(Ta.all_fine(swift_6_0(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_6_1() -> M.Yes(Ta.all_fine(swift_6_1(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_6_2() -> M.Yes(Ta.all_fine(swift_6_2(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_6_3() -> M.Yes(Ta.all_fine(swift_6_3(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_6_4() -> M.Yes(Ta.all_fine(swift_6_4(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_6() -> M.Yes(Ta.page_fine(swift_6(), swift(), 43003360, 15n, True{})):
  swift_page5(swift_6_0(), swift_6_1(), swift_6_2(), swift_6_3(), swift_6_4(), swift_6(), swift(), 43003360, 15n, True{}, {==}, swift_ok_6_0(), swift_ok_6_1(), swift_ok_6_2(), swift_ok_6_3(), swift_ok_6_4())

def swift_ok_7_0() -> M.Yes(Ta.all_fine(swift_7_0(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_7_1() -> M.Yes(Ta.all_fine(swift_7_1(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_7_2() -> M.Yes(Ta.all_fine(swift_7_2(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_7_3() -> M.Yes(Ta.all_fine(swift_7_3(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_7_4() -> M.Yes(Ta.all_fine(swift_7_4(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_7() -> M.Yes(Ta.page_fine(swift_7(), swift(), 43003360, 15n, True{})):
  swift_page5(swift_7_0(), swift_7_1(), swift_7_2(), swift_7_3(), swift_7_4(), swift_7(), swift(), 43003360, 15n, True{}, {==}, swift_ok_7_0(), swift_ok_7_1(), swift_ok_7_2(), swift_ok_7_3(), swift_ok_7_4())

def swift_ok_8_0() -> M.Yes(Ta.all_fine(swift_8_0(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_8_1() -> M.Yes(Ta.all_fine(swift_8_1(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_8_2() -> M.Yes(Ta.all_fine(swift_8_2(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_8_3() -> M.Yes(Ta.all_fine(swift_8_3(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_8_4() -> M.Yes(Ta.all_fine(swift_8_4(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_8() -> M.Yes(Ta.page_fine(swift_8(), swift(), 43003360, 15n, True{})):
  swift_page5(swift_8_0(), swift_8_1(), swift_8_2(), swift_8_3(), swift_8_4(), swift_8(), swift(), 43003360, 15n, True{}, {==}, swift_ok_8_0(), swift_ok_8_1(), swift_ok_8_2(), swift_ok_8_3(), swift_ok_8_4())

def swift_ok_9_0() -> M.Yes(Ta.all_fine(swift_9_0(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_9_1() -> M.Yes(Ta.all_fine(swift_9_1(), swift(), 43003360, 15n, True{})):
  {==}

def swift_ok_9_2() -> M.Yes(Ta.all_fine(swift_9_2(), swift(), 43003360, 15n, True{})):
  {==}

def swift_page3(+c0: +List<Ta.Row>, +c1: +List<Ta.Row>, +c2: +List<Ta.Row>, +p: Ta.Page, +rs: +List<Ta.Page>, +sp: U32, +most: Nat, +jam: Bool, +e: {Ta.Page{List.append(&2, Ta.Row, c0, List.append(&2, Ta.Row, c1, c2))} == p : Ta.Page}, +h0: M.Yes(Ta.all_fine(c0, rs, sp, most, jam)), +h1: M.Yes(Ta.all_fine(c1, rs, sp, most, jam)), +h2: M.Yes(Ta.all_fine(c2, rs, sp, most, jam))) -> M.Yes(Ta.page_fine(p, rs, sp, most, jam)):
  %e : M.Yes(Ta.page_fine(_, rs, sp, most, jam))
  rows_join(c0, List.append(&2, Ta.Row, c1, c2), rs, sp, most, jam, h0, rows_join(c1, c2, rs, sp, most, jam, h1, h2))

def swift_ok_9() -> M.Yes(Ta.page_fine(swift_9(), swift(), 43003360, 15n, True{})):
  swift_page3(swift_9_0(), swift_9_1(), swift_9_2(), swift_9(), swift(), 43003360, 15n, True{}, {==}, swift_ok_9_0(), swift_ok_9_1(), swift_ok_9_2())

def swift_all(+p0: Ta.Page, +p1: Ta.Page, +p2: Ta.Page, +p3: Ta.Page, +p4: Ta.Page, +p5: Ta.Page, +p6: Ta.Page, +p7: Ta.Page, +p8: Ta.Page, +p9: Ta.Page, +rs: +List<Ta.Page>, +sp: U32, +most: Nat, +jam: Bool, +e: {[p0, p1, p2, p3, p4, p5, p6, p7, p8, p9] == rs : +List<Ta.Page>}, +h0: M.Yes(Ta.page_fine(p0, rs, sp, most, jam)), +h1: M.Yes(Ta.page_fine(p1, rs, sp, most, jam)), +h2: M.Yes(Ta.page_fine(p2, rs, sp, most, jam)), +h3: M.Yes(Ta.page_fine(p3, rs, sp, most, jam)), +h4: M.Yes(Ta.page_fine(p4, rs, sp, most, jam)), +h5: M.Yes(Ta.page_fine(p5, rs, sp, most, jam)), +h6: M.Yes(Ta.page_fine(p6, rs, sp, most, jam)), +h7: M.Yes(Ta.page_fine(p7, rs, sp, most, jam)), +h8: M.Yes(Ta.page_fine(p8, rs, sp, most, jam)), +h9: M.Yes(Ta.page_fine(p9, rs, sp, most, jam))) -> M.Yes(Ta.pages_fine(rs, rs, sp, most, jam)):
  %e : M.Yes(Ta.pages_fine(_, rs, sp, most, jam))
  Ta.both(Ta.page_fine(p0, rs, sp, most, jam), Ta.pages_fine([p1, p2, p3, p4, p5, p6, p7, p8, p9], rs, sp, most, jam), h0, Ta.both(Ta.page_fine(p1, rs, sp, most, jam), Ta.pages_fine([p2, p3, p4, p5, p6, p7, p8, p9], rs, sp, most, jam), h1, Ta.both(Ta.page_fine(p2, rs, sp, most, jam), Ta.pages_fine([p3, p4, p5, p6, p7, p8, p9], rs, sp, most, jam), h2, Ta.both(Ta.page_fine(p3, rs, sp, most, jam), Ta.pages_fine([p4, p5, p6, p7, p8, p9], rs, sp, most, jam), h3, Ta.both(Ta.page_fine(p4, rs, sp, most, jam), Ta.pages_fine([p5, p6, p7, p8, p9], rs, sp, most, jam), h4, Ta.both(Ta.page_fine(p5, rs, sp, most, jam), Ta.pages_fine([p6, p7, p8, p9], rs, sp, most, jam), h5, Ta.both(Ta.page_fine(p6, rs, sp, most, jam), Ta.pages_fine([p7, p8, p9], rs, sp, most, jam), h6, Ta.both(Ta.page_fine(p7, rs, sp, most, jam), Ta.pages_fine([p8, p9], rs, sp, most, jam), h7, Ta.both(Ta.page_fine(p8, rs, sp, most, jam), Ta.pages_fine([p9], rs, sp, most, jam), h8, Ta.both(Ta.page_fine(p9, rs, sp, most, jam), Ta.pages_fine([], rs, sp, most, jam), h9, {==}))))))))))

def swift_closed() -> M.Yes(Ta.pages_fine(swift(), swift(), 43003360, 15n, True{})):
  swift_all(swift_0(), swift_1(), swift_2(), swift_3(), swift_4(), swift_5(), swift_6(), swift_7(), swift_8(), swift_9(), swift(), 43003360, 15n, True{}, {==}, swift_ok_0(), swift_ok_1(), swift_ok_2(), swift_ok_3(), swift_ok_4(), swift_ok_5(), swift_ok_6(), swift_ok_7(), swift_ok_8(), swift_ok_9())
