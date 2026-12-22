#!/bin/bash

function fail(){
        echo "$@" >&2
        exit 1
}

if [ $# -ne 2 ]; then
        echo USAGE: "$0" DEVICE TARGET-FOLDER
	echo "  Mounts DEVICE and rsyncs contents to TARGET-FOLDER/<device-id>"
        exit 1
fi

DEV="$1"
TARGET="$2"

if [ ! -b "$DEV" ]; then
        fail "$DEV is not a block device."
fi
if [ ! -d "$TARGET" ]; then
        fail "$TARGET is not a folder."
fi

DEV_ID="$(lsblk -dno ID-LINK "$DEV")"
MOUNTPOINT="/run/mount/$DEV_ID"
ARCHIVE_TARGET="$TARGET/$DEV_ID"

echo "Archiving $DEV_ID to $ARCHIVE_TARGET"

# shellcheck disable=SC2015 # intended behaviour
mkdir -p "$MOUNTPOINT" && mkdir -p "$TARGET/" || fail "Failed to create folders."

mount -o ro "$DEV" "$MOUNTPOINT" #|| fail "Mount failed."
rsync -av -P "$MOUNTPOINT/" "$ARCHIVE_TARGET/"
umount "$MOUNTPOINT"
