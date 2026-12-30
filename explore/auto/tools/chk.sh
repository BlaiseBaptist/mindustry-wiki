. /tmp/env.sh
cd /home/user/mindustry-wiki
bend model/$1.bend --check-only 2>&1 | tail -${2:-40} | cut -c1-420
