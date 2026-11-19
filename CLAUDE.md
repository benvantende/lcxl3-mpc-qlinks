# Notes for Claude

Scripts that turn on the MPC Live III's 16 Q-Links for a Launch Control XL 3, by
editing the MPC's active global MIDI mapping (.xmm). User docs: `README.md`;
background: `docs/how-it-works.md`, `docs/ssh.md`.

## Working on it

- Edit `src/*.sh`. `dist/*/autorun.sh` is built: `sh tools/build.sh`, which
  inserts `src/lib.sh` at `#@LIB@`. Commit `src/` and `dist/` together.
- Test: `sh tests/run.sh` (and `QL_AWK_BUSYBOX=1 sh tests/run.sh` if busybox is
  installed). The MPC runs busybox: use only POSIX sh, awk, sed and grep features.
- `QL_SETTINGS` (path to MPC.settings) and `QL_NO_RESTART` exist for the tests.
- Each script must stay a single file named `autorun.sh`: that's what the MPC's
  script runner looks for.

## Releases

Add a section to `CHANGELOG.md`, then run the Release workflow (Actions tab,
version such as `1.0.1`). It tests, and attaches the zip from `tools/package.sh`.

## Facts found on the hardware (MPC Live III, OS 3.10.1)

- Active mapping: `MidiLearnPreviousMapping` in `/data/Settings/MPC/MPC.settings`.
- Q-Links 1–16 are `Target_control` 24–39. Channel numbers in .xmm are 1–16.
- The MPC app (`acvs.service`, `/usr/bin/MPC`) writes the mapping back on
  shutdown; `systemctl kill -s KILL acvs.service` avoids that, and systemd
  restarts it.
- The MPC's browser hides .txt files; progress is shown by folder names.
- The MPC clock is UTC.

## Rules

- Never commit files copied from someone's MPC (MPC.settings lists their MIDI
  devices) or Akai's factory .xmm templates. The tests build their own fixture.
- Anything that writes to the MPC must save a backup first and change nothing
  when something is unexpected.
- Every change also updates `README.md` / `docs/` where they describe it, and
  `CHANGELOG.md`.
