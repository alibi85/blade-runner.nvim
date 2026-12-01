# Blade Runner for Neovim, MacVim & Ghostty

A neon-noir dark colorscheme for **Neovim**, **Vim 9**, **MacVim**, **Ghostty**, and **macOS Terminal.app** — companion to [Blade Runner for Zed](https://github.com/alibi85/blade-runner-zed), with an optional Ghostty GPU bloom shader for neon glow.

![Blade Runner in Neovim and Ghostty](https://raw.githubusercontent.com/alibi85/blade-runner.nvim/assets/preview-ghostty-nvim.png)

> [!NOTE]
> **How the glow works:** The colorscheme provides the crisp neon-noir palette everywhere (Neovim, Vim 9, MacVim, Terminal.app, and any other terminal or Neovim GUI). Optional neon halation comes from Ghostty's GPU `custom-shader` on macOS and Linux — Neovim and Vim 9 (with this colorscheme), `tmux` (with truecolor passthrough), and CLIs using Ghostty's ANSI palette inherit the glow automatically. Other terminal editors (such as Helix, Kakoune, or `emacs -nw`) do not have bundled themes here and only glow if configured to use the terminal's default background and ANSI colors.

## Previews

### Git Diff (`nvim -d` inside Ghostty)

![Blade Runner Git Diff](https://raw.githubusercontent.com/alibi85/blade-runner.nvim/assets/preview-diff.png)

### Without Glow (MacVim & Non-Ghostty Terminals)

_Exact same palette rendered without a GPU shader — representative of MacVim, macOS Terminal.app, Kitty, WezTerm, Alacritty, iTerm2, and Neovim GUIs (such as Neovide)._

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
    transparent = false,     -- keep false if using Ghostty bloom shader (#141A28 check)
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

<details open>
<summary><strong>Ghostty</strong> (Theme + Optional GPU Bloom Shader)</summary>

Copy [`extras/ghostty/blade-runner`](extras/ghostty/blade-runner) and the optional two-pass bloom shaders ([`blade-runner-bloom-h.glsl`](extras/ghostty/blade-runner-bloom-h.glsl) + [`blade-runner-bloom-v.glsl`](extras/ghostty/blade-runner-bloom-v.glsl)) into `~/.config/ghostty/` (from a repo checkout, or from `~/.local/share/nvim/lazy/blade-runner.nvim/` if already installed via `lazy.nvim`):

```bash
mkdir -p ~/.config/ghostty/themes ~/.config/ghostty/shaders
cp extras/ghostty/blade-runner ~/.config/ghostty/themes/
cp extras/ghostty/blade-runner-bloom-h.glsl extras/ghostty/blade-runner-bloom-v.glsl ~/.config/ghostty/shaders/
```

Add to `~/.config/ghostty/config` and reload Ghostty:

```ini
theme = blade-runner

# Optional: enable neon syntax bloom (macOS & Linux)
# Remove or comment out these lines to return to the crisp palette
custom-shader = shaders/blade-runner-bloom.glsl
custom-shader-animation = false

# macOS only:
font-thicken = true
window-colorspace = display-p3
```

- **Theme-scoped activation:** The shader activates only when the Blade Runner background (`#141A28`) is on screen, leaving other Ghostty themes unaffected.
- **Non-Retina (`1x`) displays:** Set `BLOOM_SCALE` to `0.5` at the top of both `blade-runner-bloom-h.glsl` and `blade-runner-bloom-v.glsl` for crisp halation on standard-DPI monitors.
- **`tmux` inside Ghostty:** Enable 24-bit truecolor passthrough (e.g. `set -ag terminal-features ",*:RGB"`) so `#141A28` and exact syntax hexes reach the shader.

</details>

<details>
<summary><strong>Vim 9 &amp; MacVim</strong></summary>

Install as a native Vim package so the colorscheme, Python syntax fix, and `:help` docs load automatically:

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
<summary><strong>macOS Terminal.app</strong></summary>

Double-click [`extras/terminal-app/blade-runner.terminal`](extras/terminal-app/blade-runner.terminal) to import the profile into Terminal.app.

</details>

## Syntax Palette

`blade-runner-bloom-h.glsl` + `blade-runner-bloom-v.glsl` run a two-pass separable selective bloom: high-saturation syntax accents receive a soft neon halo for maximum readability, while variables, properties, strings, comments, and links stay crisp.

<!-- BEGIN GENERATED PALETTE -->
| Scope | No Glow / Glow | HEX |
| --- | :---: | --- |
| Background | <img src="assets/palette/background.svg" alt="Background #141A28" width="198" height="40"> | `#141A28` |
| Function / Method | <picture><source media="(prefers-color-scheme: dark)" srcset="assets/palette/function-dark.svg"><img src="assets/palette/function.svg" alt="render() no glow vs glow" width="198" height="40"></picture> | `#72E7CC` |
| Keyword | <picture><source media="(prefers-color-scheme: dark)" srcset="assets/palette/keyword-dark.svg"><img src="assets/palette/keyword.svg" alt="return no glow vs glow" width="198" height="40"></picture> | `#FF83A8` |
| Built-in Type | <picture><source media="(prefers-color-scheme: dark)" srcset="assets/palette/builtin-dark.svg"><img src="assets/palette/builtin.svg" alt="string no glow vs glow" width="198" height="40"></picture> | `#FF876D` |
| Number | <picture><source media="(prefers-color-scheme: dark)" srcset="assets/palette/number-dark.svg"><img src="assets/palette/number.svg" alt="2019 no glow vs glow" width="198" height="40"></picture> | `#FF5266` |
| Type / Interface | <picture><source media="(prefers-color-scheme: dark)" srcset="assets/palette/type-dark.svg"><img src="assets/palette/type.svg" alt="Tyrell no glow vs glow" width="198" height="40"></picture> | `#FFD088` |
| String | <picture><source media="(prefers-color-scheme: dark)" srcset="assets/palette/string-dark.svg"><img src="assets/palette/string.svg" alt="SELECT string" width="198" height="40"></picture> | `#FCEEA8` |
| Attribute / Constant | <picture><source media="(prefers-color-scheme: dark)" srcset="assets/palette/attribute-dark.svg"><img src="assets/palette/attribute.svg" alt="@inline no glow vs glow" width="198" height="40"></picture> | `#FEF998` |
| Operator / Bracket | <picture><source media="(prefers-color-scheme: dark)" srcset="assets/palette/operator-dark.svg"><img src="assets/palette/operator.svg" alt=":= { } no glow vs glow" width="198" height="40"></picture> | `#55A2FF` |
| Property / Field | <picture><source media="(prefers-color-scheme: dark)" srcset="assets/palette/property-dark.svg"><img src="assets/palette/property.svg" alt=".nexus" width="198" height="40"></picture> | `#AEE6FC` |
| Foreground / Var | <picture><source media="(prefers-color-scheme: dark)" srcset="assets/palette/foreground-dark.svg"><img src="assets/palette/foreground.svg" alt="deckard" width="198" height="40"></picture> | `#E8EEF5` |
| Comment | <picture><source media="(prefers-color-scheme: dark)" srcset="assets/palette/comment-dark.svg"><img src="assets/palette/comment.svg" alt="// note" width="198" height="40"></picture> | `#606870` |
| Link Text | <picture><source media="(prefers-color-scheme: dark)" srcset="assets/palette/link-text-dark.svg"><img src="assets/palette/link-text.svg" alt="[docs]" width="198" height="40"></picture> | `#FF6090` |
| Link URI | <picture><source media="(prefers-color-scheme: dark)" srcset="assets/palette/link-uri-dark.svg"><img src="assets/palette/link-uri.svg" alt="zed.dev" width="198" height="40"></picture> | `#20C8B0` |
<!-- END GENERATED PALETTE -->

&nbsp;

<p align="center">
  <img src="assets/footer.svg" alt="Blade Runner" width="600" height="68" /><br>
  <a href="LICENSE"><picture><source media="(prefers-color-scheme: light)" srcset="assets/badge-mit-light.png"><img src="assets/badge-mit.png" alt="License: MIT" width="98" height="26" /></picture></a>
</p>

<p align="center">
  <sub>Companion to <a href="https://github.com/alibi85/blade-runner-zed">Blade Runner for Zed</a></sub>
</p>
