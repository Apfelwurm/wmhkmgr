# wmhkmgr

Give every application a shortcut that **focuses** its window, **cycles**
through its windows when pressed again, or **launches** it when it has no
window yet.

```
wmhkmgr APP        focus the next window of APP, or launch it
wmhkmgr --list     show the configured apps and how many windows each has
wmhkmgr --daemon   register the shortcuts and handle key presses
```

## Configuration

`~/.config/wmhkmgr/config.toml`. It is looked up in `--config`,
`$WMHKMGR_CONFIG`, `$XDG_CONFIG_HOME` and `$XDG_CONFIG_DIRS`
(e.g. `/etc/xdg/wmhkmgr/config.toml`), in that order.

```toml
[apps.vscode]
class = "codium"         # regex matched against the window class (default: app name)
exec = "codium"          # command that launches the app           (default: app name)
shortcut = "LOGO+v"      # preferred shortcut for --daemon
```

`[tools]` can set the paths to `kdotool`, `xdotool` and `xprop` if they are
not on `PATH`. See [config.example.toml](config.example.toml) for all
options.

## Shortcuts

`wmhkmgr --daemon` registers one shortcut per configured app through the
[XDG GlobalShortcuts portal](https://flatpak.github.io/xdg-desktop-portal/docs/doc-org.freedesktop.portal.GlobalShortcuts.html)
and keeps running to handle the key presses. Run it as a systemd user
service:

```sh
systemctl --user enable --now wmhkmgr
```

On first start the desktop asks you to confirm the shortcuts. Afterwards
they can be changed in its shortcut settings (KDE: *System Settings →
Shortcuts → wmhkmgr*). Restart the service after adding or removing apps;
changes to `class` and `exec` apply right away.

`shortcut` uses the [XDG shortcut format](https://specifications.freedesktop.org/shortcuts-spec/latest/):
modifiers `CTRL`, `ALT`, `SHIFT`, `LOGO` and a key name, e.g. `LOGO+v` or
`CTRL+ALT+F5`. It is only a suggestion: the desktop may ask for or pick
another key.

If your desktop has no GlobalShortcuts portal, bind `wmhkmgr APP` to a key
in its own shortcut settings instead.

## Requirements

- Python ≥ 3.11 and [jeepney](https://pypi.org/project/jeepney/) (only for `--daemon`)
- Wayland: [kdotool](https://github.com/jinliu/kdotool) (KDE Plasma)
- X11: `xdotool` and `xprop`

## Installation

**Debian/Ubuntu:** download the `.deb` from the
[releases](https://github.com/Apfelwurm/wmhkmgr/releases) and run
`sudo apt install ./wmhkmgr_*.deb`. kdotool is not packaged in Debian:
install it with `cargo install kdotool` or set its path under `[tools]`.

**From source:** `sudo make install`. For a per-user install, run
`make install PREFIX=~/.local SYSTEMDUSERDIR=~/.config/systemd/user`.

**Nix (Home Manager):**

```nix
{
  inputs.wmhkmgr.url = "github:Apfelwurm/wmhkmgr";
  # in your Home Manager configuration:
  imports = [ inputs.wmhkmgr.homeManagerModules.default ];
  services.wmhkmgr = {
    enable = true;
    settings.apps.vscode = { class = "codium"; exec = "codium"; shortcut = "LOGO+v"; };
  };
}
```

## Releasing

1. Add a new entry to `debian/changelog` (e.g. `dch -v 0.2.0`). Its version is
   also used by the Nix package.
2. Commit, then tag and push: `git tag v0.2.0 && git push --tags`.

GitHub Actions builds the `.deb` on every push and attaches it to a GitHub
release for `v*` tags.

## License

GPL-3.0-or-later
