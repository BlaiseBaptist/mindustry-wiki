FINISHED: .msch files for every block of B.Block, round trip and totality proved

New: model/BlockFile.bend, tests/model/blockfile.bend, tests/model-blockfile.mjs, model/Law.bend (text as given).
Copied unchanged from 95673f1: model/Blocks.bend, tests/model/blocks.bend. No change to them is needed.
A file holds only the layout. Inlets, their rates and the grid's link are not in it, so `decode` gives B.Layout, not B.Design.

## Signatures (model/BlockFile.bend)
    def Print() -> Data                               # Maybe<&2, B.Layout>
    def decode(input: +List<U32>) -> Print()          # a whole file, version 0 or 1, zlib included
    def encode(l: B.Layout) -> +List<U32>
    def in_range(+l: B.Layout) -> Bool
    def tidy(l: B.Layout) -> Bool
    type Sheet is Data: Sheet{width, height, rows}    # tiles as the file has them, positions signed
    def read_sheet(+old: Bool, input: +List<U32>) -> Maybe<&2, Sheet>
    def settle(p: Sheet) -> B.Layout                  # the least shift that leaves no negative coordinate
    def lift(l: B.Layout) -> Sheet
    def encode_sheet(p: Sheet) -> +List<U32>

## Proved in Bend
    round:            for +l, +ok: Yes(in_range(l)). {decode(encode(l)) == Some{l} : Print()}
    total:            for +input. Answer(decode(input))   # None, or a layout as in decode_range
    decode_range:     for +input, +l, e: {decode(input) == Some{l}}. Yes(S.within(17n, outline(l))) & Yes(tidy(l))
    canonical:        same premises. exs p: Sheet. Yes(sheet_ok(p)) & ({settle(p) == l} & {decode(encode_sheet(p)) == decode(input)})
    canonical_encode: same premises, +ok: Yes(in_range(l)). {decode(encode(l)) == decode(input)}
    round_sheet:      for +p, ok: Yes(sheet_ok(p)). {decode(encode_sheet(p)) == Some{settle(p)}}
    also settle_lift, sheet_write, sheet_raw, encode_bytes (encode gives bytes)
in_range: sides <= 128, <= 16384 tiles, positions < 2^15, targets within 16 signed bits of their tile (for a mass driver
also from its middle), <= 255 links a node; no Void; items only on sorters, inverted sorters and unloaders, `to` only on
bridge, phase conveyor and mass driver, links only on nodes. It does not ask that blocks fit or don't overlap.
`total` covers every list of U32, bytes or not. It speaks of the Bend function; compiled JS can still run out of stack.

## Verdicts seen (`$BEND <file> --verdict`)
model/BlockFile.bend, tests/model/blockfile.bend, model/Law.bend, model/Blocks.bend, tests/model/blocks.bend, model/Msch.bend,
model/Runs.bend: each ALL PROOFS CHECK. No @unsafe, holes or assumed lemmas in the new files.

## Computed ({==}, tests/model/blockfile.bend)
A layout with all 17 blocks and their settings through write_sheet and read_sheet, contentMap cases, layouts out of range.

## Only tested (tests/model-blockfile.mjs, compiled Bend; 12 of 12 pass)
- Every design under tests/fixtures/banks. These are JSON and hold no .msch bytes: gen/blueprint.js writes the files.
- 150 random layouts; every TypeIO type on every block; item ids; contentMap; version 0; offsets; truncated files.
- Against the real v160.9 server jar: it reads what `encode` writes, `decode` reads what it writes (all fixtures and random
  layouts), and 1500 random well-formed files read alike or are refused for a reason below.
  These two tests need Java and vendor/server-release.jar (not in the repo) and are skipped without them.

## Assumed
That the Bend text says what the game does: names, item ids, TypeIO and config handlers are read from the source and
tested as above, not proved. Vanilla content only.

## Gaps
- Refused although the game loads it: a bridge, driver or node with an absolute position (type 1); a configurable block with
  a building (type 12); an unloader set to an item other than coal, sand, silicon (B.Tile can't say it); an item setting
  under an oddly written contentMap; driver corners or targets and version 0 links beyond 16 bits; real blocks not in B.Block.
- A sorter or inverted sorter set to another item is read as unset. That is the same only while no such item passes.
- An unlinked bridge the game exported can hold a far Point2. It is read as Some target that hits nothing, and may shift
  the print. Such a layout still decodes, but is not equal to the one with None.
- Accepted although the game rejects it, as in Schematic.bend: strings that aren't modified UTF-8, a broken contentMap where
  no item needs it, ids that don't exist. By `canonical` this admits no new layout.
