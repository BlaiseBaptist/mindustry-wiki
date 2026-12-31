import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastSorted.bend as D
import ./LastStay.bend as Y
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# Where a linked phase conveyor without power leads to makes no difference to a run: it hands nothing on. So a print in which such a link has
# no power is as good as one in which the link leads nowhere, and Handover's certificate says what the smelters there still get.
# Written by explore/last/dark/far.py.

def Yes(b: Bool) -> Data:
  M.Yes(b)

# ---- The link led astray ----

def dark_at(phase: Bool, powered: Bool, to: Maybe<&2, B.Way>) -> Bool:
  match phase powered to:
    case True{} False{} Some{w}:
      True{}
    case _ _ _:
      False{}

# No print has that many blocks.
def far_to(phase: Bool, powered: Bool, to: Maybe<&2, B.Way>) -> Maybe<&2, B.Way>:
  match phase powered to:
    case True{} False{} Some{B.Way{k, d}}:
      Some{B.Way{1000n, d}}
    case a b c:
      c

def e_Part(x: B.Part) -> B.Part:
  match x:
    case B.Span{+phase, +powered, to, open, near}:
      B.Span{phase, powered, far_to(phase, powered, to), open, near}
    case o:
      o

def ahead_same(phase: Bool, powered: Bool, to: Maybe<&2, B.Way>, +dir: Game.Rot) -> {B.not_ahead(far_to(phase, powered, to), dir) == B.not_ahead(to, dir) : Bool}:
  match phase powered to:
    case True{} True{} +to:
      {==}
    case True{} False{} None{}:
      {==}
    case True{} False{} Some{B.Way{k, d}}:
      {==}
    case False{} +p +to:
      {==}

def eM_Part(x: Maybe<&2, B.Part>) -> Maybe<&2, B.Part>:
  match x:
    case None{}:
      None{}
    case Some{y}:
      Some{e_Part(y)}

def eL_Part(xs: +List<B.Part>) -> +List<B.Part>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      e_Part(x) <> eL_Part(r)

def get_Part(xs: +List<B.Part>, i: Nat) -> {List.get(&2, B.Part, eL_Part(xs), i) == eM_Part(List.get(&2, B.Part, xs, i)) : Maybe<&2, B.Part>}:
  match xs i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+k:
      {==}
    case Con{x, r} 0n:
      {==}
    case Con{x, r} 1n+k:
      get_Part(r, k)

def same_part_at(+parts: +List<B.Part>, +i: Maybe<&2, Nat>) -> {B.part_at(eL_Part(parts), i) == eM_Part(B.part_at(parts, i)) : Maybe<&2, B.Part>}:
  match i:
    case None{}:
      {==}
    case Some{+y_1}:
      get_Part(parts, y_1)

def same_take(+part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +tock: Bool) -> {B.take(eM_Part(part), cell, dir, f, item, tock) == B.take(part, cell, dir, f, item, tock) : Maybe<&2, B.Cell>}:
  match part:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Track{+speed_2, +armored_3, +rot_4, +front_5, +aligned_6}:
          match cell:
            case None{}:
              {==}
            case Some{+y_7}:
              match y_7:
                case B.Belt{+load_8, +low_9, +nap_10}:
                  {==}
                case B.Smelt{+coal_11, +sand_12, +made_13, +progress_14, +turn_15}:
                  {==}
                case B.Held{+item_16, +from_17, +gate_18, +age_19, +sand_20, +coal_21, +silicon_22}:
                  {==}
                case B.Lanes{+seen_23, +e_24, +n_25, +w_26, +s_27}:
                  {==}
                case B.Stock{+sand_28, +coal_29, +silicon_30, +take_31, +turn_32, +buffer_33, +count_34, +had_35}:
                  {==}
                case B.Flips{+e_36, +n_37, +w_38, +s_39}:
                  {==}
                case B.Lift{+timer_40, +last_41, +partners_42}:
                  {==}
                case B.Tray{+last_43, +count_44, +full_45, +cool_46, +warm_47, +turn_48}:
                  {==}
                case B.Still{}:
                  {==}
        case B.Oven{+powered_49, +gain_50, +full_51, +near_52}:
          match cell:
            case None{}:
              {==}
            case Some{+y_53}:
              match y_53:
                case B.Belt{+load_54, +low_55, +nap_56}:
                  {==}
                case B.Smelt{+coal_57, +sand_58, +made_59, +progress_60, +turn_61}:
                  {==}
                case B.Held{+item_62, +from_63, +gate_64, +age_65, +sand_66, +coal_67, +silicon_68}:
                  {==}
                case B.Lanes{+seen_69, +e_70, +n_71, +w_72, +s_73}:
                  {==}
                case B.Stock{+sand_74, +coal_75, +silicon_76, +take_77, +turn_78, +buffer_79, +count_80, +had_81}:
                  {==}
                case B.Flips{+e_82, +n_83, +w_84, +s_85}:
                  {==}
                case B.Lift{+timer_86, +last_87, +partners_88}:
                  {==}
                case B.Tray{+last_89, +count_90, +full_91, +cool_92, +warm_93, +turn_94}:
                  {==}
                case B.Still{}:
                  {==}
        case B.Hub{+near_95}:
          match cell:
            case None{}:
              {==}
            case Some{+y_96}:
              match y_96:
                case B.Belt{+load_97, +low_98, +nap_99}:
                  {==}
                case B.Smelt{+coal_100, +sand_101, +made_102, +progress_103, +turn_104}:
                  {==}
                case B.Held{+item_105, +from_106, +gate_107, +age_108, +sand_109, +coal_110, +silicon_111}:
                  {==}
                case B.Lanes{+seen_112, +e_113, +n_114, +w_115, +s_116}:
                  {==}
                case B.Stock{+sand_117, +coal_118, +silicon_119, +take_120, +turn_121, +buffer_122, +count_123, +had_124}:
                  {==}
                case B.Flips{+e_125, +n_126, +w_127, +s_128}:
                  {==}
                case B.Lift{+timer_129, +last_130, +partners_131}:
                  {==}
                case B.Tray{+last_132, +count_133, +full_134, +cool_135, +warm_136, +turn_137}:
                  {==}
                case B.Still{}:
                  {==}
        case B.Cross{+near_138}:
          match cell:
            case None{}:
              {==}
            case Some{+y_139}:
              match y_139:
                case B.Belt{+load_140, +low_141, +nap_142}:
                  {==}
                case B.Smelt{+coal_143, +sand_144, +made_145, +progress_146, +turn_147}:
                  {==}
                case B.Held{+item_148, +from_149, +gate_150, +age_151, +sand_152, +coal_153, +silicon_154}:
                  {==}
                case B.Lanes{+seen_155, +e_156, +n_157, +w_158, +s_159}:
                  {==}
                case B.Stock{+sand_160, +coal_161, +silicon_162, +take_163, +turn_164, +buffer_165, +count_166, +had_167}:
                  {==}
                case B.Flips{+e_168, +n_169, +w_170, +s_171}:
                  {==}
                case B.Lift{+timer_172, +last_173, +partners_174}:
                  {==}
                case B.Tray{+last_175, +count_176, +full_177, +cool_178, +warm_179, +turn_180}:
                  {==}
                case B.Still{}:
                  {==}
        case B.Span{+phase_181, +powered_182, +to_183, +open_184, +near_185}:
          match cell:
            case None{}:
              {==}
            case Some{+y_186}:
              match y_186:
                case B.Belt{+load_187, +low_188, +nap_189}:
                  {==}
                case B.Smelt{+coal_190, +sand_191, +made_192, +progress_193, +turn_194}:
                  {==}
                case B.Held{+item_195, +from_196, +gate_197, +age_198, +sand_199, +coal_200, +silicon_201}:
                  {==}
                case B.Lanes{+seen_202, +e_203, +n_204, +w_205, +s_206}:
                  {==}
                case B.Stock{+sand_207, +coal_208, +silicon_209, +take_210, +turn_211, +buffer_212, +count_213, +had_214}:
                  %Equal.sym(Bool, B.not_ahead(far_to(phase_181, powered_182, to_183), dir), B.not_ahead(to_183, dir), ahead_same(phase_181, powered_182, to_183, dir)) :
                    {B.guard(Nat.is_lt(Nat.add(sand_207, Nat.add(coal_208, silicon_209)), 10n) && (B.link_of(f) || _), B.stock_add(item, sand_207, coal_208, silicon_209, take_210, turn_211, buffer_212, count_213, had_214)) == B.guard(Nat.is_lt(Nat.add(sand_207, Nat.add(coal_208, silicon_209)), 10n) && (B.link_of(f) || B.not_ahead(to_183, dir)), B.stock_add(item, sand_207, coal_208, silicon_209, take_210, turn_211, buffer_212, count_213, had_214)) : Maybe<&2, B.Cell>}
                  {==}
                case B.Flips{+e_215, +n_216, +w_217, +s_218}:
                  {==}
                case B.Lift{+timer_219, +last_220, +partners_221}:
                  {==}
                case B.Tray{+last_222, +count_223, +full_224, +cool_225, +warm_226, +turn_227}:
                  {==}
                case B.Still{}:
                  {==}
        case B.Gate{+kind_228, +item_229, +near_230}:
          {==}
        case B.Lifter{+item_231, +unit_232, +full_233}:
          {==}
        case B.Stack{+dock_234, +front_235, +near_236}:
          match cell:
            case None{}:
              {==}
            case Some{+y_237}:
              match y_237:
                case B.Belt{+load_238, +low_239, +nap_240}:
                  {==}
                case B.Smelt{+coal_241, +sand_242, +made_243, +progress_244, +turn_245}:
                  {==}
                case B.Held{+item_246, +from_247, +gate_248, +age_249, +sand_250, +coal_251, +silicon_252}:
                  {==}
                case B.Lanes{+seen_253, +e_254, +n_255, +w_256, +s_257}:
                  {==}
                case B.Stock{+sand_258, +coal_259, +silicon_260, +take_261, +turn_262, +buffer_263, +count_264, +had_265}:
                  {==}
                case B.Flips{+e_266, +n_267, +w_268, +s_269}:
                  {==}
                case B.Lift{+timer_270, +last_271, +partners_272}:
                  {==}
                case B.Tray{+last_273, +count_274, +full_275, +cool_276, +warm_277, +turn_278}:
                  {==}
                case B.Still{}:
                  {==}
        case B.Sink{}:
          {==}
        case B.Fixed{}:
          {==}

def same_accepts(+fuel: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item) -> {B.accepts(fuel, eL_Part(parts), cells, me, eM_Part(part), cell, dir, f, item) == B.accepts(fuel, parts, cells, me, part, cell, dir, f, item) : Bool}:
  match fuel:
    case 0n:
      {==}
    case 1n++n_1:
      match part:
        case None{}:
          %Equal.sym(Maybe<&2, B.Cell>, B.take(None{}, cell, dir, f, item, False{}), B.take(None{}, cell, dir, f, item, False{}), same_take(None{}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, None{}, cell, dir, f, item) : Bool}
          {==}
        case Some{+y_2}:
          match y_2:
            case B.Track{+speed_3, +armored_4, +rot_5, +front_6, +aligned_7}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, False{}), B.take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, False{}), same_take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item) : Bool}
              {==}
            case B.Oven{+powered_8, +gain_9, +full_10, +near_11}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, False{}), B.take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, False{}), same_take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item) : Bool}
              {==}
            case B.Hub{+near_12}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Hub{near_12}}, cell, dir, f, item, False{}), B.take(Some{B.Hub{near_12}}, cell, dir, f, item, False{}), same_take(Some{B.Hub{near_12}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Hub{near_12}}, cell, dir, f, item) : Bool}
              {==}
            case B.Cross{+near_13}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Cross{near_13}}, cell, dir, f, item, False{}), B.take(Some{B.Cross{near_13}}, cell, dir, f, item, False{}), same_take(Some{B.Cross{near_13}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Cross{near_13}}, cell, dir, f, item) : Bool}
              {==}
            case B.Span{+phase_14, +powered_15, +to_16, +open_17, +near_18}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{e_Part(B.Span{phase_14, powered_15, to_16, open_17, near_18})}, cell, dir, f, item, False{}), B.take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, False{}), same_take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item) : Bool}
              {==}
            case B.Gate{+kind_19, +item_20, +near_21}:
              match cell:
                case None{}:
                  {==}
                case Some{+y_22}:
                  match y_22:
                    case B.Belt{+load_23, +low_24, +nap_25}:
                      {==}
                    case B.Smelt{+coal_26, +sand_27, +made_28, +progress_29, +turn_30}:
                      {==}
                    case B.Held{+item_31, +from_32, +gate_33, +age_34, +sand_35, +coal_36, +silicon_37}:
                      {==}
                    case B.Lanes{+seen_38, +e_39, +n_40, +w_41, +s_42}:
                      {==}
                    case B.Stock{+sand_43, +coal_44, +silicon_45, +take_46, +turn_47, +buffer_48, +count_49, +had_50}:
                      {==}
                    case B.Flips{+e_51, +n_52, +w_53, +s_54}:
                      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(parts), B.pick4(near_21, dir)), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), same_part_at(parts, B.pick4(near_21, dir))) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(parts), cells, B.pick4(near_21, dir), _, B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), cells, B.pick4(near_21, B.right(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), cells, B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(cells, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Bool, B.accepts(n_1, eL_Part(parts), cells, B.pick4(near_21, dir), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), same_accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item)) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, _, B.accepts(n_1, eL_Part(parts), cells, B.pick4(near_21, B.right(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), cells, B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(cells, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), same_part_at(parts, B.pick4(near_21, B.right(dir)))) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), cells, B.pick4(near_21, B.right(dir)), _, B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), cells, B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(cells, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Bool, B.accepts(n_1, eL_Part(parts), cells, B.pick4(near_21, B.right(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), same_accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item)) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, B.accepts(n_1, eL_Part(parts), cells, B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(cells, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), same_part_at(parts, B.pick4(near_21, B.left(dir)))) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), cells, B.pick4(near_21, B.left(dir)), _, B.cell_at(cells, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      %Equal.sym(Bool, B.accepts(n_1, eL_Part(parts), cells, B.pick4(near_21, B.left(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), B.cell_at(cells, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(cells, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), same_accepts(n_1, parts, cells, B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(cells, B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item)) : {(Bool.not(B.third_of(f)) && B.going(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, cells, B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(cells, B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, cells, B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(cells, B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{e_51, n_52, w_53, s_54}))) == B.accepts(1n+n_1, parts, cells, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item) : Bool}
                      {==}
                    case B.Lift{+timer_55, +last_56, +partners_57}:
                      {==}
                    case B.Tray{+last_58, +count_59, +full_60, +cool_61, +warm_62, +turn_63}:
                      {==}
                    case B.Still{}:
                      {==}
            case B.Lifter{+item_64, +unit_65, +full_66}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, False{}), B.take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, False{}), same_take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item) : Bool}
              {==}
            case B.Stack{+dock_67, +front_68, +near_69}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, False{}), B.take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, False{}), same_take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item) : Bool}
              {==}
            case B.Sink{}:
              {==}
            case B.Fixed{}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Fixed{}}, cell, dir, f, item, False{}), B.take(Some{B.Fixed{}}, cell, dir, f, item, False{}), same_take(Some{B.Fixed{}}, cell, dir, f, item, False{})) : {B.taken(_) == B.accepts(1n+n_1, parts, cells, me, Some{B.Fixed{}}, cell, dir, f, item) : Bool}
              {==}

