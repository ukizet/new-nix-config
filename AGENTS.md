# AGENTS.md — new-nix-config

Forked from <https://codeberg.org/SeniorMatthew/nixos/src/commit/c4f1a66fa0c7d59ef1613804ae4f257acf4604de/modules/sessions>

## How to approach problems

**Before making changes, read the relevant documentation.** Do not guess how tools work.
Check the official docs for niri, Noctalia, matugen, nixpkgs, home-manager, etc. to understand
their config formats, merge behavior, and available options. Many issues in this repo come from
incorrect assumptions about how things work (e.g. niri replacing `layout {}` blocks on merge,
Noctalia's hook system, or matugen's template engine).

After every change, run `nixos-rebuild build --flake .` to check for errors before deploying.
Do NOT skip this step.

## Architecture

Uses `flake-parts` with `import-tree` (`vic/import-tree`). The `./modules` directory is imported as a tree of NixOS modules.

- **`flake.nix`** — Entry point. `import-tree ./modules` auto-imports all modules.
- **`modules/flake-parts.nix`** — Enables flake-parts.
- **`modules/home.nix`** — Boilerplate: enables home-manager, sets `stateVersion = "26.05"`, sets `extraSpecialArgs = { inherit inputs self; }`.
- **`modules/theme.nix`** — Defines `font`, `wallpaper`, `border` as flake outputs. Provides `nixosModules.theming` (GTK/Qt base config).

### Shared constants (set in `theme.nix`, accessed via `self.`)

| Attribute | Value |
|-----------|-------|
| `self.font.mono` | `JetBrainsMonoNerdFontMono` |
| `self.font.propo` | `JetBrainsMonoNerdFontPropo` |
| `self.wallpaper` | `/home/sas/Pictures/Wallpapers/wallpaper.png` |
| `self.border.main` | `"12"` |
| `self.border.small` | `"8"` |
| `self.user` | (set in `base.nix`) |

### User

Set in `modules/programs/base.nix`:
```nix
flake = {
  user = "sas";
};
```

## Hosts

`/home/sas/new-nix-config/modules/hosts/laptop/`

| File | Description |
|------|-------------|
| `default.nix` | Entry point: `nixosConfigurations.nixos = nixpkgs.lib.nixosSystem { modules = [ self.nixosModules.laptop ]; }` |
| `configuration.nix` | The main NixOS config. Uses `niri-wrapped` session. |
| `hardware-configuration.nix` | Auto-generated hardware config. |

### Imports

`configuration.nix` imports these modules:

```nix
imports = [
  self.nixosModules.laptopHardware   # hardware-configuration.nix
  self.nixosModules.base
  self.nixosModules.gaming
  self.nixosModules.fastfetch
  self.nixosModules.home-manager
  self.nixosModules.niri-wrapped     # ACTIVE session
  # self.nixosModules.hyprland
  # self.nixosModules.plasma
  # self.nixosModules.cinnamon
  # self.nixosModules.gnome
];
```

All NixOS modules use the `flake.nixosModules.xxx` pattern (NOT `nixosModules.xxx` directly).

## Sessions

`/home/sas/new-nix-config/modules/sessions/`

| Module | Path |
|--------|------|
| **niri-wrapped** *(active)* | `sessions/niri/niri-wrapped.nix` — uses wrappers flake for dynamic niri config |
| niri (alternative) | `sessions/niri/niri-flake.nix` — uses `programs.niri.settings` Nix → KDL |
| niri (alternative 2) | `sessions/niri/niri.nix` — static config.kdl |
| hyprland | `sessions/hyprland/hyprland.nix` — full Hyprland config (Lua-based) |
| hyprland (default) | `sessions/hyprland/hyprland-default.nix` — minimal Hyprland config |
| cinnamon | `sessions/cinnamon` |
| gnome | `sessions/gnome` |
| plasma | `sessions/plasma` |

Also: `ly.nix` (display manager), `noctalia.nix` (shell), `rofi.nix`, `waybar.nix`.

### Active session: niri-wrapped

