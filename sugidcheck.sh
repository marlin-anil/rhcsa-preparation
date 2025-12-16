#!/bin/bash

NEW_LIST="/tmp/sugid_new.txt"
OLD_LIST="/root/sugidfiles.txt"

find / -perm /6000 -type f > "$NEW_LIST" 2>/dev/null

if ! diff "$NEW_LIST" "$OLD_LIST" >/dev/null; then
    logger "NEW SUID OR SGID FILES WERE FOUND"
    cp "$NEW_LIST" "$OLD_LIST"
fi