def same_hand(+fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) -> {B.hand(fuel, eL_Part(parts), t, me, eM_Part(part), cell, dir, f, item, w) == B.hand(fuel, parts, t, me, part, cell, dir, f, item, w) : B.Work}:
  match fuel:
    case 0n:
      {==}
    case 1n++n_1:
      match part:
        case None{}:
          %Equal.sym(Maybe<&2, B.Cell>, B.take(None{}, cell, dir, f, item, B.tock_of(t)), B.take(None{}, cell, dir, f, item, B.tock_of(t)), same_take(None{}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(cell), me, w) == B.hand(1n+n_1, parts, t, me, None{}, cell, dir, f, item, w) : B.Work}
          {==}
        case Some{+y_2}:
          match y_2:
            case B.Track{+speed_3, +armored_4, +rot_5, +front_6, +aligned_7}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, B.tock_of(t)), B.take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, B.tock_of(t)), same_take(Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(cell), me, w) == B.hand(1n+n_1, parts, t, me, Some{B.Track{speed_3, armored_4, rot_5, front_6, aligned_7}}, cell, dir, f, item, w) : B.Work}
              {==}
            case B.Oven{+powered_8, +gain_9, +full_10, +near_11}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, B.tock_of(t)), B.take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, B.tock_of(t)), same_take(Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(cell), me, w) == B.hand(1n+n_1, parts, t, me, Some{B.Oven{powered_8, gain_9, full_10, near_11}}, cell, dir, f, item, w) : B.Work}
              {==}
            case B.Hub{+near_12}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Hub{near_12}}, cell, dir, f, item, B.tock_of(t)), B.take(Some{B.Hub{near_12}}, cell, dir, f, item, B.tock_of(t)), same_take(Some{B.Hub{near_12}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(cell), me, w) == B.hand(1n+n_1, parts, t, me, Some{B.Hub{near_12}}, cell, dir, f, item, w) : B.Work}
              {==}
            case B.Cross{+near_13}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Cross{near_13}}, cell, dir, f, item, B.tock_of(t)), B.take(Some{B.Cross{near_13}}, cell, dir, f, item, B.tock_of(t)), same_take(Some{B.Cross{near_13}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(cell), me, w) == B.hand(1n+n_1, parts, t, me, Some{B.Cross{near_13}}, cell, dir, f, item, w) : B.Work}
              {==}
            case B.Span{+phase_14, +powered_15, +to_16, +open_17, +near_18}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{e_Part(B.Span{phase_14, powered_15, to_16, open_17, near_18})}, cell, dir, f, item, B.tock_of(t)), B.take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, B.tock_of(t)), same_take(Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(cell), me, w) == B.hand(1n+n_1, parts, t, me, Some{B.Span{phase_14, powered_15, to_16, open_17, near_18}}, cell, dir, f, item, w) : B.Work}
              {==}
            case B.Gate{+kind_19, +item_20, +near_21}:
              match cell:
                case None{}:
                  {==}
                case Some{+y_22}:
                  match y_22:
                    case B.Belt{+load_23, +low_24, +nap_25}:
                      {==}
                    case B.Smelt{+coal_26, +sand_27, +made_28, +progress_29, +turn_30}:
                      {==}
                    case B.Held{+item_31, +from_32, +gate_33, +age_34, +sand_35, +coal_36, +silicon_37}:
                      {==}
                    case B.Lanes{+seen_38, +e_39, +n_40, +w_41, +s_42}:
                      {==}
                    case B.Stock{+sand_43, +coal_44, +silicon_45, +take_46, +turn_47, +buffer_48, +count_49, +had_50}:
                      {==}
                    case B.Flips{+e_51, +n_52, +w_53, +s_54}:
                      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(parts), B.pick4(near_21, dir)), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), same_part_at(parts, B.pick4(near_21, dir))) : {B.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, dir), _, B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(eL_Part(parts), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, dir), _, B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, dir), _, B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, dir), _, B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, dir), _, B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, dir), _, B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)) == B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w) : B.Work}
                      %Equal.sym(Bool, B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, dir), eM_Part(B.part_at(parts, B.pick4(near_21, dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), same_accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item)) : {B.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, _, B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(eL_Part(parts), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, _, B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, _, B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, _, B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, _, B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, _, B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)) == B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w) : B.Work}
                      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(parts), B.pick4(near_21, B.right(dir))), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), same_part_at(parts, B.pick4(near_21, B.right(dir)))) : {B.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.right(dir)), _, B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(eL_Part(parts), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.right(dir)), _, B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.right(dir)), _, B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.right(dir)), _, B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.right(dir)), _, B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.right(dir)), _, B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)) == B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w) : B.Work}
                      %Equal.sym(Bool, B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.right(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.right(dir)))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), same_accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item)) : {B.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(eL_Part(parts), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), _, B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)) == B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w) : B.Work}
                      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(parts), B.pick4(near_21, B.left(dir))), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), same_part_at(parts, B.pick4(near_21, B.left(dir)))) : {B.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), _, B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(eL_Part(parts), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), _, B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), _, B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), _, B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), _, B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), _, B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)) == B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w) : B.Work}
                      %Equal.sym(Bool, B.accepts(n_1, eL_Part(parts), B.cells_of(w), B.pick4(near_21, B.left(dir)), eM_Part(B.part_at(parts, B.pick4(near_21, B.left(dir)))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), same_accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item)) : {B.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{e_51, n_52, w_53, s_54})), B.part_at(eL_Part(parts), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), _, B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)) == B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w) : B.Work}
                      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(parts), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), eM_Part(B.part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))), same_part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})))) : {B.hand(n_1, eL_Part(parts), t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), _, B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)) == B.hand(1n+n_1, parts, t, me, Some{B.Gate{kind_19, item_20, near_21}}, Some{B.Flips{e_51, n_52, w_53, s_54}}, dir, f, item, w) : B.Work}
                      same_hand(n_1, parts, t, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54})), B.part_at(parts, B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.cell_at(B.cells_of(B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w)), B.target(near_21, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}))), B.heading(B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), dir), B.onward(me, kind_19, f), item, B.flip(me, B.plan(kind_19, B.straight(kind_19, item_20, item), dir, B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, dir), B.part_at(parts, B.pick4(near_21, dir)), B.cell_at(B.cells_of(w), B.pick4(near_21, dir)), dir, B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.right(dir)), B.part_at(parts, B.pick4(near_21, B.right(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.right(dir))), B.right(dir), B.onward(me, kind_19, f), item), B.accepts(n_1, parts, B.cells_of(w), B.pick4(near_21, B.left(dir)), B.part_at(parts, B.pick4(near_21, B.left(dir))), B.cell_at(B.cells_of(w), B.pick4(near_21, B.left(dir))), B.left(dir), B.onward(me, kind_19, f), item), B.Sides{e_51, n_52, w_53, s_54}), B.Sides{e_51, n_52, w_53, s_54}, w))
                    case B.Lift{+timer_55, +last_56, +partners_57}:
                      {==}
                    case B.Tray{+last_58, +count_59, +full_60, +cool_61, +warm_62, +turn_63}:
                      {==}
                    case B.Still{}:
                      {==}
            case B.Lifter{+item_64, +unit_65, +full_66}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, B.tock_of(t)), B.take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, B.tock_of(t)), same_take(Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(cell), me, w) == B.hand(1n+n_1, parts, t, me, Some{B.Lifter{item_64, unit_65, full_66}}, cell, dir, f, item, w) : B.Work}
              {==}
            case B.Stack{+dock_67, +front_68, +near_69}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, B.tock_of(t)), B.take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, B.tock_of(t)), same_take(Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(cell), me, w) == B.hand(1n+n_1, parts, t, me, Some{B.Stack{dock_67, front_68, near_69}}, cell, dir, f, item, w) : B.Work}
              {==}
            case B.Sink{}:
              {==}
            case B.Fixed{}:
              %Equal.sym(Maybe<&2, B.Cell>, B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t)), B.take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t)), same_take(Some{B.Fixed{}}, cell, dir, f, item, B.tock_of(t))) : {B.stored(_, B.asleep(cell), me, w) == B.hand(1n+n_1, parts, t, me, Some{B.Fixed{}}, cell, dir, f, item, w) : B.Work}
              {==}

def same_sent(+ok: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) -> {B.sent(ok, eL_Part(parts), t, to, dir, f, item, w) == B.sent(ok, parts, t, to, dir, f, item, w) : Maybe<&2, B.Work>}:
  match ok:
    case True{}:
      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(parts), to), eM_Part(B.part_at(parts, to)), same_part_at(parts, to)) : {Some{B.hand(3n, eL_Part(parts), t, to, _, B.cell_at(B.cells_of(w), to), dir, f, item, w)} == B.sent(True{}, parts, t, to, dir, f, item, w) : Maybe<&2, B.Work>}
      %Equal.sym(B.Work, B.hand(3n, eL_Part(parts), t, to, eM_Part(B.part_at(parts, to)), B.cell_at(B.cells_of(w), to), dir, f, item, w), B.hand(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w), same_hand(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w)) : {Some{_} == B.sent(True{}, parts, t, to, dir, f, item, w) : Maybe<&2, B.Work>}
      {==}
    case False{}:
      {==}

def same_give(+parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) -> {B.give(eL_Part(parts), t, to, dir, f, item, w) == B.give(parts, t, to, dir, f, item, w) : Maybe<&2, B.Work>}:
  %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(parts), to), eM_Part(B.part_at(parts, to)), same_part_at(parts, to)) : {B.sent(B.accepts(3n, eL_Part(parts), B.cells_of(w), to, _, B.cell_at(B.cells_of(w), to), dir, f, item), eL_Part(parts), t, to, dir, f, item, w) == B.give(parts, t, to, dir, f, item, w) : Maybe<&2, B.Work>}
  %Equal.sym(Bool, B.accepts(3n, eL_Part(parts), B.cells_of(w), to, eM_Part(B.part_at(parts, to)), B.cell_at(B.cells_of(w), to), dir, f, item), B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item), same_accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item)) : {B.sent(_, eL_Part(parts), t, to, dir, f, item, w) == B.give(parts, t, to, dir, f, item, w) : Maybe<&2, B.Work>}
  same_sent(B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item), parts, t, to, dir, f, item, w)

def same_exits(+end: Bool, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +item: M.Item, +w: B.Work) -> {B.exits(end, eL_Part(parts), t, ln, item, w) == B.exits(end, parts, t, ln, item, w) : Maybe<&2, B.Work>}:
  match end:
    case True{}:
      match ln:
        case B.Lane{+me_1, +front_2, +rot_3}:
          same_give(parts, t, front_2, rot_3, B.From{me_1, True{}, False{}, False{}, False{}, False{}}, item, w)
    case False{}:
      {==}

def same_leave(+p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +item: M.Item, +w: B.Work) -> {B.leave(p, eL_Part(parts), t, ln, item, w) == B.leave(p, parts, t, ln, item, w) : Maybe<&2, B.Work>}:
  same_exits(U32.is_le(M.one(), p), parts, t, ln, item, w)

def same_move1(+a: M.Item, +p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {B.move1(a, p, eL_Part(parts), t, ln, w) == B.move1(a, p, parts, t, ln, w) : B.Moved}:
  %Equal.sym(Maybe<&2, B.Work>, B.leave(p, eL_Part(parts), t, ln, a, w), B.leave(p, parts, t, ln, a, w), same_leave(p, parts, t, ln, a, w)) : {B.one.go(_, a, p, w) == B.move1(a, p, parts, t, ln, w) : B.Moved}
  {==}

def same_two.go(+gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {B.two.go(gone, a, p, b, q, speed, lim, eL_Part(parts), t, ln, w) == B.two.go(gone, a, p, b, q, speed, lim, parts, t, ln, w) : B.Moved}:
  match gone:
    case None{}:
      {==}
    case Some{+y_1}:
      same_move1(b, M.lead(q, speed, lim), parts, t, ln, y_1)

def same_move2(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {B.move2(a, p, b, q, speed, lim, eL_Part(parts), t, ln, w) == B.move2(a, p, b, q, speed, lim, parts, t, ln, w) : B.Moved}:
  %Equal.sym(Maybe<&2, B.Work>, B.leave(p, eL_Part(parts), t, ln, a, w), B.leave(p, parts, t, ln, a, w), same_leave(p, parts, t, ln, a, w)) : {B.two.go(_, a, p, b, q, speed, lim, eL_Part(parts), t, ln, w) == B.move2(a, p, b, q, speed, lim, parts, t, ln, w) : B.Moved}
  same_two.go(B.leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w)

def same_three.go(+gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {B.three.go(gone, a, p, b, q, c, r, speed, lim, eL_Part(parts), t, ln, w) == B.three.go(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w) : B.Moved}:
  match gone:
    case None{}:
      {==}
    case Some{+y_1}:
      same_move2(b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, y_1)

def same_move3(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {B.move3(a, p, b, q, c, r, speed, lim, eL_Part(parts), t, ln, w) == B.move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w) : B.Moved}:
  %Equal.sym(Maybe<&2, B.Work>, B.leave(p, eL_Part(parts), t, ln, a, w), B.leave(p, parts, t, ln, a, w), same_leave(p, parts, t, ln, a, w)) : {B.three.go(_, a, p, b, q, c, r, speed, lim, eL_Part(parts), t, ln, w) == B.move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w) : B.Moved}
  same_three.go(B.leave(p, parts, t, ln, a, w), a, p, b, q, c, r, speed, lim, parts, t, ln, w)

def same_roll(+load: M.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work) -> {B.roll(load, nap, speed, lim, eL_Part(parts), t, ln, w) == B.roll(load, nap, speed, lim, parts, t, ln, w) : B.Moved}:
  match load:
    case M.Empty{}:
      {==}
    case M.One{+a_1, +p_2}:
      same_move1(a_1, M.lead(p_2, speed, lim), parts, t, ln, w)
    case M.Two{+a_3, +p_4, +b_5, +q_6}:
      same_move2(a_3, M.lead(p_4, speed, lim), b_5, q_6, speed, lim, parts, t, ln, w)
    case M.Three{+a_7, +p_8, +b_9, +q_10, +c_11, +r_12}:
      same_move3(a_7, M.lead(p_8, speed, lim), b_9, q_10, c_11, r_12, speed, lim, parts, t, ln, w)

def same_wants(+parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer, +way: B.Way) -> {B.wants(eL_Part(parts), cells, f, o, way) == B.wants(parts, cells, f, o, way) : Maybe<&2, M.Item>}:
  match o:
    case B.Offer{+sand_1, +coal_2, +silicon_3, +open_4, +skip_5}:
      match way:
        case B.Way{+to_6, +dir_7}:
          %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, eL_Part(parts), to_6), eM_Part(List.get(&2, B.Part, parts, to_6)), get_Part(parts, to_6)) : {B.first3(((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (sand_1 && B.accepts(3n, eL_Part(parts), cells, Some{to_6}, _, List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Sand{}))), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (coal_2 && B.accepts(3n, eL_Part(parts), cells, Some{to_6}, _, List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Coal{}))), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (silicon_3 && B.accepts(3n, eL_Part(parts), cells, Some{to_6}, _, List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Silicon{})))) == B.wants(parts, cells, f, B.Offer{sand_1, coal_2, silicon_3, open_4, skip_5}, B.Way{to_6, dir_7}) : Maybe<&2, M.Item>}
          %Equal.sym(Bool, B.accepts(3n, eL_Part(parts), cells, Some{to_6}, eM_Part(List.get(&2, B.Part, parts, to_6)), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Sand{}), B.accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Sand{}), same_accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Sand{})) : {B.first3(((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (sand_1 && _)), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (coal_2 && B.accepts(3n, eL_Part(parts), cells, Some{to_6}, eM_Part(List.get(&2, B.Part, parts, to_6)), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Coal{}))), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (silicon_3 && B.accepts(3n, eL_Part(parts), cells, Some{to_6}, eM_Part(List.get(&2, B.Part, parts, to_6)), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Silicon{})))) == B.wants(parts, cells, f, B.Offer{sand_1, coal_2, silicon_3, open_4, skip_5}, B.Way{to_6, dir_7}) : Maybe<&2, M.Item>}
          %Equal.sym(Bool, B.accepts(3n, eL_Part(parts), cells, Some{to_6}, eM_Part(List.get(&2, B.Part, parts, to_6)), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Coal{}), B.accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Coal{}), same_accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Coal{})) : {B.first3(((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (sand_1 && B.accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Sand{}))), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (coal_2 && _)), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (silicon_3 && B.accepts(3n, eL_Part(parts), cells, Some{to_6}, eM_Part(List.get(&2, B.Part, parts, to_6)), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Silicon{})))) == B.wants(parts, cells, f, B.Offer{sand_1, coal_2, silicon_3, open_4, skip_5}, B.Way{to_6, dir_7}) : Maybe<&2, M.Item>}
          %Equal.sym(Bool, B.accepts(3n, eL_Part(parts), cells, Some{to_6}, eM_Part(List.get(&2, B.Part, parts, to_6)), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Silicon{}), B.accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Silicon{}), same_accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Silicon{})) : {B.first3(((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (sand_1 && B.accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Sand{}))), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (coal_2 && B.accepts(3n, parts, cells, Some{to_6}, List.get(&2, B.Part, parts, to_6), List.get(&2, B.Cell, cells, to_6), dir_7, f, M.Coal{}))), ((B.bit(open_4, dir_7) && Bool.not(B.skipped(skip_5, to_6))) && (silicon_3 && _))) == B.wants(parts, cells, f, B.Offer{sand_1, coal_2, silicon_3, open_4, skip_5}, B.Way{to_6, dir_7}) : Maybe<&2, M.Item>}
          {==}

