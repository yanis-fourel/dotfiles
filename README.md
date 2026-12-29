use `stow` to install these.

usage of stow:
`stow nvim` will 'install' everything in the 'nvim' folder in '..', so if this repo was cloned in ~, `stow nvim` is enough to 'install' the nvim dotfiles


# Zellij

Run `stow bin zellij` and keep `~/bin` on `PATH`. Tested with Zellij 0.46.2.
Config edits reload automatically.

- `Super+Enter` opens Ghostty on the shared `root` session. Use `ta` in Zsh or
  Nushell to return to `root` without nesting sessions.
- `Super+J` opens the floating Kitty journal. Detach to keep Neovim open;
  quit Neovim to get a fresh Obsidian daily picker next time.

- `Ctrl+A` is the prefix: `c` new tab, `,` rename, `%` / `"` split, arrows to focus,
  `z` zoom, `x` close a pane, `s` sessions, `L` last session, `d` detach.
- `Ctrl+Alt+Left/Right` changes tabs. Add Shift to reorder. Use
  `Ctrl+Alt+Shift+Q/W/F/P/B/J/L/U/Y` or the prefix and `1`–`9` to jump directly.
- `Ctrl+U` enters scroll mode except in Vim/Neovim (requires `jq`). Use `j/k`,
  `Ctrl+U/D`, `/`, `n/N`, and `Esc` or `q`. Press `e` to open scrollback in `$EDITOR`.
- `Ctrl+F` picks `root` or a directory under `~/code` with Walker.
  `zellij-sessionizer PATH` skips the picker.
- `Ctrl+P` opens the session manager unless `~/dz/playgrouds/_templates` exists.
  With that original template directory, it creates a playground using Walker and Zenity.


# Fonts

- Can get the Symbols only nerd font at https://www.nerdfonts.com/font-downloads, search "Symbols Only"
- Can get the Emoji font at https://fonts.google.com/noto/specimen/Noto+Emoji


# Archived config

The following config have been deleted from the git repository since no longer
in use:
- omp
- picom
- tofi
- waybar
- i3
- nix
- vim

If you want to recover them, you can `git checkout archive/omp_picom_tofi_waybar_i3_nix_vim`
