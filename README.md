# Blade Runner for Neovim, MacVim & Ghostty

A neon-noir dark colorscheme for **Neovim**, **MacVim / Vim 9**, **Ghostty**, and **macOS Terminal.app** — matching [Blade Runner for Zed](https://github.com/alibi85/blade-runner-zed), with an optional Ghostty GPU bloom shader for neon glow.

## Syntax Palette

<!-- BEGIN GENERATED PALETTE -->
| Scope | Standard | Ghostty Bloom | HEX |
| --- | :---: | :---: | --- |
| Background | <img src="assets/palette/background.png" alt="Background #141A28" width="156" height="34"> | <img src="assets/palette/background.png" alt="Background #141A28" width="156" height="34"> | `#141A28` |
| Function / Method | <img src="assets/palette/function.png" alt="render() standard" width="156" height="34"> | <img src="assets/palette/function-glow.png" alt="render() glow" width="156" height="34"> | `#72E7CC` |
| Keyword | <img src="assets/palette/keyword.png" alt="return standard" width="156" height="34"> | <img src="assets/palette/keyword-glow.png" alt="return glow" width="156" height="34"> | `#FF83A8` |
| Built-in Type | <img src="assets/palette/builtin.png" alt="string standard" width="156" height="34"> | <img src="assets/palette/builtin-glow.png" alt="string glow" width="156" height="34"> | `#FF876D` |
| Number | <img src="assets/palette/number.png" alt="2019 standard" width="156" height="34"> | <img src="assets/palette/number-glow.png" alt="2019 glow" width="156" height="34"> | `#FF5266` |
| Type / Interface | <img src="assets/palette/type.png" alt="Replicant standard" width="156" height="34"> | <img src="assets/palette/type-glow.png" alt="Replicant glow" width="156" height="34"> | `#FFD088` |
| String | <img src="assets/palette/string.png" alt="SELECT id standard" width="156" height="34"> | <img src="assets/palette/string-glow.png" alt="SELECT id glow" width="156" height="34"> | `#FCEEA8` |
| Attribute / Constant | <img src="assets/palette/attribute.png" alt="@inline standard" width="156" height="34"> | <img src="assets/palette/attribute-glow.png" alt="@inline glow" width="156" height="34"> | `#FEF998` |
| Operator / Bracket | <img src="assets/palette/operator.png" alt=":= { } standard" width="156" height="34"> | <img src="assets/palette/operator-glow.png" alt=":= { } glow" width="156" height="34"> | `#55A2FF` |
| Property / Field | <img src="assets/palette/property.png" alt=".nexus" width="156" height="34"> | <img src="assets/palette/property.png" alt=".nexus" width="156" height="34"> | `#AEE6FC` |
| Foreground / Var | <img src="assets/palette/foreground.png" alt="deckard" width="156" height="34"> | <img src="assets/palette/foreground.png" alt="deckard" width="156" height="34"> | `#E8EEF5` |
| Comment | <img src="assets/palette/comment.png" alt="// replicant" width="156" height="34"> | <img src="assets/palette/comment.png" alt="// replicant" width="156" height="34"> | `#606870` |
| Link Text | <img src="assets/palette/link-text.png" alt="[docs]" width="156" height="34"> | <img src="assets/palette/link-text.png" alt="[docs]" width="156" height="34"> | `#FF6090` |
| Link URI | <img src="assets/palette/link-uri.png" alt="zed.dev" width="156" height="34"> | <img src="assets/palette/link-uri.png" alt="zed.dev" width="156" height="34"> | `#20C8B0` |
<!-- END GENERATED PALETTE -->

## Preview

### Neovim + Ghostty (GPU Bloom Shader)

![Blade Runner in Neovim and Ghostty](https://raw.githubusercontent.com/alibi85/blade-runner.nvim/assets/preview-ghostty-nvim.png)

### Git Diff (`nvim -d`)

![Blade Runner Git Diff](https://raw.githubusercontent.com/alibi85/blade-runner.nvim/assets/preview-diff.png)

### MacVim

![Blade Runner in MacVim](https://raw.githubusercontent.com/alibi85/blade-runner.nvim/assets/preview-macvim.png)

## Installation

<details open>
<summary><strong>Neovim</strong> (<code>lazy.nvim</code>)</summary>

```lua
{
  "alibi85/blade-runner.nvim",
  lazy = false,
  priority = 1000,
  opts = {
    rainbow_brackets = true, -- Tree-sitter bracket colors
    sql_strings = true,      -- bold SQL keywords inside strings
    transparent = false,     -- transparent background
    terminal_colors = true,  -- set vim.g.terminal_color_0..15
    on_highlights = nil,     -- function(highlights, palette) end
  },
  config = function(_, opts)
    require("blade-runner").setup(opts)
    vim.cmd.colorscheme("blade-runner")
  end,
}
```

Calling `setup()` is optional — `:colorscheme blade-runner` works out of the box with default options. See `:help blade-runner` for full documentation.

</details>

<details>
<summary><strong>MacVim / Vim 9</strong></summary>

Install as a Vim package so the colorscheme, Python syntax fix, and help docs load automatically:

```bash
mkdir -p ~/.vim/pack/themes/start
git clone https://github.com/alibi85/blade-runner.nvim.git ~/.vim/pack/themes/start/blade-runner.nvim
```

Add to `~/.vimrc` (or `~/.gvimrc` — see [`extras/vim/gvimrc.example`](extras/vim/gvimrc.example)):

```vim
syntax on
set termguicolors
colorscheme blade-runner
```

</details>

<details>
<summary><strong>Ghostty</strong></summary>

Copy [`extras/ghostty/blade-runner`](extras/ghostty/blade-runner) into `~/.config/ghostty/themes/`:

```bash
mkdir -p ~/.config/ghostty/themes
cp extras/ghostty/blade-runner ~/.config/ghostty/themes/
```

Add to `~/.config/ghostty/config`:

```ini
theme = blade-runner

# macOS only:
font-thicken = true
window-colorspace = display-p3
```

</details>

<details>
<summary><strong>macOS Terminal.app</strong></summary>

Double-click [`extras/terminal-app/blade-runner.terminal`](extras/terminal-app/blade-runner.terminal) to import the profile into Terminal.app.

</details>

&nbsp;

## How do I enable the glow seen in the screenshot?

The glow requires [Ghostty](https://ghostty.org) (including Neovim or Vim running inside Ghostty, on macOS and Linux). MacVim and macOS Terminal.app do not support custom shaders and render the standard crisp palette shown in the MacVim screenshot.

1. Install Ghostty and enable the `blade-runner` theme above
2. Copy [`extras/ghostty/blade-runner-bloom.glsl`](extras/ghostty/blade-runner-bloom.glsl) into `~/.config/ghostty/shaders/`:

```bash
mkdir -p ~/.config/ghostty/shaders
cp extras/ghostty/blade-runner-bloom.glsl ~/.config/ghostty/shaders/
```

3. Add to `~/.config/ghostty/config`:

```ini
custom-shader = shaders/blade-runner-bloom.glsl
```

The shader activates only on the Blade Runner theme, glowing syntax highlights while keeping regular text, strings, and comments crisp.

&nbsp;

<p align="center">
  <img src="assets/footer.svg" alt="Blade Runner" width="600" height="68" /><br>
  <a href="LICENSE"><picture><source media="(prefers-color-scheme: light)" srcset="assets/badge-mit-light.png"><img src="assets/badge-mit.png" alt="License: MIT" width="98" height="26" /></picture></a>
</p>

<p align="center">
  <sub>Companion to <a href="https://github.com/alibi85/blade-runner-zed">Blade Runner for Zed</a></sub>
</p>
