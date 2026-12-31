cd /home/user/mindustry-wiki/explore/finder
push() { python3 tools/summary.py; git add results; git commit -qm "Finder tables: $1" && git push -q origin claude/bend2-finder; }
while read kinds limit r k a b; do KINDS=$kinds LIMIT=$limit ./tables.sh $r $k $a $b; push "$r, $k machines"; done <<'L'
hta 150 graphite 1 5 6
hta 150 silicon 1 5 8
hta 150 metaglass 1 5 8
hta 150 pyratite 1 5 8
hta 150 phase 1 5 8
hta 150 graphite 2 9 10
hta 150 silicon 2 9 12
hta 150 metaglass 2 9 12
hta 150 pyratite 2 9 12
hta 150 phase 2 9 12
hta 150 graphite 3 13 16
hta 150 graphite 4 17 20
hta 150 graphite 5 21 24
hta 200 surge 1 10 15
hta 300 silicon 3 13 18
hta 300 metaglass 3 13 18
hta 300 phase 3 13 18
hta 300 graphite 6 25 30
ht 1200 pyratite 3 13 18
ht 1200 surge 2 19 24
ht 900 metaglass 4 19 24
ht 900 phase 4 19 24
ht 900 pyratite 4 19 24
L
echo done > /tmp/claude-0/s/777012463086/scratchpad/batch.done
