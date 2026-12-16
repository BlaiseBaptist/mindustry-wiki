import Base
import ../Objective.bend as Laws

# These regression checks exercise the ordering itself, independently of
# the certificate's requirement to hit both lower bounds.
def impossible(b: Bool) -> Type:
  match b:
    case True{}:
      Empty
    case False{}:
      Unit

def larger(p: Laws.no_worse(10n, 67n, 8n, 66n)) -> Empty:
  %p : impossible(_)
  Unit{}

def expensive(p: Laws.no_worse(8n, 68n, 8n, 66n)) -> Empty:
  %p : impossible(_)
  Unit{}

def area_first() -> Laws.no_worse(8n, 68n, 10n, 67n):
  {==}

def tie() -> Laws.no_worse(8n, 66n, 8n, 66n):
  {==}
