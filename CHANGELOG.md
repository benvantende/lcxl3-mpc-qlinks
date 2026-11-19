# Changelog

## 1.0.0 - 2026-11-19

First release. Tested on an MPC Live III with MPC OS 3.10.1.

- Install, revert and check scripts for the MPC's developer-mode script runner.
  They edit the active global MIDI mapping (named in MPC.settings): Q-Links 1–16
  become CC 13–28 on MIDI channel 14, **relative** (no jumps when switching
  plugins or pages). `CONTROL=5` in the install script gives absolute instead.
- The install and revert scripts force-quit the MPC software afterwards so it
  can't write its old mapping back over the change; it restarts by itself.
- Two Launch Control XL 3 modes: Q-Links Horiz (project screen numbering) and
  Q-Links Vert (plugin and effect screen numbering), with relative Q-Link
  encoders. The third encoder row, faders and buttons are inactive: LEDs
  black, CC 102 (undefined in the MIDI standard) on the global channel.
- `tools/make-modes.mjs` builds the modes with lcxl3-mpc-editor's code.
- A read-only check script that shows whether the Q-Links are installed.
- Tests against a made-up MPC, run on every push, also with busybox tools.
- A release workflow that attaches a ready-to-use zip.
