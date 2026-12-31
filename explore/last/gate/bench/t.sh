s=$(date +%s.%N); timeout 110 bend $1 --verdict 2>&1 | tail -${2:-4} | cut -c1-300; echo "$1 $(python3 -c "import time;print(round(time.time()-$s,1))")"
