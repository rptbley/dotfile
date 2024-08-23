My MacOS Terminal Settings
==========================

What I use
----------
- **[homebrew](https://brew.sh/)** for package manager.
- **[kitty](https://sw.kovidgoyal.net/kitty/)** for terminal emulator.
- **[neovim](https://neovim.io/)** for editing text, config etc.
- **[karabiner](https://karabiner-elements.pqrs.org/)** for keyboard custom keymapping.
- **[aerospace](https://github.com/nikitabobko/AeroSpace)** for window tiling manager.
- **[sketchybar](https://github.com/FelixKratz/SketchyBar)** for customizing macOS status bar.
- **[0xProto Nerd Font Mono](https://github.com/0xType/0xProto)** for font.
- **[sketchybar-app-font](https://github.com/kvndrsslr/sketchybar-app-font)** for sketchybar icon font.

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

7. Install aerospace
```bash
brew install --cask nikitabobko/tap/aerospace
```

8. Install sketchybar
```bash
brew tap FelixKratz/formulae
brew install sketchybar
```

9. Install sketchybar-app-font
```bash
curl -L https://github.com/kvndrsslr/sketchybar-app-font/releases/download/v1.0.16/sketchybar-app-font.ttf -o $HOME/Library/Fonts/sketchybar-app-font.ttf
```
