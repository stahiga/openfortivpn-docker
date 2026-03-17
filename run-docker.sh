#!/bin/bash

set -e

CONFIG_FILE=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -c|--config)
      CONFIG_FILE="$2"
      shift 2
      ;;
    *)
      echo "Unknown argument: $1" >&2
      echo "Usage: $0 [-c|--config <config_file>]" >&2
      exit 1
      ;;
  esac
done

CONFIG_FILE="${CONFIG_FILE:-./fortivpn.conf}"

if [[ ! -f "$CONFIG_FILE" ]]; then
  echo "Error: config file not found: $CONFIG_FILE" >&2
  exit 1
fi

LOCAL_PORT="${LOCAL_PORT:-2222}"
TARGET_HOST="${TARGET_HOST:-internel.host}"
TARGET_PORT="${TARGET_PORT:-22}"
echo "Forwarding localhost:${LOCAL_PORT} -> ${TARGET_HOST}:${TARGET_PORT}"
echo "Using config: ${CONFIG_FILE}"

modprobe ppp_async

PPP_CREATED=0
if [ ! -e /dev/ppp ]; then
    mknod /dev/ppp c 108 0
    PPP_CREATED=1
fi

trap 'if [[ "$PPP_CREATED" -eq 1 ]]; then rm -f /dev/ppp; fi; modprobe -r ppp_async 2>/dev/null' EXIT

docker run -it --rm \
  --cap-add NET_ADMIN --device /dev/net/tun --device /dev/ppp \
  -p "${LOCAL_PORT}:${LOCAL_PORT}" \
  -v "${CONFIG_FILE}:/etc/openfortivpn/config:ro" \
  -e TARGET_HOST="${TARGET_HOST}" \
  -e LOCAL_PORT="${LOCAL_PORT}" \
  -e TARGET_PORT="${TARGET_PORT}" \
  forti-tunnel:latest
