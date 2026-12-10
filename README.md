My MacOS Terminal Settings
==========================

What I use
----------
- **[kitty](https://sw.kovidgoyal.net/kitty/)** for terminal emulator.
- **[neovim](https://neovim.io/)** for editing text, config etc.
- **[deno](https://deno.com/)** for run markdown preview.
- **zsh** (plain, no framework) with [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) and [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting).
- **[mise](https://mise.jdx.dev/)** for Java / Node versions (replaces SDKMAN, nvm).
- **[lazygit](https://github.com/jesseduffield/lazygit)** for git TUI.
- **[zoxide](https://github.com/ajeetdsouza/zoxide)** for smarter `cd`.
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
brew install deno eza fd fzf lazygit mise neovim tmux tree-sitter zoxide zsh-autosuggestions zsh-syntax-highlighting fonttools
brew install --cask karabiner-elements kitty raycast
brew install koekeishiya/formulae/yabai
brew install koekeishiya/formulae/skhd
```

### Link zsh config and install runtimes
```bash
ln -sf ~/.config/zsh/zshrc ~/.zshrc
mise install   # installs versions from ~/.config/mise/config.toml
```

### Comic Code font for kitty
Comic Code ships without the monospace flags, so kitty does not list it.
Patch the installed fonts with fonttools (`brew install fonttools`), then re-add them to `~/Library/Fonts`:
```bash
PY="$(brew --prefix fonttools)/libexec/bin/python"
"$PY" - ~/Library/Fonts/Comic\ Code*.otf <<'PYEOF'
import sys
from fontTools.ttLib import TTFont
for p in sys.argv[1:]:
    f = TTFont(p)
    f["post"].isFixedPitch = 1
    if f["OS/2"].panose.bFamilyType == 0:
        f["OS/2"].panose.bFamilyType = 2
    f["OS/2"].panose.bProportion = 9
    if "CFF " in f:
        f["CFF "].cff.topDictIndex[0].isFixedPitch = 1
    f.save(p)
PYEOF
```
