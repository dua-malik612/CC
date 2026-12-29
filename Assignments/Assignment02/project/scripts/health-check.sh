#!/usr/bin/env bash
# Run on the Nginx instance: ./health-check.sh <web1-ip> <web2-ip> <web3-ip>
log="$HOME/backend-health.log"
[ $# -eq 3 ] || { echo "Usage: $0 ip1 ip2 ip3"; exit 1; }
while true; do
  for ip in "$@"; do
    if curl -fsS --max-time 5 -o /dev/null "http://$ip/"; then
      echo "$(date '+%F %T') OK    $ip" | tee -a "$log"
    else
      echo "$(date '+%F %T') ALERT $ip is DOWN" | tee -a "$log"
    fi
  done
  sleep 30
done
