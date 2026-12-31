#!/bin/bash
# chk.sh without the plain variables in the context of an error
C=${C---check-only} W=${W:-1800} N=${N:-200} bash "$(dirname "$0")/chk.sh" "$@" | grep -v "^- [a-z][a-z]\?[0-9]* *: "
