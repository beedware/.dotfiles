# X11 screen layouts

Each machine directory contains a `screens.sh` for its monitor layout and
X11 display DPI, and a `.Xresource` for font DPI and other X resources.

| Profile | Layout | Font DPI |
| --- | --- | --- |
| `pileus` | Laptop, native 2240×1400 | 144 (150%) |
| `nimbus` | Dual 1920×1080 monitors | 96 (100%) |

After running `stow .`, copy the matching profile into use. For example:

```sh
cp -i ~/.screen/pileus/screens.sh ~/.screen/current.sh
chmod +x ~/.screen/current.sh
cp -i --remove-destination ~/.screen/pileus/.Xresource ~/.Xresources
```

Use `nimbus` in both copy commands on the desktop. These copies are local to
the machine. If you have custom entries in `~/.Xresources`, merge the profile
settings into that file instead of replacing it.

LightDM loads `~/.Xresources` before starting i3. Both i3 and XFCE run the
executable `~/.screen/current.sh` at login. If you're upgrading from
`~/.screenlayout`, copy your active layout to the new path or select a profile
as shown above. Log out and back in to use the settings from startup.
