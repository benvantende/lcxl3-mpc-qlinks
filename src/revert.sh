#!/bin/sh
# LCXL3 Q-Links REVERT - https://github.com/benvantende/lcxl3-mpc-qlinks
# WRITES ONE FILE ON THE MPC: the active MIDI Learn mapping named in
# /data/Settings/MPC/MPC.settings. Only the 16 Q-Link slots are emptied
# again. Everything else in the file stays the same.
# A copy of the file as it was is saved on the stick first.
# Afterwards the MPC software is force-quit and starts again by itself:
# SAVE YOUR PROJECT BEFORE RUNNING THIS.
# Result: folder qlinks-revert-DONE-<time> or qlinks-revert-FAILED-<time>.
NAME=qlinks-revert
MODE=clear
DONE_MSG="Q-Link slots emptied. The MPC software now restarts."
#@LIB@
change_mapping
