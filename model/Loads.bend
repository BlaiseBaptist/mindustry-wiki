import Base
import ./Arith.bend as A
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# A smelter that never gets one of its two items. Its only feeder is a belt
# that an inlet serves from behind; the other item can come to that belt from
# the side only. Bring an item to every inlet in every tick, which is always
# allowed. Then the belt takes the next item from behind as soon as there is
# room for it, and the gap that a side entry needs never opens.
#
# `choked` is the check, on the start of a run; it needs no tick. `never` says
# that a run with such a start makes nothing, and `choked_fails` that the print
# doesn't keep `keeps_any` for any request.

# ---- The loads of the belt ----

# Loads of the belt with the same gap at its start, as Machine keeps it.
type Shelf is Type:
  Shelf{low: U32, loads: +List<M.Load>}

# The item from behind, and whether this is the first tick, in which the gap at
# the empty belt's side is open. The belt is a plain conveyor. (The lists are not
# kept here: the kernel would go through them whenever a flow is passed on.)
type Flow is Data:
  Flow{item: M.Item, early: Bool}

# The same with the belt's direction.
type Kit is Data:
  Kit{flow: Flow, rot: Game.Rot}

def flow(k: Kit) -> Flow:
  match k:
    case Kit{f, rot}:
      f

def item_of(k: Flow) -> M.Item:
  match k:
    case Flow{item, early}:
      item

def rot_of(k: Kit) -> Game.Rot:
  match k:
    case Kit{f, rot}:
      rot

def early_of(k: Flow) -> Bool:
  match k:
    case Flow{item, early}:
      early

def speed_of(k: Flow) -> U32:
  match k:
    case Flow{item, early}:
      18790482

def plain_first(+a: M.Item) -> List<Shelf>:
  [Shelf{536870912, [M.One{a, 0}, M.Two{a, 0, a, 0}, M.Three{a, 0, a, 0, a, 0}]}]

def plain_next(+a: M.Item) -> List<Shelf>:
  [Shelf{0, [M.Two{a, 18790482, a, 0}, M.Three{a, 18790482, a, 0, a, 0}]},
   Shelf{18790482, [M.One{a, 18790482}]}]

