
# ---- A whole tick ----

def still_plant(m: B.Plant) -> B.Plant:
  match m:
    case B.Plant{parts, feeds}:
      B.Plant{quiets(parts), feeds}

def tick_quiet(+m: B.Plant, +s: B.State) -> {B.tick(still_plant(m), s) == B.tick(m, s) : B.After}:
  match m:
    case B.Plant{+parts, +feeds}:
      match s:
        case B.State{+cells, +order, +levels, +clock, +warm, +fault}:
          +now = B.later(clock)
          +t = B.tick_of(now, warm)
          +w = {B.Work{cells, Nil{}, order, 0n, False{}, False{}} : B.Work}
          +was = B.tick(B.Plant{quiets(parts), feeds}, B.State{cells, order, levels, clock, warm, fault})
          %pour_quiet(feeds, parts, t, levels, B.Pour{Nil{}, 0n, 0n, w}) : {was == B.close(B.ran(parts, t, _), now, fault) : B.After}
          %ran_quiet(parts, t, B.pour(feeds, quiets(parts), t, levels, B.Pour{Nil{}, 0n, 0n, w})) : {was == B.close(_, now, fault) : B.After}
          {==}
