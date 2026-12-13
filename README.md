Install the minimum required tools:

```bash
sudo xbps-install -Sy git stow python3
```

Back up the existing Bash configuration:

```bash
mv ~/.bashrc ~/.bashrc.bak
```

Clone the dotfiles repository:

```bash
git clone https://github.com/beedware/.dotfiles.git ~/.dotfiles
cd ~/.dotfiles
```

Apply the dotfiles:

```bash
stow .
```

The repo includes `.stowrc`, so `stow .` uses `--no-folding`. Stow creates real
directories like `~/.config/nvim` and `~/.local/bin`, then symlinks only the
files inside them.

Configure MIME associations:

```bash
mkdir -p ~/.config
ln -sfn "$HOME/.dotfiles/.config/mimeapps.list" "$HOME/.config/mimeapps.list"
```

Initialise the theme:

```bash
~/.dotfiles/.local/bin/themer init
```
