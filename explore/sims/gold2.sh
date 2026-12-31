#!/bin/bash
# gold2.sh BIN: compare with the old outputs
S=/tmp/claude-0/s/344460857052/scratchpad
$S/gold.sh $1 $S/new
C='/^I\t/d;/^F\t/s/\t[0-9]*\t[0-9]*$//'
sed -i "$C" $S/new/fuzzcases $S/new/advcase
sed -i 's/^  coal: /  1: /;s/^  sand: /  0: /' $S/new/split
(cd /home/user/mindustry-wiki/tests/fixtures/banks; $1 fuzz --count 300 --ticks 600 | sed "$C" | md5sum > $S/new/fuzz;  $1 fuzz --count 200 --wide --mix --ticks 600 | sed "$C" | md5sum > $S/new/fuzzw)
diff -r $S/gold $S/new && echo SAME AS BEFORE
