#!/bin/bash
# chk.sh without the plain variables in the context of an error
C=${C---check-only} W=${W:-1800} N=${N:-200} bash "$(dirname "$0")/chk.sh" "$@" | grep -v '^- [a-z0-9]* *: \(Nat\|U32\|Bool\|G\.\|B\.\|List\|M\.T\|Pa\.K\)'
