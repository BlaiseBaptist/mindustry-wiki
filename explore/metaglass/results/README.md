Output of the searches (computed, not proved). co/: cheaper prints than the ones kept; six/: prints for six kilns.
`log` in each folder has the arguments, the exit code (0: gone through, none left; 124: stopped by the time limit) and the time.
A run that isn't in the log was still going when this was copied, so its file is partial.
Finds can cost more than the search's cap: explore/metaglass/cost.py gives the true cost.

- adversary.txt, lumps.txt: all prints of tests/fixtures/banks/metaglass. game.txt: the real game, and k6 with drifting supply.
- `split` on k4-6x4 and k4-6x4-fast was killed for want of memory after 40 million states; it had found nothing until then.
