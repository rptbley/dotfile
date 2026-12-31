My MacOS Terminal Settings
==========================

What I use
----------
### Terminal
- **Rex** for local work. Font: Comic Code D2, theme: Darcula JB.
- **[Ghostty](https://ghostty.org/)** + **[tmux](https://github.com/tmux/tmux)** for watching server logs.
- **[iTerm2](https://iterm2.com/)** as a spare terminal (its settings are not tracked here).

### Shell and CLI
- **zsh** (plain, no framework) with [zsh-autosuggestions](https://github.com/zsh-users/zsh-autosuggestions) and [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting).
- **[mise](https://mise.jdx.dev/)** for Java / Node versions (replaces SDKMAN, nvm).
- **[lazygit](https://github.com/jesseduffield/lazygit)** for git TUI.
- **[zoxide](https://github.com/ajeetdsouza/zoxide)** for smarter `cd`, **[eza](https://github.com/eza-community/eza)** for `ls`.

### Editor
- **[neovim](https://neovim.io/)** ([LazyVim](https://www.lazyvim.org/)) for editing text, config etc.
- **[VS Code](https://code.visualstudio.com/)** with neovim as its editing engine.

### Window and keyboard
- **[AeroSpace](https://github.com/nikitabobko/AeroSpace)** for tiling window manager (does not start at login).
- **[Rectangle](https://rectangleapp.com/)** for simple window snapping.
- **[Karabiner-Elements](https://karabiner-elements.pqrs.org/)** for keyboard custom keymapping.

What is in this repository
--------------------------
| Path | Description |
| --- | --- |
| `aerospace/` | AeroSpace config |
| `claude/` | Claude Code settings, `CLAUDE.md` and agents (copies, not linked to `~/.claude`) |
| `ghostty/` | Ghostty config and theme |
| `git/` | git ignore patterns (used only when `core.excludesfile` is not set) |
| `karabiner/` | Karabiner-Elements config (automatic backups are ignored) |
| `kitty/` | kitty config, kept for reference (kitty is not installed now) |
| `lazygit/` | lazygit config |
| `mise/` | global Java / Node versions |
| `nvim/` | neovim config |
| `rex/` | Rex key bindings and theme |
| `tmux/` | tmux config and colors (plugins are ignored) |
| `vscode/` | my own VS Code extension, `gradle-jdk-auto` |
| `zsh/` | `zshrc` and git aliases |

Installation
------------
### 1. Install homebrew using macos terminal
```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### 2. Clone this project in .config folder
```bash
git clone git@github.com:rptbley/dotfile.git ~/.config
```
`git clone` needs an empty or missing `~/.config`, so move an existing one away first.

### 3. Install packages by homebrew
```bash
brew install eza fd fzf lazygit mise neovim ripgrep tmux zoxide zsh-autosuggestions zsh-syntax-highlighting
brew install --cask ghostty karabiner-elements rectangle
brew install --cask nikitabobko/tap/aerospace
```
Rex, iTerm2 and VS Code were installed without homebrew.

### 4. Link zsh and tmux config, install runtimes
```bash
ln -sf ~/.config/zsh/zshrc ~/.zshrc
ln -sf ~/.config/tmux/tmux.conf ~/.tmux.conf
mise install   # installs versions from ~/.config/mise/config.toml
```

### 5. Install tmux plugins
```bash
git clone https://github.com/tmux-plugins/tpm ~/.config/tmux/plugins/tpm
~/.config/tmux/plugins/tpm/bin/install_plugins
```

### 6. Install the VS Code extension
```bash
code --install-extension ~/.config/vscode/extensions/gradle-jdk-auto/gradle-jdk-auto-0.0.1.vsix
```

Fonts
-----
Font files are not in this repository. Install them in `~/Library/Fonts`.

- **Comic Code** (commercial): Ghostty.
- **[D2Coding](https://github.com/naver/d2codingfont)**: Hangul in Ghostty.
- **Comic Code D2**: Comic Code merged with D2Coding Hangul, for Rex.

### Patch Comic Code
Comic Code ships without the monospace flags, so some terminals (e.g. kitty) do not list it.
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
