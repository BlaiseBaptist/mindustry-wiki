export PATH=/opt/tools/bend/bin:/opt/tools/lean-4.34.0-linux/bin:$PATH
cd /opt/dev; bend $1 ${2:---check-only} 2>&1 | head -${3:-45}
