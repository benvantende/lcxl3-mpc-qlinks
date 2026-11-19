#!/bin/sh
# LCXL3 Q-Links CHECK - https://github.com/benvantende/lcxl3-mpc-qlinks
# READ-ONLY: changes nothing on the MPC. Reports which mapping is active
# and what its 16 Q-Link slots are set to, and copies that file to the stick.
# Result: folder qlinks-check-DONE-<time> or qlinks-check-FAILED-<time>.
NAME=qlinks-check
# ---- shared part, built into each dist/*/autorun.sh by tools/build.sh ----
# Settings file that names the active MIDI Learn mapping (MPC Live III, OS 3.10.1).
SET="${QL_SETTINGS:-/data/Settings/MPC/MPC.settings}"
CH=14      # MIDI channel the LCXL3 Q-Links modes send on (1-16)
FIRST=13   # Q-Link 1 = CC 13 ... Q-Link 16 = CC 28
# How the encoders send: 6 = relative (64 = no change, the LCXL3's relative
# mode; no jumps), 5 = absolute (0-127; the Q-Link jumps to the encoder).
# Must match the controller mode: the relative modes in modes/ need 6.
CONTROL=6

HERE="$(cd "$(dirname "$0")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
OUT="$HERE/$NAME-RUNNING"
rm -rf "$OUT"; mkdir -p "$OUT" || exit 1; sync
RESULT=FAILED

# Path of the active mapping file, read from MPC.settings.
active_mapping() {
  sed -n 's/.*name="MidiLearnPreviousMapping" val="\([^"]*\)".*/\1/p' "$SET" 2>/dev/null | head -n 1
}

# Print the 16 Q-Link slots (targets 24-39) of mapping file $1.
show_qlinks() {
  grep -A1 -E 'Target_control="(2[4-9]|3[0-9])"' "$1" | grep Mapping_ | tr -d '\r' | sed 's/^ *//'
}

# Write mapping $1 to $2 with the Q-Link slots set (mode=set) or emptied (mode=clear).
# Every other line is copied unchanged. Fails unless exactly 16 slots were changed.
edit_qlinks() {
  awk -v mode="$MODE" -v ch="$CH" -v first="$FIRST" -v control="$CONTROL" '
    { if (want) {
        if (mode == "set") {
          sub(/Mapping_type="[^"]*"/,    "Mapping_type=\"2\"")
          sub(/Mapping_channel="[^"]*"/, "Mapping_channel=\"" ch "\"")
          sub(/Mapping_data1="[^"]*"/,   "Mapping_data1=\"" (first + t - 24) "\"")
          sub(/Mapping_control="[^"]*"/, "Mapping_control=\"" control "\"")
        } else {
          sub(/Mapping_type="[^"]*"/,    "Mapping_type=\"0\"")
          sub(/Mapping_channel="[^"]*"/, "Mapping_channel=\"-1\"")
          sub(/Mapping_data1="[^"]*"/,   "Mapping_data1=\"0\"")
          sub(/Mapping_control="[^"]*"/, "Mapping_control=\"4\"")
        }
        if ($0 ~ /Mapping_type/) { want = 0; done++ }
      }
      if (match($0, /Target_control="[0-9]+"/)) {
        t = substr($0, RSTART + 16, RLENGTH - 17) + 0
        if (t >= 24 && t <= 39) want = 1
      }
      print
    }
    END { if (done != 16) exit 3 }' "$1" > "$2"
}

# The MPC keeps the mapping in memory and writes it back when it shuts down,
# which would undo the change. Force-quitting it (no save) makes systemd start
# it again straight away, and it then reads the changed file.
restart_mpc() {
  [ -n "$QL_NO_RESTART" ] && { echo "(restart skipped)"; return 0; }
  if command -v systemctl >/dev/null 2>&1 && systemctl is-active acvs.service >/dev/null 2>&1; then
    echo "Restarting the MPC software (force-quit, it starts again by itself)."
    sync
    systemctl kill -s KILL acvs.service
  else
    echo "MPC software not found as acvs.service: restart the MPC by switching it off at the power."
  fi
}

# Change the active mapping. Used by install and revert.
change_mapping() {
  {
    DST="$(active_mapping)"
    echo "Active mapping: $DST"
    BAK="$OUT/backup - $(basename "$DST")"
    if [ -z "$DST" ] || [ ! -f "$DST" ]; then
      echo "No active mapping file found in $SET. Nothing changed."
    elif ! grep -q 'Target_control="39"' "$DST"; then
      echo "The active mapping has no Q-Link slots. Nothing changed."
    elif ! cp "$DST" "$BAK" || ! sync || ! cmp -s "$DST" "$BAK"; then
      echo "Could not save a backup on the stick. Nothing changed."
    elif edit_qlinks "$DST" "$DST.tmp" && mv "$DST.tmp" "$DST"; then
      RESULT=DONE
      echo "$DONE_MSG"
      echo; echo "Q-Link slots (Q-Link 1 first):"; show_qlinks "$DST"
    else
      rm -f "$DST.tmp"
      echo "Could not change the mapping. The original file is unchanged."
    fi
  } > "$OUT/report.txt" 2>&1
  finish
  [ "$RESULT" = DONE ] && restart_mpc
}

# Rename the progress folder so the result shows in the MPC browser.
finish() {
  sync
  mv "$OUT" "$HERE/$NAME-$RESULT-$STAMP"
  sync
}
# ---- end of shared part ----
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
