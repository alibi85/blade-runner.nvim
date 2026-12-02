#!/usr/bin/env python3
"""Headless end-to-end verification of Blade Runner Ghostty shaders on real Linux Ghostty.

Launches the actual Linux Ghostty binary under Xvfb + Mesa llvmpipe (OpenGL 4.3+),
captures live X11 framebuffer screenshots, and asserts:
  1. Zero custom-shader compile/link/runtime errors in Ghostty stderr, and exact
     2-pass shader load count (never duplicated).
  2. Default Linux blending (alpha-blending = linear-corrected): bloom activates on
     theme = blade-runner across teal (#72E7CC), pink (#FF83A8), and yellow (#FEF998)
     with strong visible halo delta vs plain (no-shader) baseline, while non-glowing
     text (#E8EEF5 / #606870) stays untouched.
  3. Explicit linear blending (alpha-blending = linear): same full bloom verification.
     (Note: Ghostty 1.4.0's Linux EGL/OpenGL Target.zig unconditionally binds a
     GL_SRGB8_ALPHA8 render target with GL_FRAMEBUFFER_SRGB enabled, so Ghostty 1.4.0
     itself double-gamma-washes alpha-blending = native even with zero custom shaders;
     sRGB RGBA8 / native shader behavior is verified in scripts/test_shader.py.)
  4. Non-Blade-Runner theme (#1E1E2E): strict 0/255 passthrough with shaders enabled.
  5. Real Neovim running blade-runner.nvim inside real Linux Ghostty 1.4.0: bloom
     activates on glowing Python syntax (including CursorLine #1B2335) while comments
     and plain text stay crisp.
"""

import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
from PIL import Image

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
THEME_SRC = os.path.join(REPO_ROOT, "extras", "ghostty", "blade-runner")
SHADER_H_SRC = os.path.join(REPO_ROOT, "extras", "ghostty", "blade-runner-bloom-h.glsl")
SHADER_V_SRC = os.path.join(REPO_ROOT, "extras", "ghostty", "blade-runner-bloom-v.glsl")

BG_BR = (0x14, 0x1A, 0x28)
BG_OTHER = (0x1E, 0x1E, 0x2E)

# Truecolor test card printed inside real Ghostty:
# - Lines 3, 5, 7: glowing Blade Runner tokens (teal #72E7CC, pink #FF83A8, yellow #FEF998)
# - Line 11: non-glowing crisp text (#E8EEF5) and comment (#606870) isolated from glowing rows
PRINT_SCRIPT = r"""
printf '\033[?25l\033[2J\033[H'
printf '\n\n'
printf '    \033[38;2;114;231;204mFUNC_TEAL  #72E7CC  ████████\033[0m\n\n'
printf '    \033[38;2;255;131;168mKEYW_PINK  #FF83A8  ████████\033[0m\n\n'
printf '    \033[38;2;254;249;152mSTR_YELLOW #FEF998  ████████\033[0m\n\n\n\n'
printf '    \033[38;2;232;238;245mPLAIN_WHITE #E8EEF5\033[0m   \033[38;2;96;104;112mCOMMENT #606870\033[0m\n'
touch "$READY_FILE"
sleep 25
"""

NVIM_DEMO_PY = """
def evaluate_subject(delta, retries):
    if delta >= 42 and True:
        return False
    return None






# plain comment line stays crisp in Neovim
"""

NVIM_INIT_LUA_TMPL = """
vim.opt.rtp:prepend({repo_root!r})
vim.opt.rtp:append({repo_after!r})
vim.o.termguicolors = true
vim.o.swapfile = false
vim.o.backup = false
vim.o.undofile = false
vim.o.number = false
vim.o.signcolumn = "no"
vim.o.laststatus = 0
vim.o.showmode = false
vim.o.ruler = false
vim.o.cmdheight = 1
vim.o.cursorline = true
vim.opt.shortmess:append("I")
vim.opt.fillchars = {{ eob = " " }}
vim.cmd("syntax on")
vim.cmd("colorscheme blade-runner")
vim.api.nvim_create_autocmd("VimEnter", {{
  callback = function()
    vim.api.nvim_win_set_cursor(0, {{ 2, 0 }})
    vim.cmd("redraw!")
    vim.defer_fn(function()
      local f = io.open(os.getenv("READY_FILE"), "w")
      if f then f:close() end
    end, 400)
  end,
}})
"""

