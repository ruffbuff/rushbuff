# Rushbuff config guide

## Where configs live

| Component | Path |
|-----------|------|
| niri | `~/.config/niri/config.kdl` |
| waybar | `~/.config/waybar/` |
| kitty | `~/.config/kitty/kitty.conf` |
| mako | `~/.config/mako/config` |
| swayidle | `~/.config/swayidle/config` |
| kando | `~/.config/kando/` |
| GTK | `~/.config/gtk-3.0/gtk.css` |

System defaults (reference): `/etc/rushbuff/defaults/`

## Edit configs

```bash
rushbuff config edit niri
rushbuff config edit waybar
rushbuff config list
```

Opens **micro** (fallback: nano). No vim.

## Apply theme from repo

After `git pull`:

```bash
./scripts/apply-configs.sh
niri msg action load-config-file   # reload if niri running
```

## Theme colors

See [themes/rushbuff-dark/COLORS.md](../themes/rushbuff-dark/COLORS.md) — change hex values consistently across files.

## Keybinds (default)

| Keys | Action |
|------|--------|
| Super+Space | Kando Apps wheel |
| Super+T | Kitty |
| Super+E | Nemo |
| Super+Tab | fuzzel |
| Super+A/S/W/D | focus window (WASD) |
| Super+Shift+A/S/W/D | move window |
| Super+Ctrl+S | suspend |
| Super+Ctrl+H | hibernate |
| Super+Shift+E | quit niri |

Full list: `rushbuff config edit niri` → `binds` section.

## Validate

```bash
niri validate
rushbuff doctor
```
