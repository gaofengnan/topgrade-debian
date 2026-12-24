<div align="center">

# Topgrade

> Fork of [dariogriffo/topgrade-debian](https://github.com/dariogriffo/topgrade-debian) (MIT); the original packaging is by Dario Griffo. Served at [deb.gaofn.xyz](https://deb.gaofn.xyz) for Debian 12 (bookworm) and 13 (trixie).

**Upgrade all the things.**

![GitHub Release](https://img.shields.io/github/v/release/topgrade-rs/topgrade?display_name=tag&color=%23a6a)
![GitHub License](https://img.shields.io/github/license/topgrade-rs/topgrade)

</div>

## About

Keeping a system up to date usually means running several package managers
one after another. Topgrade detects which tools you use (apt, flatpak, snap,
fwupd, cargo, pipx, npm, rustup, Vim and Neovim plugins, containers, git
repositories and many more) and runs the right update command for each, with
a summary at the end.

```sh
topgrade --dry-run      # print what would run
topgrade                # run every detected step
topgrade --disable snap --disable containers
topgrade --edit-config  # create and open ~/.config/topgrade.toml
```

This package is built from upstream's `.deb`, which has no self-update step:
topgrade is updated through apt like the rest of the system.

A man page (`man topgrade`) and shell completions for bash, zsh and fish are
installed.

**[Read the documentation](https://github.com/topgrade-rs/topgrade)**
