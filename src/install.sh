#!/bin/sh
# LCXL3 Q-Links INSTALLER - https://github.com/benvantende/lcxl3-mpc-qlinks
# WRITES ONE FILE ON THE MPC: the active MIDI Learn mapping named in
# /data/Settings/MPC/MPC.settings. Only the 16 Q-Link slots change, to
# CC 13-28 on MIDI channel 14, relative. Everything else in the file stays the same.
# A copy of the file as it was is saved on the stick first.
# Afterwards the MPC software is force-quit and starts again by itself:
# SAVE YOUR PROJECT BEFORE RUNNING THIS.
# Result: folder qlinks-install-DONE-<time> or qlinks-install-FAILED-<time>.
NAME=qlinks-install
MODE=set
DONE_MSG="Q-Links 1-16 set to CC 13-28 on channel 14 ($([ "$CONTROL" = 6 ] && echo relative || echo absolute)). The MPC software now restarts."
#@LIB@
change_mapping
