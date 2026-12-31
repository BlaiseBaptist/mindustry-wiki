# All checks of the sand invariant of two(), about three minutes. Run in this folder; programs and tables go to $OUT.
set -e
OUT=${OUT:-/tmp/seven-sand}; mkdir -p $OUT; HERE=$PWD
python3 check.py
g++ -O2 -DSTALL=1 -DGM=9 -DLO=19 -DNDIR=3 -DNCC=27 "-DCEX=(la*3+ld)*3+(pa-pd>=30?2:pd-pa>=30?0:1)" -o $OUT/ad sources_ad.cpp
g++ -O2 -DX0=345 -DLCC=4 -DNDIR=10 -o $OUT/be sources_be.cpp
g++ -O2 -o $OUT/runs runs.cpp
python3 - > $OUT/z_tables.txt <<'P'
import inv,zeta
for n,z in (('1',zeta.z1),('2',zeta.z2),('N',inv.zN)):
  for s,v in z.items(): print(n,*s,v)
P
cd $OUT; ./ad; ./be; ./runs 1 60; ./runs 2 60 x
