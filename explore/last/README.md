# Four needed smelters in 11 x 2

    ORDERS=24 .../strips-leak sk.txt 0 1 > leak.txt        # the candidates: explore/strips/README.md of claude/bend-strips
    BEND=.../bend python3 cases.py leak.txt 0 382 out      # Last.refuted on candidates 0 to 381, compiled; 2 to 4 minutes for all four parts at once
    BEND=.../bend python3 cases.py leak.txt 0 382 out A    # the same with shuffled tiles, mirrored or turned; A is the seed
    BEND=.../bend python3 mutants.py leak.txt 250 m1 out   # random changes of candidates; seeds with r: random designs
    BEND=.../bend good.bend -o good && ./good              # prints that work must be let through: [0n, 0n]
    BEND=.../bend python3 explore/last/tests.py leak.txt   # from the top: writes tests/model/last.bend and last_run.bend

`gen/` holds the scripts that wrote model/LastFrame.bend and model/Last.bend. They expect their files in /opt/w and the
Strips.bend of claude/bend-strips in /opt/old/strips/model. The Bend files are the source now; edit those.

Later additions:

    BEND=.../bend python3 trails.py leak.txt 0 60 trails.txt SEED     # the trail of each candidate in a shuffled order, or none
    BEND=.../bend python3 family_tests.py leak.txt trails.txt SEED 0 1   # writes tests/model/last_family1 and 2
    BEND=.../bend python3 wide_print.py [SEED]                        # a print in a larger box with a listed drawing that runs, against Flow.Last

gen/trail holds the sources of model/LastWay, LastTick, LastStart and LastFamily and the scripts that put them together.
