export PATH=/opt/tools/bend/bin:/opt/tools/lean-4.34.0-linux/bin:$PATH; cd /home/user/mindustry-wiki; D=/tmp/claude-0/s/022086466667/scratchpad
for f in "$@"; do echo "$f $(timeout 1500 bend model/$f.bend --verdict 2>&1 | tail -3 | tr '\n' ' ' | cut -c1-300)" >> $D/verdicts.txt; done