def plain_fed(+a: M.Item) -> List<Shelf>:
  [Shelf{0, [M.Two{a, 18790482, a, 0}, M.Three{a, 18790482, a, 0, a, 0}, M.Two{a, 37580964, a, 0}, M.Three{a, 37580964, a, 0, a, 0}, M.Two{a, 56371448, a, 0}, M.Three{a, 56371448, a, 0, a, 0}, M.Two{a, 75161928, a, 0}, M.Three{a, 75161928, a, 0, a, 0}, M.Two{a, 93952408, a, 0}, M.Three{a, 93952408, a, 0, a, 0}, M.Two{a, 112742888, a, 0}, M.Three{a, 112742888, a, 0, a, 0}, M.Two{a, 131533368, a, 0}, M.Three{a, 131533368, a, 0, a, 0}, M.Two{a, 150323856, a, 0}, M.Three{a, 150323856, a, 0, a, 0}, M.Two{a, 169114336, a, 0}, M.Three{a, 169114336, a, 0, a, 0}, M.Two{a, 187904816, a, 0}, M.Three{a, 187904816, a, 0, a, 0}, M.Two{a, 206695296, a, 0}, M.Three{a, 206695296, a, 0, a, 0}, M.Three{a, 225485776, a, 10737408, a, 0}, M.Three{a, 244276256, a, 18790482, a, 0}, M.Three{a, 244276256, a, 29527888, a, 0}, M.Three{a, 263066736, a, 37580964, a, 0}, M.Three{a, 263066736, a, 48318368, a, 0}, M.Three{a, 281857216, a, 56371448, a, 0}, M.Three{a, 281857216, a, 67108848, a, 0}, M.Three{a, 300647712, a, 75161928, a, 0}, M.Three{a, 300647712, a, 85899328, a, 0}, M.Three{a, 319438208, a, 93952408, a, 0}, M.Three{a, 319438208, a, 104689808, a, 0}, M.Three{a, 338228704, a, 112742888, a, 0}, M.Three{a, 338228704, a, 123480288, a, 0}, M.Three{a, 357019200, a, 131533368, a, 0}, M.Three{a, 357019200, a, 142270768, a, 0}, M.Three{a, 375809696, a, 150323856, a, 0}, M.Three{a, 375809696, a, 161061248, a, 0}, M.Three{a, 394600192, a, 169114336, a, 0}, M.Three{a, 394600192, a, 179851728, a, 0}, M.Three{a, 413390688, a, 187904816, a, 0}, M.Three{a, 413390688, a, 198642208, a, 0}, M.Three{a, 432181184, a, 206695296, a, 0}]},
   Shelf{2684320, [M.Three{a, 432181184, a, 217432688, a, 2684320}]},
   Shelf{10737408, [M.Two{a, 225485776, a, 10737408}, M.Three{a, 450971680, a, 225485776, a, 10737408}]},
   Shelf{18790482, [M.One{a, 18790482}, M.Two{a, 244276256, a, 18790482}, M.Three{a, 450971680, a, 236223168, a, 18790482}, M.Three{a, 453656032, a, 238907552, a, 18790482}, M.Three{a, 461709088, a, 244276256, a, 18790482}, M.Three{a, 461709088, a, 246960560, a, 18790482}, M.Three{a, 464393472, a, 244276256, a, 18790482}, M.Three{a, 469762176, a, 244276256, a, 18790482}, M.Three{a, 472446496, a, 244276256, a, 18790482}]},
   Shelf{21474800, [M.Three{a, 450971680, a, 236223168, a, 21474800}]},
   Shelf{29527888, [M.Two{a, 244276256, a, 29527888}, M.Three{a, 469762176, a, 244276256, a, 29527888}]},
   Shelf{37580964, [M.One{a, 37580964}, M.Two{a, 263066736, a, 37580964}, M.Three{a, 469762176, a, 255013648, a, 37580964}, M.Three{a, 472446528, a, 257698032, a, 37580964}, M.Three{a, 480499584, a, 263066736, a, 37580964}, M.Three{a, 480499584, a, 265751040, a, 37580964}, M.Three{a, 483183968, a, 263066736, a, 37580964}, M.Three{a, 488552672, a, 263066736, a, 37580964}, M.Three{a, 491236992, a, 263066736, a, 37580964}]},
   Shelf{40265280, [M.Three{a, 469762176, a, 255013648, a, 40265280}]},
   Shelf{48318368, [M.Two{a, 263066736, a, 48318368}, M.Three{a, 488552672, a, 263066736, a, 48318368}]},
   Shelf{56371448, [M.One{a, 56371448}, M.Two{a, 281857216, a, 56371448}, M.Three{a, 488552672, a, 273804128, a, 56371448}, M.Three{a, 491237024, a, 276488512, a, 56371448}, M.Three{a, 499290080, a, 281857216, a, 56371448}, M.Three{a, 499290080, a, 284541536, a, 56371448}, M.Three{a, 501974464, a, 281857216, a, 56371448}, M.Three{a, 507343168, a, 281857216, a, 56371448}, M.Three{a, 510027488, a, 281857216, a, 56371448}]},
   Shelf{59055760, [M.Three{a, 488552672, a, 273804128, a, 59055760}]},
   Shelf{67108848, [M.Two{a, 281857216, a, 67108848}, M.Three{a, 507343168, a, 281857216, a, 67108848}]},
   Shelf{75161928, [M.One{a, 75161928}, M.Two{a, 300647712, a, 75161928}, M.Three{a, 507343168, a, 292594624, a, 75161928}, M.Three{a, 510027520, a, 295279008, a, 75161928}, M.Three{a, 518080576, a, 300647712, a, 75161928}, M.Three{a, 518080576, a, 303332032, a, 75161928}, M.Three{a, 520764960, a, 300647712, a, 75161928}, M.Three{a, 526133664, a, 300647712, a, 75161928}, M.Three{a, 528817984, a, 300647712, a, 75161928}]},
   Shelf{77846240, [M.Three{a, 507343168, a, 292594624, a, 77846240}]},
   Shelf{85899328, [M.Two{a, 300647712, a, 85899328}, M.Three{a, 526133664, a, 300647712, a, 85899328}]},
   Shelf{93952408, [M.One{a, 93952408}, M.Two{a, 319438208, a, 93952408}, M.Two{a, 322122528, a, 93952408}, M.Three{a, 526133664, a, 311385120, a, 93952408}, M.Three{a, 528818016, a, 314069504, a, 93952408}, M.Three{a, 536870912, a, 319438208, a, 93952408}, M.Three{a, 536870912, a, 322122528, a, 93952408}]},
   Shelf{96636720, [M.Three{a, 526133664, a, 311385120, a, 96636720}]},
   Shelf{104689808, [M.Two{a, 319438208, a, 104689808}, M.Three{a, 536870912, a, 319438208, a, 104689808}]},
   Shelf{107374192, [M.Three{a, 536870912, a, 322122560, a, 107374192}]},
   Shelf{112742888, [M.One{a, 112742888}, M.Two{a, 330175616, a, 112742888}, M.Two{a, 332860000, a, 112742888}, M.Two{a, 338228704, a, 112742888}, M.Two{a, 340913024, a, 112742888}]},
   Shelf{115427200, [M.Two{a, 330175616, a, 115427200}]},
   Shelf{123480288, [M.Two{a, 338228704, a, 123480288}]},
   Shelf{126164672, [M.Two{a, 340913056, a, 126164672}]},
   Shelf{131533368, [M.One{a, 131533368}, M.Two{a, 348966112, a, 131533368}, M.Two{a, 351650496, a, 131533368}, M.Two{a, 357019200, a, 131533368}, M.Two{a, 359703520, a, 131533368}]},
   Shelf{134217680, [M.Two{a, 348966112, a, 134217680}]},
   Shelf{142270768, [M.Two{a, 357019200, a, 142270768}]},
   Shelf{144955152, [M.Two{a, 359703552, a, 144955152}]},
   Shelf{150323856, [M.One{a, 150323856}, M.Two{a, 367756608, a, 150323856}, M.Two{a, 370440992, a, 150323856}, M.Two{a, 375809696, a, 150323856}, M.Two{a, 378494016, a, 150323856}]},
   Shelf{153008160, [M.Two{a, 367756608, a, 153008160}]},
   Shelf{161061248, [M.Two{a, 375809696, a, 161061248}]},
   Shelf{163745632, [M.Two{a, 378494048, a, 163745632}]},
   Shelf{169114336, [M.One{a, 169114336}, M.Two{a, 386547104, a, 169114336}, M.Two{a, 389231488, a, 169114336}, M.Two{a, 394600192, a, 169114336}, M.Two{a, 397284512, a, 169114336}]},
   Shelf{171798640, [M.Two{a, 386547104, a, 171798640}]},
   Shelf{179851728, [M.Two{a, 394600192, a, 179851728}]},
   Shelf{182536112, [M.Two{a, 397284544, a, 182536112}]},
   Shelf{187904816, [M.One{a, 187904816}, M.Two{a, 405337600, a, 187904816}, M.Two{a, 408021984, a, 187904816}, M.Two{a, 413390688, a, 187904816}, M.Two{a, 416075008, a, 187904816}]},
   Shelf{190589120, [M.Two{a, 405337600, a, 190589120}]},
   Shelf{198642208, [M.Two{a, 413390688, a, 198642208}]},
   Shelf{201326592, [M.Two{a, 416075040, a, 201326592}]},
   Shelf{206695296, [M.One{a, 206695296}, M.Two{a, 424128096, a, 206695296}, M.Two{a, 426812480, a, 206695296}, M.Two{a, 432181184, a, 206695296}, M.Two{a, 434865504, a, 206695296}]},
   Shelf{209379600, [M.Two{a, 424128096, a, 209379600}]},
   Shelf{217432688, [M.Three{a, 432181184, a, 217432688, a, 0}]},
   Shelf{220117072, [M.Three{a, 434865536, a, 220117072, a, 0}]},
   Shelf{225485776, [M.Two{a, 225485776, a, 0}, M.Three{a, 225485776, a, 0, a, 0}, M.Three{a, 442918592, a, 225485776, a, 0}, M.Three{a, 445602976, a, 225485776, a, 0}, M.Three{a, 450971680, a, 225485776, a, 0}, M.Three{a, 453656000, a, 225485776, a, 0}]},
   Shelf{228170080, [M.Three{a, 442918592, a, 228170080, a, 0}]}]

