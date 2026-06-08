# Rushbuff

Personal Arch-based Linux distribution — **niri**, **Waybar**, **Kando**, **Kitty**, **Nemo**, **Zed**, **micro**.

## Install (Arch Linux)

**Prerequisite:** minimal Arch with network ([archinstall](https://wiki.archlinux.org/title/archinstall) is fine, desktop: none).

```bash
git clone <your-repo-url> rushbuff
cd rushbuff
chmod +x install.sh
./install.sh
```

The script asks for sudo, installs all packages (incl. AUR kando via paru), power management, configs, and `rushbuff` CLI.

Then:

```bash
kando &                    # create menu named "Apps" in Kando settings
dbus-run-session niri      # start desktop
rushbuff doctor
```

Full VM guide (VirtualBox on Windows 10): [docs/TESTING.md](docs/TESTING.md)

## CLI

```bash
rushbuff config edit niri
rushbuff doctor
rushbuff config list
```

## Status

**Phase 1** — configs + one-shot installer. **Phase 2** — custom ISO (archiso).

## License

MIT
