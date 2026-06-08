# Kando setup for Rushbuff

Rushbuff uses **Kando** as the primary app launcher (weapon wheel).

## Install

Installed automatically by `install/vm-bootstrap.sh` from Arch repos (`kando` package).

## Create the Apps menu

1. Start Kando (runs in system tray):

   ```bash
   kando &
   ```

2. Open Kando settings (tray icon → Settings / Menu Editor).

3. Create a new menu named **`Apps`** (must match niri bind):

   ```kdl
   spawn-sh "kando --menu Apps"
   ```

4. Add items, for example:

   | Label | Command |
   |-------|---------|
   | Terminal | `kitty` |
   | Files | `nemo` |
   | Editor | `zed` (after AUR install) |
   | Browser | `firefox` |
   | Settings | `micro ~/.config/niri/config.kdl` |

5. Save. Test from terminal:

   ```bash
   kando --menu Apps
   ```

6. In niri: **Super+Space**

## niri integration

Window rule is in `themes/rushbuff-dark/niri/config.kdl`:

- Kando menu floats full-screen overlay
- `ELECTRON_OZONE_PLATFORM_HINT=auto` for Wayland stability

## Known limits on niri

- No global shortcuts inside Kando — use niri binds to run `kando --menu Apps`
- To trigger niri actions from Kando, use **Run command**: `niri msg action focus-workspace-up`

Docs: [kando.menu — Niri](https://kando.menu/installation-on-linux/)
