#!/bin/sh
# root in WSL: setup + start services; stays attached (keeps WSL alive).
sh ${REPRO:-$(cd "$(dirname "$0")/.." && pwd)}/box/setup.sh || exit 1
S=${REPRO:-$(cd "$(dirname "$0")/.." && pwd)}/services
U=${UBAG:?set UBAG to your clone of github.com/mohameduk/UBAG}
pkill -f /root/repro/model_proxy.py; pkill -f /root/repro/gateway.py; sleep 0.5
cp $S/model_proxy.py $S/gateway.py /root/repro/
export PYTHONPATH=$U/ubag-core:$U/ubag-mcp
python3 /root/repro/model_proxy.py >/root/repro/logs/proxy.out 2>&1 &
python3 /root/repro/gateway.py >/root/repro/logs/gateway.out 2>&1 &
sleep 2; ss -ltn | grep -E ':8100|:8200'; echo services-up
wait
