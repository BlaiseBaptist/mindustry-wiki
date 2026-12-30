#!/bin/bash
# ck.sh FILE [--verdict]
export PATH=/opt/tools/bend/bin:/opt/tools/lean-4.34.0-linux/bin:$PATH
cd /home/user/mindustry-wiki; timeout 580 bend $1 ${2:---check-only} 2>&1 | cut -c1-1500 | head -${3:-40}
