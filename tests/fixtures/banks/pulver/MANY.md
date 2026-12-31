# Sand from scrap: five pulverizers and more

The prints for one to four are in README.md. Score: width x height x copies x 1.2^(copies - 1). "Calculator" is explore/baseline/BASELINE.md.

| pulverizers | sand/s | print | tiles | cost | calculator: tiles (score) | calculator: cost |
| --- | --- | --- | --- | --- | --- | --- |
| 5 | 7.5 | k5-4x3 | 12 | 301 | 36 | 769 |
| 6 | 9 | k6-4x3 (also k6-6x2, cost 408) | 12 | 402 | 35 | 897 |
| 7 | 10.5 | k7-7x2 | 14 | 467 | 36 (43.2) | 512 |
| 8 | 12 | k8-4x4 | 16 | 548 | 36 (43.2) | 512 |
| 9 | 13.5 | k9-6x3 | 18 | 609 | 54 (77.76) | 603 |
| 10 | 15 | k10-5x4 | 20 | 667 | 54 (77.76) | 768 |
| 11 | 16.5 | k11-7x3 | 21 | 774 | 54 (77.76) | 768 |
| 12 | 18 | k12-8x3 | 24 | 829 | 54 (77.76) | 768 |

How they were found and tested: explore/pulver/many.

## Copies: several small prints or one large one?

One large print wins at every count it can hold. A second copy costs a factor 2.4 in tiles, and no print for 2k machines is 2.4 times as
large as the one for k. So copies only pay where our largest print (12 pulverizers so far) ends. Then it is the fewest copies that do, each as
small as the share allows. The calculator goes to copies from 7 pulverizers on. Its rate field takes any number, so the table goes by the number of pulverizers a rate
needs; sand/s is the most that number makes. Written by explore/pulver/many/plans.py.

| pulverizers | sand/s up to | ours: copies x machines | tiles each | score | cost | calculator: copies | score | cost | score, ours to theirs |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 1.5 | 1 x 1 | 3 | 3 | 67 | 1 | 4 | 65 | 75% |
| 2 | 3 | 1 x 2 | 4 | 4 | 122 | 1 | 14 | 365 | 29% |
| 3 | 4.5 | 1 x 3 | 7 | 7 | 233 | 1 | 18 | 201 | 39% |
| 4 | 6 | 1 x 4 | 8 | 8 | 242 | 1 | 18 | 256 | 44% |
| 5 | 7.5 | 1 x 5 | 12 | 12 | 301 | 1 | 36 | 769 | 33% |
| 6 | 9 | 1 x 6 | 12 | 12 | 402 | 1 | 35 | 897 | 34% |
| 7 | 10.5 | 1 x 7 | 14 | 14 | 467 | 2 | 43.2 | 512 | 32% |
| 8 | 12 | 1 x 8 | 16 | 16 | 548 | 2 | 43.2 | 512 | 37% |
| 9 | 13.5 | 1 x 9 | 18 | 18 | 609 | 3 | 77.76 | 603 | 23% |
| 10 | 15 | 1 x 10 | 20 | 20 | 667 | 3 | 77.76 | 768 | 26% |
| 11 | 16.5 | 1 x 11 | 21 | 21 | 774 | 3 | 77.76 | 768 | 27% |
| 12 | 18 | 1 x 12 | 24 | 24 | 829 | 3 | 77.76 | 768 | 31% |
| 13 to 14 | 21 | 2 x 7 | 14 | 33.6 | 934 | 4 | 124.42 | 1024 | 27% |
| 15 to 16 | 24 | 2 x 8 | 16 | 38.4 | 1096 | 4 | 124.42 | 1024 | 31% |
| 17 | 25.5 | 2 x 9 | 18 | 43.2 | 1218 | 1 | 84 | 1729 | 51% |
| 18 | 27 | 2 x 9 | 18 | 43.2 | 1218 | 1 | 84 | 1787 | 51% |
| 19 | 28.5 | 2 x 10 | 20 | 48 | 1334 | 5 | 186.62 | 1280 | 26% |
| 20 | 30 | 2 x 10 | 20 | 48 | 1334 | 1 | 96 | 1941 | 50% |
| 21 to 22 | 33 | 2 x 11 | 21 | 50.4 | 1548 | 6 | 268.74 | 1536 | 19% |
| 23 to 24 | 36 | 2 x 12 | 24 | 57.6 | 1658 | 6 | 268.74 | 1536 | 21% |
| 25 | 37.5 | 3 x 9 | 18 | 77.76 | 1827 | 2 | 158.4 | 2756 | 49% |
| 26 to 27 | 40.5 | 3 x 9 | 18 | 77.76 | 1827 | 4 | 290.3 | 2632 | 27% |
| 28 | 42 | 3 x 10 | 20 | 86.4 | 2001 | 4 | 290.3 | 2632 | 30% |
| 29 to 30 | 45 | 3 x 10 | 20 | 86.4 | 2001 | 2 | 187.2 | 3016 | 46% |
| 31 to 32 | 48 | 3 x 11 | 21 | 90.72 | 2322 | 2 | 187.2 | 3196 | 48% |
| 33 | 49.5 | 3 x 11 | 21 | 90.72 | 2322 | 3 | 259.2 | 3471 | 35% |
| 34 to 36 | 54 | 3 x 12 | 24 | 103.68 | 2487 | 3 | 259.2 | 3765 | 40% |
| 37 to 38 | 57 | 4 x 10 | 20 | 138.24 | 2668 | 5 | 435.46 | 4480 | 32% |
| 39 to 40 | 60 | 4 x 10 | 20 | 138.24 | 2668 | 2 | 230.4 | 3882 | 60% |
| 41 to 42 | 63 | 4 x 11 | 21 | 145.15 | 3096 | 4 | 414.72 | 4628 | 35% |
| 43 to 44 | 66 | 4 x 11 | 21 | 145.15 | 3096 | 3 | 336.96 | 4524 | 43% |
| 45 | 67.5 | 4 x 12 | 24 | 165.89 | 3316 | 3 | 336.96 | 4524 | 49% |
| 46 to 48 | 72 | 4 x 12 | 24 | 165.89 | 3316 | 3 | 336.96 | 4794 | 49% |
| 49 | 73.5 | 5 x 10 | 20 | 207.36 | 3335 | 7 | 877.88 | 4606 | 24% |
| 50 | 75 | 5 x 10 | 20 | 207.36 | 3335 | 7 | 877.88 | 5012 | 24% |