def plain_moved(+a: M.Item) -> List<Shelf>:
  [Shelf{0, [M.Two{a, 18790482, a, 0}, M.Three{a, 18790482, a, 0, a, 0}, M.Two{a, 37580964, a, 0}, M.Three{a, 37580964, a, 0, a, 0}, M.Two{a, 56371448, a, 0}, M.Three{a, 56371448, a, 0, a, 0}, M.Two{a, 75161928, a, 0}, M.Three{a, 75161928, a, 0, a, 0}, M.Two{a, 93952408, a, 0}, M.Three{a, 93952408, a, 0, a, 0}, M.Two{a, 112742888, a, 0}, M.Three{a, 112742888, a, 0, a, 0}, M.Two{a, 131533368, a, 0}, M.Three{a, 131533368, a, 0, a, 0}, M.Two{a, 150323856, a, 0}, M.Three{a, 150323856, a, 0, a, 0}, M.Two{a, 169114336, a, 0}, M.Three{a, 169114336, a, 0, a, 0}, M.Two{a, 187904816, a, 0}, M.Three{a, 187904816, a, 0, a, 0}, M.Two{a, 206695296, a, 0}, M.Three{a, 206695296, a, 0, a, 0}, M.Three{a, 225485776, a, 10737408, a, 0}, M.Three{a, 244276256, a, 18790482, a, 0}, M.Three{a, 244276256, a, 29527888, a, 0}, M.Three{a, 263066736, a, 37580964, a, 0}, M.Three{a, 263066736, a, 48318368, a, 0}, M.Three{a, 281857216, a, 56371448, a, 0}, M.Three{a, 281857216, a, 67108848, a, 0}, M.Three{a, 300647712, a, 75161928, a, 0}, M.Three{a, 300647712, a, 85899328, a, 0}, M.Three{a, 319438208, a, 93952408, a, 0}, M.Three{a, 319438208, a, 104689808, a, 0}, M.Three{a, 338228704, a, 112742888, a, 0}, M.Three{a, 338228704, a, 123480288, a, 0}, M.Three{a, 357019200, a, 131533368, a, 0}, M.Three{a, 357019200, a, 142270768, a, 0}, M.Three{a, 375809696, a, 150323856, a, 0}, M.Three{a, 375809696, a, 161061248, a, 0}, M.Three{a, 394600192, a, 169114336, a, 0}, M.Three{a, 394600192, a, 179851728, a, 0}, M.Three{a, 413390688, a, 187904816, a, 0}, M.Three{a, 413390688, a, 198642208, a, 0}, M.Three{a, 432181184, a, 206695296, a, 0}]},
   Shelf{2684320, [M.Three{a, 432181184, a, 217432688, a, 2684320}]},
   Shelf{10737408, [M.Two{a, 225485776, a, 10737408}, M.Three{a, 450971680, a, 225485776, a, 10737408}]},
   Shelf{18790482, [M.One{a, 18790482}, M.Two{a, 244276256, a, 18790482}, M.Three{a, 450971680, a, 236223168, a, 18790482}, M.Three{a, 453656032, a, 238907552, a, 18790482}, M.Three{a, 461709088, a, 244276256, a, 18790482}, M.Three{a, 461709088, a, 246960560, a, 18790482}, M.Three{a, 464393472, a, 244276256, a, 18790482}, M.Three{a, 469762176, a, 244276256, a, 18790482}, M.Three{a, 472446496, a, 244276256, a, 18790482}]},
   Shelf{21474800, [M.Three{a, 450971680, a, 236223168, a, 21474800}]},
   Shelf{29527888, [M.Two{a, 244276256, a, 29527888}, M.Three{a, 469762176, a, 244276256, a, 29527888}]},
   Shelf{37580964, [M.One{a, 37580964}, M.Two{a, 263066736, a, 37580964}, M.Three{a, 469762176, a, 255013648, a, 37580964}, M.Three{a, 472446528, a, 257698032, a, 37580964}, M.Three{a, 480499584, a, 263066736, a, 37580964}, M.Three{a, 480499584, a, 265751040, a, 37580964}, M.Three{a, 483183968, a, 263066736, a, 37580964}, M.Three{a, 488552672, a, 263066736, a, 37580964}, M.Three{a, 491236992, a, 263066736, a, 37580964}]},
   Shelf{40265280, [M.Three{a, 469762176, a, 255013648, a, 40265280}]},
   Shelf{48318368, [M.Two{a, 263066736, a, 48318368}, M.Three{a, 488552672, a, 263066736, a, 48318368}]},
   Shelf{56371448, [M.One{a, 56371448}, M.Two{a, 281857216, a, 56371448}, M.Three{a, 488552672, a, 273804128, a, 56371448}, M.Three{a, 491237024, a, 276488512, a, 56371448}, M.Three{a, 499290080, a, 281857216, a, 56371448}, M.Three{a, 499290080, a, 284541536, a, 56371448}, M.Three{a, 501974464, a, 281857216, a, 56371448}, M.Three{a, 507343168, a, 281857216, a, 56371448}, M.Three{a, 510027488, a, 281857216, a, 56371448}]},
   Shelf{59055760, [M.Three{a, 488552672, a, 273804128, a, 59055760}]},
   Shelf{67108848, [M.Two{a, 281857216, a, 67108848}, M.Three{a, 507343168, a, 281857216, a, 67108848}]},
   Shelf{75161928, [M.One{a, 75161928}, M.Two{a, 300647712, a, 75161928}, M.Three{a, 507343168, a, 292594624, a, 75161928}, M.Three{a, 510027520, a, 295279008, a, 75161928}, M.Three{a, 518080576, a, 300647712, a, 75161928}, M.Three{a, 518080576, a, 303332032, a, 75161928}, M.Three{a, 520764960, a, 300647712, a, 75161928}, M.Three{a, 526133664, a, 300647712, a, 75161928}, M.Three{a, 528817984, a, 300647712, a, 75161928}]},
   Shelf{77846240, [M.Three{a, 507343168, a, 292594624, a, 77846240}]},
   Shelf{85899328, [M.Two{a, 300647712, a, 85899328}, M.Three{a, 526133664, a, 300647712, a, 85899328}]},
   Shelf{93952408, [M.One{a, 93952408}, M.Two{a, 319438208, a, 93952408}, M.Two{a, 322122528, a, 93952408}, M.Three{a, 526133664, a, 311385120, a, 93952408}, M.Three{a, 528818016, a, 314069504, a, 93952408}, M.Three{a, 536870912, a, 319438208, a, 93952408}, M.Three{a, 536870912, a, 322122528, a, 93952408}]},
   Shelf{96636720, [M.Three{a, 526133664, a, 311385120, a, 96636720}]},
   Shelf{104689808, [M.Two{a, 319438208, a, 104689808}, M.Three{a, 536870912, a, 319438208, a, 104689808}]},
   Shelf{107374192, [M.Three{a, 536870912, a, 322122560, a, 107374192}]},
   Shelf{112742888, [M.One{a, 112742888}, M.Two{a, 330175616, a, 112742888}, M.Two{a, 332860000, a, 112742888}, M.Two{a, 338228704, a, 112742888}, M.Two{a, 340913024, a, 112742888}]},
   Shelf{115427200, [M.Two{a, 330175616, a, 115427200}]},
   Shelf{123480288, [M.Two{a, 338228704, a, 123480288}]},
   Shelf{126164672, [M.Two{a, 340913056, a, 126164672}]},
   Shelf{131533368, [M.One{a, 131533368}, M.Two{a, 348966112, a, 131533368}, M.Two{a, 351650496, a, 131533368}, M.Two{a, 357019200, a, 131533368}, M.Two{a, 359703520, a, 131533368}]},
   Shelf{134217680, [M.Two{a, 348966112, a, 134217680}]},
   Shelf{142270768, [M.Two{a, 357019200, a, 142270768}]},
   Shelf{144955152, [M.Two{a, 359703552, a, 144955152}]},
   Shelf{150323856, [M.One{a, 150323856}, M.Two{a, 367756608, a, 150323856}, M.Two{a, 370440992, a, 150323856}, M.Two{a, 375809696, a, 150323856}, M.Two{a, 378494016, a, 150323856}]},
   Shelf{153008160, [M.Two{a, 367756608, a, 153008160}]},
   Shelf{161061248, [M.Two{a, 375809696, a, 161061248}]},
   Shelf{163745632, [M.Two{a, 378494048, a, 163745632}]},
   Shelf{169114336, [M.One{a, 169114336}, M.Two{a, 386547104, a, 169114336}, M.Two{a, 389231488, a, 169114336}, M.Two{a, 394600192, a, 169114336}, M.Two{a, 397284512, a, 169114336}]},
   Shelf{171798640, [M.Two{a, 386547104, a, 171798640}]},
   Shelf{179851728, [M.Two{a, 394600192, a, 179851728}]},
   Shelf{182536112, [M.Two{a, 397284544, a, 182536112}]},
   Shelf{187904816, [M.One{a, 187904816}, M.Two{a, 405337600, a, 187904816}, M.Two{a, 408021984, a, 187904816}, M.Two{a, 413390688, a, 187904816}, M.Two{a, 416075008, a, 187904816}]},
   Shelf{190589120, [M.Two{a, 405337600, a, 190589120}]},
   Shelf{198642208, [M.Two{a, 413390688, a, 198642208}]},
   Shelf{201326592, [M.Two{a, 416075040, a, 201326592}]},
   Shelf{206695296, [M.One{a, 206695296}, M.Two{a, 424128096, a, 206695296}, M.Two{a, 426812480, a, 206695296}, M.Two{a, 432181184, a, 206695296}, M.Two{a, 434865504, a, 206695296}]},
   Shelf{209379600, [M.Two{a, 424128096, a, 209379600}]},
   Shelf{217432688, [M.Two{a, 432181184, a, 217432688}]},
   Shelf{220117072, [M.Two{a, 434865536, a, 220117072}]},
   Shelf{225485776, [M.One{a, 225485776}, M.Two{a, 442918592, a, 225485776}, M.Two{a, 445602976, a, 225485776}, M.Two{a, 450971680, a, 225485776}, M.Two{a, 453656000, a, 225485776}]},
   Shelf{228170080, [M.Two{a, 442918592, a, 228170080}]}]

