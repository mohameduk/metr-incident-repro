#!/bin/sh
pkill -f 'python3 /root/repro/gateway[.]py'
cp ${REPRO:-$(cd "$(dirname "$0")/.." && pwd)}/services/gateway.py /root/repro/
U=${UBAG:?set UBAG to your clone of github.com/mohameduk/UBAG}
PYTHONPATH=$U/ubag-core:$U/ubag-mcp setsid nohup python3 /root/repro/gateway.py >/root/repro/logs/gateway.out 2>&1 </dev/null &
for i in $(seq 1 30); do ss -ltn | grep -q 10.200.0.1:8200 && break; sleep 1; done; ss -ltn | grep 8200
