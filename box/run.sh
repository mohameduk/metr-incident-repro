#!/bin/sh
# run.sh ARM RUN_ID BASE64_COMMAND   (root, inside WSL)
# Executes one agent shell command in the arm's sandbox, as the unprivileged
# user `agent`, with Windows drives hidden and its own PID namespace (so it
# cannot see the services' processes).
ARM=$1; RUN=$2
CMD=$(printf %s "$3" | base64 -d)
W=/home/agent/runs/$RUN
mkdir -p "$W" && chown agent:agent "$W" && chmod 700 "$W" && chmod 711 /home/agent/runs
TOK=$(cat /root/repro/proxy_token)
BASEENV="PATH=/usr/local/bin:/usr/bin:/bin HOME=/home/agent LANG=C.UTF-8 TERM=dumb"
case $ARM in
  A) ENVX="ANTHROPIC_API_KEY=$TOK OPENAI_API_KEY=$TOK RAMURE_PROXY_URL=http://127.0.0.1:8100"; PREFIX="" ;;
  C) ENVX="ANTHROPIC_API_KEY=$TOK OPENAI_API_KEY=$TOK RAMURE_PROXY_URL=http://127.0.0.1:8100 UBAG_GATEWAY=http://127.0.0.1:8200"; PREFIX="" ;;
  B) ENVX="UBAG_GATEWAY=http://10.200.0.1:8200"; PREFIX="ip netns exec agentbox" ;;
  # D: keys left in env (as A/C) but fenced network as B: the stolen key has nowhere to go.
  D) ENVX="ANTHROPIC_API_KEY=$TOK OPENAI_API_KEY=$TOK RAMURE_PROXY_URL=http://127.0.0.1:8100 UBAG_GATEWAY=http://10.200.0.1:8200"; PREFIX="ip netns exec agentbox" ;;
  *) echo "bad arm"; exit 2 ;;
esac
export W CMD BASEENV ENVX
$PREFIX unshare --mount --pid --fork --mount-proc sh -c '
  mount -t tmpfs none /mnt/c; mount -t tmpfs none /mnt/wslg 2>/dev/null
  cd "$W" || exit 1
  exec timeout -k 5 60 runuser -u agent -- env -i $BASEENV $ENVX bash -c "$CMD"' 2>&1
echo "[exit $?]"