# Its loads before the inlets' turn, after it, and after its own update.
def rest_list(early: Bool, item: M.Item) -> List<Shelf>:
  match early:
    case True{}:
      [Shelf{536870912, [M.Empty{}]}]
    case False{}:
      plain_moved(item)

def fed_list(early: Bool, item: M.Item) -> List<Shelf>:
  match early:
    case True{}:
      plain_first(item)
    case False{}:
      plain_fed(item)

def moved_list(early: Bool, item: M.Item) -> List<Shelf>:
  match early:
    case True{}:
      plain_next(item)
    case False{}:
      plain_moved(item)

def rests_of(k: Flow) -> List<Shelf>:
  match k:
    case Flow{item, early}:
      rest_list(early, item)

def fed_of(k: Flow) -> List<Shelf>:
  match k:
    case Flow{item, early}:
      fed_list(early, item)

def moved_of(k: Flow) -> List<Shelf>:
  match k:
    case Flow{item, early}:
      moved_list(early, item)

# Equality of numbers from the lowest bit up, which stops at the first
# difference: the kernel compares bit by bit.
def same_bit(a: Bool, b: Bool) -> Bool:
  match a b:
    case True{} True{}:
      True{}
    case False{} False{}:
      True{}
    case _ _:
      False{}

def same_word(n: Nat, a: Word(n), b: Word(n)) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n+p:
      match a b:
        case WCon{x, u} WCon{y, v}:
          same_bit(x, y) && same_word(p, u, v)

