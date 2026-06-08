# Testing Rushbuff on Windows 10 (VirtualBox)

Guide for a **weak laptop** — no custom ISO yet. One script (`install.sh`) after minimal Arch.

## What you need

| Item | Recommendation |
|------|----------------|
| Hypervisor | **VirtualBox 7.x** (free, works well on Win10) |
| Arch ISO | [archlinux.org/download](https://archlinux.org/download/) (~800 MB) |
| Host RAM | 8 GB total → give VM **3–4 GB** |
| Disk space | **25 GB** dynamic VDI on host |
| Time | ~40 min Arch install, ~15 min `./install.sh` (AUR build) |

Alternatives: VMware Player (heavier), Hyper-V (Win10 Pro only, Wayland can be fussy). **VirtualBox is the simplest start.**

## Create the VM

1. VirtualBox → **New**
   - Name: `rushbuff-dev`
   - Type: Linux / Arch (64-bit)
2. **Memory:** 4096 MB (if host has 8 GB; use 3072 MB if host struggles)
3. **Disk:** Create VDI, 25 GB, dynamically allocated
4. **Settings → System:**
   - Enable **EFI**
   - Processor: **2 CPUs** (1 if host is very weak)
5. **Settings → Display:**
   - Graphics controller: **VMSVGA**
   - Video memory: **128 MB**
   - Enable **3D Acceleration** (try on; disable if niri glitches)
6. **Settings → Storage:** attach Arch ISO to optical drive
7. Boot the VM

## Install minimal Arch

Easiest path — **archinstall** (TUI on the live ISO):

```bash
# on live ISO as root
pacman -Sy archinstall
archinstall
```

Suggested choices:

- Keyboard: your layout
- Disk: erase VM disk (safe inside VM)
- Filesystem: **ext4** (simplest for first test)
- Hostname: `rushbuff-dev`
- User: your name + password
- Desktop: **none**
- Network: NetworkManager
- Optional: multilib, git

Reboot, remove ISO, log in as your user.

Enable network:

```bash
sudo systemctl enable --now NetworkManager
```

Install git if archinstall skipped it:

```bash
sudo pacman -S git
```

## Get Rushbuff into the VM

**Option A — git (needs internet in VM):**

```bash
git clone <your-repo-url> rushbuff
cd rushbuff
```

**Option B — shared folder (from Windows):**

1. VM Settings → Shared Folders → add `C:\Users\...\Desktop\ruffOS` as `rushbuff`
2. In VM: `sudo pacman -S virtualbox-guest-utils`
3. `sudo mount -t vboxsf rushbuff ~/rushbuff`

**Option C — USB stick / zip** — copy folder manually.

## Install Rushbuff (one command)

From repo root, as your normal user:

```bash
cd ~/rushbuff
chmod +x install.sh
./install.sh
```

Script automatically: sudo, pacman packages, paru + kando-bin (AUR), swap/hibernate, configs, `rushbuff` CLI, PipeWire user service (if session active).

**That's it for automated setup.** Only manual steps left: Kando menu + start niri (below).

## Kando app wheel (one-time)

Kando menus are created in its UI. See [KANDO.md](KANDO.md).

Quick version:

1. Launch Kando from app menu or run `kando` in terminal (tray icon)
2. Create menu named **`Apps`**
3. Add apps: Kitty, Nemo, Firefox, etc.
4. In niri: **Super+Space** opens the wheel

## Start the desktop

From a TTY login (not inside another DE):

```bash
dbus-run-session niri
```

To exit niri: **Super+Shift+E** → confirm quit.

### If niri fails to start

```bash
niri validate
echo $WAYLAND_DISPLAY
```

Try without 3D acceleration in VirtualBox settings, or reduce VM RAM consumers.

Software rendering fallback (slow but works):

```bash
WLR_RENDERER=pixman dbus-run-session niri
```

## Verify

```bash
rushbuff doctor
```

Manual checks:

| Action | Key |
|--------|-----|
| App wheel | Super+Space |
| Terminal | Super+T |
| Files | Super+E |
| Fuzzy launcher | Super+Tab |
| Lock | Super+Alt+L |
| Suspend | Super+Ctrl+S |

## Weak laptop tips

- Close browsers and heavy apps on **Windows host** while VM runs
- Start with **1280×720** VM window — less GPU load
- Skip Zed/AUR in VM until desktop works (`rushbuff pkg add` later)
- **Do not build archiso** inside this VM on weak hardware — build ISO on a faster machine or WSL2 later
- Snapshots: take a VirtualBox snapshot after Arch install and after successful niri boot

## Troubleshooting

| Problem | Fix |
|---------|-----|
| Black screen after `niri` | Disable 3D accel; try `WLR_RENDERER=pixman` |
| No sound | `systemctl --user status wireplumber` |
| No network | `nmcli device status` |
| Kando missing | Re-run bootstrap or: `paru -S kando-bin` |
| Kando menu missing | Create menu named exactly `Apps` |
| Hibernate fails in VM | Expected — VM swap/UEFI often incomplete; suspend is enough for testing |
| Font missing | `sudo pacman -S ttf-jetbrains-mono noto-fonts` |

## Next phase

When desktop is stable in VM, we add **archiso** custom ISO so you can boot Rushbuff live/installer directly without manual Arch setup.
