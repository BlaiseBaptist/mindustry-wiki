-- In parts
-- ========
-- Def.check looks at one def in a finished book, so the defs can be shared out.
-- Every part reads the text itself: a book that several threads use is slow.

-- the check of the defs whose number leaves r when divided by k
def Book.check_part (bk tb : Book) (k r : Nat) : Nat → List Def → Res Unit
  | _, [] => pure ()
  | i, d :: ds =>
    if i % k = r then do
      (Def.check bk tb i d).mapError (fun e => "In " ++ d.k ++ ":\n" ++ e)
      Book.check_part bk tb k r (i + 1) ds
    else
      Book.check_part bk tb k r (i + 1) ds

def Book.read_part (s : String) (k r : Nat) : Res Unit :=
  match Book.parse s with
  | .ok bk => Book.check_part bk (Book.of (bk.defs.map ({ · with o := false }))) k r 0 bk.defs
  | .error e => .error e

def Tasks.await : List (Task (Res Unit)) → Res Unit
  | [] => pure ()
  | t :: ts =>
    match t.get with
    | .ok _ => Tasks.await ts
    | .error e => .error e

-- all parts are started before the first is awaited
def Book.check_parts (s : String) (k : Nat) : Res Unit :=
  Tasks.await ((List.range (k + 1)).map fun r => Task.spawn fun _ => Book.read_part s (k + 1) r)

theorem Tasks.await_ok (f : Nat → Res Unit) (rs : List Nat) :
    Tasks.await (rs.map fun r => Task.spawn fun _ => f r) = .ok () ↔ ∀ r ∈ rs, f r = .ok () := by
  induction rs with
  | nil => simp [Tasks.await, pure, Except.pure]
  | cons r rs ih =>
    simp only [List.map_cons, Tasks.await, Task.spawn, List.mem_cons, forall_eq_or_imp]
    cases h : f r with
    | ok u => simpa [Task.spawn] using ih
    | error e => simp

theorem Book.part_ok (bk tb : Book) (k r : Nat) (ds : List Def) : ∀ i,
    Book.check_part bk tb k r i ds = .ok () ↔
      ∀ j (h : j < ds.length), (i + j) % k = r → Def.check bk tb (i + j) ds[j] = .ok () := by
  induction ds with
  | nil => intro i; simp [Book.check_part, pure, Except.pure]
  | cons d ds ih =>
    intro i
    have step : (∀ j (h : j < (d :: ds).length), (i + j) % k = r → Def.check bk tb (i + j) (d :: ds)[j] = .ok ()) ↔
        (i % k = r → Def.check bk tb i d = .ok ()) ∧
          ∀ j (h : j < ds.length), (i + 1 + j) % k = r → Def.check bk tb (i + 1 + j) ds[j] = .ok () := by
      constructor
      · intro H
        refine ⟨fun e => H 0 (by simp) e, fun j h e => ?_⟩
        have := H (j + 1) (by simpa using h) (by rwa [← Nat.add_assoc, Nat.add_right_comm])
        simpa [Nat.add_assoc, Nat.add_comm 1 j] using this
      · rintro ⟨H0, H⟩ j h e
        cases j with
        | zero => exact H0 e
        | succ j =>
          have := H j (by simpa using h) (by rwa [Nat.add_assoc, Nat.add_comm 1 j])
          simpa [Nat.add_assoc, Nat.add_comm 1 j] using this
    rw [step, ← ih (i + 1)]
    by_cases hr : i % k = r
    · cases h : Def.check bk tb i d with
      | ok u => simp [Book.check_part, h, Except.mapError, bind, Except.bind, hr]
      | error e => simp [Book.check_part, h, Except.mapError, bind, Except.bind, hr]
    · simp [Book.check_part, hr]

theorem Book.from_ok (bk tb : Book) (ds : List Def) : ∀ i,
    Book.check_from bk tb i ds = .ok () ↔ Book.check_part bk tb 1 0 i ds = .ok () := by
  induction ds with
  | nil => intro i; simp [Book.check_from, Book.check_part]
  | cons d ds ih =>
    intro i
    simp only [Book.check_from, Book.check_part, Nat.mod_one, ite_true]
    cases h : Def.check bk tb i d with
    | ok u => simpa [Except.mapError, bind, Except.bind] using ih (i + 1)
    | error e => simp [Except.mapError, bind, Except.bind]

-- The parts pass exactly when bend's own kernel passes the text.
theorem Book.check_parts_ok (s : String) (k : Nat) :
    Book.check_parts s k = .ok () ↔ (Book.parse s >>= Book.check) = .ok () := by
  unfold Book.check_parts
  rw [Tasks.await_ok]
  cases hp : Book.parse s with
  | error e =>
    simp only [Book.read_part, hp, bind, Except.bind, List.mem_range]
    exact ⟨fun h => h 0 (by omega), fun h => by simp at h⟩
  | ok bk =>
    simp only [Book.read_part, hp, bind, Except.bind, Book.check, List.mem_range, Book.from_ok, Book.part_ok, Nat.mod_one]
    constructor
    · intro H j h _
      exact H ((0 + j) % (k + 1)) (Nat.mod_lt _ (by omega)) j h rfl
    · intro H r _ j h _
      exact H j h trivial
