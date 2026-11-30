# Blade Runner for Neovim, MacVim & Ghostty

A neon-noir dark colorscheme for **Neovim**, **MacVim / Vim 9**, **Ghostty**, and **macOS Terminal.app** — matching [Blade Runner for Zed](https://github.com/alibi85/blade-runner-zed), with a cross-platform Ghostty GPU bloom shader for optical neon glow on any font.

## Syntax Palette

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

## Preview

### Neovim + Ghostty (GPU Bloom Shader)

![Blade Runner in Neovim and Ghostty](assets/preview-ghostty-nvim.png)

### Git Diff (`nvim -d`)

![Blade Runner Git Diff](assets/preview-diff.png)

### MacVim

![Blade Runner in MacVim](assets/preview-macvim.png)

## Installation

### Neovim (`lazy.nvim`)

```lua
{
  "alibi85/blade-runner.nvim",
  lazy = false,
  priority = 1000,
  opts = {
    rainbow_brackets = true, -- Tree-sitter bracket depth colors (debounced)
    sql_strings = true,      -- bold curated SQL keywords inside string literals
    transparent = false,     -- transparent background for terminal compositors
    terminal_colors = true,  -- set vim.g.terminal_color_0..15
    on_highlights = nil,     -- function(highlights, palette) end
  },
  config = function(_, opts)
    require("blade-runner").setup(opts)
    vim.cmd.colorscheme("blade-runner")
  end,
}
```

`:colorscheme blade-runner` also works with default options without calling `setup()`, includes full Vim regex syntax fallbacks for buffers without Tree-sitter parsers, and automatically cleans up all extmarks and autocmds if you switch to another colorscheme.

### Ghostty (Theme + Optical Neon Bloom Shader)

Copy the Ghostty theme and GLSL bloom shader into `~/.config/ghostty/`:

```bash
mkdir -p ~/.config/ghostty/themes ~/.config/ghostty/shaders
cp extras/ghostty/blade-runner ~/.config/ghostty/themes/
cp extras/ghostty/blade-runner-bloom.glsl ~/.config/ghostty/shaders/
```

Add to `~/.config/ghostty/config`:

```ini
theme = blade-runner
custom-shader = shaders/blade-runner-bloom.glsl

# macOS only (keeps extras/ghostty/blade-runner portable to Linux):
font-thicken = true            # match CoreText/Zed stroke weight
window-colorspace = display-p3 # match Zed's Display P3 output
```

- **Works with any font** on macOS and Linux (Metal / OpenGL / Vulkan).
- **Canvas-locked:** Activates only on the Blade Runner canvas (`#141A28` / `#1B2335` / `#101520`) — leaving non-Blade-Runner dark and light themes bit-identical (`0` changed pixels).
- **Zero-bleed hierarchy:** Functions, keywords, built-in types, types, numbers, constants, and operators receive calibrated per-tier Gaussian halos (tuned for 2x Retina; set `#define BLOOM_SCALE 0.5` at the top of the shader on 1x displays) while foreground text, strings, properties, comments, Markdown links, and tinted diff/diagnostic surfaces stay crisp.

### MacVim / Vim 9

Copy [`colors/blade-runner.vim`](colors/blade-runner.vim) into `~/.vim/colors/`:

```bash
mkdir -p ~/.vim/colors
cp colors/blade-runner.vim ~/.vim/colors/
```

Add to `~/.vimrc` (or `~/.gvimrc` — see [`extras/macvim/gvimrc.example`](extras/macvim/gvimrc.example) for recommended Go syntax flags):

```vim
syntax on
set termguicolors
colorscheme blade-runner
```

Includes full 256-color `cterm` fallbacks for terminals running Vim without `termguicolors`.

### macOS Terminal.app

Double-click [`extras/terminal_app/Blade Runner.terminal`](extras/terminal_app/Blade%20Runner.terminal) to import the profile into Terminal.app (configured with stock macOS `Menlo-Regular` and the full Blade Runner terminal palette).

&nbsp;

<p align="center">
  <img src="assets/footer.svg" alt="Blade Runner" width="600" height="68" /><br>
  <a href="LICENSE"><picture><source media="(prefers-color-scheme: light)" srcset="assets/badge-mit-light.png"><img src="assets/badge-mit.png" alt="License: MIT" width="98" height="26" /></picture></a>
</p>

<p align="center">
  <sub>Companion to <a href="https://github.com/alibi85/blade-runner-zed">Blade Runner for Zed</a></sub>
</p>
