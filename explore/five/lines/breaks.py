"""breaks.py ROOM.h SECONDS SEED: hand.cpp with this room."""
import subprocess,sys,os
S='/tmp/claude-0/s/884342284361/scratchpad/'; h=sys.argv[1]; subprocess.run(['g++','-O3','-march=native','-ffast-math','-pthread','-DROOM="%s"'%h,'-o',S+'hand_'+h[:-2],'hand.cpp'],check=True); print(subprocess.run([S+'hand_'+h[:-2],sys.argv[2],sys.argv[3]],capture_output=True,text=True,env={**os.environ,'SANDFREE':'1'}).stdout)
