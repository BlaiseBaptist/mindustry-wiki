cd /home/user/mindustry-wiki
O=/tmp/claude-0/s/432977924524/scratchpad/o; timeout ${3:-110} /opt/t/bend/bin/bend model/$1.bend --verdict > $O.$1 2>&1; grep -v "^- [a-z0-9_]* *: [^{]" $O.$1 | cut -c1-${2:-700} | head -40