SHADER_ERROR_RE = re.compile(
    r"(shader.*(fail|error|invalid)|failed to (compile|link|load).*shader|custom[- ]shader.*error|glCompileShader|glLinkProgram)",
    re.I,
)


def hex_dist(a, b):
    return max(abs(a[0] - b[0]), abs(a[1] - b[1]), abs(a[2] - b[2]))


def count_bg_and_fg(img, bg_rgb):
    raw = img.tobytes()
    br, bg, bb = bg_rgb
    bg_cnt = 0
    fg_cnt = 0
    for i in range(0, len(raw), 3):
        r, g, b = raw[i], raw[i + 1], raw[i + 2]
        if r == 0 and g == 0 and b == 0:
            continue
        if abs(r - br) <= 2 and abs(g - bg) <= 2 and abs(b - bb) <= 2:
            bg_cnt += 1
        elif (
            (abs(r - 0x72) <= 35 and abs(g - 0xE7) <= 35 and abs(b - 0xCC) <= 35)
            or (abs(r - 0xFF) <= 35 and abs(g - 0x83) <= 35 and abs(b - 0xA8) <= 35)
        ):
            fg_cnt += 1
    return bg_cnt, fg_cnt


def capture_root(out_png):
    r = subprocess.run(["import", "-window", "root", out_png], capture_output=True, text=True)
    if r.returncode != 0:
        raise RuntimeError(f"import -window root failed: {r.stderr}")
    return Image.open(out_png).convert("RGB")


def find_terminal_bbox(img, bg_rgb):
    w, h = img.size
    raw = img.tobytes()
    br, bg, bb = bg_rgb
    x0, y0, x1, y1 = w, h, -1, -1
    for y in range(h):
        row_off = y * w * 3
        for x in range(w):
            o = row_off + x * 3
            if abs(raw[o] - br) <= 2 and abs(raw[o + 1] - bg) <= 2 and abs(raw[o + 2] - bb) <= 2:
                if x < x0: x0 = x
                if y < y0: y0 = y
                if x > x1: x1 = x
                if y > y1: y1 = y
    assert x1 > x0 + 200 and y1 > y0 + 150, f"Terminal window bbox not found for bg {bg_rgb}: {(x0, y0, x1, y1)}"
    return (x0, y0, x1 + 1, y1 + 1)


def summarize_stderr(stderr_txt):
    out = []
    dmabuf_cnt = 0
    for line in stderr_txt.splitlines():
        if "failed to export DMABUF" in line:
            dmabuf_cnt += 1
            if dmabuf_cnt == 1:
                out.append(line)
        else:
            out.append(line)
    if dmabuf_cnt > 1:
        out.append(f"... ({dmabuf_cnt - 1} more repeated DMABUF fallback warnings suppressed)")
    return "\n".join(out).strip() or "(empty)"


