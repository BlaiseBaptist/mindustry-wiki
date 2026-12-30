cd /home/user/mindustry-wiki/model; . /opt/tools/env.sh
python3 ../explore/floor/src/expand.py ../explore/floor/src/$1.src $1.bend; bend $1.bend --check-only 2>&1 | head -${2:-30} | cut -c1-900
