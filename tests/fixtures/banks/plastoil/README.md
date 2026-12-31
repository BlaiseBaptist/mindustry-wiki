# Plastanium with its own oil

Titanium and spore pods come in, plastanium goes out; a spore press hands its oil to the compressor beside it.

| compressors + presses | print | tiles | cost | plastanium a second | smaller ones | calculator now (tiles, score, cost) |
| ---: | --- | ---: | ---: | ---: | --- | --- |
| 1 + 1 | k1-4x3 | 12 | 411 | 1 | proof under way | the same print (12, 12, 411) |

    S N T O     S, T  conveyors down: spore pods, titanium (both from the north)
    P P C C     O  conveyor out to the east, N  small power node
    P P C C     P  spore press, C  plastanium compressor

- **One press is enough.** A plastanium takes 15 oil, a pod gives 6: 2.5 pods a second for full speed, and a press can do 3. It would feed 1.2 compressors.
- **No smaller print at a lower rate.** Any rate over zero takes both machines, and those two already set the size: with 10 tiles (5x2) what is left
  is one column of two tiles, one of them the node.
- **Calculator:** `plastanium=1&use.oil=spore-press&p=serpulo&raw=spore-pod,titanium`. For 1.2 a second it takes two copies. The 22x6 of
  explore/baseline (132 tiles, cost 2561) is for the chain that also grows its spore pods.

## Tested

- Real game (explore/plast/game.sh): 55 cases of 7200 ticks, exact and too much supply, lumps, three building orders; the same in every tick.
- explore/plast/test.sh with 2.51 and 2.55 pods a second: supply that tries to break it, lumps with long pauses, each inlet by itself, tiles as placed,
  reversed and in 62 random orders, both timings: no failure. After tick 6000 the compressor loses no tick.
- With exactly 2.5 pods a second `adversary` and `lumps` count 5 of 120 ticks as lost, though the print makes 2 plastanium in those 120: the tank is at the
  bottom, and rounding in the game's floats makes a tick worth a hair less than a whole one. explore/recipe/gifts, which counts crafts, finds it 0.000 crafts
  behind after 160,000 ticks (8 runs) and after every pause.
- `orders` says "not full speed" for nominal timing: it counts the press, which is idle one tick in six by design. The compressor's idle ticks are 0.
- Only one order of neighbours makes a difference here, and it is the one tested: each machine has one block it can give to.