def run_case(ghostty_bin, out_dir, name, bg_rgb, alpha_blending, enable_shaders, use_br_theme, mode="ansi"):
    print(
        f"\n=== Case: {name} (mode={mode}, theme={'blade-runner' if use_br_theme else '#1E1E2E'}, "
        f"alpha-blending={alpha_blending}, shaders={enable_shaders}) ===",
        flush=True,
    )
    with tempfile.TemporaryDirectory() as td:
        cfg_dir = os.path.join(td, "ghostty")
        themes_dir = os.path.join(cfg_dir, "themes")
        shaders_dir = os.path.join(cfg_dir, "shaders")
        os.makedirs(themes_dir)
        os.makedirs(shaders_dir)
        shutil.copy2(THEME_SRC, os.path.join(themes_dir, "blade-runner"))
        shutil.copy2(SHADER_H_SRC, os.path.join(shaders_dir, "blade-runner-bloom-h.glsl"))
        shutil.copy2(SHADER_V_SRC, os.path.join(shaders_dir, "blade-runner-bloom-v.glsl"))

        cfg_lines = [
            "window-decoration = none",
            "window-width = 72",
            "window-height = 18",
            "window-padding-x = 24",
            "window-padding-y = 24",
            "font-size = 16",
            "cursor-style = bar",
            "cursor-style-blink = false",
            "gtk-single-instance = false",
            "confirm-close-surface = false",
            "window-save-state = never",
            f"alpha-blending = {alpha_blending}",
        ]
        if use_br_theme:
            cfg_lines.append("theme = blade-runner")
        else:
            cfg_lines.append("background = #1E1E2E")
            cfg_lines.append("foreground = #CDD6F4")

        if enable_shaders:
            cfg_lines.extend([
                f"custom-shader = {os.path.join(shaders_dir, 'blade-runner-bloom-h.glsl')}",
                f"custom-shader = {os.path.join(shaders_dir, 'blade-runner-bloom-v.glsl')}",
                "custom-shader-animation = false",
            ])

        # Load config solely via XDG_CONFIG_HOME/ghostty/config (passing --config-file
        # as well would load the same file twice and duplicate custom-shader passes).
        cfg_path = os.path.join(cfg_dir, "config")
        with open(cfg_path, "w") as f:
            f.write("\n".join(cfg_lines) + "\n")

        ready_file = os.path.join(td, "ready")
        script_path = os.path.join(td, "run.sh")
        if mode == "nvim":
            demo_py = os.path.join(td, "demo.py")
            init_lua = os.path.join(td, "init.lua")
            with open(demo_py, "w") as f:
                f.write(NVIM_DEMO_PY)
            with open(init_lua, "w") as f:
                f.write(NVIM_INIT_LUA_TMPL.format(
                    repo_root=REPO_ROOT,
                    repo_after=os.path.join(REPO_ROOT, "after"),
                ))
            with open(script_path, "w") as f:
                f.write(f"#!/usr/bin/env bash\nexec nvim -u {init_lua} {demo_py}\n")
        else:
            with open(script_path, "w") as f:
                f.write("#!/usr/bin/env bash\n" + PRINT_SCRIPT)
        os.chmod(script_path, 0o755)

        env = os.environ.copy()
        env["XDG_CONFIG_HOME"] = td
        env["READY_FILE"] = ready_file
        env["LIBGL_ALWAYS_SOFTWARE"] = "true"
        env["GALLIUM_DRIVER"] = "llvmpipe"
        env["__GLX_VENDOR_LIBRARY_NAME"] = "mesa"
        env["GDK_BACKEND"] = "x11"

        stderr_path = os.path.join(td, "stderr.log")
        stderr_f = open(stderr_path, "w")
        proc = subprocess.Popen(
            [ghostty_bin, "--gtk-single-instance=false", "-e", script_path],
            env=env,
            stdout=subprocess.DEVNULL,
            stderr=stderr_f,
        )

        out_png = os.path.join(out_dir, f"{name}.png")
        img = None
        deadline = time.time() + 25.0
        try:
            while time.time() < deadline:
                if proc.poll() is not None:
                    break
                if os.path.exists(ready_file):
                    try:
                        cand = capture_root(out_png)
                        bg_cnt, fg_cnt = count_bg_and_fg(cand, bg_rgb)
                        if bg_cnt >= 40000 and fg_cnt >= 25:
                            time.sleep(0.8)
                            img = capture_root(out_png)
                            break
                    except Exception:
                        pass
                time.sleep(0.4)
        finally:
            if proc.poll() is None:
                proc.terminate()
                try:
                    proc.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    proc.kill()
                    proc.wait()
            stderr_f.close()

        stderr_txt = open(stderr_path).read()
        print("--- ghostty stderr ---", flush=True)
        print(summarize_stderr(stderr_txt), flush=True)
        print("----------------------", flush=True)

        bad = SHADER_ERROR_RE.search(stderr_txt)
        assert not bad, f"Ghostty logged a shader error in {name}: {bad.group(0)}\n{stderr_txt}"

        loaded_shaders = re.findall(r"loaded custom shader path=", stderr_txt)
        expected_loads = 2 if enable_shaders else 0
        assert len(loaded_shaders) == expected_loads, (
            f"Expected {expected_loads} loaded custom shaders in {name}, got {len(loaded_shaders)}\n{stderr_txt}"
        )

        assert img is not None, f"Timed out waiting for Ghostty to render {name} (rc={proc.returncode})\n{stderr_txt}"

        bbox = find_terminal_bbox(img, bg_rgb)
        cropped = img.crop(bbox)
        cropped.save(out_png)
        print(
            f"Captured {name}.png: bg=#{bg_rgb[0]:02x}{bg_rgb[1]:02x}{bg_rgb[2]:02x}, "
            f"bbox={bbox}, size={cropped.size}",
            flush=True,
        )
        return cropped


