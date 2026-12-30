export CAPA=9.1
FAR=1 ./netf 8 5 7 300 40 blu3as > f1-8x5.txt
FAR=1 ./netf 10 4 7 400 40 blu3as > f1-10x4.txt
FAR=2 ./netf 8 5 7 400 40 blu3as > f2-8x5.txt
FAR=2 ./netf 10 4 7 500 40 blu3as > f2-10x4.txt
./netr 11 4 7 1500 40 bl > p-11x4.txt
./netr 9 5 7 2400 40 bl > p-9x5.txt