def same_due(+now: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer, +way: B.Way) -> {B.due(now, eL_Part(parts), cells, f, o, way) == B.due(now, parts, cells, f, o, way) : Maybe<&2, M.Item>}:
  match now:
    case True{}:
      same_wants(parts, cells, f, o, way)
    case False{}:
      {==}

def found_at(item: Maybe<&2, M.Item>, way: B.Way, +k: Nat, +old: Maybe<&2, B.Found>, +new: Maybe<&2, B.Found>, +e: {new == old : Maybe<&2, B.Found>}) ->
    {B.found(item, way, k, u => new) == B.found(item, way, k, u => old) : Maybe<&2, B.Found>}:
  match item:
    case None{}:
      e
    case Some{i}:
      match way:
        case B.Way{to, dir}:
          {==}

def same_seek(ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer) ->
    {B.seek(ways, k, turn, late, eL_Part(parts), cells, f, o) == B.seek(ways, k, turn, late, parts, cells, f, o) : Maybe<&2, B.Found>}:
  match ways:
    case Nil{}:
      {==}
    case Con{+way, +rest}:
      +b = {Bool.not(Bool.xor(Nat.is_le(turn, k), late)) : Bool}
      +more = {B.seek(rest, 1n+k, turn, late, eL_Part(parts), cells, f, o) : Maybe<&2, B.Found>}
      +old = {B.seek(rest, 1n+k, turn, late, parts, cells, f, o) : Maybe<&2, B.Found>}
      %Equal.sym(Maybe<&2, M.Item>, B.due(b, eL_Part(parts), cells, f, o, way), B.due(b, parts, cells, f, o, way), same_due(b, parts, cells, f, o, way)) :
        {B.found(_, way, k, u => more) == B.found(B.due(b, parts, cells, f, o, way), way, k, u => old) : Maybe<&2, B.Found>}
      found_at(B.due(b, parts, cells, f, o, way), way, k, old, more, same_seek(rest, 1n+k, turn, late, parts, cells, f, o))

def same_or_early(+got: Maybe<&2, B.Found>, +ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer) -> {B.or_early(got, ways, turn, eL_Part(parts), cells, f, o) == B.or_early(got, ways, turn, parts, cells, f, o) : Maybe<&2, B.Found>}:
  match got:
    case None{}:
      same_seek(ways, 0n, turn, False{}, parts, cells, f, o)
    case Some{+y_1}:
      {==}

def same_scan(+ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer) -> {B.scan(ways, turn, eL_Part(parts), cells, f, o) == B.scan(ways, turn, parts, cells, f, o) : Maybe<&2, B.Found>}:
  %Equal.sym(Maybe<&2, B.Found>, B.seek(ways, 0n, turn, True{}, eL_Part(parts), cells, f, o), B.seek(ways, 0n, turn, True{}, parts, cells, f, o), same_seek(ways, 0n, turn, True{}, parts, cells, f, o)) : {B.or_early(_, ways, turn, eL_Part(parts), cells, f, o) == B.scan(ways, turn, parts, cells, f, o) : Maybe<&2, B.Found>}
  same_or_early(B.seek(ways, 0n, turn, True{}, parts, cells, f, o), ways, turn, parts, cells, f, o)

def same_emit(+got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +f: B.From, +w: B.Work) -> {B.emit(got, eL_Part(parts), t, f, w) == B.emit(got, parts, t, f, w) : Maybe<&2, B.Sent>}:
  match got:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Found{+k_2, +to_3, +dir_4, +item_5}:
          %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, eL_Part(parts), to_3), eM_Part(List.get(&2, B.Part, parts, to_3)), get_Part(parts, to_3)) : {Some{B.Sent{1n+k_2, item_5, B.hand(3n, eL_Part(parts), t, Some{to_3}, _, List.get(&2, B.Cell, B.cells_of(w), to_3), dir_4, f, item_5, w)}} == B.emit(Some{B.Found{k_2, to_3, dir_4, item_5}}, parts, t, f, w) : Maybe<&2, B.Sent>}
          %Equal.sym(B.Work, B.hand(3n, eL_Part(parts), t, Some{to_3}, eM_Part(List.get(&2, B.Part, parts, to_3)), List.get(&2, B.Cell, B.cells_of(w), to_3), dir_4, f, item_5, w), B.hand(3n, parts, t, Some{to_3}, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, B.cells_of(w), to_3), dir_4, f, item_5, w), same_hand(3n, parts, t, Some{to_3}, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, B.cells_of(w), to_3), dir_4, f, item_5, w)) : {Some{B.Sent{1n+k_2, item_5, _}} == B.emit(Some{B.Found{k_2, to_3, dir_4, item_5}}, parts, t, f, w) : Maybe<&2, B.Sent>}
          {==}

def same_unload(+parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: B.Offer, +w: B.Work) -> {B.unload(eL_Part(parts), t, me, near, turn, o, w) == B.unload(parts, t, me, near, turn, o, w) : Maybe<&2, B.Sent>}:
  %Equal.sym(Maybe<&2, B.Found>, B.scan(near, turn, eL_Part(parts), B.cells_of(w), B.plain(me), o), B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o), same_scan(near, turn, parts, B.cells_of(w), B.plain(me), o)) : {B.emit(_, eL_Part(parts), t, B.plain(me), w) == B.unload(parts, t, me, near, turn, o, w) : Maybe<&2, B.Sent>}
  same_emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w)

def same_heat(+unfinished: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +full: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) -> {B.heat(unfinished, coal, sand, made, progress, full, turn, eL_Part(parts), t, me, near, w) == B.heat(unfinished, coal, sand, made, progress, full, turn, parts, t, me, near, w) : B.Moved}:
  match unfinished:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Maybe<&2, B.Sent>, B.unload(eL_Part(parts), t, me, near, turn, B.silicon_only(), w), B.unload(parts, t, me, near, turn, B.silicon_only(), w), same_unload(parts, t, me, near, turn, B.silicon_only(), w)) : {B.crafted(_, coal, sand, made, M.within((progress - full : U32)), turn, w) == B.heat(False{}, coal, sand, made, progress, full, turn, parts, t, me, near, w) : B.Moved}
      {==}

def same_cook(+ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) -> {B.cook(ready, coal, sand, made, progress, turn, gain, full, eL_Part(parts), t, me, near, w) == B.cook(ready, coal, sand, made, progress, turn, gain, full, parts, t, me, near, w) : B.Moved}:
  match ready:
    case True{}:
      match coal:
        case 0n:
          {==}
        case 1n++n_1:
          match sand:
            case 0n:
              {==}
            case 1n++n_2:
              match n_2:
                case 0n:
                  {==}
                case 1n++n_4:
                  same_heat(U32.is_lt(M.rounded((progress + gain : U32)), full), n_1, n_4, made, M.rounded((progress + gain : U32)), full, turn, parts, t, me, near, w)
    case False{}:
      {==}

def same_dump(+fire: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +r: B.Moved) -> {B.dump(fire, eL_Part(parts), t, me, near, r) == B.dump(fire, parts, t, me, near, r) : B.Moved}:
  match fire:
    case True{}:
      match r:
        case B.Moved{+cell_1, +work_2}:
          match cell_1:
            case B.Belt{+load_3, +low_4, +nap_5}:
              {==}
            case B.Smelt{+coal_6, +sand_7, +made_8, +progress_9, +turn_10}:
              match made_8:
                case 0n:
                  {==}
                case 1n++n_11:
                  %Equal.sym(Maybe<&2, B.Sent>, B.unload(eL_Part(parts), t, me, near, turn_10, B.silicon_only(), work_2), B.unload(parts, t, me, near, turn_10, B.silicon_only(), work_2), same_unload(parts, t, me, near, turn_10, B.silicon_only(), work_2)) : {B.dumped(_, coal_6, sand_7, n_11, progress_9, turn_10, work_2) == B.dump(True{}, parts, t, me, near, B.Moved{B.Smelt{coal_6, sand_7, 1n+n_11, progress_9, turn_10}, work_2}) : B.Moved}
                  {==}
            case B.Held{+item_12, +from_13, +gate_14, +age_15, +sand_16, +coal_17, +silicon_18}:
              {==}
            case B.Lanes{+seen_19, +e_20, +n_21, +w_22, +s_23}:
              {==}
            case B.Stock{+sand_24, +coal_25, +silicon_26, +take_27, +turn_28, +buffer_29, +count_30, +had_31}:
              {==}
            case B.Flips{+e_32, +n_33, +w_34, +s_35}:
              {==}
            case B.Lift{+timer_36, +last_37, +partners_38}:
              {==}
            case B.Tray{+last_39, +count_40, +full_41, +cool_42, +warm_43, +turn_44}:
              {==}
            case B.Still{}:
              {==}
    case False{}:
      {==}

def same_slow(+p: Maybe<&2, B.Part>) -> {B.slow(eM_Part(p)) == B.slow(p) : Bool}:
  match p:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Track{+speed_2, +armored_3, +rot_4, +front_5, +aligned_6}:
          {==}
        case B.Oven{+powered_7, +gain_8, +full_9, +near_10}:
          {==}
        case B.Hub{+near_11}:
          {==}
        case B.Cross{+near_12}:
          {==}
        case B.Span{+phase_13, +powered_14, +to_15, +open_16, +near_17}:
          {==}
        case B.Gate{+kind_18, +item_19, +near_20}:
          {==}
        case B.Lifter{+item_21, +unit_22, +full_23}:
          {==}
        case B.Stack{+dock_24, +front_25, +near_26}:
          {==}
        case B.Sink{}:
          {==}
        case B.Fixed{}:
          {==}

def same_hub_send(+go: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +k: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> {B.hub_send(go, eL_Part(parts), t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w) == B.hub_send(go, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w) : B.Moved}:
  match go:
    case True{}:
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, eL_Part(parts), to), eM_Part(List.get(&2, B.Part, parts, to)), get_Part(parts, to)) : {B.Moved{B.emptied(item, 1n+k, sand, coal, silicon), B.hand(3n, eL_Part(parts), t, Some{to}, _, List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w)} == B.hub_send(True{}, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w) : B.Moved}
      %Equal.sym(B.Work, B.hand(3n, eL_Part(parts), t, Some{to}, eM_Part(List.get(&2, B.Part, parts, to)), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w), B.hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w), same_hand(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w)) : {B.Moved{B.emptied(item, 1n+k, sand, coal, silicon), _} == B.hub_send(True{}, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w) : B.Moved}
      {==}
    case False{}:
      {==}

def same_hub_go(+got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +w: B.Work) -> {B.hub_go(got, eL_Part(parts), t, me, item, from, gate, age, sand, coal, silicon, w) == B.hub_go(got, parts, t, me, item, from, gate, age, sand, coal, silicon, w) : B.Moved}:
  match got:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Found{+k_2, +to_3, +dir_4, +item_5}:
          %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, eL_Part(parts), to_3), eM_Part(List.get(&2, B.Part, parts, to_3)), get_Part(parts, to_3)) : {B.hub_send((Nat.is_le(8n, age) || Bool.not(B.slow(_))), eL_Part(parts), t, me, item, from, gate, age, sand, coal, silicon, k_2, to_3, dir_4, w) == B.hub_go(Some{B.Found{k_2, to_3, dir_4, item_5}}, parts, t, me, item, from, gate, age, sand, coal, silicon, w) : B.Moved}
          %Equal.sym(Bool, B.slow(eM_Part(List.get(&2, B.Part, parts, to_3))), B.slow(List.get(&2, B.Part, parts, to_3)), same_slow(List.get(&2, B.Part, parts, to_3))) : {B.hub_send((Nat.is_le(8n, age) || Bool.not(_)), eL_Part(parts), t, me, item, from, gate, age, sand, coal, silicon, k_2, to_3, dir_4, w) == B.hub_go(Some{B.Found{k_2, to_3, dir_4, item_5}}, parts, t, me, item, from, gate, age, sand, coal, silicon, w) : B.Moved}
          same_hub_send((Nat.is_le(8n, age) || Bool.not(B.slow(List.get(&2, B.Part, parts, to_3)))), parts, t, me, item, from, gate, age, sand, coal, silicon, k_2, to_3, dir_4, w)

