
# ---- A whole tick ----

def still_plant(m: G.Plant) -> G.Plant:
  match m:
    case G.Plant{parts, feeds, gauge}:
      G.Plant{quiets(parts), feeds, gauge}

def tick_quiet(+m: G.Plant, +s: G.State) -> {G.tick(still_plant(m), s) == G.tick(m, s) : G.After}:
  match m:
    case G.Plant{+parts, +feeds, +gauge}:
      match s:
        case G.State{+cells, +order, +levels, +clock, +warm, +fault}:
          +now = B.later(clock)
          +t = B.tick_of(now, warm)
          +w = {G.Work{cells, Nil{}, order, 0n, False{}, False{}} : G.Work}
          +was = G.tick(G.Plant{quiets(parts), feeds, gauge}, G.State{cells, order, levels, clock, warm, fault})
          %pour_quiet(feeds, parts, t, levels, G.Pour{Nil{}, w}) : {was == G.close(G.ran(parts, t, _), now, fault) : G.After}
          %ran_quiet(parts, t, G.pour(feeds, quiets(parts), t, levels, G.Pour{Nil{}, w})) : {was == G.close(_, now, fault) : G.After}
          {==}
