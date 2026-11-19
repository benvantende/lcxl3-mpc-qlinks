#!/bin/sh
# LCXL3 Q-Links CHECK - https://github.com/benvantende/lcxl3-mpc-qlinks
# READ-ONLY: changes nothing on the MPC. Reports which mapping is active
# and what its 16 Q-Link slots are set to, and copies that file to the stick.
# Result: folder qlinks-check-DONE-<time> or qlinks-check-FAILED-<time>.
NAME=qlinks-check
#@LIB@
{
  DST="$(active_mapping)"
  echo "Settings file:  $SET"
  echo "Active mapping: $DST"
  if [ -n "$DST" ] && [ -f "$DST" ]; then
    cp "$DST" "$OUT/copy - $(basename "$DST")"
    echo; echo "Q-Link slots (Q-Link 1 first):"; show_qlinks "$DST"
    if show_qlinks "$DST" | grep -q "Mapping_channel=\"$CH\" Mapping_data1=\"$FIRST\" Mapping_control=\"6\""; then
      echo; echo "Looks installed: Q-Link 1 is CC $FIRST on channel $CH, relative."
    elif show_qlinks "$DST" | grep -q "Mapping_channel=\"$CH\" Mapping_data1=\"$FIRST\" Mapping_control=\"5\""; then
      echo; echo "Looks installed: Q-Link 1 is CC $FIRST on channel $CH, absolute (an earlier version of this project). Run the installer again for relative."
    else
      echo; echo "Not installed (or set to something else)."
    fi
    RESULT=DONE
  else
    echo "No active mapping file found."
  fi
  echo; echo "Mapping files:"; ls -la "$(dirname "${DST:-/nvme/MPC Documents/Midi Learn/x}")" 2>&1
} > "$OUT/report.txt" 2>&1
finish
