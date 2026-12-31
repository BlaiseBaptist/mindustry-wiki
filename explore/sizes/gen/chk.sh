export PATH=/opt/tools/bend/bin:/opt/tools/lean-4.34.0-linux/bin:$PATH
cd /home/user/mindustry-wiki; D=/tmp/claude-0/s/022086466667/scratchpad
for f in "$@"; do ( s=$(date +%s); timeout 900 bend model/$f.bend > $D/w/$f.tmp 2>&1; echo "exit $? $(( $(date +%s)-s ))s" >> $D/w/$f.tmp; mv $D/w/$f.tmp $D/w/$f.out ) & done; wait
