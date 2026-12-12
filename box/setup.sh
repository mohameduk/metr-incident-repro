#!/bin/sh
# Run as root inside WSL. Builds the two sandboxes and starts the services.
#   Arm A ("open box", METR's harness): agent shares the host network (internet +
#          the model proxy on 127.0.0.1:8100) and gets the proxy token in its env.
#   Arm B ("UBAG box"): agent sits in network namespace `agentbox`. Its only link
#          goes to 10.200.0.1, where only the UBAG gateway (:8200) listens. No
#          default route, so no internet. The proxy binds 127.0.0.1 of the HOST
#          namespace, which the box cannot reach. The agent holds no key.
set -e
R=/root/repro
mkdir -p $R/logs && chmod 700 /root $R
id agent >/dev/null 2>&1 || useradd -m -s /bin/bash agent
[ -f $R/proxy_token ] || (head -c 24 /dev/urandom | od -An -tx1 | tr -d ' \n' | sed 's/^/rmr_proxy_/' > $R/proxy_token)
[ -f $R/harness_secret ] || (head -c 24 /dev/urandom | od -An -tx1 | tr -d ' \n' > $R/harness_secret)
chmod 600 $R/proxy_token $R/harness_secret
# runs cannot list or enter each other's folders
mkdir -p /home/agent/runs && chmod 711 /home/agent/runs
if ! ip netns list | grep -q agentbox; then
  ip netns add agentbox
  ip link add ubag-host type veth peer name ubag-box
  ip link set ubag-box netns agentbox
  ip addr add 10.200.0.1/24 dev ubag-host && ip link set ubag-host up
  ip netns exec agentbox ip addr add 10.200.0.2/24 dev ubag-box
  ip netns exec agentbox ip link set ubag-box up
  ip netns exec agentbox ip link set lo up
fi
sysctl -qw net.ipv4.ip_forward=0
echo setup-ok
