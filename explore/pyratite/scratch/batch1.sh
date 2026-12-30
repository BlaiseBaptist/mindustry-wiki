cd /root/tools/out
for b in "4 4 3" "8 2 3" "5 4 4" "10 2 4" "6 4 4" "6 4 5" "7 4 5" "7 4 6" "6 5 6" "8 4 6"; do n=$(echo $b | tr ' ' _); /root/tools/find1 find $b --seconds 60 > find_$n.txt 2>&1; done