def same_hub(+held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) -> {B.hub(held, from, gate, age, sand, coal, silicon, eL_Part(parts), t, me, near, w) == B.hub(held, from, gate, age, sand, coal, silicon, parts, t, me, near, w) : B.Moved}:
  match held:
    case None{}:
      {==}
    case Some{+y_1}:
      %Equal.sym(Maybe<&2, B.Found>, B.scan(near, B.cycle(y_1, sand, coal, silicon), eL_Part(parts), B.cells_of(w), B.plain(me), B.only(y_1, B.skip_if(gate, from))), B.scan(near, B.cycle(y_1, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(y_1, B.skip_if(gate, from))), same_scan(near, B.cycle(y_1, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(y_1, B.skip_if(gate, from)))) : {B.hub_go(_, eL_Part(parts), t, me, y_1, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, w) == B.hub(Some{y_1}, from, gate, age, sand, coal, silicon, parts, t, me, near, w) : B.Moved}
      same_hub_go(B.scan(near, B.cycle(y_1, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(y_1, B.skip_if(gate, from))), parts, t, me, y_1, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, w)

def same_ripe_give(+ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) -> {B.ripe_give(ripe, eL_Part(parts), t, to, dir, f, item, w) == B.ripe_give(ripe, parts, t, to, dir, f, item, w) : Maybe<&2, B.Work>}:
  match ripe:
    case True{}:
      same_give(parts, t, to, dir, f, item, w)
    case False{}:
      {==}

def same_lane(+q: +List<B.Parcel>, +wait: Nat, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: B.Work) -> {B.lane(q, wait, eL_Part(parts), t, to, dir, f, w) == B.lane(q, wait, parts, t, to, dir, f, w) : B.Passed}:
  match q:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Parcel{+item_3, +age_4}:
          %Equal.sym(Maybe<&2, B.Work>, B.ripe_give(Nat.is_le(wait, age_4), eL_Part(parts), t, to, dir, f, item_3, w), B.ripe_give(Nat.is_le(wait, age_4), parts, t, to, dir, f, item_3, w), same_ripe_give(Nat.is_le(wait, age_4), parts, t, to, dir, f, item_3, w)) : {B.lane_go(_, item_3, age_4, r_2, w) == B.lane(Con{B.Parcel{item_3, age_4}, r_2}, wait, parts, t, to, dir, f, w) : B.Passed}
          {==}

def same_cross_w(+pw: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four) -> {B.cross_w(pw, e, n, s, eL_Part(parts), t, me, near) == B.cross_w(pw, e, n, s, parts, t, me, near) : B.Moved}:
  match pw:
    case B.Passed{+rest_1, +work_2}:
      %Equal.sym(B.Passed, B.lane(s, 26n, eL_Part(parts), t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), work_2), B.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), work_2), same_lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), work_2)) : {B.cross_s(_, e, n, rest_1, t) == B.cross_w(B.Passed{rest_1, work_2}, e, n, s, parts, t, me, near) : B.Moved}
      {==}

def same_cross_n(+pn: B.Passed, +e: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four) -> {B.cross_n(pn, e, w, s, eL_Part(parts), t, me, near) == B.cross_n(pn, e, w, s, parts, t, me, near) : B.Moved}:
  match pn:
    case B.Passed{+rest_1, +work_2}:
      %Equal.sym(B.Passed, B.lane(w, 26n, eL_Part(parts), t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), work_2), B.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), work_2), same_lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), work_2)) : {B.cross_w(_, e, rest_1, s, eL_Part(parts), t, me, near) == B.cross_n(B.Passed{rest_1, work_2}, e, w, s, parts, t, me, near) : B.Moved}
      same_cross_w(B.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), work_2), e, rest_1, s, parts, t, me, near)

def same_cross_e(+pe: B.Passed, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four) -> {B.cross_e(pe, n, w, s, eL_Part(parts), t, me, near) == B.cross_e(pe, n, w, s, parts, t, me, near) : B.Moved}:
  match pe:
    case B.Passed{+rest_1, +work_2}:
      %Equal.sym(B.Passed, B.lane(n, 26n, eL_Part(parts), t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), work_2), B.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), work_2), same_lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), work_2)) : {B.cross_n(_, rest_1, w, s, eL_Part(parts), t, me, near) == B.cross_e(B.Passed{rest_1, work_2}, n, w, s, parts, t, me, near) : B.Moved}
      same_cross_n(B.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), work_2), rest_1, w, s, parts, t, me, near)

def same_cross(+e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +v: B.Work) -> {B.cross(e, n, w, s, eL_Part(parts), t, me, near, v) == B.cross(e, n, w, s, parts, t, me, near, v) : B.Moved}:
  %Equal.sym(B.Passed, B.lane(e, 26n, eL_Part(parts), t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v), B.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v), same_lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v)) : {B.cross_e(_, n, w, s, eL_Part(parts), t, me, near) == B.cross(e, n, w, s, parts, t, me, near, v) : B.Moved}
  same_cross_e(B.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v), n, w, s, parts, t, me, near)

def same_bridge_out(+beat: Bool, +q: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> {B.bridge_out(beat, q, eL_Part(parts), t, me, to, dir, w) == B.bridge_out(beat, q, parts, t, me, to, dir, w) : B.Passed}:
  match beat:
    case True{}:
      same_lane(q, 74n, parts, t, Some{to}, dir, B.linked(me), w)
    case False{}:
      {==}

def same_bridge(+tk: B.Taken, +buffer: +List<B.Parcel>, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> {B.bridge(tk, buffer, turn, eL_Part(parts), t, me, to, dir, w) == B.bridge(tk, buffer, turn, parts, t, me, to, dir, w) : B.Moved}:
  match tk:
    case B.Taken{+item_1, +sand_2, +coal_3, +silicon_4, +take_5}:
      %Equal.sym(B.Passed, B.bridge_out(B.beat_of(t), B.pushed(item_1, buffer), eL_Part(parts), t, me, to, dir, w), B.bridge_out(B.beat_of(t), B.pushed(item_1, buffer), parts, t, me, to, dir, w), same_bridge_out(B.beat_of(t), B.pushed(item_1, buffer), parts, t, me, to, dir, w)) : {B.bridge_done(_, sand_2, coal_3, silicon_4, take_5, turn) == B.bridge(B.Taken{item_1, sand_2, coal_3, silicon_4, take_5}, buffer, turn, parts, t, me, to, dir, w) : B.Moved}
      {==}

def same_phase_sent(+tk: B.Taken, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> {B.phase_sent(tk, count, turn, eL_Part(parts), t, me, to, dir, w) == B.phase_sent(tk, count, turn, parts, t, me, to, dir, w) : B.Moved}:
  match tk:
    case B.Taken{+item_1, +sand_2, +coal_3, +silicon_4, +take_5}:
      match item_1:
        case None{}:
          {==}
        case Some{+y_6}:
          %Equal.sym(Maybe<&2, B.Work>, B.give(eL_Part(parts), t, Some{to}, dir, B.linked(me), y_6, w), B.give(parts, t, Some{to}, dir, B.linked(me), y_6, w), same_give(parts, t, Some{to}, dir, B.linked(me), y_6, w)) : {B.phase_back(_, y_6, sand_2, coal_3, silicon_4, take_5, turn, count, w) == B.phase_sent(B.Taken{Some{y_6}, sand_2, coal_3, silicon_4, take_5}, count, turn, parts, t, me, to, dir, w) : B.Moved}
          {==}

def same_phase_go(+now: Bool, +count: Nat, +take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) -> {B.phase_go(now, count, take, sand, coal, silicon, turn, eL_Part(parts), t, me, to, dir, w) == B.phase_go(now, count, take, sand, coal, silicon, turn, parts, t, me, to, dir, w) : B.Moved}:
  match now:
    case True{}:
      same_phase_sent(B.take3(take, sand, coal, silicon), Nat.sub(count, 2n), turn, parts, t, me, to, dir, w)
    case False{}:
      {==}

def same_hand_out(+sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +open: B.Sides, +near: +List<B.Way>, +w: B.Work) -> {B.hand_out(sand, coal, silicon, take, turn, buffer, count, eL_Part(parts), t, me, open, near, w) == B.hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w) : B.Moved}:
  %Equal.sym(Maybe<&2, B.Found>, B.scan(near, turn, eL_Part(parts), B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), same_scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}})) : {B.out_go(B.emit(_, eL_Part(parts), t, B.plain(me), w), sand, coal, silicon, take, turn, buffer, count, w) == B.hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w) : B.Moved}
  %Equal.sym(Maybe<&2, B.Sent>, B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), eL_Part(parts), t, B.plain(me), w), B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w), same_emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}}), parts, t, B.plain(me), w)) : {B.out_go(_, sand, coal, silicon, take, turn, buffer, count, w) == B.hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w) : B.Moved}
  {==}

# Nothing happens: its count stays at 0.
def dark_span(+k: Nat, +d: Game.Rot, +open: B.Sides, +near: +List<B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h: Yes(Nat.is_eq(count, 0n))) ->
    {B.span(Some{B.Way{k, d}}, True{}, False{}, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w) == B.Moved{B.Stock{sand, coal, silicon, take, turn, Nil{}, 0n, True{}}, w} : B.Moved}:
  match t:
    case B.Tick{+fire, +beat, +tock, True{}}:
      %Equal.sym(Nat, count, 0n, A.eq_of_is_eq(count, 0n, h)) : {B.span(Some{B.Way{k, d}}, True{}, False{}, open, near, sand, coal, silicon, take, turn, buffer, _, had, parts, B.Tick{fire, beat, tock, True{}}, me, w) == B.Moved{B.Stock{sand, coal, silicon, take, turn, Nil{}, 0n, True{}}, w} : B.Moved}
      {==}
    case B.Tick{+fire, +beat, +tock, False{}}:
      %Equal.sym(Nat, count, 0n, A.eq_of_is_eq(count, 0n, h)) : {B.span(Some{B.Way{k, d}}, True{}, False{}, open, near, sand, coal, silicon, take, turn, buffer, _, had, parts, B.Tick{fire, beat, tock, False{}}, me, w) == B.Moved{B.Stock{sand, coal, silicon, take, turn, Nil{}, 0n, True{}}, w} : B.Moved}
      {==}

def lit_span(+to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) ->
    {B.span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, eL_Part(parts), t, me, w) == B.span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w) : B.Moved}:
  match to phase:
    case None{} +phase:
      same_hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w)
    case Some{B.Way{+k, +d}} True{}:
      +n = {Nat.add(count, M.ones(B.warm_of(t) && (powered && had))) : Nat}
      same_phase_go(Nat.is_le(2n, n), n, take, sand, coal, silicon, turn, parts, t, me, k, d, w)
    case Some{B.Way{+k, +d}} False{}:
      same_bridge(B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon), B.older(buffer, 74n), turn, parts, t, me, k, d, w)

def same_span_at(phase: Bool, powered: Bool, to: Maybe<&2, B.Way>, +open: B.Sides, +near: +List<B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h: Yes(Bool.not(dark_at(phase, powered, to)) || Nat.is_eq(count, 0n))) ->
    {B.span(far_to(phase, powered, to), phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, eL_Part(parts), t, me, w) == B.span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w) : B.Moved}:
  match phase powered to:
    case True{} True{} +to:
      lit_span(to, True{}, True{}, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w)
    case True{} False{} None{}:
      lit_span(None{}, True{}, False{}, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w)
    case True{} False{} Some{B.Way{+k, +d}}:
      +end = {B.Moved{B.Stock{sand, coal, silicon, take, turn, Nil{}, 0n, True{}}, w} : B.Moved}
      Equal.trans(B.Moved, B.span(Some{B.Way{1000n, d}}, True{}, False{}, open, near, sand, coal, silicon, take, turn, buffer, count, had, eL_Part(parts), t, me, w), end, B.span(Some{B.Way{k, d}}, True{}, False{}, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w),
        dark_span(1000n, d, open, near, sand, coal, silicon, take, turn, buffer, count, had, eL_Part(parts), t, me, w, h), Equal.sym(B.Moved, B.span(Some{B.Way{k, d}}, True{}, False{}, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w), end, dark_span(k, d, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w, h)))
    case False{} +pw +to:
      lit_span(to, False{}, pw, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w)

def same_span(+to: Maybe<&2, B.Way>, +phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +h: Yes(Bool.not(dark_at(phase, powered, to)) || Nat.is_eq(count, 0n))) ->
    {B.span(far_to(phase, powered, to), phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, eL_Part(parts), t, me, w) == B.span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w) : B.Moved}:
  same_span_at(phase, powered, to, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w, h)

# ---- What stays true: the count of such a block is 0 ----

def dark(p: B.Part) -> Bool:
  match p:
    case B.Span{phase, powered, to, open, near}:
      dark_at(phase, powered, to)
    case o:
      False{}

def fits(part: Maybe<&2, B.Part>, c: Maybe<&2, B.Cell>) -> Bool:
  match part:
    case None{}:
      True{}
    case Some{p}:
      Bool.not(dark(p)) || Y.eye(Y.Turn{}, c)

def same_gives_at(+p: Maybe<&2, B.Part>, +c: Maybe<&2, B.Cell>, +item: M.Item) -> {B.gives_at(eM_Part(p), c, item) == B.gives_at(p, c, item) : Bool}:
  match p:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Track{+speed_2, +armored_3, +rot_4, +front_5, +aligned_6}:
          {==}
        case B.Oven{+powered_7, +gain_8, +full_9, +near_10}:
          {==}
        case B.Hub{+near_11}:
          {==}
        case B.Cross{+near_12}:
          {==}
        case B.Span{+phase_13, +powered_14, +to_15, +open_16, +near_17}:
          {==}
        case B.Gate{+kind_18, +item_19, +near_20}:
          {==}
        case B.Lifter{+item_21, +unit_22, +full_23}:
          {==}
        case B.Stack{+dock_24, +front_25, +near_26}:
          match c:
            case None{}:
              {==}
            case Some{+y_27}:
              match y_27:
                case B.Belt{+load_28, +low_29, +nap_30}:
                  {==}
                case B.Smelt{+coal_31, +sand_32, +made_33, +progress_34, +turn_35}:
                  {==}
                case B.Held{+item_36, +from_37, +gate_38, +age_39, +sand_40, +coal_41, +silicon_42}:
                  {==}
                case B.Lanes{+seen_43, +e_44, +n_45, +w_46, +s_47}:
                  {==}
                case B.Stock{+sand_48, +coal_49, +silicon_50, +take_51, +turn_52, +buffer_53, +count_54, +had_55}:
                  {==}
                case B.Flips{+e_56, +n_57, +w_58, +s_59}:
                  {==}
                case B.Lift{+timer_60, +last_61, +partners_62}:
                  {==}
                case B.Tray{+last_63, +count_64, +full_65, +cool_66, +warm_67, +turn_68}:
                  {==}
                case B.Still{}:
                  {==}
        case B.Sink{}:
          {==}
        case B.Fixed{}:
          {==}

