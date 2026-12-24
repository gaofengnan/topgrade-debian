![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/gaofengnan/topgrade-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/gaofengnan/topgrade-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/gaofengnan/topgrade-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/gaofengnan/topgrade-debian)

<h1>
   <p align="center">
     <a href="https://github.com/topgrade-rs/topgrade"><img src="https://github.com/gaofengnan/topgrade-debian/blob/main/topgrade-logo.png" alt="Topgrade Logo" width="280" style="margin-right: 20px"></a>
     <a href="https://www.debian.org/"><img src="https://github.com/gaofengnan/topgrade-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104" style="margin-left: 20px"></a>
     <br>Topgrade for Debian
   </p>
</h1>
<p align="center">
 Upgrade all the things: one command for every package manager.
</p>

# Topgrade for Debian

> Fork of [dariogriffo/topgrade-debian](https://github.com/dariogriffo/topgrade-debian) (MIT); the original packaging is by Dario Griffo. Served at [deb.gaofn.xyz](https://deb.gaofn.xyz) for Debian 12 (bookworm) and 13 (trixie).

This repository contains build scripts to produce the _unofficial_ Debian and
Ubuntu packages (.deb) for [Topgrade](https://github.com/topgrade-rs/topgrade)
hosted at [deb.gaofn.xyz](https://deb.gaofn.xyz)

The package and the command are both `topgrade`, the same name as upstream's
own `.deb`, so an install of upstream's package upgrades in place. Debian and
Ubuntu don't ship topgrade.

Currently supported distros are:
- Debian Trixie (v13), Forky (v14), Sid
- Ubuntu Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

Supported architectures (all distributions above):
- amd64 (x86_64)
- arm64 (aarch64)
- armhf (32-bit ARM)

Upstream builds its Linux binaries against glibc 2.39 on every architecture,
so they don't run on Debian Bookworm (glibc 2.36) or Ubuntu Jammy (glibc 2.35),
and the package isn't published there. Upstream publishes no `.deb` for i386,
armel, ppc64el, s390x or riscv64.

One package per architecture is built and shared by every suite
(`topgrade_<version>-<build>~griffo_<arch>.deb`). It repackages upstream's own
`.deb`: the `topgrade` binary, its man page and the bash, zsh and fish
completions are shipped unchanged.

### Self-update

Upstream's release tarballs are built with the `self-update` feature, which
makes `topgrade` replace its own binary from GitHub as its first step.
Upstream's `.deb` is built without it, and that is the binary this package
ships: the `self_update` step is compiled out and does nothing, so topgrade is
updated through apt (topgrade's own apt step does it, or
`sudo apt update && sudo apt upgrade`). Nothing to configure.

For reference, on a build that does have the feature (upstream's tarballs),
it is turned off with `topgrade --disable self_update`, with
`disable = ["self_update"]` in the `[misc]` section of
`~/.config/topgrade.toml`, or with the environment variable
`TOPGRADE_NO_SELF_UPGRADE` set to any value. (The old `--no-self-update` flag
was removed upstream in favour of `--disable self_update`.)

This is an unofficial community project to provide a package that's easy to
install on Debian. If you're looking for the Topgrade source code, see
[Topgrade](https://github.com/topgrade-rs/topgrade).

## Install/Update

### The Debian way

```sh
sudo install -d -m 0755 /etc/apt/keyrings
sudo curl -fsSL https://deb.gaofn.xyz/deb.gaofn.xyz.gpg -o /etc/apt/keyrings/deb.gaofn.xyz.gpg
sudo curl -fsSL https://deb.gaofn.xyz/deb.gaofn.xyz.sources -o /etc/apt/sources.list.d/deb.gaofn.xyz.sources
# Debian 12 (bookworm): fetch deb.gaofn.xyz-bookworm.sources instead
sudo apt update
sudo apt install -y topgrade
```

Then preview what it would do, and run it:

```sh
topgrade --dry-run
topgrade
```

Skip steps with `topgrade --disable <step>` or `disable = [...]` in
`~/.config/topgrade.toml` (`topgrade --edit-config` creates and opens it).

### Manual Installation

1. Download the .deb package for your architecture from
   the [Releases](https://github.com/gaofengnan/topgrade-debian/releases) page.
2. Install it with apt, so the dependencies are pulled in.

```sh
sudo apt install ./<filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

### Build for single architecture
```sh
./build.sh <topgrade_version> <build_version> <architecture>
# Example: ./build.sh 18.0.0 1 arm64
```

### Build for all architectures
```sh
./build.sh <topgrade_version> <build_version> all
# Example: ./build.sh 18.0.0 1 all
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64, armhf)

## Disclaimer

- This repo is not open for issues related to Topgrade. This repo is only for _unofficial_ Debian packaging.
