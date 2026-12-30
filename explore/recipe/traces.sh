. /opt/t/env.sh; export MINDUSTRY_VENDOR=/opt/t/vendor; cd /home/user/mindustry-wiki
node --test tests/gen-traces.mjs 2>&1 | grep -v JAVA | cut -c1-1200