def same_stats(+ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item) -> {B.stats(ps, eL_Part(parts), cells, me, item) == B.stats(ps, parts, cells, me, item) : +List<B.Stat>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+x_1, +r_2}:
      match x_1:
        case B.Partner{+to_3, +dir_4, +used_5}:
          %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, eL_Part(parts), to_3), eM_Part(List.get(&2, B.Part, parts, to_3)), get_Part(parts, to_3)) : {Con{B.Stat{to_3, dir_4, used_5, B.load_of(List.get(&2, B.Cell, cells, to_3), item), B.gives_at(_, List.get(&2, B.Cell, cells, to_3), item), B.accepts(3n, eL_Part(parts), cells, Some{to_3}, _, List.get(&2, B.Cell, cells, to_3), dir_4, B.plain(me), item)}, B.stats(r_2, eL_Part(parts), cells, me, item)} == B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item) : +List<B.Stat>}
          %Equal.sym(Bool, B.gives_at(eM_Part(List.get(&2, B.Part, parts, to_3)), List.get(&2, B.Cell, cells, to_3), item), B.gives_at(List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), item), same_gives_at(List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), item)) : {Con{B.Stat{to_3, dir_4, used_5, B.load_of(List.get(&2, B.Cell, cells, to_3), item), _, B.accepts(3n, eL_Part(parts), cells, Some{to_3}, eM_Part(List.get(&2, B.Part, parts, to_3)), List.get(&2, B.Cell, cells, to_3), dir_4, B.plain(me), item)}, B.stats(r_2, eL_Part(parts), cells, me, item)} == B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item) : +List<B.Stat>}
          %Equal.sym(Bool, B.accepts(3n, eL_Part(parts), cells, Some{to_3}, eM_Part(List.get(&2, B.Part, parts, to_3)), List.get(&2, B.Cell, cells, to_3), dir_4, B.plain(me), item), B.accepts(3n, parts, cells, Some{to_3}, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), dir_4, B.plain(me), item), same_accepts(3n, parts, cells, Some{to_3}, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), dir_4, B.plain(me), item)) : {Con{B.Stat{to_3, dir_4, used_5, B.load_of(List.get(&2, B.Cell, cells, to_3), item), B.gives_at(List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), item), _}, B.stats(r_2, eL_Part(parts), cells, me, item)} == B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item) : +List<B.Stat>}
          %Equal.sym(+List<B.Stat>, B.stats(r_2, eL_Part(parts), cells, me, item), B.stats(r_2, parts, cells, me, item), same_stats(r_2, parts, cells, me, item)) : {Con{B.Stat{to_3, dir_4, used_5, B.load_of(List.get(&2, B.Cell, cells, to_3), item), B.gives_at(List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), item), B.accepts(3n, parts, cells, Some{to_3}, List.get(&2, B.Part, parts, to_3), List.get(&2, B.Cell, cells, to_3), dir_4, B.plain(me), item)}, _} == B.stats(Con{B.Partner{to_3, dir_4, used_5}, r_2}, parts, cells, me, item) : +List<B.Stat>}
          {==}

def same_try(+ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item) -> {B.try(ps, eL_Part(parts), cells, me, item) == B.try(ps, parts, cells, me, item) : Maybe<&2, B.Chosen>}:
  %Equal.sym(+List<B.Stat>, B.stats(ps, eL_Part(parts), cells, me, item), B.stats(ps, parts, cells, me, item), same_stats(ps, parts, cells, me, item)) : {B.chosen(B.distinct(_, False{}, False{}), item, _) == B.try(ps, parts, cells, me, item) : Maybe<&2, B.Chosen>}
  {==}

def same_choose(set: Maybe<&2, M.Item>, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat) ->
    {B.choose(set, last, ps, eL_Part(parts), cells, me) == B.choose(set, last, ps, parts, cells, me) : Maybe<&2, B.Chosen>}:
  match set:
    case Some{+i}:
      same_try(ps, parts, cells, me, i)
    case None{}:
      +end = {B.choose(None{}, last, ps, parts, cells, me) : Maybe<&2, B.Chosen>}
      %Equal.sym(Maybe<&2, B.Chosen>, B.try(ps, eL_Part(parts), cells, me, B.after_item(last)), B.try(ps, parts, cells, me, B.after_item(last)), same_try(ps, parts, cells, me, B.after_item(last))) : {B.or_try(_, u => B.or_try(B.try(ps, eL_Part(parts), cells, me, B.after_item(B.after_item(last))), v => B.try(ps, eL_Part(parts), cells, me, last))) == end : Maybe<&2, B.Chosen>}
      %Equal.sym(Maybe<&2, B.Chosen>, B.try(ps, eL_Part(parts), cells, me, B.after_item(B.after_item(last))), B.try(ps, parts, cells, me, B.after_item(B.after_item(last))), same_try(ps, parts, cells, me, B.after_item(B.after_item(last)))) : {B.or_try(B.try(ps, parts, cells, me, B.after_item(last)), u => B.or_try(_, v => B.try(ps, eL_Part(parts), cells, me, last))) == end : Maybe<&2, B.Chosen>}
      %Equal.sym(Maybe<&2, B.Chosen>, B.try(ps, eL_Part(parts), cells, me, last), B.try(ps, parts, cells, me, last), same_try(ps, parts, cells, me, last)) : {B.or_try(B.try(ps, parts, cells, me, B.after_item(last)), u => B.or_try(B.try(ps, parts, cells, me, B.after_item(B.after_item(last))), v => _)) == end : Maybe<&2, B.Chosen>}
      {==}

def same_moving(+yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {B.moving(yes, to, dir, from, item, sorted, now, full, eL_Part(parts), t, me, w) == B.moving(yes, to, dir, from, item, sorted, now, full, parts, t, me, w) : B.Moved}:
  match yes:
    case True{}:
      %Equal.sym(Maybe<&2, B.Work>, B.give(eL_Part(parts), t, Some{to}, dir, B.plain(me), item, w), B.give(parts, t, Some{to}, dir, B.plain(me), item, w), same_give(parts, t, Some{to}, dir, B.plain(me), item, w)) : {B.lifted(_, from, to, item, sorted, now, full, w) == B.moving(True{}, to, dir, from, item, sorted, now, full, parts, t, me, w) : B.Moved}
      {==}
    case False{}:
      {==}

def same_move(+to: Maybe<&2, B.Stat>, +from: Maybe<&2, B.Stat>, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {B.move(to, from, item, sorted, now, full, eL_Part(parts), t, me, w) == B.move(to, from, item, sorted, now, full, parts, t, me, w) : B.Moved}:
  match to:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Stat{+to_2, +dir_3, +used_4, +load_5, +gives_6, +takes_7}:
          match from:
            case None{}:
              {==}
            case Some{+y_8}:
              match y_8:
                case B.Stat{+to_9, +dir_10, +used_11, +load_12, +gives_13, +takes_14}:
                  same_moving((Bool.not(Nat.is_eq(load_12, load_5)) || Bool.not(takes_14)), to_2, dir_3, to_9, item, sorted, now, full, parts, t, me, w)

def same_sorted_move(+item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {B.sorted_move(item, sorted, now, full, eL_Part(parts), t, me, w) == B.sorted_move(item, sorted, now, full, parts, t, me, w) : B.Moved}:
  same_move(B.first_taker(sorted), B.last_giver(sorted), item, sorted, now, full, parts, t, me, w)

def same_act(+c: Maybe<&2, B.Chosen>, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {B.act(c, now, full, last, ps, eL_Part(parts), t, me, w) == B.act(c, now, full, last, ps, parts, t, me, w) : B.Moved}:
  match c:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Chosen{+item_2, +stats_3}:
          same_sorted_move(item_2, B.sort(B.bump(stats_3), Nil{}), now, full, parts, t, me, w)

def same_lifting(+few: Bool, +wait: Bool, +set: Maybe<&2, M.Item>, +timer: U32, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {B.lifting(few, wait, set, timer, now, full, last, ps, eL_Part(parts), t, me, w) == B.lifting(few, wait, set, timer, now, full, last, ps, parts, t, me, w) : B.Moved}:
  match few:
    case True{}:
      {==}
    case False{}:
      match wait:
        case True{}:
          {==}
        case False{}:
          %Equal.sym(Maybe<&2, B.Chosen>, B.choose(set, last, ps, eL_Part(parts), B.cells_of(w), me), B.choose(set, last, ps, parts, B.cells_of(w), me), same_choose(set, last, ps, parts, B.cells_of(w), me)) : {B.act(_, now, full, last, ps, eL_Part(parts), t, me, w) == B.lifting(False{}, False{}, set, timer, now, full, last, ps, parts, t, me, w) : B.Moved}
          same_act(B.choose(set, last, ps, parts, B.cells_of(w), me), now, full, last, ps, parts, t, me, w)

def same_lifter(+set: Maybe<&2, M.Item>, +unit: U32, +full: U32, +timer: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work) -> {B.lifter(set, unit, full, timer, last, ps, eL_Part(parts), t, me, w) == B.lifter(set, unit, full, timer, last, ps, parts, t, me, w) : B.Moved}:
  same_lifting(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt((timer + unit : U32), full), set, timer, (timer + unit : U32), full, last, ps, parts, t, me, w)

def tray_done_at(done: Bool, +p: Nat, +last: Maybe<&2, M.Item>, +c: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +k: Nat, +v: B.Work,
  h: {B.pour_out(p, last, c, k, eL_Part(parts), t, i, near, v) == B.pour_out(p, last, c, k, parts, t, i, near, v) : B.Moved}) ->
    {B.tray_done(done, k, v, n => w => B.pour_out(p, last, c, n, eL_Part(parts), t, i, near, w)) == B.tray_done(done, k, v, n => w => B.pour_out(p, last, c, n, parts, t, i, near, w)) : B.Moved}:
  match done:
    case True{}:
      {==}
    case False{}:
      h

def poured_at(out: Maybe<&2, B.Sent>, +p: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +w: B.Work, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>,
  h: @+k:Nat -> @+v:B.Work -> {B.pour_out(p, last, Nat.sub(count, 1n), k, eL_Part(parts), t, i, near, v) == B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v) : B.Moved}) ->
    {B.poured(out, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, eL_Part(parts), t, i, near, x)) ==
      B.poured(out, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, parts, t, i, near, x)) : B.Moved}:
  match out:
    case None{}:
      {==}
    case Some{B.Sent{+k, item, +v}}:
      tray_done_at(Nat.is_eq(count, 1n), p, last, Nat.sub(count, 1n), parts, t, i, near, k, v, h(k, v))

def same_pour_out(fuel: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: B.Work) ->
    {B.pour_out(fuel, last, count, turn, eL_Part(parts), t, i, near, w) == B.pour_out(fuel, last, count, turn, parts, t, i, near, w) : B.Moved}:
  match fuel:
    case 0n:
      {==}
    case 1n++p:
      +old = {B.unload(parts, t, i, near, turn, B.tray_offer(last), w) : Maybe<&2, B.Sent>}
      %Equal.sym(Maybe<&2, B.Sent>, B.unload(eL_Part(parts), t, i, near, turn, B.tray_offer(last), w), old, same_unload(parts, t, i, near, turn, B.tray_offer(last), w)) :
        {B.poured(_, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, eL_Part(parts), t, i, near, x)) == B.poured(old, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, parts, t, i, near, x)) : B.Moved}
      poured_at(old, p, last, count, turn, w, parts, t, i, near, +k => +v => same_pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v))

def same_pass_to(+front: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +w: B.Work) -> {B.pass_to(front, eM_Part(part), cell, last, count, warm, turn, w) == B.pass_to(front, part, cell, last, count, warm, turn, w) : B.Moved}:
  match front:
    case None{}:
      {==}
    case Some{+y_1}:
      match part:
        case None{}:
          {==}
        case Some{+y_2}:
          match y_2:
            case B.Track{+speed_3, +armored_4, +rot_5, +front_6, +aligned_7}:
              {==}
            case B.Oven{+powered_8, +gain_9, +full_10, +near_11}:
              {==}
            case B.Hub{+near_12}:
              {==}
            case B.Cross{+near_13}:
              {==}
            case B.Span{+phase_14, +powered_15, +to_16, +open_17, +near_18}:
              {==}
            case B.Gate{+kind_19, +item_20, +near_21}:
              {==}
            case B.Lifter{+item_22, +unit_23, +full_24}:
              {==}
            case B.Stack{+dock_25, +front_26, +near_27}:
              match cell:
                case None{}:
                  {==}
                case Some{+y_28}:
                  match y_28:
                    case B.Belt{+load_29, +low_30, +nap_31}:
                      {==}
                    case B.Smelt{+coal_32, +sand_33, +made_34, +progress_35, +turn_36}:
                      {==}
                    case B.Held{+item_37, +from_38, +gate_39, +age_40, +sand_41, +coal_42, +silicon_43}:
                      {==}
                    case B.Lanes{+seen_44, +e_45, +n_46, +w_47, +s_48}:
                      {==}
                    case B.Stock{+sand_49, +coal_50, +silicon_51, +take_52, +turn_53, +buffer_54, +count_55, +had_56}:
                      {==}
                    case B.Flips{+e_57, +n_58, +w_59, +s_60}:
                      {==}
                    case B.Lift{+timer_61, +last_62, +partners_63}:
                      {==}
                    case B.Tray{+last_64, +count_65, +full_66, +cool_67, +warm_68, +turn_69}:
                      match full_66:
                        case True{}:
                          {==}
                        case False{}:
                          {==}
                    case B.Still{}:
                      {==}
            case B.Sink{}:
              {==}
            case B.Fixed{}:
              {==}

def same_pass_on(+go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +w: B.Work) -> {B.pass_on(go, front, last, count, warm, turn, eL_Part(parts), w) == B.pass_on(go, front, last, count, warm, turn, parts, w) : B.Moved}:
  match go:
    case True{}:
      %Equal.sym(Maybe<&2, B.Part>, B.part_at(eL_Part(parts), front), eM_Part(B.part_at(parts, front)), same_part_at(parts, front)) : {B.pass_to(front, _, B.cell_at(B.cells_of(w), front), last, count, warm, turn, w) == B.pass_on(True{}, front, last, count, warm, turn, parts, w) : B.Moved}
      same_pass_to(front, B.part_at(parts, front), B.cell_at(B.cells_of(w), front), last, count, warm, turn, w)
    case False{}:
      {==}

