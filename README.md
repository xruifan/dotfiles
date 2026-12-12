# dotfiles

Personal dotfiles managed with [GNU Stow](https://www.gnu.org/software/stow/), synced across desktop and laptops.

## Configs

- **Common**: zsh, kitty, tmux, nvim, opencode
- **linux-gnu**: hypr, sway, i3, waybar, swaync, i3blocks, picom, wofi, wlogout
- **darwin**: aerospace

## Fonts

- nerd-fonts
- maple-mono (NF-CN) → `~/.local/share/fonts/` (or AUR `maplemono-nf-cn`)
- adobe-source-han-sans-tw, adobe-source-han-sans-cn

## Prerequisites

```sh
sudo pacman -S stow zsh tmux neovim sway swaybg waybar swaync wofi grim slurp \
  wl-clipboard swaylock swayidle playerctl fcitx5 htop cliphist gammastep \
  swappy udiskie kanshi libappindicator-gtk3
yay -S wlogout   # AUR-only
```

oh-my-zsh:

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
git clone https://github.com/zsh-users/zsh-autosuggestions \
  ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting \
  ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting
git clone https://github.com/TamCore/autoupdate-oh-my-zsh-plugins \
  ~/.oh-my-zsh/custom/plugins/autoupdate
```

nvm: https://github.com/nvm-sh/nvm#installing-and-updating

tmux TPM:

```sh
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

Then `prefix + I` in tmux. Neovim 0.11+. opencode is optional.

## Usage

```sh
git clone https://github.com/xruifan/dotfiles.git ~/dotfiles
~/dotfiles/stow_dotfiles.sh
```

Re-run anytime; it aborts if a real file blocks a symlink.

## Per-machine overrides

`~/.zshenv.local` and `~/.zshrc.local` are sourced when present, never tracked. See `~/.zshrc.local.example`.

## Not tracked

Never commit these:

- `~/.zshenv.local`, `~/.zshrc.local`
- `~/.config/opencode/cli.json`
- `~/.config/opencode/service.json` (**contains a local service password**)

Only `opencode.json` is tracked.
