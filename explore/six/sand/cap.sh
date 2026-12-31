# cap.sh ID CAP KA KO "SET": constants of the other lines, written to ../back/KF-ID
L="e ab abd cf cef abde abcdef a b c ac bc ce ae be ace bce d f ad bd"; F="- abc abcdef abcde abcdf abcef abcd abce abcf ab a b c ac bc"
timeout 118 env MOD=${MOD:-sets13} NP=1 NAME="cap$2 KA=$3 KO=$4" CAP=$2 KA=$3 KO=$4 ASSUME=1 TOP=5000 LIM=88 MORE="$L" FUL="$F" SET="ce=0 $5" python3 lfp3.py A O > r/E$1 2>&1; sed -n 2p r/E$1 | tr ' ' '\n' | grep : > ../back/KF-$1
