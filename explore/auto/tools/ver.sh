. /tmp/env.sh
cd /home/user/mindustry-wiki
printf '%s\n' "$@" | xargs -P2 -I{} sh -c 'bend model/{}.bend --verdict > /tmp/v_{}.txt 2>&1'
