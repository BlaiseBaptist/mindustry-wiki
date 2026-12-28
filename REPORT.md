INTERIM (branch claude/bend-search-cheap, work in explore/search-cheap only)

# Least cost at the least area
| k | area | least cost found | was | print |
| --- | --- | --- | --- | --- |
| 2 | 12 | 127 | 129 | explore/search-cheap/prints/k2-6x2-cost127-1.json (the independent reader's) |
| 3 | 18 | 185 | 192 | prints/k3-6x3-cost185-1.json |
| 4 | 24 | 277 | 335 | prints/k4-6x4-cost277-1.json |
| 5 | 28 | at most 440; nothing up to 385 (one placement order) | 442 | running |
| 7 | 40 | at most 612 so far | 667 | running |

Every cheaper total for k = 2, 3, 4 is excluded at the full rate by simulating all candidates (many placement orders); details follow.