def same_hauling(+go: Bool, +dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) -> {B.hauling(go, dock, front, near, last, count, full, cool, warm, turn, eL_Part(parts), t, i, w) == B.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w) : B.Moved}:
  match go:
    case True{}:
      match dock:
        case B.Hauls{}:
          same_pass_on(True{}, front, last, count, warm, turn, parts, w)
        case B.Loads{}:
          same_pass_on(Nat.is_lt(9n, count), front, last, count, warm, turn, parts, w)
        case B.Unloads{}:
          same_pour_out(count, last, count, turn, parts, t, i, near, w)
    case False{}:
      {==}

def same_haul(+dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) -> {B.haul(dock, front, near, last, count, full, cool, warm, turn, eL_Part(parts), t, i, w) == B.haul(dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w) : B.Moved}:
  same_hauling((full && Nat.is_eq(cool, 0n)), dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w)

def same_update(+part: Maybe<&2, B.Part>, +c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +h: Yes(fits(part, Some{c}))) -> {B.update(eM_Part(part), c, eL_Part(parts), t, i, w) == B.update(part, c, parts, t, i, w) : B.Moved}:
  match part:
    case None{}:
      {==}
    case Some{+y_1}:
      match y_1:
        case B.Track{+speed_2, +armored_3, +rot_4, +front_5, +aligned_6}:
          match c:
            case B.Belt{+load_7, +low_8, +nap_9}:
              same_roll(load_7, nap_9, speed_2, B.limit(aligned_6, front_5, B.cells_of(w)), parts, t, B.Lane{i, front_5, rot_4}, w)
            case B.Smelt{+coal_10, +sand_11, +made_12, +progress_13, +turn_14}:
              {==}
            case B.Held{+item_15, +from_16, +gate_17, +age_18, +sand_19, +coal_20, +silicon_21}:
              {==}
            case B.Lanes{+seen_22, +e_23, +n_24, +w_25, +s_26}:
              {==}
            case B.Stock{+sand_27, +coal_28, +silicon_29, +take_30, +turn_31, +buffer_32, +count_33, +had_34}:
              {==}
            case B.Flips{+e_35, +n_36, +w_37, +s_38}:
              {==}
            case B.Lift{+timer_39, +last_40, +partners_41}:
              {==}
            case B.Tray{+last_42, +count_43, +full_44, +cool_45, +warm_46, +turn_47}:
              {==}
            case B.Still{}:
              {==}
        case B.Oven{+powered_48, +gain_49, +full_50, +near_51}:
          match c:
            case B.Belt{+load_52, +low_53, +nap_54}:
              {==}
            case B.Smelt{+coal_55, +sand_56, +made_57, +progress_58, +turn_59}:
              %Equal.sym(B.Moved, B.cook((powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, eL_Part(parts), t, i, near_51, w), B.cook((powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, parts, t, i, near_51, w), same_cook((powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, parts, t, i, near_51, w)) : {B.dump(B.fire_of(t), eL_Part(parts), t, i, near_51, _) == B.update(Some{B.Oven{powered_48, gain_49, full_50, near_51}}, B.Smelt{coal_55, sand_56, made_57, progress_58, turn_59}, parts, t, i, w) : B.Moved}
              same_dump(B.fire_of(t), parts, t, i, near_51, B.cook((powered_48 && (B.warm_of(t) && Nat.is_lt(made_57, 10n))), coal_55, sand_56, made_57, progress_58, turn_59, gain_49, full_50, parts, t, i, near_51, w))
            case B.Held{+item_60, +from_61, +gate_62, +age_63, +sand_64, +coal_65, +silicon_66}:
              {==}
            case B.Lanes{+seen_67, +e_68, +n_69, +w_70, +s_71}:
              {==}
            case B.Stock{+sand_72, +coal_73, +silicon_74, +take_75, +turn_76, +buffer_77, +count_78, +had_79}:
              {==}
            case B.Flips{+e_80, +n_81, +w_82, +s_83}:
              {==}
            case B.Lift{+timer_84, +last_85, +partners_86}:
              {==}
            case B.Tray{+last_87, +count_88, +full_89, +cool_90, +warm_91, +turn_92}:
              {==}
            case B.Still{}:
              {==}
        case B.Hub{+near_93}:
          match c:
            case B.Belt{+load_94, +low_95, +nap_96}:
              {==}
            case B.Smelt{+coal_97, +sand_98, +made_99, +progress_100, +turn_101}:
              {==}
            case B.Held{+item_102, +from_103, +gate_104, +age_105, +sand_106, +coal_107, +silicon_108}:
              same_hub(item_102, from_103, gate_104, age_105, sand_106, coal_107, silicon_108, parts, t, i, near_93, w)
            case B.Lanes{+seen_109, +e_110, +n_111, +w_112, +s_113}:
              {==}
            case B.Stock{+sand_114, +coal_115, +silicon_116, +take_117, +turn_118, +buffer_119, +count_120, +had_121}:
              {==}
            case B.Flips{+e_122, +n_123, +w_124, +s_125}:
              {==}
            case B.Lift{+timer_126, +last_127, +partners_128}:
              {==}
            case B.Tray{+last_129, +count_130, +full_131, +cool_132, +warm_133, +turn_134}:
              {==}
            case B.Still{}:
              {==}
        case B.Cross{+near_135}:
          match c:
            case B.Belt{+load_136, +low_137, +nap_138}:
              {==}
            case B.Smelt{+coal_139, +sand_140, +made_141, +progress_142, +turn_143}:
              {==}
            case B.Held{+item_144, +from_145, +gate_146, +age_147, +sand_148, +coal_149, +silicon_150}:
              {==}
            case B.Lanes{+seen_151, +e_152, +n_153, +w_154, +s_155}:
              same_cross(e_152, n_153, w_154, s_155, parts, t, i, near_135, w)
            case B.Stock{+sand_156, +coal_157, +silicon_158, +take_159, +turn_160, +buffer_161, +count_162, +had_163}:
              {==}
            case B.Flips{+e_164, +n_165, +w_166, +s_167}:
              {==}
            case B.Lift{+timer_168, +last_169, +partners_170}:
              {==}
            case B.Tray{+last_171, +count_172, +full_173, +cool_174, +warm_175, +turn_176}:
              {==}
            case B.Still{}:
              {==}
        case B.Span{+phase_177, +powered_178, +to_179, +open_180, +near_181}:
          match c:
            case B.Belt{+load_182, +low_183, +nap_184}:
              {==}
            case B.Smelt{+coal_185, +sand_186, +made_187, +progress_188, +turn_189}:
              {==}
            case B.Held{+item_190, +from_191, +gate_192, +age_193, +sand_194, +coal_195, +silicon_196}:
              {==}
            case B.Lanes{+seen_197, +e_198, +n_199, +w_200, +s_201}:
              {==}
            case B.Stock{+sand_202, +coal_203, +silicon_204, +take_205, +turn_206, +buffer_207, +count_208, +had_209}:
              same_span(to_179, phase_177, powered_178, open_180, near_181, sand_202, coal_203, silicon_204, take_205, turn_206, buffer_207, count_208, had_209, parts, t, i, w, h)
            case B.Flips{+e_210, +n_211, +w_212, +s_213}:
              {==}
            case B.Lift{+timer_214, +last_215, +partners_216}:
              {==}
            case B.Tray{+last_217, +count_218, +full_219, +cool_220, +warm_221, +turn_222}:
              {==}
            case B.Still{}:
              {==}
        case B.Gate{+kind_223, +item_224, +near_225}:
          {==}
        case B.Lifter{+item_226, +unit_227, +full_228}:
          match c:
            case B.Belt{+load_229, +low_230, +nap_231}:
              {==}
            case B.Smelt{+coal_232, +sand_233, +made_234, +progress_235, +turn_236}:
              {==}
            case B.Held{+item_237, +from_238, +gate_239, +age_240, +sand_241, +coal_242, +silicon_243}:
              {==}
            case B.Lanes{+seen_244, +e_245, +n_246, +w_247, +s_248}:
              {==}
            case B.Stock{+sand_249, +coal_250, +silicon_251, +take_252, +turn_253, +buffer_254, +count_255, +had_256}:
              {==}
            case B.Flips{+e_257, +n_258, +w_259, +s_260}:
              {==}
            case B.Lift{+timer_261, +last_262, +partners_263}:
              same_lifter(item_226, unit_227, full_228, timer_261, last_262, partners_263, parts, t, i, w)
            case B.Tray{+last_264, +count_265, +full_266, +cool_267, +warm_268, +turn_269}:
              {==}
            case B.Still{}:
              {==}
        case B.Stack{+dock_270, +front_271, +near_272}:
          match c:
            case B.Belt{+load_273, +low_274, +nap_275}:
              {==}
            case B.Smelt{+coal_276, +sand_277, +made_278, +progress_279, +turn_280}:
              {==}
            case B.Held{+item_281, +from_282, +gate_283, +age_284, +sand_285, +coal_286, +silicon_287}:
              {==}
            case B.Lanes{+seen_288, +e_289, +n_290, +w_291, +s_292}:
              {==}
            case B.Stock{+sand_293, +coal_294, +silicon_295, +take_296, +turn_297, +buffer_298, +count_299, +had_300}:
              {==}
            case B.Flips{+e_301, +n_302, +w_303, +s_304}:
              {==}
            case B.Lift{+timer_305, +last_306, +partners_307}:
              {==}
            case B.Tray{+last_308, +count_309, +full_310, +cool_311, +warm_312, +turn_313}:
              same_haul(dock_270, front_271, near_272, last_308, count_309, full_310, Nat.sub(cool_311, 1n), Nat.sub(warm_312, 1n), turn_313, parts, t, i, w)
            case B.Still{}:
              {==}
        case B.Sink{}:
          {==}
        case B.Fixed{}:
          {==}

def is_con(xs: +List<B.Part>) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{p, r}:
      True{}

def imp_any(a: Bool, -b: Bool, h: Yes(b)) -> Yes(H.imp(a, b)):
  match a:
    case True{}:
      h
    case False{}:
      {==}

def own_at(gone: Bool, w: B.Work, +i: Nat, +c: B.Cell, +h: Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(w), i))), +n: Yes(Y.eye(Y.Turn{}, Some{c}))) ->
    Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.requeue(gone, c, i, w)), i))):
  match gone w:
    case True{} B.Work{+cells, done, todo, sold, wrong, lost}:
      Y.set_eye(cells, i, c, i, Y.Turn{}, h, imp_any(Nat.is_eq(i, i), Y.eye(Y.Turn{}, Some{c}), n))
    case False{} B.Work{+cells, done, todo, sold, wrong, lost}:
      Y.set_eye(cells, i, c, i, Y.Turn{}, h, imp_any(Nat.is_eq(i, i), Y.eye(Y.Turn{}, Some{c}), n))

# ---- Looking at one block ----

def no_nil(+p: B.Part, +r: +List<B.Part>, +e: {Nil{} == p <> r : +List<B.Part>}) -> Empty:
  M.clash(Equal.cong(+List<B.Part>, Bool, z => is_con(z), Nil{}, p <> r, e))

def eye_placed(w: B.Work, +j: Nat, +h: Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(w), j)))) -> Yes(Y.seen(Y.Place{True{}}, Y.Turn{}, j, w)):
  match w:
    case B.Work{+cells, done, todo, sold, wrong, lost}:
      M.joined(Y.eye(Y.Turn{}, List.get(&2, B.Cell, cells, j)), True{}, h, {==})

def put_own(w: B.Work, +i: Nat, +c: B.Cell, +h: Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(w), i))), +n: Yes(Y.eye(Y.Turn{}, Some{c}) && Bool.not(B.cell_asleep(c)))) ->
    Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.requeue(B.cell_asleep(c), c, i, w)), i))):
  own_at(B.cell_asleep(c), w, i, c, h, M.left(Y.eye(Y.Turn{}, Some{c}), Bool.not(B.cell_asleep(c)), n))

def same_visit(cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +h: Yes(fits(part, cell))) ->
    {B.visit(cell, eM_Part(part), eL_Part(parts), t, i, w) == B.visit(cell, part, parts, t, i, w) : B.Work}:
  match cell w:
    case None{} B.Work{cells, done, todo, sold, wrong, lost}:
      {==}
    case Some{+c} +w:
      %Equal.sym(B.Moved, B.update(eM_Part(part), c, eL_Part(parts), t, i, w), B.update(part, c, parts, t, i, w), same_update(part, c, parts, t, i, w, h)) : {B.settle(i, _) == B.settle(i, B.update(part, c, parts, t, i, w)) : B.Work}
      {==}

def dark_own(phase: Bool, powered: Bool, to: Maybe<&2, B.Way>, +open: B.Sides, +near: +List<B.Way>, c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +dk: Yes(dark_at(phase, powered, to)),
  +ec: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}, +h: Yes(Y.eye(Y.Turn{}, Some{c}))) ->
    Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.settle(i, B.update(Some{B.Span{phase, powered, to, open, near}}, c, parts, t, i, w))), i))):
  match phase powered to c:
    case True{} False{} Some{B.Way{+k, +d}} B.Belt{+z0, +z1, +z2}:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.settle(i, B.update(Some{B.Span{True{}, False{}, Some{B.Way{k, d}}, open, near}}, B.Belt{z0, z1, z2}, parts, t, i, w))), i))), M.clash(h))
    case True{} False{} Some{B.Way{+k, +d}} B.Smelt{+z0, +z1, +z2, +z3, +z4}:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.settle(i, B.update(Some{B.Span{True{}, False{}, Some{B.Way{k, d}}, open, near}}, B.Smelt{z0, z1, z2, z3, z4}, parts, t, i, w))), i))), M.clash(h))
    case True{} False{} Some{B.Way{+k, +d}} B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.settle(i, B.update(Some{B.Span{True{}, False{}, Some{B.Way{k, d}}, open, near}}, B.Held{z0, z1, z2, z3, z4, z5, z6}, parts, t, i, w))), i))), M.clash(h))
    case True{} False{} Some{B.Way{+k, +d}} B.Lanes{+z0, +z1, +z2, +z3, +z4}:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.settle(i, B.update(Some{B.Span{True{}, False{}, Some{B.Way{k, d}}, open, near}}, B.Lanes{z0, z1, z2, z3, z4}, parts, t, i, w))), i))), M.clash(h))
    case True{} False{} Some{B.Way{+k, +d}} B.Flips{+z0, +z1, +z2, +z3}:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.settle(i, B.update(Some{B.Span{True{}, False{}, Some{B.Way{k, d}}, open, near}}, B.Flips{z0, z1, z2, z3}, parts, t, i, w))), i))), M.clash(h))
    case True{} False{} Some{B.Way{+k, +d}} B.Lift{+z0, +z1, +z2}:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.settle(i, B.update(Some{B.Span{True{}, False{}, Some{B.Way{k, d}}, open, near}}, B.Lift{z0, z1, z2}, parts, t, i, w))), i))), M.clash(h))
    case True{} False{} Some{B.Way{+k, +d}} B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.settle(i, B.update(Some{B.Span{True{}, False{}, Some{B.Way{k, d}}, open, near}}, B.Tray{z0, z1, z2, z3, z4, z5}, parts, t, i, w))), i))), M.clash(h))
    case True{} False{} Some{B.Way{+k, +d}} B.Still{}:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.settle(i, B.update(Some{B.Span{True{}, False{}, Some{B.Way{k, d}}, open, near}}, B.Still{}, parts, t, i, w))), i))), M.clash(h))
    case True{} False{} Some{B.Way{+k, +d}} B.Stock{+sand, +coal, +silicon, +take, +turn, +buffer, +count, +had}:
      +me = {B.Stock{sand, coal, silicon, take, turn, buffer, count, had} : B.Cell}
      +new = {B.Stock{sand, coal, silicon, take, turn, Nil{}, 0n, True{}} : B.Cell}
      %Equal.sym(B.Moved, B.span(Some{B.Way{k, d}}, True{}, False{}, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, i, w), B.Moved{new, w}, dark_span(k, d, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, i, w, h)) :
        Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.settle(i, _)), i)))
      put_own(w, i, new, (%Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(w), i), Some{me}, ec) : Yes(Y.eye(Y.Turn{}, _))
        h), {==})
    case True{} True{} +to +c:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.settle(i, B.update(Some{B.Span{True{}, True{}, to, open, near}}, c, parts, t, i, w))), i))), M.clash(dk))
    case True{} False{} None{} +c:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.settle(i, B.update(Some{B.Span{True{}, False{}, None{}, open, near}}, c, parts, t, i, w))), i))), M.clash(dk))
    case False{} +pw +to +c:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.settle(i, B.update(Some{B.Span{False{}, pw, to, open, near}}, c, parts, t, i, w))), i))), M.clash(dk))

