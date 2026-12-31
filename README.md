use `stow` to install these.

usage of stow:
`stow nvim` will 'install' everything in the 'nvim' folder in '..', so if this repo was cloned in ~, `stow nvim` is enough to 'install' the nvim dotfiles


## Laptop power (Arch Linux, optional)

Use Stow for the session and a root-owned copy for TLP. From this repo:

```sh
stow hypr quickshell
./system/install.sh --check   # no changes; also checks optional bar commands
./system/install.sh           # run as yourself; prompts for sudo
```

The installer checks dependencies (it doesn't install packages), copies
[`90-laptop.conf`](system/tlp/90-laptop.conf) into `/etc/tlp.d/`, enables
`tlp.service` and `tlp-pd.service`, and applies the policy. Run it again
after pulling system changes. Don't Stow `system/` or symlink root config into
your home directory. Settings in `/etc/tlp.conf` override drop-ins.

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