`niri-wrapped.nix` creates a wrapped niri binary (via `inputs.wrappers`) that:
1. Includes `~/.config/niri/colors.kdl` (niri layout: gaps, focus-ring, border, shadow)
2. Includes `~/.config/niri/config-nix.kdl` (Nix-generated config: `geometry-corner-radius`)
3. Reads `./config.kdl` (static config: input, bindings, window rules, animations)
4. Reads `./binds.kdl` (keybindings)

Imports: `dolphin`, `labwc`, `ly`, `matugen`, `noctalia`, `noctalia-niri-colors`, `theming`.

## Theming System

### How niri border/focus-ring colors work (live Noctalia-based)

**niri no longer gets colors from matugen for border/focus-ring/shadow.** Instead, a helper module (`noctalia-niri-colors`) watches Noctalia's live `colors.json` and updates niri on the fly:

1. A systemd **path watcher** (`noctalia-niri-colors.path`) monitors `~/.config/noctalia/colors.json` for changes.
2. When Noctalia rotates the wallpaper and regenerates colors, the watcher triggers `noctalia-niri-colors.service`.
3. The service runs a script that reads Noctalia's `mPrimary`, `mOutline`, `mError`, `mShadow` and writes a complete `~/.config/niri/colors.kdl` (gaps, focus-ring, border, shadow, tab-indicator, insert-hint).
4. It then runs `niri msg action load-config-file` to reload instantly — no rebuild needed.

**IMPORTANT**: The static `config.kdl` must NOT contain a `layout { }` block, because niri replaces the entire layout when it encounters a second one. The layout is fully managed by the `noctalia-niri-colors` script.

### How matugen works

`modules/programs/matugen/matugen.nix`:
- **Activation script**: `matugen image <wallpaper> --opacity 0.85 --source-color-index 0` (runs once per rebuild)
- Generates templates into `~/.config/<app>/` from templates in `modules/programs/matugen/templates/`
- Config written to `~/.config/matugen/config.toml`
- **matugen no longer generates niri colors** — that's handled by `noctalia-niri-colors`

### Matugen templates (`modules/programs/matugen/templates/`)

| Template | Output | Applied To |
|----------|--------|------------|
| `gtk-colors.css` | `~/.config/gtk-3.0/colors.css`, `~/.config/gtk-4.0/colors.css` | GTK3, GTK4 |
| `Matugen.colors` | `~/.local/share/color-schemes/Matugen.colors` | KDE Plasma |
| `qtct-colors.conf` | `~/.config/qt5ct/colors/matugen.conf`, `~/.config/qt6ct/colors/matugen.conf` | Qt5, Qt6 via qt5ct/qt6ct |
| `kvantum-colors.kvconfig` | `~/.config/Kvantum/matugen/matugen.kvconfig` | Kvantum theme |
| `kvantum-colors.svg` | `~/.config/Kvantum/matugen/matugen.svg` | Kvantum theme SVG assets |
| `colors.css` | `~/.config/waybar/colors.css` | Waybar |
| `rofi-colors.rasi` | *(exists but unused)* | — |

**NOTE**: `niri-colors.kdl` template is still present but **unused** — niri's colors now come from the `noctalia-niri-colors` script.

### Qt theming (from matugen)

```nix
qt = {
  enable = true;
  platformTheme.name = lib.mkForce "qt6ct";   # overrides theme.nix's "gtk3"
  style.name = lib.mkForce "kvantum";
};
```

### GTK theming

```nix
gtk = {
  enable = true;
  gtk4.extraCss = "@import 'colors.css';";
  gtk3.extraCss = "@import 'colors.css';";
};
```

GTK theme is `adw-gtk3-dark` (from `theme.nix`), but `colors.css` from matugen overrides colors.

### wallpapers

- `modules/programs/pywal.nix` — pywal is **removed** but the file still exists (legacy)
- `modules/programs/matugen/matugen.nix` — matugen is used for GTK/Qt/Kvantum/waybar colors
- **Noctalia** handles live wallpaper rotation and generates its own `colors.json` with Material You colors

## Programs

`/home/sas/new-nix-config/modules/programs/`