def own_dark(p: B.Part, c: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +dk: Yes(dark(p)), +ec: {List.get(&2, B.Cell, B.cells_of(w), i) == c : Maybe<&2, B.Cell>}, +h: Yes(Y.eye(Y.Turn{}, c))) ->
    Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.visit(c, Some{p}, parts, t, i, w)), i))):
  match p c:
    case +p None{}:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.visit(None{}, Some{p}, parts, t, i, w)), i))), M.clash(h))
    case B.Span{+phase, +powered, +to, +open, +near} Some{+c}:
      dark_own(phase, powered, to, open, near, c, parts, t, i, w, dk, ec, h)
    case B.Track{+z0, +z1, +z2, +z3, +z4} Some{+c}:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.visit(Some{c}, Some{B.Track{z0, z1, z2, z3, z4}}, parts, t, i, w)), i))), M.clash(dk))
    case B.Oven{+z0, +z1, +z2, +z3} Some{+c}:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.visit(Some{c}, Some{B.Oven{z0, z1, z2, z3}}, parts, t, i, w)), i))), M.clash(dk))
    case B.Hub{+z0} Some{+c}:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.visit(Some{c}, Some{B.Hub{z0}}, parts, t, i, w)), i))), M.clash(dk))
    case B.Cross{+z0} Some{+c}:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.visit(Some{c}, Some{B.Cross{z0}}, parts, t, i, w)), i))), M.clash(dk))
    case B.Gate{+z0, +z1, +z2} Some{+c}:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.visit(Some{c}, Some{B.Gate{z0, z1, z2}}, parts, t, i, w)), i))), M.clash(dk))
    case B.Lifter{+z0, +z1, +z2} Some{+c}:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.visit(Some{c}, Some{B.Lifter{z0, z1, z2}}, parts, t, i, w)), i))), M.clash(dk))
    case B.Stack{+z0, +z1, +z2} Some{+c}:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.visit(Some{c}, Some{B.Stack{z0, z1, z2}}, parts, t, i, w)), i))), M.clash(dk))
    case B.Fixed{} Some{+c}:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.visit(Some{c}, Some{B.Fixed{}}, parts, t, i, w)), i))), M.clash(dk))
    case B.Sink{} Some{+c}:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.visit(Some{c}, Some{B.Sink{}}, parts, t, i, w)), i))), M.clash(dk))

# Block j after the update of block i.
def at_visit(same: Bool, +i: Nat, +j: Nat, +p: B.Part, +parts: +List<B.Part>, +t: B.Tick, +w: B.Work, +e: {Nat.is_eq(i, j) == same : Bool}, +ep: {List.get(&2, B.Part, parts, j) == Some{p} : Maybe<&2, B.Part>}, +dk: Yes(dark(p)),
  +h: Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(w), j)))) -> Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.visit(List.get(&2, B.Cell, B.cells_of(w), i), List.get(&2, B.Part, parts, i), parts, t, i, w)), j))):
  match same:
    case True{}:
      %Equal.sym(Nat, i, j, A.eq_of_is_eq(i, j, e)) : Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.visit(List.get(&2, B.Cell, B.cells_of(w), _), List.get(&2, B.Part, parts, _), parts, t, _, w)), j)))
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, j), Some{p}, ep) : Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.visit(List.get(&2, B.Cell, B.cells_of(w), j), _, parts, t, j, w)), j)))
      own_dark(p, List.get(&2, B.Cell, B.cells_of(w), j), parts, t, j, w, dk, {==}, h)
    case False{}:
      +c = {List.get(&2, B.Cell, B.cells_of(w), i) : Maybe<&2, B.Cell>}
      +q = {List.get(&2, B.Part, parts, i) : Maybe<&2, B.Part>}
      +v = {B.visit(c, q, parts, t, i, w) : B.Work}
      Y.placed_eye(v, True{}, Y.Turn{}, j, Y.visit_seen(c, q, parts, t, i, w, Y.Place{True{}}, Y.Turn{}, j, e, eye_placed(w, j, h)))

# ---- All blocks from number k on ----

def skip(n: Nat, xs: +List<B.Part>) -> +List<B.Part>:
  match n xs:
    case 0n xs:
      xs
    case 1n+k Nil{}:
      Nil{}
    case 1n+k Con{x, r}:
      skip(k, r)

def skip_get(k: Nat, xs: +List<B.Part>, +p: B.Part, +r: +List<B.Part>, +e: {skip(k, xs) == p <> r : +List<B.Part>}) -> {List.get(&2, B.Part, xs, k) == Some{p} : Maybe<&2, B.Part>}:
  match k xs:
    case 0n Nil{}:
      Empty.absurd({List.get(&2, B.Part, Nil{}, 0n) == Some{p} : Maybe<&2, B.Part>}, no_nil(p, r, e))
    case 0n Con{+x, +s}:
      %Equal.sym(+List<B.Part>, x <> s, p <> r, e) : {List.get(&2, B.Part, _, 0n) == Some{p} : Maybe<&2, B.Part>}
      {==}
    case 1n+k Nil{}:
      Empty.absurd({List.get(&2, B.Part, Nil{}, 1n+k) == Some{p} : Maybe<&2, B.Part>}, no_nil(p, r, e))
    case 1n+k Con{+x, +s}:
      skip_get(k, s, p, r, e)

def rest_of(xs: +List<B.Part>) -> +List<B.Part>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      r

def skip_more(k: Nat, xs: +List<B.Part>) -> {skip(1n+k, xs) == rest_of(skip(k, xs)) : +List<B.Part>}:
  match k xs:
    case 0n Nil{}:
      {==}
    case 0n Con{x, r}:
      {==}
    case 1n+k Nil{}:
      {==}
    case 1n+k Con{x, r}:
      skip_more(k, r)

def all(ps: +List<B.Part>, +k: Nat, +cells: +List<B.Cell>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, r}:
      fits(Some{p}, List.get(&2, B.Cell, cells, k)) && all(r, 1n+k, cells)

def shift(k: Nat, +j: Nat) -> {Nat.add(k, 1n+j) == 1n+Nat.add(k, j) : Nat}:
  match k:
    case 0n:
      {==}
    case 1n+i:
      Equal.cong(Nat, Nat, z => 1n+z, Nat.add(i, 1n+j), 1n+Nat.add(i, j), shift(i, j))

def none_at(j: Nat, +k: Nat, +cells: +List<B.Cell>) -> Yes(fits(List.get(&2, B.Part, Nil{}, j), List.get(&2, B.Cell, cells, Nat.add(k, j)))):
  match j:
    case 0n:
      {==}
    case 1n+i:
      {==}

def all_at(ps: +List<B.Part>, +k: Nat, +cells: +List<B.Cell>, j: Nat, +h: Yes(all(ps, k, cells))) -> Yes(fits(List.get(&2, B.Part, ps, j), List.get(&2, B.Cell, cells, Nat.add(j, k)))):
  match ps j:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+j:
      {==}
    case Con{+p, +r} 0n:
      M.left(fits(Some{p}, List.get(&2, B.Cell, cells, k)), all(r, 1n+k, cells), h)
    case Con{+p, +r} 1n++j:
      %shift(j, k) : Yes(fits(List.get(&2, B.Part, r, j), List.get(&2, B.Cell, cells, _)))
      all_at(r, 1n+k, cells, j, M.right(fits(Some{p}, List.get(&2, B.Cell, cells, k)), all(r, 1n+k, cells), h))

def all_here(+parts: +List<B.Part>, +cells: +List<B.Cell>, +j: Nat, +h: Yes(all(parts, 0n, cells))) -> Yes(fits(List.get(&2, B.Part, parts, j), List.get(&2, B.Cell, cells, j))):
  %A.add_zero(j) : Yes(fits(List.get(&2, B.Part, parts, j), List.get(&2, B.Cell, cells, _)))
  all_at(parts, 0n, cells, j, h)

def fits_after(+p: B.Part, +c: Maybe<&2, B.Cell>, +d: Maybe<&2, B.Cell>, b: Bool, +eb: {dark(p) == b : Bool}, +h: Yes(fits(Some{p}, c)), next: @+dk:Yes(dark(p)) -> @+h:Yes(Y.eye(Y.Turn{}, c)) -> Yes(Y.eye(Y.Turn{}, d))) -> Yes(fits(Some{p}, d)):
  match b:
    case True{}:
      D.or_r(Bool.not(dark(p)), Y.eye(Y.Turn{}, d), next(eb, (%eb : Yes(Bool.not(_) || Y.eye(Y.Turn{}, c))
        h)))
    case False{}:
      %Equal.sym(Bool, dark(p), False{}, eb) : Yes(Bool.not(_) || Y.eye(Y.Turn{}, d))
      {==}

def all_visit(ps: +List<B.Part>, +k: Nat, +i: Nat, +parts: +List<B.Part>, +t: B.Tick, +w: B.Work, +e: {skip(k, parts) == ps : +List<B.Part>}, +h: Yes(all(ps, k, B.cells_of(w)))) ->
    Yes(all(ps, k, B.cells_of(B.visit(List.get(&2, B.Cell, B.cells_of(w), i), List.get(&2, B.Part, parts, i), parts, t, i, w)))):
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      +a = {B.cells_of(w) : +List<B.Cell>}
      +b = {B.cells_of(B.visit(List.get(&2, B.Cell, a, i), List.get(&2, B.Part, parts, i), parts, t, i, w)) : +List<B.Cell>}
      +f = {fits(Some{p}, List.get(&2, B.Cell, a, k)) : Bool}
      M.joined(fits(Some{p}, List.get(&2, B.Cell, b, k)), all(r, 1n+k, b),
        fits_after(p, List.get(&2, B.Cell, a, k), List.get(&2, B.Cell, b, k), dark(p), {==}, M.left(f, all(r, 1n+k, a), h), +dk => +y => at_visit(Nat.is_eq(i, k), i, k, p, parts, t, w, {==}, skip_get(k, parts, p, r, e), dk, y)),
        all_visit(r, 1n+k, i, parts, t, w, Equal.trans(+List<B.Part>, skip(1n+k, parts), rest_of(skip(k, parts)), r, skip_more(k, parts), Equal.cong(+List<B.Part>, +List<B.Part>, z => rest_of(z), skip(k, parts), p <> r, e)), M.right(f, all(r, 1n+k, a), h)))

# ---- The updates of a tick ----

def same_run(fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, w: B.Work, +h: Yes(all(parts, 0n, B.cells_of(w)))) -> {B.run(fuel, eL_Part(parts), t, w) == B.run(fuel, parts, t, w) : B.Work}:
  match fuel w:
    case 0n B.Work{cells, done, Nil{}, sold, wrong, lost}:
      {==}
    case 0n B.Work{cells, done, Con{i, r}, sold, wrong, lost}:
      {==}
    case 1n+f B.Work{cells, done, Nil{}, sold, wrong, lost}:
      {==}
    case 1n++f B.Work{+cells, +done, Con{+i, +r}, +sold, +wrong, +lost}:
      +c = {List.get(&2, B.Cell, cells, i) : Maybe<&2, B.Cell>}
      +p = {List.get(&2, B.Part, parts, i) : Maybe<&2, B.Part>}
      +v = {B.Work{cells, done, r, sold, wrong, lost} : B.Work}
      +end = {B.run(f, parts, t, B.visit(c, p, parts, t, i, v)) : B.Work}
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, eL_Part(parts), i), eM_Part(p), get_Part(parts, i)) : {B.run(f, eL_Part(parts), t, B.visit(c, _, eL_Part(parts), t, i, v)) == end : B.Work}
      %Equal.sym(B.Work, B.visit(c, eM_Part(p), eL_Part(parts), t, i, v), B.visit(c, p, parts, t, i, v), same_visit(c, p, parts, t, i, v, all_here(parts, cells, i, h))) : {B.run(f, eL_Part(parts), t, _) == end : B.Work}
      same_run(f, parts, t, B.visit(c, p, parts, t, i, v), all_visit(parts, 0n, i, parts, t, v, {==}, h))

def run_all(fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, w: B.Work, +h: Yes(all(parts, 0n, B.cells_of(w)))) -> Yes(all(parts, 0n, B.cells_of(B.run(fuel, parts, t, w)))):
  match fuel w:
    case 0n B.Work{cells, done, Nil{}, sold, wrong, lost}:
      h
    case 0n B.Work{cells, done, Con{i, r}, sold, wrong, lost}:
      h
    case 1n+f B.Work{cells, done, Nil{}, sold, wrong, lost}:
      h
    case 1n++f B.Work{+cells, +done, Con{+i, +r}, +sold, +wrong, +lost}:
      +v = {B.Work{cells, done, r, sold, wrong, lost} : B.Work}
      run_all(f, parts, t, B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, v), all_visit(parts, 0n, i, parts, t, v, {==}, h))

# ---- The inlets ----