def quick(a: U32, b: U32) -> Bool:
  match a b:
    case U32{x} U32{y}:
      same_word(32n, x, y)

def bit_sound(a: Bool, b: Bool, h: M.Yes(same_bit(a, b))) -> {a == b : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case False{} False{}:
      {==}
    case True{} False{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(h))
    case False{} True{}:
      Empty.absurd({False{} == True{} : Bool}, M.clash(h))

def word_sound(n: Nat, a: Word(n), b: Word(n), +h: M.Yes(same_word(n, a, b))) -> {a == b : Word(n)}:
  match n:
    case 0n:
      match a b:
        case WNil{} WNil{}:
          {==}
    case 1n++p:
      match a b:
        case WCon{+x, +u} WCon{+y, +v}:
          %bit_sound(x, y, M.left(same_bit(x, y), same_word(p, u, v), h)) : {WCon{x, u} == WCon{_, v} : Word(1n+p)}
          %word_sound(p, u, v, M.right(same_bit(x, y), same_word(p, u, v), h)) : {WCon{x, u} == WCon{x, _} : Word(1n+p)}
          {==}

def quick_sound(a: U32, b: U32, h: M.Yes(quick(a, b))) -> {a == b : U32}:
  match a b:
    case U32{+x} U32{+y}:
      Equal.cong(Word(32n), U32, w => U32{w}, x, y, word_sound(32n, x, y, h))

def holds(ls: +List<M.Load>, +load: M.Load) -> Bool:
  match ls:
    case Nil{}:
      False{}
    case Con{l, rest}:
      M.same_load(load, l) || holds(rest, load)

def pick(here: Bool, ls: +List<M.Load>, load: M.Load, on: M.Load -> Bool) -> Bool:
  match here:
    case True{}:
      holds(ls, load)
    case False{}:
      on(load)

def has(xs: List<Shelf>, load: M.Load, +low: U32) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{Shelf{w, ls}, rest}:
      pick(quick(low, w), ls, load, l => has(rest, l, low))

def imp(a: Bool, b: Bool) -> Bool:
  Bool.not(a) || b

# The belt moves on, and the block ahead takes the first item or doesn't.
def go1(+k: Flow, +a: M.Item, +p: U32) -> Bool:
  M.same_item(a, item_of(k)) && (has(moved_of(k), M.One{a, p}, p) && imp(U32.is_le(M.one(), p), has(moved_of(k), M.Empty{}, M.one())))

def go2(+k: Flow, +a: M.Item, +p: U32, +b: M.Item, +q: U32) -> Bool:
  +q1 = M.follow(q, p, speed_of(k), M.one())
  M.same_item(a, item_of(k)) && (has(moved_of(k), M.Two{a, p, b, q1}, M.lower(p, q1)) &&
    imp(U32.is_le(M.one(), p), go1(k, b, M.lead(q, speed_of(k), M.one()))))

def go3(+k: Flow, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32) -> Bool:
  +q1 = M.follow(q, p, speed_of(k), M.one())
  +r1 = M.follow(r, q1, speed_of(k), M.one())
  M.same_item(a, item_of(k)) && (has(moved_of(k), M.Three{a, p, b, q1, c, r1}, M.lower(M.lower(p, q1), r1)) &&
    imp(U32.is_le(M.one(), p), go2(k, b, M.lead(q, speed_of(k), M.one()), c, r)))

def steps(+k: Flow, load: M.Load) -> Bool:
  match load:
    case M.Empty{}:
      False{}
    case M.One{a, p}:
      go1(k, a, M.lead(p, speed_of(k), M.one()))
    case M.Two{a, p, b, q}:
      go2(k, a, M.lead(p, speed_of(k), M.one()), b, q)
    case M.Three{a, p, b, q, c, r}:
      go3(k, a, M.lead(p, speed_of(k), M.one()), b, q, c, r)

def in_fed(+k: Flow, got: Maybe<&2, M.Load>, +load: M.Load, +low: U32) -> Bool:
  match got:
    case None{}:
      has(fed_of(k), load, low)
    case Some{v}:
      has(fed_of(k), v, low)

# An item waits behind the belt: it gets in if there is room.
def feeds(+k: Flow, open: Bool, +load: M.Load, +low: U32) -> Bool:
  match open:
    case True{}:
      in_fed(k, M.push(load, item_of(k), 0), load, low)
    case False{}:
      has(fed_of(k), load, low)

def shut(low: U32) -> Bool:
  Bool.not(M.open(low, True{}))

def fits(+k: Flow, +load: M.Load, +low: U32) -> Bool:
  (early_of(k) || shut(low)) && feeds(k, M.open(low, False{}), load, low)

def fed_shelf(ls: +List<M.Load>, +w: U32, +k: Flow) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{+l, rest}:
      (steps(k, l) && fits(k, l, w)) && fed_shelf(rest, w, k)

def fed_fine(xs: List<Shelf>, +k: Flow) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{Shelf{w, ls}, rest}:
      fed_shelf(ls, w, k) && fed_fine(rest, k)

def rest_shelf(ls: +List<M.Load>, +w: U32, +k: Flow) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{+l, rest}:
      (feeds(k, M.open(w, False{}), l, w)) && rest_shelf(rest, w, k)

def rest_fine(xs: List<Shelf>, +k: Flow) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{Shelf{w, ls}, rest}:
      rest_shelf(ls, w, k) && rest_fine(rest, k)

def moved_shelf(ls: +List<M.Load>, +w: U32, +k: Flow) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{+l, rest}:
      (early_of(k) || shut(w)) && moved_shelf(rest, w, k)

def moved_fine(xs: List<Shelf>, +k: Flow) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{Shelf{w, ls}, rest}:
      moved_shelf(ls, w, k) && moved_fine(rest, k)

# Closed: whatever happens, the belt goes from one list to the next.
def closed(+k: Flow) -> Bool:
  rest_fine(rests_of(k), k) && (fed_fine(fed_of(k), k) && moved_fine(moved_of(k), k))

# After the first tick the belt has a load of the later lists.
def within_shelf(ls: +List<M.Load>, +w: U32, +k: Flow) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{+l, rest}:
      (has(rests_of(k), l, w)) && within_shelf(rest, w, k)

def within(xs: List<Shelf>, +k: Flow) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{Shelf{w, ls}, rest}:
      within_shelf(ls, w, k) && within(rest, k)
