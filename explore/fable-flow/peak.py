#!/usr/bin/env python3
"""peak.py BEND TIMING CASES.jsonl [LIMIT] : the most bits a state takes in each random site, against its room."""
import json, os, subprocess, sys
sys.path.insert(0, 'explore/fable-flow')
import fixture, fuzz
bend, timing, path = sys.argv[1:4]
limit = int(sys.argv[4]) if len(sys.argv) > 4 else 10**9
gen = 'explore/fable-flow/gen_peak.bend'
worst = (0, 0, 0)
n = 0
for line in list(open(path))[:limit]:
    c = json.loads(line)
    ticks = len(c['holds']) - 1
    luck = fixture.luck(c['near'])
    prog = fixture.HEAD + fuzz.site(c) + f'''
def used(x: B.Live) -> Nat:
  M.blen(B.state_bits(B.live_state(x)))

def peak(n: Nat, +x: B.Live, top: Nat) -> Nat:
  match n:
    case 0n:
      Nat.max(top, used(x))
    case 1n+p:
      peak(p, B.step(x), Nat.max(top, used(x)))

def start() -> B.Live:
  B.Live{{B.plant_of(fx(), M.{timing}{{}}, {luck}), B.start(fx(), {luck}, False{{}})}}

def main() -> IO(Unit):
  IO.print(Nat.show(peak({ticks}n, start(), 0n)) ++ " " ++ Nat.show(B.room(B.live_plant(start()))) ++ " " ++
    Nat.show(M.ones(B.calm({ticks}n, start()))))
'''
    open(gen, 'w').write(prog)
    out = subprocess.run([bend, gen], capture_output=True, text=True).stdout.strip().split('\n')[0].split()
    try:
        used, room, calm = map(int, out)
    except ValueError:
        print('FAILED seed', c['seed'], out[:5]); continue
    n += 1
    if calm != 1:
        print('NOT CALM seed', c['seed'], used, room)
    if used * worst[1] >= worst[0] * room or worst[1] == 0:
        worst = (used, room, c['seed'])
os.remove(gen)
print(f'{n} sites; fullest: {worst[0]} of {worst[1]} bits (seed {worst[2]})')
