import Base
import ../Objective.bend as Laws

# These regression checks exercise the ordering itself, independently of
# the certificate's requirement to hit both lower bounds. A deployment is
# (tiles per copy, copies, total items).
def impossible(b: Bool) -> Type:
  match b:
    case True{}:
      Empty
    case False{}:
      Unit

# A strictly larger score is never no worse, whatever it costs.
def larger(p: Laws.no_worse(10n, 1n, 67n, 8n, 1n, 66n)) -> Empty:
  match p:
    case Inl{lt}:
      %lt : impossible(_)
      Unit{}
    case Inr{(e, f)}:
      %e : impossible(Nat.is_eq(_, 8n))
      Unit{}

# Same score and copies: the dearer one loses.
def expensive(p: Laws.no_worse(8n, 1n, 68n, 8n, 1n, 66n)) -> Empty:
  match p:
    case Inl{lt}:
      %lt : impossible(_)
      Unit{}
    case Inr{(e, f)}:
      match f:
        case Inl{fewer}:
          %fewer : impossible(_)
          Unit{}
        case Inr{(same, cheaper)}:
          %cheaper : impossible(_)
          Unit{}

def area_first() -> Laws.no_worse(8n, 1n, 68n, 10n, 1n, 67n):
  Inl{{==}}

def tie() -> Laws.no_worse(8n, 1n, 66n, 8n, 1n, 66n):
  Inr{({==}, Inr{({==}, {==})})}

# Two copies of 4 tiles score 9.6 and lose to one copy of 8 tiles.
def one_copy_first() -> Laws.better(8n, 1n, 66n, 4n, 2n, 0n):
  Laws.strict(8n, 1n, 66n, 4n, 2n, 0n, {==})

# One copy of 12 tiles and two copies of 5 tiles both score 12. Fewer
# copies win the tie even at a higher cost.
def fewer_copies() -> Laws.no_worse(12n, 1n, 100n, 5n, 2n, 0n):
  Inr{({==}, Inl{{==}})}

def more_copies(p: Laws.no_worse(5n, 2n, 0n, 12n, 1n, 100n)) -> Empty:
  match p:
    case Inl{lt}:
      %lt : impossible(_)
      Unit{}
    case Inr{(e, f)}:
      match f:
        case Inl{fewer}:
          %fewer : impossible(_)
          Unit{}
        case Inr{(same, cheaper)}:
          %same : impossible(Nat.is_eq(_, 1n))
          Unit{}
