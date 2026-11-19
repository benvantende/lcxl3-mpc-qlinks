# LCXL3 → MPC Q-Links

Control all 16 **Q-Links** of an **Akai MPC Live III** in standalone mode with a
**Novation Launch Control XL 3**: no computer, no custom firmware.

The MPC has no menu for this. In standalone mode an external controller can
only be "MIDI learned" to project parameters, not to the Q-Links themselves.
This project fills in the Q-Link slots of the MPC's own global MIDI mapping
file, using the official developer mode in MPC OS 3.10.1. Because the knobs
then drive the Q-Links, they follow whatever is on screen: a plugin, an insert
effect, the project or a pad.

> **Status:** works on the author's MPC Live III with MPC OS 3.10.1, including
> relative encoders and both layouts. Not tested on other MPC models or other
> firmware. Still to be confirmed on the hardware: the automatic restart at the
> end of the install script (the same step done by hand over SSH works). Read
> [What can go wrong](#what-can-go-wrong) before you start.

Companion project: [lcxl3-mpc-editor](https://github.com/benvantende/lcxl3-mpc-editor),
a browser editor for the Launch Control XL 3's custom modes.

## What you need

- An MPC Live III with **MPC OS 3.10.1** or later (Menu → Preferences → Info shows the version).
- A Novation Launch Control XL 3, connected to the MPC by USB or 5-pin MIDI.
- A USB stick (FAT32 or exFAT).
- A way to put a custom mode on the controller: Novation Components or
  [lcxl3-mpc-editor](https://github.com/benvantende/lcxl3-mpc-editor).

## What is in this project

| Folder | What it is |
|---|---|
| `dist/install/autorun.sh` | Turns the Q-Links on in the MPC's active MIDI mapping. |
| `dist/revert/autorun.sh` | Turns them off again. |
| `dist/check/autorun.sh` | Read-only: shows whether they are on. Changes nothing. |
| `modes/` | Two custom modes for the Launch Control XL 3 (see [Layouts](#the-two-modes)). |
| `docs/` | How it works, and how to use SSH instead of a USB stick. |

To download: open the [latest release](https://github.com/benvantende/lcxl3-mpc-qlinks/releases/latest)
and download the `lcxl3-mpc-qlinks-….zip` file under **Assets**, then unpack it.
In that zip the scripts are in `scripts/install`, `scripts/revert` and
`scripts/check` (in this repository they're in `dist/`).

## Step by step

### 1. Turn on developer mode on the MPC

1. **Menu → Preferences → Enhancements**: set **Enable Enhancements** to **On**,
   then turn on **Developer panel**. Read the warning: developer mode gives full
   access to the MPC's system.
2. Hold **SHIFT** and press **MENU**, then choose **Developer**.

Developer mode also turns on SSH without a password, so anyone on the same
network can log in to the MPC while it is on. Turn it off again when you are
done (step 6).

### 2. Put a Q-Links mode on the controller

Send `modes/Q-Links Horizontal.syx` and/or `modes/Q-Links Vertical.syx` to a free
slot on the Launch Control XL 3, with Novation Components or lcxl3-mpc-editor.
Both send on MIDI channel 14, so they don't clash with modes on other channels.
The Q-Link encoders send **relative** values: only which way and how far you
turn. The MPC adds that to the Q-Link's current value, so nothing jumps when you
switch plugins or pages. (The value on the controller's screen hovers around 64;
that's normal, the real value is on the MPC.)

### 3. Check the MPC's MIDI settings

**Menu → MIDI / Sync**: for the input the controller is connected to (the
controller's USB port, or "MPC 1" / "MPC 2" for 5-pin MIDI), turn on
**Global** and **Control**.

### 4. Install

1. **Save your project.** The installer restarts the MPC software at the end,
   and anything unsaved is lost.
2. Copy **only** `dist/install/autorun.sh` to the top level of the USB stick.
   Leave any other `autorun.sh` off the stick.
3. Put the stick in the MPC. When it asks to run the script, choose **OK**.
4. A folder appears on the stick: `qlinks-install-RUNNING`. After a few seconds
   it is renamed **`qlinks-install-DONE-…`** and the MPC software restarts by itself.
   If it says **FAILED** instead, nothing was changed: the folder's `report.txt`
   says why. (The MPC's browser hides .txt files; read it on a computer.)
5. Take the stick out. The `qlinks-install-DONE-…` folder holds a backup of the
   mapping file as it was.

### 5. Try it

Select a Q-Links mode on the controller, open a plugin or effect on the MPC and
turn the top two rows of encoders. The Q-Links on screen should move with them.

### 6. Turn developer mode off

Hold SHIFT, press MENU and leave developer mode, or switch the developer panel
off in Preferences → Enhancements. The Q-Links keep working without it.

## The two modes

The MPC numbers its 16 on-screen Q-Links in two different ways:

- **Horizontal** (project screen and similar): Q-Links 1–4 are the bottom row,
  5–8 the row above, up to 13–16 at the top.
- **Vertical** (plugin and effect screens): Q-Links 1–4 are the first column
  from the top, 5–8 the second column, and so on.

The MPC side is the same for both (Q-Link *n* = CC 12+*n* on channel 14, relative). The two
controller modes only place those CCs on the top two encoder rows so they match
how you read the screen.

**Q-Links Horiz** (left half orange, right half yellow): the top half of the
screen is on the left four encoders, the bottom half on the right four.

| | Left 4 encoders | Right 4 encoders |
|---|---|---|
| Row 1 | 13 14 15 16 | 5 6 7 8 |
| Row 2 | 9 10 11 12 | 1 2 3 4 |

**Q-Links Vert** (left half blue, right half cyan): the same grid turned 90
degrees, so each pair of encoders above each other follows one column on screen.

| | Left 4 encoders | Right 4 encoders |
|---|---|---|
| Row 1 | 16 12 8 4 | 14 10 6 2 |
| Row 2 | 15 11 7 3 | 13 9 5 1 |

Every Q-Link encoder is labelled with its number. The third encoder row, the
faders and the buttons are switched off as far as a mode allows: LEDs black (both
states for the buttons), CC 102 on the controller's global channel. CC 102 is
"undefined" in the MIDI standard, so the MPC and most gear ignore it.

The modes are built with `node tools/make-modes.mjs <path to lcxl3-mpc-editor/src/editor.html>`.

## After a firmware update or a preferences reset

The MPC may then start a new, empty mapping file (for example
`New MIDI Mapping 8.xmm`) and the Q-Links stop responding. Run the **check**
script to see which file is active, then run the **install** script again: it
always edits whichever mapping is active.

## Absolute instead of relative

If you prefer absolute encoders (0–127, the Q-Link jumps to the encoder's
position): set `CONTROL=5` near the top of the install script (`dist/install/autorun.sh`),
and turn off **Relative CC** for the 16 Q-Link encoders in the controller modes.
Both sides must match: a relative encoder on an absolute mapping only moves the
Q-Link to the middle.

## Undo

Run `dist/revert/autorun.sh` the same way as the installer. It empties the 16
Q-Link slots again and leaves everything else in the mapping as it was. The
backup in the install folder on the stick is a second way back.

## What can go wrong

- **Unsaved work is lost:** the installer and the revert force-quit the MPC
  software so it cannot write its old copy back over the change (see
  [How it works](docs/how-it-works.md)). It restarts by itself a few seconds later.
- **It only changes one file**, the active MIDI mapping, and only its 16 Q-Link
  lines. If anything is unexpected (no settings, no mapping, no Q-Link slots,
  the backup could not be saved) it stops and changes nothing.
- **Developer mode is unsupported by Akai/inMusic.** Their own warning says
  changes to the system may cause problems and may void the warranty. This
  project changes no system files, only a mapping file in your own documents.
- **The controller can't show the MPC's values:** the MPC sends nothing back, so
  the encoder LEDs and the controller's screen don't show the Q-Link's value.
  Look at the MPC's screen.

If the Q-Links stop working, run the check script, and open an issue with its
`report.txt` if it doesn't make sense.

## More

- [How it works](docs/how-it-works.md): the mapping file, MPC.settings, and why
  the MPC software has to be restarted.
- [Using SSH instead of a USB stick](docs/ssh.md)
- [CHANGELOG](CHANGELOG.md)

Not affiliated with Akai Professional, inMusic or Novation. Use at your own risk.