def same_fill.go(n: Nat, +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, f: B.Fill) ->
    {B.fill.go(n, eL_Part(parts), t, entry, dir, back, unit, item, f) == B.fill.go(n, parts, t, entry, dir, back, unit, item, f) : B.Fill}:
  match n f:
    case 0n f:
      {==}
    case 1n++p B.Fill{+level, +count, +w}:
      +a = {B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w) : Maybe<&2, B.Work>}
      %Equal.sym(Maybe<&2, B.Work>, B.ripe_give(Nat.is_le(unit, level), eL_Part(parts), t, entry, dir, B.supply(back), item, w), a, same_ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w)) :
        {B.fill.go(p, eL_Part(parts), t, entry, dir, back, unit, item, B.fed(_, level, unit, count, w)) == B.fill.go(p, parts, t, entry, dir, back, unit, item, B.fed(a, level, unit, count, w)) : B.Fill}
      same_fill.go(p, parts, t, entry, dir, back, unit, item, B.fed(a, level, unit, count, w))

def same_fill(f: B.Feed, +parts: +List<B.Part>, +t: B.Tick, +level: Nat, +w: B.Work) -> {B.fill(f, eL_Part(parts), t, level, w) == B.fill(f, parts, t, level, w) : B.Fill}:
  match f:
    case B.Feed{+entry, +dir, +back, +item, +rate}:
      +x = {B.Fill{Nat.add(Rate.num(rate), level), 0n, w} : B.Fill}
      Equal.cong(B.Fill, B.Fill, z => B.capped(Rate.den(rate), z), B.fill.go(6n, eL_Part(parts), t, entry, dir, back, Rate.den(rate), item, x), B.fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, x),
        same_fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, x))

def same_pour(feeds: +List<B.Feed>, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour) -> {B.pour(feeds, eL_Part(parts), t, levels, acc) == B.pour(feeds, parts, t, levels, acc) : B.Pour}:
  match feeds:
    case Nil{}:
      {==}
    case Con{+f, +r}:
      +a = {B.fill(f, parts, t, P.head0(levels), B.work_of(acc)) : B.Fill}
      %Equal.sym(B.Fill, B.fill(f, eL_Part(parts), t, P.head0(levels), B.work_of(acc)), a, same_fill(f, parts, t, P.head0(levels), B.work_of(acc))) :
        {B.pour(r, eL_Part(parts), t, P.tail0(levels), B.absorb(_, acc, B.item_of(f))) == B.pour(r, parts, t, P.tail0(levels), B.absorb(a, acc, B.item_of(f))) : B.Pour}
      same_pour(r, parts, t, P.tail0(levels), B.absorb(a, acc, B.item_of(f)))

# What is seen in block j stays while the inlets give.
def Sees(+j: Nat, +w: B.Work) -> Data:
  Yes(Y.seen(Y.Place{True{}}, Y.Turn{}, j, w))

def fill_work(f: B.Fill) -> B.Work:
  match f:
    case B.Fill{level, count, w}:
      w

def ripe_seen(b: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +j: Nat, +h: Sees(j, w)) -> Y.Maybe_seen(B.ripe_give(b, parts, t, to, dir, f, item, w), Y.Place{True{}}, Y.Turn{}, j):
  match b:
    case True{}:
      Y.give_seen(parts, t, to, dir, f, item, w, Y.Place{True{}}, Y.Turn{}, j, h)
    case False{}:
      Unit{}

def fed_seen(got: Maybe<&2, B.Work>, +level: Nat, +unit: Nat, +count: Nat, +w: B.Work, +j: Nat, +h: Sees(j, w), g: Y.Maybe_seen(got, Y.Place{True{}}, Y.Turn{}, j)) -> Sees(j, fill_work(B.fed(got, level, unit, count, w))):
  match got:
    case None{}:
      h
    case Some{v}:
      g

def go_seen(n: Nat, +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, f: B.Fill, +j: Nat, +h: Sees(j, fill_work(f))) ->
    Sees(j, fill_work(B.fill.go(n, parts, t, entry, dir, back, unit, item, f))):
  match n f:
    case 0n f:
      h
    case 1n++p B.Fill{+level, +count, +w}:
      +a = {B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w) : Maybe<&2, B.Work>}
      go_seen(p, parts, t, entry, dir, back, unit, item, B.fed(a, level, unit, count, w), j, fed_seen(a, level, unit, count, w, j, h, ripe_seen(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w, j, h)))

def capped_seen(+unit: Nat, f: B.Fill, +j: Nat, h: Sees(j, fill_work(f))) -> Sees(j, fill_work(B.capped(unit, f))):
  match f:
    case B.Fill{level, count, w}:
      h

def fill_seen(f: B.Feed, +parts: +List<B.Part>, +t: B.Tick, +level: Nat, +w: B.Work, +j: Nat, +h: Sees(j, w)) -> Sees(j, fill_work(B.fill(f, parts, t, level, w))):
  match f:
    case B.Feed{+entry, +dir, +back, +item, +rate}:
      +x = {B.Fill{Nat.add(Rate.num(rate), level), 0n, w} : B.Fill}
      capped_seen(Rate.den(rate), B.fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, x), j, go_seen(6n, parts, t, entry, dir, back, Rate.den(rate), item, x, j, h))

def absorb_seen(f: B.Fill, acc: B.Pour, it: M.Item, +j: Nat, h: Sees(j, fill_work(f))) -> Sees(j, B.work_of(B.absorb(f, acc, it))):
  match f acc it:
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Coal{}:
      h
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Sand{}:
      h
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Silicon{}:
      h

def pour_seen(feeds: +List<B.Feed>, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +j: Nat, +h: Sees(j, B.work_of(acc))) -> Sees(j, B.work_of(B.pour(feeds, parts, t, levels, acc))):
  match feeds:
    case Nil{}:
      h
    case Con{+f, +r}:
      +a = {B.fill(f, parts, t, P.head0(levels), B.work_of(acc)) : B.Fill}
      pour_seen(r, parts, t, P.tail0(levels), B.absorb(a, acc, B.item_of(f)), j, absorb_seen(a, acc, B.item_of(f), j, fill_seen(f, parts, t, P.head0(levels), B.work_of(acc), j, h)))

def all_pour(ps: +List<B.Part>, +k: Nat, +feeds: +List<B.Feed>, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +h: Yes(all(ps, k, B.cells_of(B.work_of(acc))))) ->
    Yes(all(ps, k, B.cells_of(B.work_of(B.pour(feeds, parts, t, levels, acc))))):
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      +v = {B.work_of(acc) : B.Work}
      +u = {B.work_of(B.pour(feeds, parts, t, levels, acc)) : B.Work}
      +f = {fits(Some{p}, List.get(&2, B.Cell, B.cells_of(v), k)) : Bool}
      M.joined(fits(Some{p}, List.get(&2, B.Cell, B.cells_of(u), k)), all(r, 1n+k, B.cells_of(u)),
        fits_after(p, List.get(&2, B.Cell, B.cells_of(v), k), List.get(&2, B.Cell, B.cells_of(u), k), dark(p), {==}, M.left(f, all(r, 1n+k, B.cells_of(v)), h), +dk => +y => Y.placed_eye(u, True{}, Y.Turn{}, k, pour_seen(feeds, parts, t, levels, acc, k, eye_placed(v, k, y)))),
        all_pour(r, 1n+k, feeds, parts, t, levels, acc, M.right(f, all(r, 1n+k, B.cells_of(v)), h)))

# ---- A tick, and a run ----

def len_Part(xs: +List<B.Part>) -> {List.length(&2, B.Part, eL_Part(xs)) == List.length(&2, B.Part, xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{x, +r}:
      Equal.cong(Nat, Nat, z => 1n+z, List.length(&2, B.Part, eL_Part(r)), List.length(&2, B.Part, r), len_Part(r))

def same_ran(+parts: +List<B.Part>, +t: B.Tick, p: B.Pour, +h: Yes(all(parts, 0n, B.cells_of(B.work_of(p))))) -> {B.ran(eL_Part(parts), t, p) == B.ran(parts, t, p) : B.Pour}:
  match p:
    case B.Pour{+levels, +coal, +sand, +w}:
      +n = {List.length(&2, B.Part, parts) : Nat}
      %Equal.sym(Nat, List.length(&2, B.Part, eL_Part(parts)), n, len_Part(parts)) : {B.Pour{levels, coal, sand, B.run(Nat.mul(4n, _), eL_Part(parts), t, w)} == B.Pour{levels, coal, sand, B.run(Nat.mul(4n, n), parts, t, w)} : B.Pour}
      Equal.cong(B.Work, B.Pour, z => B.Pour{levels, coal, sand, z}, B.run(Nat.mul(4n, n), eL_Part(parts), t, w), B.run(Nat.mul(4n, n), parts, t, w), same_run(Nat.mul(4n, n), parts, t, w, h))

def ran_all(+parts: +List<B.Part>, +t: B.Tick, p: B.Pour, +h: Yes(all(parts, 0n, B.cells_of(B.work_of(p))))) -> Yes(all(parts, 0n, B.cells_of(B.work_of(B.ran(parts, t, p))))):
  match p:
    case B.Pour{+levels, +coal, +sand, +w}:
      run_all(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, t, w, h)

def cells_after(a: B.After) -> +List<B.Cell>:
  match a:
    case B.After{B.State{cells, order, levels, clock, warm, fault}, r}:
      cells

def closed_cells(p: B.Pour, +now: Nat, +fault: Bool) -> {cells_after(B.close(p, now, fault)) == B.cells_of(B.work_of(p)) : +List<B.Cell>}:
  match p:
    case B.Pour{levels, coal, sand, B.Work{cells, done, todo, sold, wrong, lost}}:
      {==}

def calm_live(x: B.Live) -> Bool:
  match x:
    case B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}}:
      all(parts, 0n, cells)

def e_Live(x: B.Live) -> B.Live:
  match x:
    case B.Live{B.Plant{parts, feeds}, s}:
      B.Live{B.Plant{eL_Part(parts), feeds}, s}

def same_tick(+parts: +List<B.Part>, +feeds: +List<B.Feed>, s: B.State, +h: Yes(calm_live(B.Live{B.Plant{parts, feeds}, s}))) -> {B.tick(B.Plant{eL_Part(parts), feeds}, s) == B.tick(B.Plant{parts, feeds}, s) : B.After}:
  match s:
    case B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +t = {B.tick_of(B.later(clock), warm) : B.Tick}
      +acc = {B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}} : B.Pour}
      +p = {B.pour(feeds, parts, t, levels, acc) : B.Pour}
      +end = {B.close(B.ran(parts, t, p), B.later(clock), fault) : B.After}
      %Equal.sym(B.Pour, B.pour(feeds, eL_Part(parts), t, levels, acc), p, same_pour(feeds, parts, t, levels, acc)) : {B.close(B.ran(eL_Part(parts), t, _), B.later(clock), fault) == end : B.After}
      %Equal.sym(B.Pour, B.ran(eL_Part(parts), t, p), B.ran(parts, t, p), same_ran(parts, t, p, all_pour(parts, 0n, feeds, parts, t, levels, acc, h))) : {B.close(_, B.later(clock), fault) == end : B.After}
      {==}

def tick_all(+parts: +List<B.Part>, +feeds: +List<B.Feed>, s: B.State, +h: Yes(calm_live(B.Live{B.Plant{parts, feeds}, s}))) -> Yes(all(parts, 0n, cells_after(B.tick(B.Plant{parts, feeds}, s)))):
  match s:
    case B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +t = {B.tick_of(B.later(clock), warm) : B.Tick}
      +acc = {B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}} : B.Pour}
      +p = {B.ran(parts, t, B.pour(feeds, parts, t, levels, acc)) : B.Pour}
      %Equal.sym(+List<B.Cell>, cells_after(B.close(p, B.later(clock), fault)), B.cells_of(B.work_of(p)), closed_cells(p, B.later(clock), fault)) : Yes(all(parts, 0n, _))
      ran_all(parts, t, B.pour(feeds, parts, t, levels, acc), all_pour(parts, 0n, feeds, parts, t, levels, acc, h))

def after_same(+parts: +List<B.Part>, +feeds: +List<B.Feed>, a: B.After) -> {B.after(B.Plant{eL_Part(parts), feeds}, a) == e_Live(B.after(B.Plant{parts, feeds}, a)) : B.Live}:
  match a:
    case B.After{s, r}:
      {==}

def after_all(+parts: +List<B.Part>, +feeds: +List<B.Feed>, a: B.After, h: Yes(all(parts, 0n, cells_after(a)))) -> Yes(calm_live(B.after(B.Plant{parts, feeds}, a))):
  match a:
    case B.After{B.State{cells, order, levels, clock, warm, fault}, r}:
      h

def same_step(x: B.Live, +h: Yes(calm_live(x))) -> {B.step(e_Live(x)) == e_Live(B.step(x)) : B.Live}:
  match x:
    case B.Live{B.Plant{+parts, +feeds}, +s}:
      %Equal.sym(B.After, B.tick(B.Plant{eL_Part(parts), feeds}, s), B.tick(B.Plant{parts, feeds}, s), same_tick(parts, feeds, s, h)) : {B.after(B.Plant{eL_Part(parts), feeds}, _) == e_Live(B.after(B.Plant{parts, feeds}, B.tick(B.Plant{parts, feeds}, s))) : B.Live}
      after_same(parts, feeds, B.tick(B.Plant{parts, feeds}, s))

def step_all(x: B.Live, +h: Yes(calm_live(x))) -> Yes(calm_live(B.step(x))):
  match x:
    case B.Live{B.Plant{+parts, +feeds}, +s}:
      after_all(parts, feeds, B.tick(B.Plant{parts, feeds}, s), tick_all(parts, feeds, s, h))

def same_silicon(x: B.Live, +h: Yes(calm_live(x))) -> {B.silicon(e_Live(x)) == B.silicon(x) : Nat}:
  match x:
    case B.Live{B.Plant{+parts, +feeds}, +s}:
      Equal.cong(B.After, Nat, z => M.silicon_in(B.report_of(z)), B.tick(B.Plant{eL_Part(parts), feeds}, s), B.tick(B.Plant{parts, feeds}, s), same_tick(parts, feeds, s, h))

# The same silicon, for ever.
def same_made(n: Nat, +x: B.Live, +h: Yes(calm_live(x))) -> {C.made(~B.Live, ~B.step, ~B.silicon, n, e_Live(x)) == C.made(~B.Live, ~B.step, ~B.silicon, n, x) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n++p:
      +end = {Nat.add(B.silicon(x), C.made(~B.Live, ~B.step, ~B.silicon, p, B.step(x))) : Nat}
      %Equal.sym(Nat, B.silicon(e_Live(x)), B.silicon(x), same_silicon(x, h)) : {Nat.add(_, C.made(~B.Live, ~B.step, ~B.silicon, p, B.step(e_Live(x)))) == end : Nat}
      %Equal.sym(B.Live, B.step(e_Live(x)), e_Live(B.step(x)), same_step(x, h)) : {Nat.add(B.silicon(x), C.made(~B.Live, ~B.step, ~B.silicon, p, _)) == end : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(B.silicon(x), z), C.made(~B.Live, ~B.step, ~B.silicon, p, e_Live(B.step(x))), C.made(~B.Live, ~B.step, ~B.silicon, p, B.step(x)), same_made(p, B.step(x), step_all(x, h)))