| Module | Description |
|--------|-------------|
| `alacritty.nix` | Alacritty terminal (minimal config, just font) |
| `base.nix` | System packages, sets `self.user = "sas"` |
| `bash.nix` | Zsh config (aliases, autosuggestions, highlighting) |
| `kitty.nix` | Kitty terminal. Uses `Catppuccin-Mocha` theme with `background_opacity 0.85` |
| `matugen/matugen.nix` | Matugen color generation for GTK/Qt/Kvantum/waybar |
| `noctalia-niri-colors.nix` | **Syncs Noctalia colors to niri live** via systemd path watcher |
| `pywal.nix` | Pywal (legacy, no longer imported) |
| `zen-browser.nix` | Zen browser config |
| `nvf.nix` | Neovim config via nvf |
| `dolphin.nix` | Dolphin file manager |
| `labwc.nix` | LabWC stacking WM config |
| `git.nix` | Git config |
| Various others | `audio_prod`, `video_prod`, `gamedev`, `gaming`, `vpn`, `syncthing`, `tmux`, `fastfetch`, `dolphin` |

## Important paths

| Path | Purpose |
|------|---------|
| `/home/sas/Pictures/Wallpapers/wallpaper.png` | Default wallpaper used by matugen on rebuild |
| `~/.config/noctalia/colors.json` | Noctalia's live color palette (updated on wallpaper change) |
| `~/.config/noctalia/settings.json` | Noctalia settings, includes hooks and wallpaper config |
| `~/.config/niri/colors.kdl` | Niri layout + border/focus-ring/shadow colors (generated by noctalia-niri-colors) |
| `~/.config/niri/config-nix.kdl` | Niri Nix-generated config (geometry-corner-radius) |
| `~/.config/niri/config.kdl` | Niri static config (input, window rules, binds, **no layout block**) |
| `~/.config/niri/binds.kdl` | Niri keybinds |
| `~/.config/gtk-3.0/colors.css` | GTK3 matugen colors |
| `~/.config/gtk-4.0/colors.css` | GTK4 matugen colors |
| `~/.config/qt5ct/colors/matugen.conf` | Qt5 matugen colors |
| `~/.config/qt6ct/colors/matugen.conf` | Qt6 matugen colors |
| `~/.config/Kvantum/matugen/matugen.kvconfig` | Kvantum theme config |
| `~/.config/Kvantum/matugen/matugen.svg` | Kvantum theme SVG |
| `~/.config/waybar/colors.css` | Waybar matugen colors |
| `~/.local/share/color-schemes/Matugen.colors` | KDE color scheme |

## build & deployment

```bash
nh os switch          # rebuild and switch (from repo root)
nh os boot -u         # rebuild, upgrade, and boot into it
sudo nixos-rebuild boot --flake .  # legacy
```

## testing

After every change, build without applying to check for errors:

```bash
cd /home/sas/new-nix-config
nixos-rebuild build --flake .
```

If this succeeds, the config is valid. If it errors, fix the errors before deploying.
Do NOT use `nh os switch` or `nh os boot` until a dry build passes cleanly.

Do NOT skip this step — even trivial typos or missing attributes will fail to build.

## Key known issues / things to be careful about

1. **Matugen activation runs every rebuild** — if the wallpaper path is wrong, no theme files are generated and all themed apps fall back to defaults. The activation script is non-fatal (doesn't block rebuilds), so failures are silent.
2. **Niri layout must NOT be in `config.kdl`** — it's fully managed by `noctalia-niri-colors` and lives in `colors.kdl`. If you add a `layout {}` block to `config.kdl`, niri will replace the entire layout from `colors.kdl` and border colors will be lost.
3. **niri config reload is instant** — `niri msg action load-config-file` applies `colors.kdl` changes without restarting niri.
4. **`noctalia-niri-colors` script needs `jq`** — installed system-wide via `base.nix`. The script uses absolute paths for `jq` and `niri`.
5. **Pywal** (`pywal.nix`) is no longer imported anywhere but the file still exists as a legacy module.
6. **Kitty** uses Catppuccin-Mocha theme with `background_opacity 0.85`, not matugen colors.
7. **Qt6 color scheme path** in `matugen.nix` points to qt5ct's path (`~/.config/qt5ct/colors/matugen.conf`) — this is intentional (same file used for both).