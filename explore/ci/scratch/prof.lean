import Std.Data.HashMap

-- BendTT
-- ======
--
-- BendTT is Bend's kernel: a dependent affine calculus with Type : Type,
-- no universe levels and no native datatypes. This file holds the whole
-- kernel and the argument for its consistency, in three parts:
--
-- 1. THEORY: terms, evaluator, conversion, the bidirectional checker, the
--    live check, a parser for .bendtt text and a CLI.
-- 2. CLAIMS: the declarative theory, and the claims about Part 1's check.
-- 3. PROOF: the lemmas, in order.
--
-- A term has a dead part and a live part, read off its syntax. Types,
-- annotations, motives, and the argument, field or value of a q=0 App,
-- Tup or Let are dead: they are checked for types only, never run, and
-- may be inconsistent (Girard's paradox fits there). All else is live.
-- Every binder, App and Tup states its quantity, so the live part needs
-- no types. The typing checker (Checker) ignores usage; the live check
-- (Termination) ignores types. The live part of a def must be affine (a
-- q=1 variable is used at most once, a q=0 one never), may call only
-- earlier defs, and may call its own def only on arguments no bigger
-- than its parameters, then a smaller one, as bend2's term_descend.
-- A q=2 binder needs a Data domain, and Data holds no λ and no call.
-- A kind is *(q), for a quantity q : <Q0, Q1, Q2>: *1 is *(.Q1), Type,
-- and *2 is *(.Q2), Data. A meet (a <&> b) runs on two of those labels.
-- *(g) fits *(h) when g is .Q2 wherever h is, so a *(q) type is Data
-- only there; ∀s fit by their parts, the domain reversed.
--
-- Then live evaluation terminates by a measure that ignores types: a call
-- is replaced by smaller calls, and all else shrinks. Subject reduction
-- and progress carry the type along, and no value has type <>. So no live
-- term inhabits Empty: termination follows from linearity, and types
-- only rule out stuck terms.
--
-- A datatype is a Σ over a label: Nat = Σt:<Z, S> -> (Nat.arms t). A
-- match is a λ-match: λ{(,): h} splits a pair, λ{.k: h; m} switches on
-- a label, λ{} eliminates the empty enum. A def's leading λs and λ-matches
-- (and λ-matches applied to variables it bound) are its case tree: a call
-- unfolds only when its arguments walk the whole tree, so a stuck call
-- stays a call, and compares by its spine.
--
--   Term ::=
--   | Var ::= k                            # a bound name
--   | Ref ::= k                            # a def's name
--   | Ann ::= "{" x ":" T "}"
--   | Let ::= "!" q k "=" v ";" f          # transparent
--   | Typ ::= "*(" q ")" | "*1" | "*2"     # the kind of quantity q; Type, Data
--   | Min ::= "(" a "<&>" b ")"            # the meet of two quantities
--   | All ::= "∀" q k ":" A "->" B
--   | Lam ::= "λ" q k "=>" f
--   | App ::= "(" f (q x)+ ")"
--   | Sig ::= "Σ" q k ":" A "->" B
--   | Tup ::= "(" q a "," b ")"            # (a, b, c) is (a, (b, c))
--   | Prj ::= "λ{(,):" h "}"
--   | Enu ::= "<" k,* ">"                  # k may be ()
--   | Lab ::= "." k | "()"
--   | Mat ::= "λ{" Lab ":" h ";" m "}"
--   | Efq ::= "λ{}"
--   | Eql ::= "{" a "==" b ":" T "}"
--   | Rfl ::= "{==}"
--   | Rwt ::= "%" e ":" k "," k "=>" P ";" f  # J: P binds x, h : {a == x}
--   q    ::= "-" | "" | "+"                # 0, 1, 2
--   Def  ::= ["opaque"] k ":" T "=" v

-- Types
-- =====

inductive Quan where
  | Q0 | Q1 | Q2
  deriving DecidableEq, Repr, Inhabited

inductive Term where
  | Var (i : Nat)
  | Ref (k : String)
  | Ann (x T : Term)
  | Let (q : Quan) (v f : Term)
  | Typ (q : Term)
  | Min (a b : Term)
  | All (q : Quan) (A B : Term)
  | Lam (q : Quan) (f : Term)
  | App (q : Quan) (f x : Term)
  | Sig (q : Quan) (A B : Term)
  | Tup (q : Quan) (a b : Term)
  | Prj (h : Term)
  | Enu (ks : List String)
  | Lab (k : String)
  | Mat (k : String) (h m : Term)
  | Efq
  | Eql (a b T : Term)
  | Rfl
  | Rwt (e P f : Term)
  deriving DecidableEq, Repr, Inhabited

open Quan Term

-- an opaque def (o) never unfolds; its body is a model, checked with
-- every def transparent, so no other def learns what it computes
structure Def where
  k : String
  T : Term
  v : Term
  o : Bool
  deriving Inhabited

-- each def at its index, from n on (a def's first copy wins)
def Book.table : Nat → List Def → Std.HashMap String (Nat × Def)
  | _, [] => {}
  | n, d :: ds => (Book.table (n + 1) ds).insert d.k (n, d)

-- a Book lists defs, and a def's index orders its live calls; lib is
-- their table, so a lookup is one map read
structure Book where
  defs : List Def
  lib  : Std.HashMap String (Nat × Def)
  ok   : lib = Book.table 0 defs

-- a Ctx lists, innermost first, each variable's type and let value
abbrev Ctx := List (Term × Option Term)

-- an Env lists, innermost first, the values a case tree's λs bound
abbrev Env := List Term

-- an Arg is one spine argument and its quantity
abbrev Arg := Quan × Term

-- a Step is where a walk goes on: a term, its environment and spine
abbrev Step := Term × Env × List Arg

abbrev Ren := Nat → Nat

abbrev Subst := Nat → Term

abbrev Res := Except String

-- a Tag says a variable is the piece of column j at a path: each step,
-- innermost first, takes a pair's first (false) or second (true) field
abbrev Tag := Option (Nat × List Bool)

-- a Guard carries a def's book, its own index, column liveness, var
-- tags, and the labels its matches hit, with their columns and paths
structure Guard where
  book : Book
  self : Nat
  cols : List Bool
  tags : List Tag
  hits : List ((Nat × List Bool) × String)

abbrev Parse := ReaderT ByteArray (StateT Nat (Except String))

-- Constants
-- =========

-- the step budget of each wnf, conv and check (a comparison's rigid and
-- full passes get one each); a native build at -O3 runs it within a 4 GB
-- stack (LEAN_STACK_SIZE_KB=4194304)
def FUEL : Nat := 400000000

-- Quan
-- ====

def Quan.live : Quan → Bool
  | Q0 => false
  | _  => true

-- a λ's quantity, as far as conversion sees it: q=2 only says how a λ
-- runs (it copies), so a λ+ converts as a λ
def Quan.lin : Quan → Quan
  | Q2 => Q1
  | q  => q

-- the quantity of a pair's first field, when the pair is used at q
def Quan.fld : Quan → Quan → Quan
  | Q0, _ => Q0
  | Q1, q => q
  | Q2, _ => Q2

-- Type and Data
abbrev T1 : Term := Typ (Lab "Q1")
abbrev T2 : Term := Typ (Lab "Q2")

-- the kind a q binder's domain needs, inside a type of kind K
def Term.kindof : Quan → Term → Term
  | Q0, _ => T1
  | Q1, K => K
  | Q2, _ => T2

-- the labels of a quantity
def QS : List String := ["Q0", "Q1", "Q2"]

-- the meet of two quantities, as far as they are known: .Q2 is its
-- identity and .Q0 absorbs it, on either side, as bend2's
def Term.qmin : Term → Term → Term
  | Lab "Q2", b | b, Lab "Q2" => b
  | Lab "Q0", _ | _, Lab "Q0" => Lab "Q0"
  | Lab "Q1", Lab "Q1" => Lab "Q1"
  | a, b => Min a b

-- a q binder allows n live uses
def Quan.allows : Quan → Nat → Bool
  | Q0, n => n == 0
  | Q1, n => n ≤ 1
  | Q2, _ => true

-- Ren
-- ===

def Ren.up (r : Ren) : Nat → Nat
  | 0     => 0
  | i + 1 => r i + 1

-- moves variable v to index 0, under a new binder
def Ren.pick (v i : Nat) : Nat :=
  if i == v then 0 else i + 1

-- Term
-- ====

def Term.ren (r : Ren) : Term → Term
  | Var i => Var (r i)
  | Ref k => Ref k
  | Ann x T =>
    let x := Term.ren r x
    let T := Term.ren r T
    Ann x T
  | Let q v f =>
    let v := Term.ren r v
    let f := Term.ren (Ren.up r) f
    Let q v f
  | Typ q => Typ (Term.ren r q)
  | Min a b => Min (Term.ren r a) (Term.ren r b)
  | All q A B =>
    let A := Term.ren r A
    let B := Term.ren (Ren.up r) B
    All q A B
  | Lam q f =>
    let f := Term.ren (Ren.up r) f
    Lam q f
  | App q f x =>
    let f := Term.ren r f
    let x := Term.ren r x
    App q f x
  | Sig q A B =>
    let A := Term.ren r A
    let B := Term.ren (Ren.up r) B
    Sig q A B
  | Tup q a b =>
    let a := Term.ren r a
    let b := Term.ren r b
    Tup q a b
  | Prj h =>
    let h := Term.ren r h
    Prj h
  | Enu ks => Enu ks
  | Lab k => Lab k
  | Mat k h m =>
    let h := Term.ren r h
    let m := Term.ren r m
    Mat k h m
  | Efq => Efq
  | Eql a b T =>
    let a := Term.ren r a
    let b := Term.ren r b
    let T := Term.ren r T
    Eql a b T
  | Rfl => Rfl
  | Rwt e P f =>
    let e := Term.ren r e
    let P := Term.ren (Ren.up (Ren.up r)) P
    let f := Term.ren r f
    Rwt e P f

def Term.spine (t : Term) : List Arg → Term
  | []           => t
  | (q, x) :: xs => Term.spine (App q t x) xs

def Term.unspine : Term → List Arg → Term × List Arg
  | App q f x, xs => Term.unspine f ((q, x) :: xs)
  | t,         xs => (t, xs)

-- a λ or a λ-match: a node of a case tree, which takes an argument
def Term.takes : Term → Bool
  | Lam _ _   => true
  | Prj _     => true
  | Mat _ _ _ => true
  | Efq       => true
  | _         => false

-- an argument as it enters a type: a λ goes annotated, so its calls infer
def Term.arg (x A : Term) : Term :=
  if Term.takes x then Ann x A else x

-- a former whose parts may bind a variable
def Term.binds : Term → Bool
  | All .. | Lam .. | Sig .. | Rwt .. => true
  | _ => false

-- a node of a case tree: a λ, a λ-match, or a spine of one on a variable
def Term.node : Term → Bool
  | App _ f (Var _) => Term.takes (Term.unspine f []).1
  | t               => Term.takes t

-- Subst
-- =====

def Subst.up (s : Subst) : Nat → Term
  | 0     => Var 0
  | i + 1 => Term.ren Nat.succ (s i)

def Term.sub (s : Subst) : Term → Term
  | Var i => s i
  | Ref k => Ref k
  | Ann x T =>
    let x := Term.sub s x
    let T := Term.sub s T
    Ann x T
  | Let q v f =>
    let v := Term.sub s v
    let f := Term.sub (Subst.up s) f
    Let q v f
  | Typ q => Typ (Term.sub s q)
  | Min a b => Min (Term.sub s a) (Term.sub s b)
  | All q A B =>
    let A := Term.sub s A
    let B := Term.sub (Subst.up s) B
    All q A B
  | Lam q f =>
    let f := Term.sub (Subst.up s) f
    Lam q f
  | App q f x =>
    let f := Term.sub s f
    let x := Term.sub s x
    App q f x
  | Sig q A B =>
    let A := Term.sub s A
    let B := Term.sub (Subst.up s) B
    Sig q A B
  | Tup q a b =>
    let a := Term.sub s a
    let b := Term.sub s b
    Tup q a b
  | Prj h =>
    let h := Term.sub s h
    Prj h
  | Enu ks => Enu ks
  | Lab k => Lab k
  | Mat k h m =>
    let h := Term.sub s h
    let m := Term.sub s m
    Mat k h m
  | Efq => Efq
  | Eql a b T =>
    let a := Term.sub s a
    let b := Term.sub s b
    let T := Term.sub s T
    Eql a b T
  | Rfl => Rfl
  | Rwt e P f =>
    let e := Term.sub s e
    let P := Term.sub (Subst.up (Subst.up s)) P
    let f := Term.sub s f
    Rwt e P f

-- The CLI runs Term.sub as Term.subz (sub_subz): the same map, but it
-- passes the binder depth d down, so a value shifts once, not once per
-- binder, and a variable costs one lookup, not one per binder.

-- s under d binders
def Subst.lift (s : Subst) (d : Nat) (i : Nat) : Term :=
  if i < d then Var i else if d = 0 then s i else Term.ren (· + d) (s (i - d))

def Term.subk (s : Subst) (d : Nat) : Term → Term
  | Var i => Subst.lift s d i
  | Ref k => Ref k
  | Ann x T =>
    let x := Term.subk s d x
    let T := Term.subk s d T
    Ann x T
  | Let q v f =>
    let v := Term.subk s d v
    let f := Term.subk s (d + 1) f
    Let q v f
  | Typ q => Typ (Term.subk s d q)
  | Min a b => Min (Term.subk s d a) (Term.subk s d b)
  | All q A B =>
    let A := Term.subk s d A
    let B := Term.subk s (d + 1) B
    All q A B
  | Lam q f =>
    let f := Term.subk s (d + 1) f
    Lam q f
  | App q f x =>
    let f := Term.subk s d f
    let x := Term.subk s d x
    App q f x
  | Sig q A B =>
    let A := Term.subk s d A
    let B := Term.subk s (d + 1) B
    Sig q A B
  | Tup q a b =>
    let a := Term.subk s d a
    let b := Term.subk s d b
    Tup q a b
  | Prj h =>
    let h := Term.subk s d h
    Prj h
  | Enu ks => Enu ks
  | Lab k => Lab k
  | Mat k h m =>
    let h := Term.subk s d h
    let m := Term.subk s d m
    Mat k h m
  | Efq => Efq
  | Eql a b T =>
    let a := Term.subk s d a
    let b := Term.subk s d b
    let T := Term.subk s d T
    Eql a b T
  | Rfl => Rfl
  | Rwt e P f =>
    let e := Term.subk s d e
    let P := Term.subk s (d + 2) P
    let f := Term.subk s d f
    Rwt e P f

def Term.subz (s : Subst) (t : Term) : Term :=
  Term.subk s 0 t

theorem up_ren : Ren.up r ∘ Ren.up s = Ren.up (r ∘ s) := by
  funext i; cases i <;> rfl

theorem ren_ren (t : Term) : Term.ren r (Term.ren s t) = Term.ren (r ∘ s) t := by
  induction t generalizing r s <;> simp [Term.ren, up_ren, *]

theorem subk_sub (t : Term) : Term.subk s d t = Term.sub (Subst.lift s d) t := by
  have up d : Subst.up (Subst.lift s d) = Subst.lift s (d + 1) := by
    funext i; cases i; rfl
    simp [Subst.up, Subst.lift]; split <;> (try split) <;> simp_all [Term.ren, ren_ren]; rfl
  induction t generalizing d <;> simp [Term.subk, Term.sub, *]

@[csimp] theorem sub_subz : @Term.sub = @Term.subz := by
  funext s t; rw [Term.subz, subk_sub]; rfl

def Subst.one (v : Term) : Nat → Term
  | 0     => v
  | i + 1 => Var i

-- a pair match's motive, at the pair of its two new variables
def Subst.tup (q : Quan) : Nat → Term
  | 0     => Tup q (Var 1) (Var 0)
  | i + 1 => Var (i + 2)

def Term.inst (f v : Term) : Term :=
  Term.sub (Subst.one v) f

-- Env
-- ===

def Env.sub : Env → Nat → Term
  | [],     i     => Var i
  | x :: _, 0     => x
  | _ :: e, i + 1 => Env.sub e i

-- Book
-- ====

def Book.get (bk : Book) (k : String) : Option Def :=
  (bk.lib[k]?).map (·.2)

def Book.index (bk : Book) (k : String) : Option Nat :=
  (bk.lib[k]?).map (·.1)

def Book.length (bk : Book) : Nat :=
  bk.defs.length

def Book.of (ds : List Def) : Book :=
  ⟨ds, Book.table 0 ds, rfl⟩

-- the empty book: it unfolds no def
def Book.nil : Book :=
  Book.of []

-- Ctx
-- ===

-- replaces each let variable by its value; every index stays
def Ctx.sub : Ctx → Nat → Term
  | [],               i     => Var i
  | (_, some v) :: c, 0     => Term.ren Nat.succ (Term.sub (Ctx.sub c) v)
  | (_, none) :: _,   0     => Var 0
  | _ :: c,           i + 1 => Term.ren Nat.succ (Ctx.sub c i)

-- (a context without lets leaves t as is)
def Ctx.zeta (c : Ctx) (t : Term) : Term :=
  if c.any (·.2.isSome) then Term.sub (Ctx.sub c) t else t

-- Guard
-- =====

def Guard.bind (g : Guard) (o : Tag) : Guard :=
  { g with tags := o :: g.tags }

-- the tag of the next argument of a case tree: a pending piece, or
-- a new column of the given liveness
def Guard.next (g : Guard) : List Tag → Bool → Tag × Guard × List Tag
  | p :: ps, _ => (p, g, ps)
  | [],      l =>
    let p := some (g.cols.length, [])
    let g := { g with cols := g.cols ++ [l] }
    (p, g, [])

-- Show
-- ====

def Quan.mark : Quan → String
  | Q0 => "-"
  | Q1 => ""
  | Q2 => "+"

-- the name of the variable bound at depth d
def Nat.name (d : Nat) : String :=
  "x" ++ toString d

def Term.show (d : Nat) : Term → String
  | Var i => Nat.name (d - i - 1)
  | Ref k => k
  | Ann x T =>
    let x := Term.show d x
    let T := Term.show d T
    "{" ++ x ++ " : " ++ T ++ "}"
  | Let q v f =>
    let v := Term.show d v
    let f := Term.show (d + 1) f
    "!" ++ Quan.mark q ++ Nat.name d ++ " = " ++ v ++ "; " ++ f
  | Typ (Lab "Q1") => "*1"
  | Typ (Lab "Q2") => "*2"
  | Typ q => "*(" ++ Term.show d q ++ ")"
  | Min a b => "(" ++ Term.show d a ++ " <&> " ++ Term.show d b ++ ")"
  | All q A B =>
    let A := Term.show d A
    let B := Term.show (d + 1) B
    "∀" ++ Quan.mark q ++ Nat.name d ++ " : " ++ A ++ " -> " ++ B
  | Lam q f =>
    let f := Term.show (d + 1) f
    "λ" ++ Quan.mark q ++ Nat.name d ++ " => " ++ f
  | App q f x =>
    let f := Term.show d f
    let x := Term.show d x
    "(" ++ f ++ " " ++ Quan.mark q ++ x ++ ")"
  | Sig q A B =>
    let A := Term.show d A
    let B := Term.show (d + 1) B
    "Σ" ++ Quan.mark q ++ Nat.name d ++ " : " ++ A ++ " -> " ++ B
  | Tup q a b =>
    let a := Term.show d a
    let b := Term.show d b
    "(" ++ Quan.mark q ++ a ++ ", " ++ b ++ ")"
  | Prj h =>
    let h := Term.show d h
    "λ{(,): " ++ h ++ "}"
  | Enu ks => "<" ++ ", ".intercalate ks ++ ">"
  | Lab k => if k == "()" then k else "." ++ k
  | Mat k h m =>
    let k := if k == "()" then k else "." ++ k
    let h := Term.show d h
    let m := Term.show d m
    "λ{" ++ k ++ ": " ++ h ++ "; " ++ m ++ "}"
  | Efq => "λ{}"
  | Eql a b T =>
    let a := Term.show d a
    let b := Term.show d b
    let T := Term.show d T
    "{" ++ a ++ " == " ++ b ++ " : " ++ T ++ "}"
  | Rfl => "{==}"
  | Rwt e P f =>
    let e := Term.show d e
    let P := Term.show (d + 2) P
    let f := Term.show d f
    "%" ++ e ++ " : " ++ Nat.name d ++ ", " ++ Nat.name (d + 1) ++ " => " ++ P ++ "; " ++ f

-- Parser
-- ======

-- the parser reads the text's UTF-8 bytes at a position; a name, a space
-- and every mark but ∀, Σ and λ is one ASCII byte

-- the first byte at or after i where p fails
partial def Parse.upto (p : Char → Bool) (b : ByteArray) (i : Nat) : Nat :=
  if i < b.size && p (Char.ofUInt8 b[i]!) then Parse.upto p b (i + 1) else i

-- shows the 30 chars at i: they fit in 120 bytes, cut at a char's start
def Parse.fail (e : String) : Parse α := do
  let b ← read
  let i ← get
  let j := Parse.upto (fun c => c.toNat &&& 0xC0 == 0x80) b (i + 120)
  let s := (String.fromUTF8? (b.extract i j)).getD ""
  throw ("parse error: expected " ++ e ++ " at '" ++ (s.take 30).toString ++ "'")

-- the first byte at or after i that is not a space or in a comment
partial def Parse.gap (b : ByteArray) (i : Nat) : Nat :=
  if i < b.size then
    let c := Char.ofUInt8 b[i]!
    if c == '#' then Parse.gap b (Parse.upto (fun c => c != '\n') b i)
    else if c.isWhitespace then Parse.gap b (i + 1)
    else i
  else i

def Parse.skip : Parse Unit := do
  let b ← read
  modify (Parse.gap b)

def Parse.peek : Parse Char := do
  Parse.skip
  let b ← read
  let i ← get
  pure (if i < b.size then Char.ofUInt8 b[i]! else ' ')

-- whether the text at i starts with w
partial def Parse.at (b : ByteArray) (i : Nat) (w : String) (j : Nat := 0) : Bool :=
  if h : j < w.utf8ByteSize then
    i + j < b.size && b[i + j]! == w.getUTF8Byte ⟨j⟩ h && Parse.at b i w (j + 1)
  else true

-- whether w comes next, without taking it
def Parse.sees (w : String) : Parse Bool := do
  Parse.skip
  pure (Parse.at (← read) (← get) w)

def Parse.take (w : String) : Parse Bool := do
  if ← Parse.sees w then
    modify (· + w.utf8ByteSize)
    pure true
  else
    pure false

def Parse.eat (w : String) : Parse Unit := do
  let ok ← Parse.take w
  if !ok then
    Parse.fail ("'" ++ w ++ "'")

def Parse.name : Parse String := do
  Parse.skip
  let b ← read
  let i ← get
  let j := Parse.upto (fun c => c.isAlphanum || c == '_' || c == '.') b i
  if j == i then
    Parse.fail "a name"
  set j
  pure ((String.fromUTF8? (b.extract i j)).getD "")

-- a label name: a name, or (); as a key, .k or ()
def Parse.label (key : Bool) : Parse String := do
  if ← Parse.take "()" then
    return "()"
  if key then
    Parse.eat "."
  Parse.name

def Quan.parse : Parse Quan := do
  if ← Parse.take "-" then
    return Q0
  if ← Parse.take "+" then
    return Q2
  return Q1

mutual

partial def Term.parse (vs : List String) : Parse Term := do
  let c ← Parse.peek
  if c.toNat ≥ 128 then
    if ← Parse.sees "∀" then
      return ← Term.parse_bind vs "∀"
    if ← Parse.sees "Σ" then
      return ← Term.parse_bind vs "Σ"
    if ← Parse.sees "λ" then
      return ← Term.parse_lam vs
  match c with
  | '{' => Term.parse_brace vs
  | '*' => Term.parse_typ vs
  | '!' => Term.parse_let vs
  | '(' => Term.parse_paren vs
  | '<' =>
    Parse.eat "<"
    Term.parse_enum []
  | '.' => Lab <$> Parse.label true
  | '%' => Term.parse_rwt vs
  | _   => Term.parse_name vs

partial def Term.parse_name (vs : List String) : Parse Term := do
  let k ← Parse.name
  match vs.findIdx? (· == k) with
  | some i => return Var i
  | none   => return Ref k

partial def Term.parse_brace (vs : List String) : Parse Term := do
  Parse.eat "{"
  if ← Parse.take "==" then
    Parse.eat "}"
    return Rfl
  let a ← Term.parse vs
  if ← Parse.take "==" then
    let b ← Term.parse vs
    Parse.eat ":"
    let T ← Term.parse vs
    Parse.eat "}"
    return Eql a b T
  Parse.eat ":"
  let T ← Term.parse vs
  Parse.eat "}"
  return Ann a T

partial def Term.parse_typ (vs : List String) : Parse Term := do
  Parse.eat "*"
  if ← Parse.take "(" then
    let q ← Term.parse vs
    Parse.eat ")"
    return Typ q
  if ← Parse.take "2" then
    return T2
  Parse.eat "1"
  return T1

partial def Term.parse_let (vs : List String) : Parse Term := do
  Parse.eat "!"
  let q ← Quan.parse
  let k ← Parse.name
  Parse.eat "="
  let v ← Term.parse vs
  Parse.eat ";"
  let f ← Term.parse (k :: vs)
  return Let q v f

partial def Term.parse_bind (vs : List String) (c : String) : Parse Term := do
  Parse.eat c
  let q ← Quan.parse
  let k ← Parse.name
  Parse.eat ":"
  let A ← Term.parse vs
  Parse.eat "->"
  let B ← Term.parse (k :: vs)
  return if c == "∀" then All q A B else Sig q A B

partial def Term.parse_lam (vs : List String) : Parse Term := do
  Parse.eat "λ"
  if ← Parse.take "{" then
    Term.parse_match vs
  else
    let q ← Quan.parse
    let k ← Parse.name
    Parse.eat "=>"
    let f ← Term.parse (k :: vs)
    return Lam q f

partial def Term.parse_match (vs : List String) : Parse Term := do
  if ← Parse.take "}" then
    return Efq
  if ← Parse.take "(,)" then
    Parse.eat ":"
    let h ← Term.parse vs
    Parse.eat "}"
    return Prj h
  let k ← Parse.label true
  Parse.eat ":"
  let h ← Term.parse vs
  Parse.eat ";"
  let m ← Term.parse vs
  Parse.eat "}"
  return Mat k h m

partial def Term.parse_paren (vs : List String) : Parse Term := do
  Parse.eat "("
  if ← Parse.take ")" then
    return Lab "()"
  Term.parse_tup vs true

-- the rest of a parenthesis (top), or of a tuple after a ","
partial def Term.parse_tup (vs : List String) (top : Bool) : Parse Term := do
  let q ← Quan.parse
  let a ← Term.parse vs
  if ← Parse.take "," then
    let b ← Term.parse_tup vs false
    return Tup q a b
  else if q == Q1 then
    if !top then
      Parse.eat ")"
      return a
    if ← Parse.take "<&>" then
      let b ← Term.parse vs
      Parse.eat ")"
      return Min a b
    Term.parse_args vs a
  else
    Parse.fail "a pair after a quantity mark"

partial def Term.parse_args (vs : List String) (f : Term) : Parse Term := do
  if ← Parse.take ")" then
    return f
  let q ← Quan.parse
  let x ← Term.parse vs
  Term.parse_args vs (App q f x)

partial def Term.parse_enum (ks : List String) : Parse Term := do
  if ← Parse.take ">" then
    return Enu ks.reverse
  let k ← Parse.label false
  if ks.contains k then
    Parse.fail "a fresh label"
  let _ ← Parse.take ","
  Term.parse_enum (k :: ks)

partial def Term.parse_rwt (vs : List String) : Parse Term := do
  Parse.eat "%"
  let e ← Term.parse vs
  Parse.eat ":"
  let x ← Parse.name
  Parse.eat ","
  let h ← Parse.name
  Parse.eat "=>"
  let P ← Term.parse (h :: x :: vs)
  Parse.eat ";"
  let f ← Term.parse vs
  return Rwt e P f

end

partial def Book.parse_defs : Parse (List Def) := do
  Parse.skip
  if (← getThe Nat) ≥ (← readThe ByteArray).size then
    return []
  let k ← Parse.name
  let o := k == "opaque" && (← Parse.peek) != ':'
  let k ← if o then Parse.name else pure k
  Parse.eat ":"
  let T ← Term.parse []
  Parse.eat "="
  let v ← Term.parse []
  let ds ← Book.parse_defs
  return ⟨k, T, v, o⟩ :: ds

def Book.parse (s : String) : Res Book :=
  ((Book.parse_defs.run s.toUTF8).run' 0).map Book.of

-- Evaluator
-- =========

-- wnf reduces a head on a spine. A λ or a λ-match fires on its next
-- argument; a def unfolds only when it is not opaque and its case tree
-- takes the whole walk (run), else the call stays, so a stuck call
-- folds back to itself. Each takes fuel and returns the fuel it left,
-- so one budget bounds all the work. A caller goes on with min m n, as
-- Lean needs to see the fuel shrink (m ≤ n holds anyway).
-- On a closed term (cl), a q=2 let value or argument, which is Data,
-- goes to normal form (val) before it is bound, so its copies share the
-- work. An open term stays lazy: its stuck parts can grow without end.

mutual

def Term.wnf (ck : Book) (cl : Bool) : Nat → Term → List Arg → Term × Nat
  | 0, t, xs => (Term.spine t xs, 0)
  | n + 1, Ann x _, xs => Term.wnf ck cl n x xs
  | n + 1, Let q v f, xs =>
    let (v, m) := Term.val ck cl n q v
    Term.wnf ck cl (min m n) (Term.inst f v) xs
  | n + 1, App q f x, xs => Term.wnf ck cl n f ((q, x) :: xs)
  | n + 1, Rwt e P f, xs =>
    match Term.wnf ck cl n e [] with
    | (Rfl, m) => Term.wnf ck cl (min m n) f xs
    | (e, m)   => (Term.spine (Rwt e P f) xs, m)
  | n + 1, Min a b, xs =>
    let (a, m) := Term.wnf ck cl n a []
    let (b, m) := Term.wnf ck cl (min m n) b []
    (Term.spine (Term.qmin a b) xs, m)
  | n + 1, Ref k, xs =>
    match ck.get k with
    | some ⟨_, _, v, false⟩ =>
      match Term.run ck cl n v [] xs with
      | (some t, m) => Term.wnf ck cl (min m n) t []
      | (none, m)   => (Term.spine (Ref k) xs, m)
    | _ => (Term.spine (Ref k) xs, n)
  | n + 1, t, xs =>
    match Term.fire ck cl n t [] xs with
    | (some (t, e, xs), m) =>
      let t := Term.sub (Env.sub e) t
      Term.wnf ck cl (min m n) t xs
    | (none, m) => (Term.spine t xs, m)

-- walks a def's case tree on a spine, binding its variables in the
-- environment e: some leaf when the walk leaves the tree
def Term.run (ck : Book) (cl : Bool) : Nat → Term → Env → List Arg → Option Term × Nat
  | 0, _, _, _ => (none, 0)
  | n + 1, t, e, xs =>
    match Term.fire ck cl n t e xs with
    | (some (t, e, xs), m) => Term.run ck cl (min m n) t e xs
    | (none, m) =>
      if Term.takes t then
        (none, m)
      else
        let t := Term.sub (Env.sub e) t
        let t := Term.spine t xs
        (some t, m)

-- fires a λ or a λ-match on its next argument; a λ binds it in e, and
-- a spine of a λ-match on a variable takes the variable's value. That
-- step comes only from run, which took its fuel, so it takes none here
def Term.fire (ck : Book) (cl : Bool) : Nat → Term → Env → List Arg → Option Step × Nat
  | n, t@(App q f (Var v)), e, xs =>
    if Term.node t then
      (some (f, e, (q, Env.sub e v) :: xs), n)
    else
      (none, n)
  | n + 1, Lam q f, e, (_, x) :: xs =>
    let (x, m) := Term.val ck cl n q x
    (some (f, x :: e, xs), m)
  | n + 1, Prj h, e, (q, x) :: xs =>
    match Term.wnf ck cl n x [] with
    | (Tup r a b, n) =>
      let xs := (Quan.fld r q, a) :: (q, b) :: xs
      (some (h, e, xs), n)
    | (_, n)         => (none, n)
  | n + 1, Mat k h m, e, (q, x) :: xs =>
    match Term.wnf ck cl n x [] with
    | (Lab j, n) =>
      if j == k then
        (some (h, e, xs), n)
      else
        (some (m, e, (q, Lab j) :: xs), n)
    | (_, n)     => (none, n)
  | n, _, _, _ => (none, n)

-- a value bound at q: on a closed term, a q=2 one goes to normal form
def Term.val (ck : Book) : Bool → Nat → Quan → Term → Term × Nat
  | true, n + 1, Q2, t =>
    match Term.wnf ck true n t [] with
    | (Tup q a b, m) =>
      let (a, m) := Term.val ck true (min m n) (Quan.fld q Q2) a
      let (b, m) := Term.val ck true (min m n) Q2 b
      (Tup q a b, m)
    | r => r
  | _, n, _, t => (t, n)

end

def Ctx.wnf (ck : Book) (c : Ctx) (t : Term) : Term :=
  (Term.wnf ck c.isEmpty FUEL (Ctx.zeta c t) []).1

-- Equality
-- ========

-- the parts two weak heads must match on: the children of one former,
-- as pairs; none when the heads differ. A λ+ matches a λ
def Term.parts : Term → Term → Option (List (Term × Term))
  | All q A B, All p C D => if q = p then some [(A, C), (B, D)] else none
  | Lam q f,   Lam p g   => if q.lin = p.lin then some [(f, g)] else none
  | App q f x, App p g y => if q = p then some [(f, g), (x, y)] else none
  | Sig q A B, Sig p C D => if q = p then some [(A, C), (B, D)] else none
  | Tup q a b, Tup p c d => if q = p then some [(a, c), (b, d)] else none
  | Prj h,     Prj g     => some [(h, g)]
  | Typ q,     Typ p     => some [(q, p)]
  | Min a b,   Min c d   => some [(a, c), (b, d)]
  | Mat k h m, Mat j g n => if k = j then some [(h, g), (m, n)] else none
  | Eql a b T, Eql c d U => some [(a, c), (b, d), (T, U)]
  | Rwt e P f, Rwt d Q g => some [(e, d), (P, Q), (f, g)]
  | a,         b         => if a = b then some [] else none

-- a and b convert, lazily: they are equal, or their weak heads match
-- and each pair of parts converts, in turn. Returns the fuel left:
-- 0 when it ran out. A binder's parts may be open.
def Term.conv (ck : Book) (cl : Bool) : Nat → Term → Term → Bool × Nat
  | 0, _, _ => (false, 0)
  | n + 1, a, b =>
    if a = b then
      (true, n)
    else
      let (a, m) := Term.wnf ck cl n a []
      let (b, m) := Term.wnf ck cl (min m n) b []
      match Term.parts a b with
      | some ps =>
        let go := fun (r : Bool × Nat) (p : Term × Term) =>
          if r.1 then Term.conv ck (cl && !Term.binds a) (min r.2 n) p.1 p.2 else r
        ps.foldl go (true, min m n)
      | none => (false, m)

-- g is at least h, in the quantity order: .Q2 is the top, .Q0 and .Q1
-- the bottom, a meet on the left needs both sides, on the right either;
-- and the fuel left, as conv gives it
def Term.qge (ck : Book) (cl : Bool) : Nat → Term → Term → Bool × Nat
  | 0, _, _ => (false, 0)
  | n + 1, g, h =>
    let (g, m) := Term.wnf ck cl n g []
    let (h, m) := Term.wnf ck cl (min m n) h []
    match g, h with
    | Min a b, h =>
      let r := Term.qge ck cl (min m n) a h
      if r.1 then Term.qge ck cl (min r.2 n) b h else r
    | g, Min a b =>
      let r := Term.qge ck cl (min m n) g a
      if r.1 then r else Term.qge ck cl (min r.2 n) g b
    | g, h =>
      if g == Lab "Q2" || h == Lab "Q0" || h == Lab "Q1" then (true, m) else Term.conv ck cl (min m n) g h

-- U fits T: they convert, or both are kinds and U's quantity is at least
-- T's, or U is an enum with fewer labels, or both are ∀s at one quantity,
-- T's domain fitting U's and U's codomain T's; and the fuel left
def Term.fits (ck : Book) (cl : Bool) : Nat → Term → Term → Bool × Nat
  | 0, _, _ => (false, 0)
  | n + 1, U, T =>
    if U = T then
      (true, n)
    else
      let (U, m) := Term.wnf ck cl n U []
      let (T, m) := Term.wnf ck cl (min m n) T []
      match U, T with
      | Typ g, Typ h => Term.qge ck cl (min m n) g h
      | Enu ks, Enu js => (ks.all js.contains, m)
      | All q A B, All p C D =>
        let r := if q == p then Term.fits ck cl (min m n) C A else (false, m)
        if r.1 then Term.fits ck false (min r.2 n) B D else r
      | U, T => Term.conv ck cl (min m n) U T

-- f's comparison of a and b, first with every def rigid (a book with
-- none unfolds none), then with ck's; each pass from n fuel
def Term.rigid (f : Book → Bool → Nat → Term → Term → Bool × Nat)
    (ck : Book) (cl : Bool) (n : Nat) (a b : Term) : Bool × Nat :=
  let r := f Book.nil cl n a b
  if r.1 then r else f ck cl n a b

-- Checker
-- =======

def Res.need (ok : Bool) (e : String) : Res Unit :=
  if ok then pure () else throw e

def Ctx.fail (c : Ctx) (x : String) (o : Term) : Res α :=
  let o := Term.show c.length (Ctx.zeta c o)
  throw ("expected: " ++ x ++ "\nobserved: " ++ o)

-- passes when r holds; else fails as out of fuel, or on the mismatch
def Ctx.need (c : Ctx) (r : Bool × Nat) (x : String) (o : Term) : Res Unit :=
  match r with
  | (true, _) => pure ()
  | (_, 0)    => throw "out of fuel"
  | _         => Ctx.fail c x o

def Ctx.fit (ck : Book) (c : Ctx) (U T : Term) : Res Unit :=
  let U := Ctx.zeta c U
  let T := Ctx.zeta c T
  Ctx.need c (Term.rigid Term.fits ck c.isEmpty FUEL U T) (Term.show c.length T) U

mutual

-- Γ[i] = A              Book[k] = T         Γ ⊢ T : *1   Γ ⊢ x : T
-- ----------- var       ----------- ref     ---------------------- ann
-- Γ ⊢ i : A             Γ ⊢ k : T           Γ ⊢ {x : T} : T
--
-- Γ ⊢ A : kindof(q, *1)   Γ, A ⊢ B : *1       Γ ⊢ f : ∀q x:A -> B   Γ ⊢ a : A
-- ------------------------------ all    ---------------------------- app
-- Γ ⊢ ∀q x:A -> B : *1                   Γ ⊢ (f q a) : B[a]
--
-- q : <Q0, Q1, Q2>
-- ------------ typ    ------------ enu    Γ ⊢ T : *1   Γ ⊢ a, b : T
-- Γ ⊢ *(q) : *1       Γ ⊢ <ks> : *2       ------------------------ eql
--                                         Γ ⊢ {a == b : T} : *2
-- Γ ⊢ a, b : <Q0, Q1, Q2>
-- ---------------------------- min
-- Γ ⊢ (a <&> b) : <Q0, Q1, Q2>
def Term.infer (ck : Book) : Nat → Ctx → Term → Res Term
  | 0, _, _ => throw "out of fuel"
  | _ + 1, c, Var i =>
    match c[i]? with
    | some (A, _) => pure (Term.ren (· + (i + 1)) A)
    | none        => throw "unbound variable"
  | _ + 1, _, Ref k =>
    match ck.get k with
    | some d => pure d.T
    | none   => throw ("unknown def: " ++ k)
  | n + 1, c, Ann x T => do
    Term.check ck n c T T1
    Term.check ck n c x T
    pure T
  | n + 1, c, Typ q => do
    Term.check ck n c q (Enu QS)
    pure T1
  | n + 1, c, Min a b => do
    Term.check ck n c a (Enu QS)
    Term.check ck n c b (Enu QS)
    pure (Enu QS)
  | n + 1, c, All q A B => do
    Term.check ck n c A (Term.kindof q T1)
    Term.check ck n ((A, none) :: c) B T1
    pure T1
  | n + 1, c, App q f x => do
    let F ← Term.infer ck n c f
    match Ctx.wnf ck c F with
    | All p A B => do
      Res.need (p == q) "an argument of its binder's quantity"
      Term.check ck n c x A
      pure (Term.inst B (Term.arg x A))
    | F => Ctx.fail c "a function" F
  | _ + 1, _, Enu _ => pure T2
  | n + 1, c, Eql a b T => do
    Term.check ck n c T T1
    Term.check ck n c a T
    Term.check ck n c b T
    pure T2
  | _ + 1, c, t => Ctx.fail c "an annotated term" t

-- Γ ⊢ v : V   V : *2 if q=2   Γ, V := v ⊢ f : T
-- -------------------------------------------- let
-- Γ ⊢ !q x = v; f : T
--
-- T = ∀p x:A -> B   live p = live q   A : *2 if q=2   Γ, A ⊢ f : B
-- ---------------------------------------------------------- lam
-- Γ ⊢ λq x => f : T
--
-- T = *(g)   Γ ⊢ A : kindof(q, *(g))   Γ, A ⊢ B : *(g)
-- ------------------------------------------------- sig
-- Γ ⊢ Σq x:A -> B : T
--
-- T = Σq x:A -> B   Γ ⊢ a : A   Γ ⊢ b : B[a]      T = <ks>   k ∈ ks
-- ------------------------------------ tup     ---------------- lab
-- Γ ⊢ (q a, b) : T                              Γ ⊢ .k : T
--
-- T = ∀q s:(Σr x:A -> B) -> P   live q
-- Γ ⊢ h : ∀fld(r, q) x:A -> ∀q y:B -> P[(r x, y)]
-- ---------------------------------------------- prj
-- Γ ⊢ λ{(,): h} : T
--
-- T = ∀q s:<ks> -> P   live q   k ∈ ks
-- Γ ⊢ h : P[.k]   Γ ⊢ m : ∀q s:<ks - k> -> P
-- ----------------------------------------- mat
-- Γ ⊢ λ{.k: h; m} : T
--
-- T = ∀q s:<> -> P   live q       T = {a == b : A}   a ≡ b
-- ------------------------ efq    ----------------------- rfl
-- Γ ⊢ λ{} : T                     Γ ⊢ {==} : T
--
-- Γ ⊢ e : {a == b : A}   Γ, x : A, h : {a == x : A} ⊢ P : *1
-- P[b, e] ≤ T   Γ ⊢ f : P[a, {==}]
-- ------------------------------------------------------- rwt
-- Γ ⊢ %e : x, h => P; f : T
--
-- Γ ⊢ x : A   Γ ⊢ f : ∀q s:A -> T[x := s]    f's head is a λ or a λ-match
-- -------------------------------------------------------------- elim
-- Γ ⊢ (f q x) : T
--
-- Γ ⊢ x : U   U ≤ T
-- ----------------- any
-- Γ ⊢ x : T
def Term.check (ck : Book) : Nat → Ctx → Term → Term → Res Unit
  | 0, _, _, _ => throw "out of fuel"
  | n + 1, c, Let q v f, T => do
    let V := Ctx.wnf ck c (← Term.infer ck n c v)
    if q == Q2 then
      Term.check ck n c V T2
    Term.check ck n ((V, some v) :: c) f (Term.ren Nat.succ T)
  | n + 1, c, Lam q f, T =>
    match Ctx.wnf ck c T with
    | All p A B => do
      let A := Ctx.wnf ck c A
      Res.need (Quan.live p == Quan.live q) "a λ of its binder's liveness"
      if q == Q2 then
        Term.check ck n c A T2
      Term.check ck n ((A, none) :: c) f B
    | T => Ctx.fail c "a function type" T
  | n + 1, c, Sig q A B, T =>
    match Ctx.wnf ck c T with
    | Typ g => do
      Term.check ck n c A (Term.kindof q (Typ g))
      Term.check ck n ((A, none) :: c) B (Typ (Term.ren Nat.succ g))
    | T => Ctx.fail c "a kind" T
  | n + 1, c, Tup q a b, T =>
    match Ctx.wnf ck c T with
    | Sig p A B => do
      Res.need (p == q) "a field of its Σ's quantity"
      Term.check ck n c a A
      Term.check ck n c b (Term.inst B a)
    | T => Ctx.fail c "a Σ type" T
  | _ + 1, c, Lab k, T =>
    match Ctx.wnf ck c T with
    | Enu ks => Res.need (ks.contains k) ("a label of " ++ Term.show 0 (Enu ks))
    | T      => Ctx.fail c "an enum" T
  | n + 1, c, Prj h, T =>
    match Ctx.wnf ck c T with
    | All q D P =>
      match Ctx.wnf ck c D with
      | Sig r A B => do
        Res.need (Quan.live q) "a live scrutinee"
        let P := Term.sub (Subst.tup r) P
        Term.check ck n c h (All (Quan.fld r q) A (All q B P))
      | D => Ctx.fail c "a Σ type" D
    | T => Ctx.fail c "a function type" T
  | n + 1, c, Mat k h m, T =>
    match Ctx.wnf ck c T with
    | All q D P =>
      match Ctx.wnf ck c D with
      | Enu ks => do
        Res.need (Quan.live q) "a live scrutinee"
        Res.need (ks.contains k) ("a label of " ++ Term.show 0 (Enu ks))
        Term.check ck n c h (Term.inst P (Lab k))
        Term.check ck n c m (All q (Enu (ks.erase k)) P)
      | D => Ctx.fail c "an enum" D
    | T => Ctx.fail c "a function type" T
  | _ + 1, c, Efq, T =>
    match Ctx.wnf ck c T with
    | All q D _ =>
      match Ctx.wnf ck c D with
      | Enu [] => Res.need (Quan.live q) "a live scrutinee"
      | D      => Ctx.fail c "an empty enum" D
    | T => Ctx.fail c "a function type" T
  | _ + 1, c, Rfl, T =>
    match Ctx.wnf ck c T with
    | Eql a b _ => Ctx.need c (Term.rigid Term.conv ck c.isEmpty FUEL a b) (Term.show c.length a) b
    | T => Ctx.fail c "an equation" T
  | n + 1, c, Rwt e P f, T => do
    let E ← Term.infer ck n c e
    match Ctx.wnf ck c E with
    | Eql a b A => do
      let E := Eql (Term.ren Nat.succ a) (Var 0) (Term.ren Nat.succ A)
      Term.check ck n ((E, none) :: (A, none) :: c) P T1
      Ctx.fit ck c (Term.inst (Term.inst P (Term.ren Nat.succ e)) b) T
      Term.check ck n c f (Term.inst (Term.inst P Rfl) a)
    | E => Ctx.fail c "an equation" E
  | n + 1, c, t@(App q f (Var i)), T =>
    if Term.node t then do
      let A ← Term.infer ck n c (Var i)
      let P := Term.ren (Ren.pick i) T
      Term.check ck n c f (All q A P)
    else do
      let U ← Term.infer ck n c t
      Ctx.fit ck c U T
  | n + 1, c, t, T => do
    let U ← Term.infer ck n c t
    Ctx.fit ck c U T

end

-- Termination
-- ===========

-- The live check reads only the live part. A binder's variable is used
-- live at most as its quantity allows (Term.uses); the two arms of a
-- match add up. A def's case tree gives each variable it binds a tag:
-- a column j and a path into it; a λ-match on a tagged variable splits
-- it into pieces one step deeper, or hits a label, which the guard
-- records. A live call must name an earlier def, or its own def with
-- arguments that descend: compared left to right, each live column gets
-- a value no bigger than itself (eq) until one gets a smaller one (lt),
-- as bend2's term_descend decides against the column's pattern (Pat.cmp).
-- Dead columns are skipped.

-- the live uses of variable i in t
def Term.uses : Term → Nat → Nat
  | Var j, i => if i == j then 1 else 0
  | Ann x _, i => Term.uses x i
  | Let q v f, i =>
    let v := if Quan.live q then Term.uses v i else 0
    let f := Term.uses f (i + 1)
    v + f
  | Lam _ f, i => Term.uses f (i + 1)
  | App q f x, i =>
    let f := Term.uses f i
    let x := if Quan.live q then Term.uses x i else 0
    f + x
  | Tup q a b, i =>
    let a := if Quan.live q then Term.uses a i else 0
    let b := Term.uses b i
    a + b
  | Prj h, i => Term.uses h i
  | Mat _ h m, i =>
    let h := Term.uses h i
    let m := Term.uses m i
    h + m
  | Rwt e _ f, i =>
    let e := Term.uses e i
    let f := Term.uses f i
    e + f
  | Min a b, i =>
    let a := Term.uses a i
    let b := Term.uses b i
    a + b
  | _, _ => 0

-- A column's pattern: the pieces the def's case tree split open, each a
-- pair of its parts, and holes for the rest
inductive Pat where
  | hole
  | pair (a b : Pat)

-- p, split open down to the piece at π (outermost step first)
def Pat.ins : List Bool → Pat → Pat
  | [], p => p
  | b :: π, p =>
    let (x, y) := match p with | .pair x y => (x, y) | .hole => (.hole, .hole)
    if b then .pair x (Pat.ins π y) else .pair (Pat.ins π x) y

-- column j's pattern: split down to every variable the case tree bound in
-- it and every label a match hit
def Guard.pat (g : Guard) (j : Nat) : Pat :=
  let ps := (g.tags.filterMap id ++ g.hits.map (·.1)).filterMap fun (c, π) =>
    if c == j then some π else none
  ps.foldl (fun p π => Pat.ins π.reverse p) .hole

-- x is the piece at π of column j as the case tree saw it: the variable it
-- bound there, or the label a match hit there
def Guard.at (g : Guard) (j : Nat) (π : List Bool) : Term → Bool
  | Var v => g.tags[v]? == some (some (j, π))
  | Lab k => g.hits.contains ((j, π), k)
  | _ => false

mutual
-- how x compares to the piece at π of column j, whose pattern is p, as
-- bend2's term_descend: field by field (Pat.fields), and when one may be
-- bigger, x is lt if it is no bigger than another of those fields
def Pat.cmp (g : Guard) (j : Nat) (p : Pat) (π : List Bool) (x : Term) : Ordering :=
  match Pat.fields g j p π x with
  | .ok o => o
  | .error bad => match p with
    | .pair _ b => if Pat.visit g j bad b (true :: π) x then .lt else .gt
    | .hole => .gt
termination_by 2 * sizeOf p + 1

-- x against the piece at π, whose pattern is p: eq when it is the
-- variable the case tree bound there, or the label a match hit there;
-- else a constructor's fields in turn, down its right spine (a dead one
-- must be such a variable): how they compare, or the path of the first
-- that may be bigger, or x's when it is no constructor
def Pat.fields (g : Guard) (j : Nat) (p : Pat) (π : List Bool) (x : Term) :
    Except (List Bool) Ordering :=
  if g.at j π x then .ok .eq else
  match p, x with
  | .pair a b, Tup q x y =>
    let o := if Quan.live q then Pat.cmp g j a (false :: π) x
      else if g.at j (false :: π) x then .eq else .gt
    match o with
    | .gt => .error (false :: π)
    | o => (Pat.fields g j b (true :: π) y).map o.then
  | _, _ => .error π
termination_by 2 * sizeOf p

-- x is no bigger than a field on the chain q at ρ, other than the one
-- that failed: as bend2, only the constructor's fields are tried, not its
-- tag or the pairs that chain them
def Pat.visit (g : Guard) (j : Nat) (bad : List Bool) (q : Pat) (ρ : List Bool)
    (x : Term) : Bool :=
  match q with
  | .pair a b =>
    (bad != false :: ρ && Pat.cmp g j a (false :: ρ) x != .gt) || Pat.visit g j bad b (true :: ρ) x
  | .hole => false
termination_by 2 * sizeOf q
end

def Arg.cmp (g : Guard) (j : Nat) : Arg → Ordering
  | (q, x) =>
    if g.cols[j]? != some (Quan.live q) then
      .gt
    else if Quan.live q then
      Pat.cmp g j (g.pat j) [] x
    else
      .eq

def Arg.descend (g : Guard) : Nat → List Arg → Ordering
  | _, [] => .eq
  | j, x :: xs =>
    match Arg.cmp g j x with
    | .eq => Arg.descend g (j + 1) xs
    | o   => o

-- a live call names an earlier def, or its own def on a descent
def Term.called (g : Guard) (t : Term) : Bool :=
  match Term.unspine t [] with
  | (Ref k, xs) =>
    match Book.index g.book k with
    | some j => j < g.self || (j == g.self && Arg.descend g 0 xs == .lt)
    | none   => false
  | _ => true

-- the live check of a term; top is false on the head of an App
def Term.live (g : Guard) : Bool → Term → Bool
  | top, App q f x =>
    let s := !top || Term.called g (App q f x)
    let f := Term.live g false f
    let x := !Quan.live q || Term.live g true x
    s && f && x
  | top, Ref k => !top || Term.called g (Ref k)
  | _, Ann x _ => Term.live g true x
  | _, Let q v f =>
    let a := Quan.allows q (Term.uses f 0)
    let v := !Quan.live q || Term.live g true v
    let f := Term.live (Guard.bind g none) true f
    a && v && f
  | _, Lam q f =>
    let a := Quan.allows q (Term.uses f 0)
    let f := Term.live (Guard.bind g none) true f
    a && f
  | _, Tup q a b =>
    let a := !Quan.live q || Term.live g true a
    let b := Term.live g true b
    a && b
  | _, Prj h => Term.live g true h
  | _, Mat _ h m =>
    let h := Term.live g true h
    let m := Term.live g true m
    h && m
  | _, Rwt e _ f =>
    let e := Term.live g true e
    let f := Term.live g true f
    e && f
  | _, Min a b =>
    let a := Term.live g true a
    let b := Term.live g true b
    a && b
  | _, _ => true

-- the live check of a def's case tree: ps are the pending arguments
def Term.tree (g : Guard) (ps : List Tag) : Term → Bool
  | Lam q f =>
    let (p, g, ps) := Guard.next g ps (Quan.live q)
    let a := Quan.allows q (Term.uses f 0)
    let f := Term.tree (Guard.bind g p) ps f
    a && f
  | Prj h =>
    let (p, g, ps) := Guard.next g ps true
    let a := p.map (fun (j, π) => (j, false :: π))
    let b := p.map (fun (j, π) => (j, true :: π))
    Term.tree g (a :: b :: ps) h
  | Mat k h m =>
    let (p, g, ps) := Guard.next g ps true
    let hits := p.toList.map (·, k) ++ g.hits
    let h := Term.tree { g with hits := hits } ps h
    let m := Term.tree g (p :: ps) m
    h && m
  | Efq => true
  | t@(App _ f (Var v)) =>
    if Term.node t then
      Term.tree g ((g.tags[v]?).join :: ps) f
    else
      Term.live g true t
  | t => Term.live g true t

-- Validator
-- =========

def Def.check (bk tb : Book) (i : Nat) (d : Def) : Res Unit := do
  let ck := if d.o then tb else bk
  Res.need (Book.index bk d.k == some i) "a fresh name"
  Term.check ck FUEL [] d.T T1
  Term.check ck FUEL [] d.v d.T
  Res.need (Term.ren Nat.succ d.v == d.v) "a closed def"
  let g : Guard := ⟨bk, i, [], [], []⟩
  Res.need (Term.tree g [] d.v) "affine live code, calls that descend"

-- tb is bk with every def transparent
def Book.check_from (bk tb : Book) : Nat → List Def → Res Unit
  | _, [] => pure ()
  | i, d :: ds => do
    (Def.check bk tb i d).mapError (fun e => "In " ++ d.k ++ ":\n" ++ e)
    Book.check_from bk tb (i + 1) ds

def Book.check (bk : Book) : Res Unit :=
  Book.check_from bk (Book.of (bk.defs.map ({ · with o := false }))) 0 bk.defs

-- Main
-- ====

def main (args : List String) : IO UInt32 := do
  match args with
  | path :: want =>
    let s ← IO.FS.readFile path
    let t0 ← IO.monoNanosNow
    match Book.parse s with
    | .ok bk =>
      let tb := Book.of (bk.defs.map ({ · with o := false }))
      let t1 ← IO.monoNanosNow
      IO.println s!"{(t1-t0)/1000}\t(parse)"
      let mut i := 0
      for d in bk.defs do
        if !want.isEmpty && !want.any (fun w => (d.k.splitOn w).length > 1) then
          i := i + 1; continue
        let a ← IO.monoNanosNow
        match Def.check bk tb i d with
        | .ok _ => pure ()
        | .error e => IO.println ("FAIL " ++ d.k ++ "\n" ++ e); return 1
        let b ← IO.monoNanosNow
        IO.println s!"{(b-a)/1000}\t{d.k}"
        i := i + 1
      IO.println "ALL PROOFS CHECK"
      pure 0
    | .error e =>
      IO.println ("SOME PROOFS FAIL\n" ++ e)
      pure 1
  | _ => pure 2
