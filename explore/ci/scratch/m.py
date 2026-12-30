import sys,subprocess,time,os
# m.py label cmd... : wall, cpu, peak memory of the whole tree
lab=sys.argv[1];t=time.time()
p=subprocess.Popen(sys.argv[2:],stdout=open(f'{os.path.dirname(__file__)}/out.{lab}','w'),stderr=subprocess.STDOUT)
_,st,ru=os.wait4(p.pid,0)
open(f'{os.path.dirname(__file__)}/times.txt','a').write(f'{lab}\tst={st}\twall={time.time()-t:.1f}\tcpu={ru.ru_utime+ru.ru_stime:.1f}\tpeakMB={ru.ru_maxrss//1024}\n')
