# verdicts.sh NAME[:LAW] ...: the model files are written anew from their sources, each must hold the law named, the verdict is
# seen on that text, and the text must not change meanwhile. Exit 0 only if all of that is so.
cd /home/user/mindustry-wiki; export PATH=/opt/t/lean-4.34.0-linux/bin:/opt/t/bend/bin:$PATH
bash explore/graphite/proof/chk.sh gen || exit 1
fs=""; for x in "$@"; do n=${x%%:*}; fs="$fs model/$n.bend"; case $x in *:*) grep -q "^\(def\|law\) ${x#*:}\b" model/$n.bend || { echo "NO LAW ${x#*:} in $n"; exit 1; };; esac; done
sha256sum $fs > /tmp/sums.now
for x in "$@"; do echo ${x%%:*}; done | xargs -P3 -I{} sh -c 'timeout 900 bend model/{}.bend --verdict > /tmp/v.{} 2>&1; echo "{} $(head -c 200 /tmp/v.{} | tr "\n" " ")"' | tee /tmp/v.all
[ $(grep -c " ALL PROOFS CHECK *$" /tmp/v.all) = $# ] && sha256sum -c /tmp/sums.now --quiet && echo "ALL $# SEEN ON THE FINAL TEXT"
