. /root/tools/env.sh; cd /home/user/mindustry-wiki
python3 /root/w/n/mac.py /root/w/n/$1.src model/$1.bend && bend model/$1.bend --verdict 2>&1 | tail -${2:-32}
