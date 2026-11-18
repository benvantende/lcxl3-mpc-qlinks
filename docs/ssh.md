# Using SSH instead of a USB stick

With developer mode on, the MPC runs an SSH server. From a computer on the same
network you can look around, copy files and run the scripts directly.

## Connect

1. Turn on developer mode (see the README, step 1).
2. Find the MPC's IP address. In the developer panel's terminal:
   ```sh
   ip -4 addr
   ```
   Use the `inet` address under `wlan0` (Wi-Fi) or `eth0` (cable), without the `/24`.
3. On the computer (Linux, macOS, a Chromebook's Linux terminal, or Windows' PowerShell):
   ```sh
   ssh root@192.168.x.y
   ```
   Answer `yes` the first time. There is no password: just press Enter if asked.

You are now root on the MPC: nothing stops you from deleting things. Prefer
copying files *from* the MPC over editing them in place.

## Useful commands

```sh
# Which mapping is active
grep MidiLearnPreviousMapping /data/Settings/MPC/MPC.settings

# The mapping files
ls -la "/nvme/MPC Documents/Midi Learn/"

# Q-Link 1 in the active mapping (should show channel 14, CC 13 when installed)
grep -A1 'Target_control="24"' "/nvme/MPC Documents/Midi Learn/New MIDI Mapping 7.xmm"
```

## Run the scripts over SSH

From the folder where you unpacked this project, on the computer:

```sh
scp dist/install/autorun.sh root@192.168.x.y:/tmp/qlinks-install.sh
ssh root@192.168.x.y sh /tmp/qlinks-install.sh
ssh root@192.168.x.y cat /tmp/qlinks-install-*/report.txt
```

The same works for `dist/check` and `dist/revert`. Results go to `/tmp` on the
MPC, which is emptied at the next start.

## Browse files

Most Linux file managers accept `sftp://root@192.168.x.y/nvme` in the address
bar. FileZilla, Cyberduck or WinSCP work too: protocol SFTP, user root, empty
password.

## When you're done

Turn developer mode off. While it's on, anyone on the network can log in. To
require a password or key instead, see `/data/ssh/sshd_config.d/allow-access.conf`
on the MPC, as its login message explains.
