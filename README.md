My MacOS Terminal Settings
==========================

What I use
----------
- **[kitty](https://sw.kovidgoyal.net/kitty/)** for terminal emulator.
- **[neovim](https://neovim.io/)** for editing text, config etc.
- **[deno](https://deno.com/)** for run markdown preview.
- **[oh-my-zsh](https://ohmyz.sh/#install)** for powerful terminal.
- **[powerlevel10k](https://github.com/romkatv/powerlevel10k)** for beautiful terminal command line.
- **[yabai](https://github.com/koekeishiya/yabai)** for window manager.
- **[skhd](https://github.com/koekeishiya/skhd)** for yabai keymapping.
- **[karabiner](https://karabiner-elements.pqrs.org/)** for keyboard custom keymapping.

How to apply this config
-------------------------------
### Install homebrew using macos terminal.

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### Using homebrew, install others in order.
1. Install font first.
```bash
brew install --cask font-0xproto-nerd-font
```

2. Install kitty.
```bash
brew install --cask kitty
```

3. Clone this project in .config folder.
```bash
git clone git@github.com:rptbley/dotfile.git ~/.config/
```
or
```bash
cd ~/.config
git clone git@github.com:rptbley/dotfile.git .
```

4. Press **cmd + ctrl + ,** for reload kitty preferences.
5. Install neovim and deno for peek plugin.
```bash
brew install neovim deno
```

6. Install karabiner
```bash
brew install --cask karabiner-elements
```

Installation
------------
### Install homebrew using macos terminal.

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### Install packages by homebrew
```bash
brew install deno eza fd fzf lazygit neovim nvm tmux tree-sitter
brew install --cask karabiner-elements kitty raycast
brew install koekeishiya/formulae/yabai
brew install koekeishiya/formulae/skhd
```
