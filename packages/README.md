# Packages

This directory records the package baseline from the reference Arch Linux
machine. The lists are plain text, one package per line, suitable for `pacman`
and AUR helpers.

## Files

- `native.txt` — explicitly installed packages provided by configured pacman
  repositories (including `base`, `base-devel`, and firmware/kernel packages).
- `aur.txt` — explicitly installed foreign packages (AUR or other custom
  sources).
- `versions.txt` — exact package versions captured from the reference machine
  for troubleshooting and comparison. It is informational; normal installs use
  `native.txt` and `aur.txt`.

## Install

```bash
sudo pacman -S --needed - < packages/native.txt
yay -S --needed - < packages/aur.txt
```

Install an AUR helper (for example `yay`) before using `aur.txt`. The reference
machine already lists `yay` in `aur.txt`; bootstrapping `yay` itself requires a
manual `git clone`/`makepkg` or `pacman -S --needed base-devel git` followed by
your preferred helper bootstrap procedure.

## Hardware and environment notes

The reference manifest includes machine-specific choices that may need review
on another PC:

- Kernel and microcode: `linux`, `linux-lts`, `linux-firmware`, `intel-ucode`
- Graphics: `xf86-video-amdgpu`, `xf86-video-ati`, `vulkan-radeon`, `vkd3d`,
  `lib32-vkd3d`
- Gaming and virtualisation utilities: `steam`, `lutris`, `mangohud`,
  `gamemode`, `proton-vpn-cli`
- Desktop services: `sddm`, `hyprland`, `hyprsunset`, `noctalia`, `pipewire`,
  `wireplumber`, `networkmanager`, `ufw`

Replace AMD/Intel-specific entries on machines with different hardware. Do not
remove `base` or `base-devel` from the manifest unless you intentionally manage
them separately.

## Rules

- Add packages to `native.txt` for repository packages and `aur.txt` for AUR
  packages.
- Keep the lists sorted and one package per line.
- Do not commit build directories, downloaded PKGBUILD sources, or credentials.
