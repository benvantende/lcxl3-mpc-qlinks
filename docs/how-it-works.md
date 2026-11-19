# How it works

Everything here was found on an MPC Live III with MPC OS 3.10.1. Other models
and firmware versions may differ.

## Global MIDI mappings

The MPC has two kinds of MIDI Learn:

- **Project MIDI Learn**: the Source / Target / Type screen in standalone mode.
  Assignments are saved inside the project (`.xpj`). Targets are parameters:
  track volume, a plugin knob, an insert effect and so on.
- **Global MIDI mappings**: saved in a separate `.xmm` file and used in every
  project. Targets are the MPC's own controls: pads, Q-Links, buttons. In the
  MPC desktop software these are set up in the MIDI Learn browser's Global tab.
  In standalone mode there is no screen for them.

## Where the files are

| What | Where |
|---|---|
| Your mapping files | `/nvme/MPC Documents/Midi Learn/*.xmm` |
| Akai's templates (read-only) | `/usr/share/Akai/SME0/Midi Learn/*.xmm` |
| Which mapping is active | `/data/Settings/MPC/MPC.settings`, the line `<VALUE name="MidiLearnPreviousMapping" val="…"/>` |

The MPC creates `New MIDI Mapping.xmm`, `New MIDI Mapping 2.xmm` and so on by
itself, for example when you start a new mapping. Only the one named in
MPC.settings is used. Its clock runs on UTC, so file times look one or two
hours off in Europe.

## The .xmm format

An XML file with one `<pairing>` per target:

```xml
<pairing>
  <Target_ Target_control="24"/>
  <Mapping_ Mapping_type="2" Mapping_channel="14" Mapping_data1="13" Mapping_control="6"
            Mapping_reverse="0"/>
</pairing>
```

| Attribute | Meaning |
|---|---|
| `Target_control` | The MPC control. **24–39 are Q-Links 1–16.** 0–15 are the pads. |
| `Mapping_type` | 0 = not mapped, 1 = note, 2 = CC |
| `Mapping_channel` | MIDI channel 1–16, or -1 for none |
| `Mapping_data1` | Note or CC number |
| `Mapping_control` | 1 toggle, 2 momentary, 3 fixed button, 4 note, **5 absolute CC**, 6 relative offset CC, 7 relative CC (two's complement) |
| `Mapping_reverse` | 1 reverses the direction |

Akai's own template for the MPD232 maps Q-Links 24–39 as CCs too, with absolute
values (control 5). This project uses **control 6, relative offset**: 64 means
no change, 65 is one step up, 63 one step down. That's the encoding of the Launch
Control XL 3's "Relative CC" setting, so the MPC adds each turn to the Q-Link's
current value and nothing jumps. The installer only rewrites the
`Mapping_` line of targets 24–39 and keeps every other byte, including the
file's Windows line endings.

Credit: the global mapping method and the meaning of these attributes were first
documented by TheKikGen in the
[MPC-LiveXplore wiki](https://github.com/TheKikGen/MPC-LiveXplore/wiki/MPC-and-Force-global-midi-mapping-in-standalone-mode-how-to),
and the Q-Link targets on a Live III at 3.10.1 by an Elektronauts user with an
Allen & Heath Xone:K3.

## Why the MPC software is restarted

The MPC software reads the active mapping when it starts, keeps it in memory, and
**writes it back to the file when it shuts down**. So if you change the file and
then switch the MPC off normally, the old version overwrites your change. (This
was seen on the hardware: after a normal shutdown the file was back to its
original size, with its time stamp at the moment of shutdown.)

The fix is to force-quit the software without letting it save:

```sh
systemctl kill -s KILL acvs.service
```

`acvs.service` is the MPC application. systemd starts it again by itself, and it
then reads the changed file. From then on a normal shutdown saves the version
with the Q-Links, so the change stays.

## Developer mode

MPC OS 3.10.1 added experimental "Enhancements", including a developer panel
with an on-screen terminal, a script runner and an SSH server. The script runner
runs `autorun.sh` from the top level of a USB stick, as root, after asking.
That's how these scripts run. Developer mode starts SSH for the user `root`
with no password; see [ssh.md](ssh.md).

The scripts write their results to the stick and use the folder name
(`…-RUNNING`, then `…-DONE-…` or `…-FAILED-…`) to show progress, because the
MPC's file browser shows folders but hides `.txt` files.