def diff_stats(img_a, img_b, bg_rgb):
    assert img_a.size == img_b.size, f"Size mismatch: {img_a.size} vs {img_b.size}"
    w, h = img_a.size
    pa, pb = img_a.load(), img_b.load()
    max_d = 0
    halo_px = 0
    for y in range(4, h - 4):
        for x in range(4, w - 4):
            a, b = pa[x, y], pb[x, y]
            d = hex_dist(a, b)
            if d > max_d:
                max_d = d
            if hex_dist(b, bg_rgb) <= 2 and d >= 5:
                halo_px += 1
    return max_d, halo_px


def band_max_diff(img_bloom, img_plain, y0_frac, y1_frac):
    w, h = img_bloom.size
    y0 = max(4, int(h * y0_frac))
    y1 = min(h - 4, int(h * y1_frac))
    pa, pb = img_bloom.load(), img_plain.load()
    mx = 0
    for y in range(y0, y1):
        for x in range(4, w - 4):
            d = hex_dist(pa[x, y], pb[x, y])
            if d > mx:
                mx = d
    return mx


def main():
    if len(sys.argv) < 2:
        print("Usage: test_ghostty_linux.py <path-to-ghostty-bin> [artifacts_dir]", file=sys.stderr)
        sys.exit(2)

    ghostty_bin = sys.argv[1]
    out_dir = sys.argv[2] if len(sys.argv) > 2 else tempfile.mkdtemp(prefix="ghostty_e2e_")
    os.makedirs(out_dir, exist_ok=True)

    ver = subprocess.run([ghostty_bin, "+version"], capture_output=True, text=True)
    print("Ghostty version:\n" + (ver.stdout or ver.stderr).strip(), flush=True)

    # 1. Linux default alpha-blending = linear-corrected (with vs without shaders)
    lc_plain = run_case(ghostty_bin, out_dir, "01_linux_linear_corrected_plain", BG_BR, "linear-corrected", False, True)
    lc_bloom = run_case(ghostty_bin, out_dir, "02_linux_linear_corrected_bloom", BG_BR, "linear-corrected", True, True)

    d_lc, halo_lc = diff_stats(lc_bloom, lc_plain, BG_BR)
    teal_lc = band_max_diff(lc_bloom, lc_plain, 0.12, 0.23)
    pink_lc = band_max_diff(lc_bloom, lc_plain, 0.23, 0.34)
    yell_lc = band_max_diff(lc_bloom, lc_plain, 0.34, 0.45)
    ng_lc = band_max_diff(lc_bloom, lc_plain, 0.62, 0.98)
    print(
        f"\n[CHECK 1] Linux default (linear-corrected): max_halo_diff={d_lc}/255, "
        f"halo_bg_pixels={halo_lc}, bands(teal={teal_lc}, pink={pink_lc}, yellow={yell_lc}), "
        f"non_glow_band_diff={ng_lc}/255",
        flush=True,
    )
    assert d_lc >= 15, f"Bloom did NOT activate under Linux default linear-corrected (max diff {d_lc}/255 < 15)"
    assert teal_lc >= 15 and pink_lc >= 15 and yell_lc >= 15, (
        f"Not all 3 neon families bloomed under linear-corrected: teal={teal_lc}, pink={pink_lc}, yellow={yell_lc}"
    )
    assert halo_lc >= 500, f"Too few halo pixels under Linux default linear-corrected ({halo_lc} < 500)"
    assert ng_lc <= 2, f"Non-glowing text/comment band leaked bloom ({ng_lc}/255 > 2)"

    # 2. Linux explicit alpha-blending = linear (with vs without shaders)
    lin_plain = run_case(ghostty_bin, out_dir, "03_linux_linear_plain", BG_BR, "linear", False, True)
    lin_bloom = run_case(ghostty_bin, out_dir, "04_linux_linear_bloom", BG_BR, "linear", True, True)

    d_lin, halo_lin = diff_stats(lin_bloom, lin_plain, BG_BR)
    teal_lin = band_max_diff(lin_bloom, lin_plain, 0.12, 0.23)
    pink_lin = band_max_diff(lin_bloom, lin_plain, 0.23, 0.34)
    yell_lin = band_max_diff(lin_bloom, lin_plain, 0.34, 0.45)
    ng_lin = band_max_diff(lin_bloom, lin_plain, 0.62, 0.98)
    print(
        f"[CHECK 2] Linux explicit linear: max_halo_diff={d_lin}/255, halo_bg_pixels={halo_lin}, "
        f"bands(teal={teal_lin}, pink={pink_lin}, yellow={yell_lin}), non_glow_band_diff={ng_lin}/255",
        flush=True,
    )
    assert d_lin >= 15, f"Bloom did NOT activate under Linux linear (max diff {d_lin}/255 < 15)"
    assert teal_lin >= 15 and pink_lin >= 15 and yell_lin >= 15, (
        f"Not all 3 neon families bloomed under linear: teal={teal_lin}, pink={pink_lin}, yellow={yell_lin}"
    )
    assert halo_lin >= 500, f"Too few halo pixels under Linux linear ({halo_lin} < 500)"
    assert ng_lin <= 2, f"Non-glowing text/comment band leaked bloom under linear ({ng_lin}/255 > 2)"

    # 3. Non-Blade-Runner theme (#1E1E2E) strict passthrough under Linux default linear-corrected
    oth_plain = run_case(ghostty_bin, out_dir, "05_linux_other_plain", BG_OTHER, "linear-corrected", False, False)
    oth_bloom = run_case(ghostty_bin, out_dir, "06_linux_other_bloom", BG_OTHER, "linear-corrected", True, False)

    d_oth, halo_oth = diff_stats(oth_bloom, oth_plain, BG_OTHER)
    print(
        f"[CHECK 3] Non-Blade-Runner (#1E1E2E) passthrough: max_diff={d_oth}/255, halo_pixels={halo_oth}",
        flush=True,
    )
    assert d_oth == 0, f"Shaders modified non-Blade-Runner theme in real Ghostty! (max diff {d_oth}/255)"

    # 4. Real Neovim (colorscheme blade-runner) inside real Linux Ghostty 1.4.0
    nvim_plain = run_case(ghostty_bin, out_dir, "07_linux_nvim_plain", BG_BR, "linear-corrected", False, True, mode="nvim")
    nvim_bloom = run_case(ghostty_bin, out_dir, "08_linux_nvim_bloom", BG_BR, "linear-corrected", True, True, mode="nvim")

    d_nvim, halo_nvim = diff_stats(nvim_bloom, nvim_plain, BG_BR)
    code_nvim = band_max_diff(nvim_bloom, nvim_plain, 0.05, 0.35)
    comment_nvim = band_max_diff(nvim_bloom, nvim_plain, 0.55, 0.90)
    print(
        f"[CHECK 4] Real Neovim inside Linux Ghostty: max_halo_diff={d_nvim}/255, "
        f"halo_bg_pixels={halo_nvim}, code_band={code_nvim}/255, comment_band={comment_nvim}/255",
        flush=True,
    )
    assert code_nvim >= 15, f"Neovim syntax did NOT bloom inside Linux Ghostty (code_band {code_nvim}/255 < 15)"
    assert halo_nvim >= 300, f"Too few halo pixels in Neovim inside Linux Ghostty ({halo_nvim} < 300)"
    assert comment_nvim <= 2, f"Neovim comment band leaked bloom inside Linux Ghostty ({comment_nvim}/255 > 2)"

    print("\nALL REAL LINUX GHOSTTY E2E CHECKS PASSED.", flush=True)


if __name__ == "__main__":
    main()
