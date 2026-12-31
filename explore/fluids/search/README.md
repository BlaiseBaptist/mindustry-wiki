# The search

    cargo build --release
    target/release/fluids scan coal 3 12 20 DIR    every box of 12 to 20 tiles, smallest first, until one has a print
    target/release/fluids box coal 3 6 3 DIR       one box, the cheapest print in it

For every way to put the n machines (mirrored and turned ones once), it lists all nets that bring the item, bring the liquid or take the product: every
tree of belts and pipes from the edge to all machines, cheapest first. Then it joins nets that share no tile (two liquid junctions may cross), puts a power
node, or two joined ones, on what is left, and runs the cheapest in explore/sim2 with steady and uneven supply. Without `SLACK`, "none" means that
nothing of what is listed below fits the box.

**In it**: conveyors, titanium conveyors, junctions, bridge conveyors, routers, unloaders between two machines; conduits, pulse conduits, liquid routers, liquid
junctions, bridge conduits; small power nodes. Phase conveyors and phase conduits where a bridge doesn't reach or is too slow; with `FAR=1` everywhere.

**Not in it**: liquid containers and tanks, distributors, item junctions inside a net of bridges, sorters and gates, plastanium conveyors, mass drivers, plated
conduits, armored conveyors, large power nodes (they cover 4 tiles where the small one takes 1, so they can't make a print smaller), two nets for one
item, a machine that hands its product on through another one, and belts that go a longer way than they must (the shorter net is in the list).

Settings (environment): `THREADS`; `MOST`, `KEEP` how many nets and prints are kept; `SLACK=n` looks only at joints up to n tiles over the least, which is quick but
**not complete**: its "none" proves nothing. `AT="0,0 3,0"` looks at one place for the machines only; its "none" says nothing about the box. `DEBUG=1` says more. `../batch.sh` runs several scans, `../test.sh` tests the prints.
