#!/bin/sh
# Tests the built scripts in dist/ against a made-up MPC (no hardware needed).
# Run from the repository root: sh tests/run.sh
# Set QL_AWK_BUSYBOX=1 to run awk, sed and grep from busybox, like on the MPC.
set -u
ROOT="$(pwd)"
T="$(mktemp -d)"
trap 'rm -rf "$T"' EXIT
fails=0
ok()   { echo "ok   - $1"; }
bad()  { echo "FAIL - $1"; fails=$((fails + 1)); }
check() { if eval "$2"; then ok "$1"; else bad "$1"; fi; }

if [ "${QL_AWK_BUSYBOX:-}" = 1 ]; then
  mkdir -p "$T/bin"
  for a in awk sed grep head tr cmp; do ln -s "$(command -v busybox)" "$T/bin/$a"; done
  PATH="$T/bin:$PATH"; export PATH
  echo "# using busybox applets"
fi

# A made-up mapping in the MPC's layout: 121 pairings, CRLF line endings,
# empty except target 50, which must survive untouched.
fixture() {
  {
    printf '<?xml version="1.0" encoding="UTF-8"?>\r\n\r\n<MidiLearnMap_ Manufacturer="User">\r\n'
    i=0
    while [ $i -le 120 ]; do
      if [ $i = 50 ]; then a='Mapping_type="2" Mapping_channel="3" Mapping_data1="77" Mapping_control="5"'
      else a='Mapping_type="0" Mapping_channel="-1" Mapping_data1="0" Mapping_control="4"'; fi
      printf '  <pairing>\r\n    <Target_ Target_control="%s"/>\r\n    <Mapping_ %s\r\n              Mapping_reverse="0"/>\r\n  </pairing>\r\n' $i "$a"
      i=$((i + 1))
    done
    printf '</MidiLearnMap_>\r\n'
  } > "$1"
}

setup() {
  rm -rf "$T/mpc" "$T/stick"; mkdir -p "$T/mpc/ml" "$T/mpc/set" "$T/stick"
  MAP="$T/mpc/ml/New MIDI Mapping 7.xmm"
  fixture "$MAP"; cp "$MAP" "$T/orig.xmm"
  printf '<SETTINGS>\n  <VALUE name="MidiLearnPreviousMapping" val="%s"/>\n</SETTINGS>\n' "$MAP" > "$T/mpc/set/MPC.settings"
  QL_SETTINGS="$T/mpc/set/MPC.settings"; QL_NO_RESTART=1; export QL_SETTINGS QL_NO_RESTART
}
run() { cp "$ROOT/dist/$1/autorun.sh" "$T/stick/autorun.sh"; sh "$T/stick/autorun.sh" >/dev/null 2>&1; }
folder() { ls -d "$T/stick/qlinks-$1-$2-"* 2>/dev/null | head -n 1; }

setup
run install
D="$(folder install DONE)"
check "install finishes with a DONE folder" '[ -n "$D" ]'
check "install backs up the original" 'cmp -s "$D/backup - New MIDI Mapping 7.xmm" "$T/orig.xmm"'
check "Q-Link 1 is CC 13 on channel 14, relative" 'grep -A1 "Target_control=\"24\"" "$MAP" | grep -q "Mapping_type=\"2\" Mapping_channel=\"14\" Mapping_data1=\"13\" Mapping_control=\"6\""'
check "Q-Link 16 is CC 28 on channel 14" 'grep -A1 "Target_control=\"39\"" "$MAP" | grep -q "Mapping_channel=\"14\" Mapping_data1=\"28\""'
check "exactly 16 lines changed" '[ "$(diff "$T/orig.xmm" "$MAP" | grep -c "^>")" = 16 ]'
check "slot 23 and 40 untouched" '! diff "$T/orig.xmm" "$MAP" | grep -q -E "data1=\"(12|29)\""'
check "other assignments kept" 'grep -A1 "Target_control=\"50\"" "$MAP" | grep -q "Mapping_data1=\"77\""'
check "CRLF line endings kept" '[ "$(grep -c "$(printf "\r")" "$MAP")" = "$(grep -c "" "$MAP")" ]'
check "report lists the 16 slots" '[ "$(grep -c "Mapping_type=\"2\"" "$D/report.txt")" = 16 ]'

run check
C="$(folder check DONE)"
check "check reports installed, relative" 'grep -q "Looks installed.*relative" "$C/report.txt"'
check "check changes nothing" '[ "$(cat "$MAP" | cksum)" = "$(cat "$C/copy - New MIDI Mapping 7.xmm" | cksum)" ]'

run install
check "installing twice gives the same file" '[ "$(diff "$T/orig.xmm" "$MAP" | grep -c "^>")" = 16 ]'

run revert
check "revert finishes with a DONE folder" '[ -n "$(folder revert DONE)" ]'
check "revert restores the original exactly" 'cmp -s "$MAP" "$T/orig.xmm"'

setup
printf '<SETTINGS/>\n' > "$QL_SETTINGS"
run install
check "no active mapping: FAILED" '[ -n "$(folder install FAILED)" ]'
check "no active mapping: file unchanged" 'cmp -s "$MAP" "$T/orig.xmm"'

setup
grep -v 'Target_control="3[0-9]"' "$T/orig.xmm" > "$MAP"; cp "$MAP" "$T/short.xmm"
run install
check "mapping without Q-Link slots: FAILED" '[ -n "$(folder install FAILED)" ]'
check "mapping without Q-Link slots: unchanged" 'cmp -s "$MAP" "$T/short.xmm"'

echo
if [ $fails = 0 ]; then echo "all tests passed"; else echo "$fails test(s) failed"; exit 1; fi
