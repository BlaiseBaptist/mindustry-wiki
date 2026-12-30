cd /opt/w/lead; cat fam[0-9].bend > /tmp/lf.bend; python3 /opt/w/order.py /tmp/lf.bend; cp /tmp/lf.bend /opt/dev/model/LastFamily.bend; time /opt/w/dck.sh model/LastFamily.bend --check-only ${1:-45}
