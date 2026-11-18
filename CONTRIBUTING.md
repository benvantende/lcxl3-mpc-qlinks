# Contributing

Reports from other MPC models and firmware versions are the most useful thing.
Please open an issue with:

- the MPC model and MPC OS version,
- the `report.txt` from the **check** script (it is read-only),
- what you expected and what happened.

Don't attach MPC.settings: it lists your MIDI devices.

For code changes: edit `src/`, run `sh tools/build.sh` and `sh tests/run.sh`,
and commit `src/` and `dist/` together.
