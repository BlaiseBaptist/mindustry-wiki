# The prints for six smelters in the real game

RunPrint.java and run.sh are unchanged copies from t3/finish-bend-proof (explore/game-runs, 9bb3662). They need
vendor/server-release.jar, which is not in the repository. They were run on the
user's side with v160.9; the results are in REPORT.md. The command:

    sh explore/six/game/run.sh explore/six/game/six-7x5.json explore/six/game/table-six-7x5.json explore/six/game/table-six-low-8x4.json

That runs each print at full and half rate, with exact and plenty supply, tiles placed as listed, reversed and in three random orders.
six-7x5: SixPrint.six(). table-six-7x5: Table.six(), up to 9 a second. table-six-low-8x4: Table.six_low(), up to 7.95.
