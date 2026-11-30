# Blade Runner for Neovim, MacVim & Ghostty

A neon-noir dark colorscheme for **Neovim**, **MacVim / Vim 9**, and **Ghostty** — matching [Blade Runner for Zed](https://github.com/alibi85/blade-runner-zed), with an optional Ghostty GPU bloom shader for cross-platform optical neon glow on any font.

## Installation

### Neovim (`lazy.nvim`)

```lua
{
  "alibi85/blade-runner.nvim",
  lazy = false,
  priority = 1000,
  opts = {
    rainbow_brackets = true, -- built-in Tree-sitter bracket depth colors
    sql_strings = true,      -- bold curated SQL keywords inside string literals
    transparent = false,
    terminal_colors = true,
  },
  config = function(_, opts)
    require("blade-runner").setup(opts)
    vim.cmd.colorscheme("blade-runner")
  end,
}
```

### MacVim / Vim 9

Copy `colors/blade-runner.vim` into `~/.vim/colors/`:

```bash
mkdir -p ~/.vim/colors
cp colors/blade-runner.vim ~/.vim/colors/
```

Add to `~/.vimrc` (or `~/.gvimrc` — see [`extras/macvim/gvimrc.example`](extras/macvim/gvimrc.example)):

```vim
syntax on
set termguicolors
colorscheme blade-runner
```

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
font-thicken = true # macOS: match CoreText/Zed stroke weight
```

The shader runs on the GPU (macOS and Linux) with **any** font and locks itself to the Blade Runner canvas (`#141A28`) and palette hex codes, so functions, keywords, numbers, types, and operators bloom while foreground text, strings, properties, and comments stay crisp.

### macOS Terminal.app

Double-click [`extras/terminal_app/Blade Runner.terminal`](extras/terminal_app/Blade%20Runner.terminal) to import the profile into Terminal.app.

## License

[MIT](LICENSE)
