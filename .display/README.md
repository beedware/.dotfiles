# Display profiles

Each machine directory contains `monitors.sh` for its monitor layout and X11
display DPI, `.Xresource` for font DPI, and `install.sh` for one-time setup.

| Profile | Layout | Font DPI |
| --- | --- | --- |
| `pileus` | Laptop, native 2240×1400 | 144 (150%) |
| `nimbus` | Dual 1920×1080 monitors | 96 (100%) |

After running `stow .`, run `themer` from a terminal and select a display
profile if `~/.display/monitors.sh` does not exist yet. It runs the profile's
installer before making a local copy of the monitor script. The pileus
installer sets a 24 px GRUB font and may prompt for sudo; Nimbus has no
installation steps.

To select a profile by hand:

```sh
sh ~/.display/pileus/install.sh
cp -i ~/.display/pileus/monitors.sh ~/.display/monitors.sh
chmod +x ~/.display/monitors.sh
cp -i --remove-destination ~/.display/pileus/.Xresource ~/.Xresources
```

Use `nimbus` in both copy commands on the desktop. These copies are local to
the machine. If you have custom entries in `~/.Xresources`, merge the profile
settings into that file instead of replacing it.

LightDM loads `~/.Xresources` before starting i3. XFCE and i3 (via `dex`) use
the same `monitors.desktop` entry to run `~/.display/monitors.sh` at
login. If you're upgrading from
`~/.screen`, copy your active layout to the new path or select a profile
as shown above. Log out and back in to use the settings from startup.
