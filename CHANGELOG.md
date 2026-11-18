# Changelog

## Unreleased

- Install, revert and check scripts for the MPC's developer-mode script runner.
  They edit the active global MIDI mapping (named in MPC.settings): Q-Links 1–16
  become CC 13–28 on MIDI channel 14, absolute.
- The install and revert scripts force-quit the MPC software afterwards so it
  can't write its old mapping back over the change; it restarts by itself.
- Two Launch Control XL 3 modes: Q-Links Horiz (project screen numbering) and
  Q-Links Vert (plugin and effect screen numbering).
- Tests against a made-up MPC, run on every push.
