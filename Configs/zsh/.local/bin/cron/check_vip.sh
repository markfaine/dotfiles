#!/usr/bin/env bash
# Check if the IP is assigned to any interface
if ip addr show | grep -q "$VIP"; then
  # Success: This node is the VIP_MAIN. Push to Kuma.
  /usr/local/bin/send-ntfy.sh --topic "vip" --message "$(hostname) lost VIP"
fi
