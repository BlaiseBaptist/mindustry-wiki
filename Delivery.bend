import Base
import ./Optimize.bend as Opt
import ./Search.bend as Search
import ./Serving.bend as Serving

def Serving.every_served_blueprint_is_minimal(Request, request, legal, serves, width, height, items, bytes, copies, proof):
  match proof:
    case None{}:
      (Serving.Withheld{}, Unit{}, {==})
    case Some{minimal}:
      (Serving.Blueprint{bytes, copies}, minimal, {==})

def present(-A: Type, x: Maybe<A>) -> Bool:
  match x:
    case None{}:
      False{}
    case Some{v}:
      True{}

def exported(reply: Serving.Response) -> Bool:
  match reply:
    case Serving.Withheld{}:
      False{}
    case Serving.Blueprint{x, n}:
      True{}

# Only mint a successful response from the optimizer's dependent pair:
# the proof cannot be used for different bytes, copies, or a different request.
def deliver(
  -R: Data, -r: R, -placed: +List<U32> -> Type, -serves: R -> +List<U32> -> Nat -> Type,
  -w: +List<U32> -> Nat, -h: +List<U32> -> Nat, -items: +List<U32> -> Nat,
  solution: Opt.result(R, r, placed, serves, w, h, items)
) -> (&reply:Serving.Response ->
    Serving.safe(R, r, y => Opt.legal(placed, w, h, y), serves, w, h, items, reply) &
    {exported(reply) == True{} : Bool}):
  (x, n, proof) = solution
  (Serving.Blueprint{x, n}, proof, {==})

law generate:
  for -R: Data
  for -r: R
  for -placed: +List<U32> -> Type
  for -serves: R -> +List<U32> -> Nat -> Type
  for w: +List<U32> -> Nat
  for h: +List<U32> -> Nat
  for items: +List<U32> -> Nat
  for evidence: Maybe<Search.minimum(a => n => c => Opt.feasible(R, r, placed, serves, w, h, items, a, n, c))>
  exs reply: Serving.Response
  Serving.safe(R, r, y => Opt.legal(placed, w, h, y), serves, w, h, items, reply) &
  {exported(reply) == present(Search.minimum(a => n => c => Opt.feasible(R, r, placed, serves, w, h, items, a, n, c)),
    evidence) : Bool}

def generate(R, r, placed, serves, w, h, items, evidence):
  match evidence:
    case None{}:
      (Serving.Withheld{}, Unit{}, {==})
    case Some{solution}:
      deliver(R, r, placed, serves, w, h, items,
        Opt.certify(R, r, placed, serves, w, h, items, solution))
