# System

This directory contains system-related configuration submodules and metadata.

## Layout

```text
system/
├── README.md
├── desktop/
│   ├── hypr/        # Hyprland configuration
│   ├── kitty/       # Kitty terminal
│   ├── noctalia/    # Noctalia templates, hooks, portable state
│   ├── btop/        # btop configuration
│   └── fastfetch/   # Fastfetch configuration
└── shell/
    └── zsh-config/  # Zsh and Bash shell configuration
```

## Notes

- Each directory is an independent Git repository linked as a submodule.
- Generated Noctalia colors are recreated from the wallpaper selected on each
  machine; app repositories may include starter output files that Noctalia
  overwrites on the next template application.
- Legacy notification/bar/launcher repositories (`dunst`, `rofi`, `waybar`) are
  intentionally not integrated because Noctalia supersedes them on this setup.
- Use `scripts/init-submodules.sh` to populate the directories and
  `installation/deploy-configs.sh` to copy them into `$HOME` safely.
