FINISHED: the function now gives blueprint files, and LAWS.bend `generate` is instantiated; nothing is left open.

## Proved (Bend 2.0.41, Lean 4.34.0, no @unsafe, no holes, no assumed lemma, no open argument)

model/RuleFiles.bend: from a request to the bytes of the best file. m is Files.Measure: Own measures the
tiles in the file, Built what a paste of it builds. Every law holds for both.
- generate(m, q: Request) -> Answer: Nothing, or Build{entry} with entry = Files.Entry{bytes, inlets,
  outlets, grid, copies}. Total, for every q.
- generate_right(m, q) -> Right(m, q, generate(m, q)):
  - Build{e}: there is a layout l with Files.Counts(Rule.works, q, e, l): e's bytes decode to l, copies > 0,
    and BlockPlace.pasted(l, inlets, outlets, grid) meets Rule.works. The bytes are real bytes (0 to 255).
    For every entry e' and layout l' with Counts(Rule.works, q, e', l'), Objective.no_worse holds: lower
    score, or the same with fewer copies, or the same with both at a lower or equal total cost.
  - Nothing: Counts(Rule.works, q, e', l') is impossible for every e' and l'.
- decide_has(r, a, n, c): whether some file has area a, n copies and total cost c and works (LAWS' `query`).
- list_file: whatever scores a file of any bytes has, a case of the finite list has them too.
- seed(m, q, want, fit): the file of the 4x2, for a request that wants silicon and has the coal and sand.

The point to settle: I search among the files; I did not turn the best design into a file. "Each design has
a file with the same area, cost and behaviour" can't hold for every design: the format allows at most 128
tiles a side, 16384 rows, positions and link offsets below 2^15 and 255 links a node.
How: BlockFile.canonical gives each decodable file a sheet within those limits, so there are finitely many
sheets (sheets_of). For each sheet and number of copies, Home.settle_by leaves finitely many ports, rates
and grids (settled_ports). AnySupply.any_decided decides each case; Generate.minimize picks the best.

model/RuleLaw.bend: LAWS.bend `generate` with every argument given.
- generate(m, q, want: Wants(q), fit: FitsData(q)) -> RuleFiles.Best(m, q), by Laws.generate with
  R = (measure, request); P = RuleFiles.Has; query = decide_has; placed = our decoder reads it;
  serves = with some ports and grid it meets Rule.works; w, h = its box; items = its cost;
  seed = the 4x2 file; caps = no file costs more than all sheets together.
- every_request(m, q) -> Best(m, q) | None_has(m, q): for the other requests no seed exists, because no file
  serves them. LAWS.generate says nothing about those; RuleFiles.generate answers Nothing.

From the first task, still true: model/RuleHome.bend best_of_all (search over all designs) and
model/RuleGenerate.bend generate, generate_right, always_served, nothing_idle, nothing_unfit, works_any.
RuleGenerate is now the version of t3/finish-bend-proof (50a880f, merged here), which uses OneAny.one_any.
model/FourAny.bend proves the same claim another way; nothing imports it any more.

## Limits
- Neither generate can be run in practice and neither has been. They don't say which print wins; that is
  still the job of the table and the size limits (Top, RuleTop).
- Not claimed: that a paste of the best file builds every tile in it (Files.Good asks for that). With m = Own
  a skipped tile still counts as area and cost, with m = Built it does not. The rule is judged on what is built.
- Not claimed: that the best file scores the same as RuleGenerate's best design. A design outside the
  format's limits could in principle score better.
- "File" means what BlockFile.decode reads. "Best" is within the model (Law, Blocks, Rule).

## Tested, not proved
explore/search/backlog.py (first task): 20,000 random inlets of 100 ticks each, no counterexample.

## Verdicts seen: `bend FILE --verdict` printed exactly ALL PROOFS CHECK on the final text
model/RuleFiles.bend, model/RuleLaw.bend, tests/model/rulefiles.bend, tests/model/rulelaw.bend, and after
the merge tests/model/rulegenerate.bend. First task: model/RuleHome.bend, model/FourAny.bend,
tests/model/rulehome.bend (unchanged since).
