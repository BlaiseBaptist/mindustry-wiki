# ---- The invariant ----
# That of FourRuns, with g1 and g2 owed by the inlets.

def IN(+t: M.Timing, +md: Nat, +u1: Nat, +u2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +t1: Nat, +t2: Nat, +dl1: Dl, +dl2: Dl, +d3: Nat, +a: Nat, +s: Nat, +pr: U32, +b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +b3: Pos, +lo3: U32, +n3: Nat, +order: +List<Nat>, +l1: Nat, +l2: Nat, +warm: Bool) -> Data:
  M.Both(Sch40(Nat.add(cc, sg), a, 0n, 0n, t1, b1, dl1), M.Both(LoF(b1, dl1, lo1), M.Both(Nz(b1, n1), M.Both(K40(md, u1, rc, hold(l1, u1, g1), t1), M.Both(Sch20(Nat.add(cc, sg), s, 0n, 0n, t2, b2, dl2), M.Both(LoF(b2, dl2, lo2), M.Both(Nz(b2, n2), M.Both(K20(md, u2, rc, hold(l2, u2, g2), t2), M.Both(Out3(b3, d3, lo3, cc, 0n, 0n), M.Both(Nz(b3, n3), M.Both(Clk(t, cc, pr), M.Both(Le(1n+rc, md), M.Both(Warm(warm, sg), Cn(order, Nil{}, n1, n2, n3))))))))))))))

def IZ(+t: M.Timing, +md: Nat, +u1: Nat, +u2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, z: Z, fault: Bool, +order: +List<Nat>, +l1: Nat, +l2: Nat, +warm: Bool) -> Data:
  match z:
    case Z{+a, +s, m, +pr, tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, n5, n6}:
      match m:
        case 0n:
          match fault:
            case False{}:
              Sigma<&2, &2, Nat, t1 => Sigma<&2, &2, Nat, t2 => Sigma<&2, &2, Dl, dl1 => Sigma<&2, &2, Dl, dl2 => Sigma<&2, &2, Nat, d3 => IN(t, md, u1, u2, g1, g2, cc, sg, rc, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, order, l1, l2, warm)>>>>>
            case True{}:
              Empty
        case 1n+k:
          Empty

# The invariant between two ticks: cc steps of the craft left, sg the allowance, rc the demand clock.
def Inv(+t: M.Timing, +md: Nat, +u1: Nat, +u2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, u: U) -> Data:
  match u:
    case U{+z, +order, +l1, +l2, clock, +warm, +fault}:
      IZ(t, md, u1, u2, g1, g2, cc, sg, rc, z, fault, order, l1, l2, warm)

def l1_of(u: U) -> Nat:
  match u:
    case U{z, order, l1, l2, clock, warm, fault}:
      l1

def l2_of(u: U) -> Nat:
  match u:
    case U{z, order, l1, l2, clock, warm, fault}:
      l2

# After a tick: as in FourRuns, and what the inlets owe is counted on.
def Post(+t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<Which>, +c1: Bool, +c2: Bool, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: U, k: Tk) -> Data:
  match k:
    case Tk{+v, +sold, coal, sand}:
      Sigma<&2, &2, Nat, cc2 => Sigma<&2, &2, Nat, sg2 => Sigma<&2, &2, Nat, rc2 => M.Both(Inv(t, md, 1n+gp1, 1n+gp2, owe(Nat.is_le(5n, l1_of(v)), gn1, gp1, c1, g1), owe(Nat.is_le(5n, l2_of(v)), gn2, gp2, c2, g2), cc2, sg2, rc2, v),
        M.Both(Le(Nat.add(Nat.add(kd, rc), Nat.mul(md, sg2)), Nat.add(Nat.add(Nat.mul(md, mw(t, ks, rb(c1), rb(c2), u, v)), Nat.mul(md, sg)), rc2)),
          SlT(t, mw(t, ks, rb(c1), rb(c2), u, v), usz(u), usz(v), cc, cc2, M.deliver(fault_of(v), sold))))>>>
