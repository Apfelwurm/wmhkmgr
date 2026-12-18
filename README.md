# wmhkmgr

> ⚠️ **Notice**: This software was primarily built with Claude Code but includes extensive human adjustments and testing. While tested, there may be edge cases or issues that haven't been identified.  There might be jank in the code, feel free to PR :)



Give every application a shortcut that **focuses** its window, **cycles**
through its windows when pressed again, or **launches** it when it has no
window yet. For KDE Plasma on Wayland.

```text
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

`[tools]` can set the path to `kdotool` if it is not on `PATH`. See [config.example.toml](config.example.toml) for all
options.

## Shortcuts

`wmhkmgr --daemon` registers one shortcut per configured app through the
[XDG GlobalShortcuts portal](https://flatpak.github.io/xdg-desktop-portal/docs/doc-org.freedesktop.portal.GlobalShortcuts.html)
and keeps running to handle the key presses. Run it as a systemd user
service:

```sh
systemctl --user enable --now wmhkmgr
```

On first start KDE asks you to confirm the shortcuts. Afterwards they can
be changed in *System Settings → Shortcuts → wmhkmgr*. Restart the service after adding or removing apps;
changes to `class` and `exec` apply right away.

`shortcut` uses the [XDG shortcut format](https://specifications.freedesktop.org/shortcuts-spec/latest/):
modifiers `CTRL`, `ALT`, `SHIFT`, `LOGO` and a key name, e.g. `LOGO+v` or
`CTRL+ALT+F5`. It is only a suggestion: KDE may ask for another key if it
is already taken.

For declarative KDE configurations, set `kde.manage_shortcuts = true`. On
daemon restart, wmhkmgr releases obsolete registrations before opening the
portal session. KDE asks for confirmation on migration and for new or changed
bindings. Unchanged bindings keep the choice made in System Settings.

To release specific Plasma bindings at startup, list their component and action
IDs in `kde.disable_shortcuts`, for example:

```toml
[kde]
manage_shortcuts = true

[kde.disable_shortcuts]
kwin = ["Overview", "Edit Tiles"]
"org.kde.dolphin.desktop" = ["_launch"]
```

This clears those actions in KDE's live shortcut registry. Removing an entry
stops managing it; its former binding can be restored in System Settings.

## Requirements

- KDE Plasma on Wayland
- Python ≥ 3.11 and [jeepney](https://pypi.org/project/jeepney/) (only for `--daemon`)
- [kdotool](https://github.com/jinliu/kdotool)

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
