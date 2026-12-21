#!/bin/bash
destination_ip="$1"

if [ -z "$destination_ip" ]; then
	echo Usage: "$0" DESTINATION >&2
	exit 1
fi

# Set initial packet size
packet_size=1200
echo "Using initial packet size $packet_size" >&2

# Loop to find the maximum MTU size
while true; do
  if ! ping -M "do" -c 1 -s $packet_size "$destination_ip" &> /dev/null; then
    echo "$((packet_size + 28 - 2))"
    break
  fi
  packet_size=$((packet_size + 2))
done

