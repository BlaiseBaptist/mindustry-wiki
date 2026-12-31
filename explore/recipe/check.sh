. /opt/t/env.sh; cd /home/user/mindustry-wiki; bend $1 --check-only 2>&1 | cut -c1-1000 | head -${2:-40}
