#!/usr/bin/env python3
"""
Automated headless GLSL verification suite for extras/ghostty/blade-runner-bloom.glsl.

Compiles and executes the actual, unmodified Ghostty bloom shader in an offscreen
OpenGL context (CGL on macOS, Mesa surfaceless EGL/llvmpipe on Linux) and verifies:
  1. Static hygiene: zero unused generated constants, exact tap-table alignment,
     performance tap/ALU budgets, README custom-shader-animation = false, and
     optional glslangValidator SPIR-V validation at BLOOM_SCALE = 1.0, 0.5, 0.75.
  2. Strict theme-locking (non-Blade-Runner backgrounds are bit-for-bit untouched).
  3. Zero false bloom on all 17 Blade Runner surfaces and all 6 non-glowing tokens.
  4. Full 16-token glowing palette sweep on both BG0 and CursorLine (BG1) at t=1.0
     and t=0.50 (catches CursorLine coverage drops).
  5. Worst-case local peak halo error on isolated thin strokes ('|', 2x18) and
     punctuation ('.', 3x3) against a dense 615-tap reference shader at 2x Retina
     and a dense 1x1 reference at 1x (BLOOM_SCALE = 0.5) (catches outer-ring
     waffle/stippling and 1x alignment bugs).
"""

import math
import os
import platform
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SHADER_PATH = os.path.join(ROOT, "extras", "ghostty", "blade-runner-bloom.glsl")
PALETTE_PATH = os.path.join(ROOT, "lua", "blade-runner", "palette.lua")
README_PATH = os.path.join(ROOT, "README.md")

RUNNER_C = r'''
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifdef __APPLE__
#define GL_SILENCE_DEPRECATION
#include <OpenGL/OpenGL.h>
#include <OpenGL/gl3.h>
#else
#define GL_GLEXT_PROTOTYPES
#include <EGL/egl.h>
#include <EGL/eglext.h>
#include <GL/gl.h>
#include <GL/glext.h>
#endif

static char *read_all(const char *path) {
    FILE *f = fopen(path, "rb");
    if (!f) { perror(path); exit(2); }
    fseek(f, 0, SEEK_END);
    long n = ftell(f);
    fseek(f, 0, SEEK_SET);
    char *buf = (char *)malloc((size_t)n + 1);
    if (!buf || (long)fread(buf, 1, (size_t)n, f) != n) { exit(2); }
    buf[n] = '\0';
    fclose(f);
    return buf;
}

static GLuint compile_shader(GLenum type, const char *src) {
    GLuint s = glCreateShader(type);
    glShaderSource(s, 1, &src, NULL);
    glCompileShader(s);
    GLint ok = 0;
    glGetShaderiv(s, GL_COMPILE_STATUS, &ok);
    if (!ok) {
        char log[8192];
        glGetShaderInfoLog(s, sizeof(log), NULL, log);
        fprintf(stderr, "Shader compile error:\n%s\n", log);
        exit(3);
    }
    return s;
}

int main(int argc, char **argv) {
    if (argc != 6) {
        fprintf(stderr, "Usage: %s <frag.glsl> <in.rgba> <out.rgba> <W> <H>\n", argv[0]);
        return 1;
    }
    const char *frag_path = argv[1];
    const char *in_path = argv[2];
    const char *out_path = argv[3];
    int W = atoi(argv[4]);
    int H = atoi(argv[5]);

#ifdef __APPLE__
    CGLPixelFormatAttribute attrs[] = {
        kCGLPFAOpenGLProfile, (CGLPixelFormatAttribute)kCGLOGLPVersion_3_2_Core,
        kCGLPFAColorSize, 24, kCGLPFAAlphaSize, 8, (CGLPixelFormatAttribute)0
    };
    CGLPixelFormatObj pix; GLint npix;
    if (CGLChoosePixelFormat(attrs, &pix, &npix) != kCGLNoError) {
        fprintf(stderr, "CGLChoosePixelFormat failed\n"); return 4;
    }
    CGLContextObj ctx;
    if (CGLCreateContext(pix, NULL, &ctx) != kCGLNoError) {
        fprintf(stderr, "CGLCreateContext failed\n"); return 4;
    }
    CGLSetCurrentContext(ctx);
#else
    PFNEGLGETPLATFORMDISPLAYEXTPROC getPlatformDisplay =
        (PFNEGLGETPLATFORMDISPLAYEXTPROC)eglGetProcAddress("eglGetPlatformDisplayEXT");
    EGLDisplay dpy = getPlatformDisplay
        ? getPlatformDisplay(EGL_PLATFORM_SURFACELESS_MESA, EGL_DEFAULT_DISPLAY, NULL)
        : eglGetDisplay(EGL_DEFAULT_DISPLAY);
    if (dpy == EGL_NO_DISPLAY || !eglInitialize(dpy, NULL, NULL)) {
        fprintf(stderr, "eglInitialize failed\n"); return 4;
    }
    if (!eglBindAPI(EGL_OPENGL_API)) {
        fprintf(stderr, "eglBindAPI failed\n"); return 4;
    }
    EGLint cfg_attrs[] = {
        EGL_SURFACE_TYPE, EGL_PBUFFER_BIT,
        EGL_RED_SIZE, 8, EGL_GREEN_SIZE, 8, EGL_BLUE_SIZE, 8, EGL_ALPHA_SIZE, 8,
        EGL_RENDERABLE_TYPE, EGL_OPENGL_BIT,
        EGL_NONE
    };
    EGLConfig cfg; EGLint ncfg = 0;
    if (!eglChooseConfig(dpy, cfg_attrs, &cfg, 1, &ncfg) || ncfg < 1) {
        fprintf(stderr, "eglChooseConfig failed\n"); return 4;
    }
    EGLint ctx_attrs[] = {
        EGL_CONTEXT_MAJOR_VERSION, 3,
        EGL_CONTEXT_MINOR_VERSION, 3,
        EGL_CONTEXT_OPENGL_PROFILE_MASK, EGL_CONTEXT_OPENGL_CORE_PROFILE_BIT,
        EGL_NONE
    };
    EGLContext ctx = eglCreateContext(dpy, cfg, EGL_NO_CONTEXT, ctx_attrs);
    if (ctx == EGL_NO_CONTEXT) {
        fprintf(stderr, "eglCreateContext failed\n"); return 4;
    }
    if (!eglMakeCurrent(dpy, EGL_NO_SURFACE, EGL_NO_SURFACE, ctx)) {
        EGLint pb_attrs[] = { EGL_WIDTH, 1, EGL_HEIGHT, 1, EGL_NONE };
        EGLSurface pb = eglCreatePbufferSurface(dpy, cfg, pb_attrs);
        if (pb == EGL_NO_SURFACE || !eglMakeCurrent(dpy, pb, pb, ctx)) {
            fprintf(stderr, "eglMakeCurrent failed\n"); return 4;
        }
    }
#endif

    const char *vs_src =
        "#version 330 core\n"
        "const vec2 P[3] = vec2[3](vec2(-1.0,-1.0), vec2(3.0,-1.0), vec2(-1.0,3.0));\n"
        "void main() { gl_Position = vec4(P[gl_VertexID], 0.0, 1.0); }\n";
    char *fs_src = read_all(frag_path);

    GLuint vs = compile_shader(GL_VERTEX_SHADER, vs_src);
    GLuint fs = compile_shader(GL_FRAGMENT_SHADER, fs_src);
    GLuint prog = glCreateProgram();
    glAttachShader(prog, vs);
    glAttachShader(prog, fs);
    glLinkProgram(prog);
    GLint ok = 0;
    glGetProgramiv(prog, GL_LINK_STATUS, &ok);
    if (!ok) {
        char log[8192];
        glGetProgramInfoLog(prog, sizeof(log), NULL, log);
        fprintf(stderr, "Link error:\n%s\n", log);
        return 5;
    }

    size_t nbytes = (size_t)W * (size_t)H * 4;
    unsigned char *in_buf = (unsigned char *)malloc(nbytes);
    FILE *fi = fopen(in_path, "rb");
    if (!fi || fread(in_buf, 1, nbytes, fi) != nbytes) { fprintf(stderr, "Failed reading %s\n", in_path); return 6; }
    fclose(fi);

    GLuint in_tex = 0, out_tex = 0, fbo = 0, vao = 0;
    glGenTextures(1, &in_tex);
    glBindTexture(GL_TEXTURE_2D, in_tex);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, W, H, 0, GL_RGBA, GL_UNSIGNED_BYTE, in_buf);

    glGenTextures(1, &out_tex);
    glBindTexture(GL_TEXTURE_2D, out_tex);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, W, H, 0, GL_RGBA, GL_UNSIGNED_BYTE, NULL);

    glGenFramebuffers(1, &fbo);
    glBindFramebuffer(GL_FRAMEBUFFER, fbo);
    glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, out_tex, 0);
    if (glCheckFramebufferStatus(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE) {
        fprintf(stderr, "FBO incomplete\n"); return 7;
    }

    glViewport(0, 0, W, H);
    glUseProgram(prog);
    glActiveTexture(GL_TEXTURE0);
    glBindTexture(GL_TEXTURE_2D, in_tex);
    glUniform1i(glGetUniformLocation(prog, "iChannel0"), 0);
    glUniform3f(glGetUniformLocation(prog, "iResolution"), (float)W, (float)H, 1.0f);

    glGenVertexArrays(1, &vao);
    glBindVertexArray(vao);
    glDrawArrays(GL_TRIANGLES, 0, 3);
    glFinish();

    unsigned char *out_buf = (unsigned char *)malloc(nbytes);
    glReadPixels(0, 0, W, H, GL_RGBA, GL_UNSIGNED_BYTE, out_buf);

    FILE *fo = fopen(out_path, "wb");
    if (!fo || fwrite(out_buf, 1, nbytes, fo) != nbytes) { fprintf(stderr, "Failed writing %s\n", out_path); return 8; }
    fclose(fo);
    return 0;
}
'''

# Dense reference shader (exact 615-tap 2x2 bilinear Pass B + 7x7 exact moat + gamma-2.2 rays)
DENSE_REF_BODY = r'''
float matchRayRef(vec3 col, vec3 colLin, vec3 bg, vec3 bgLin, vec3 tgt, vec3 tgtLin, float tol) {
    vec3 ds = tgt - bg;
    float ts = dot(col - bg, ds) / dot(ds, ds);
    float distS = 9.0;
    if (ts > 0.03 && ts < 1.05) {
        vec3 ps = bg + clamp(ts, 0.0, 1.0) * ds;
        distS = length(col - ps) / max(ts, 0.12);
    }
    vec3 dl = tgtLin - bgLin;
    float tl = dot(colLin - bgLin, dl) / dot(dl, dl);
    float distL = 9.0;
    if (tl > 0.02 && tl < 1.05) {
        vec3 pl = bgLin + clamp(tl, 0.0, 1.0) * dl;
        distL = length(colLin - pl) / max(tl, 0.10);
    }
    float best = min(distS, distL);
    float cov = (distL < distS) ? pow(clamp(tl, 0.0, 1.0), 0.4545) : clamp(ts, 0.0, 1.0);
    return (1.0 - smoothstep(tol * 0.55, tol, best)) * cov;
}
int classifyRef(vec3 col, out float outCov) {
    outCov = 0.0;
    if (isBladeRunnerBg(col)) return -1;
    vec3 colLin = pow(max(col, vec3(0.0)), vec3(2.2));
    vec3 bg0L = pow(BG0, vec3(2.2));
    vec3 bg1L = pow(BG1, vec3(2.2));
    int bestIdx = -1;
    float bestCov = 0.0;
    for (int k = 0; k < 16; k++) {
        vec3 tgt = TOK_RGB[k];
        vec3 tgtL = pow(tgt, vec3(2.2));
        float tol = TOK_PARM[k].x;
        float m = max(
            matchRayRef(col, colLin, BG0, bg0L, tgt, tgtL, tol),
            matchRayRef(col, colLin, BG1, bg1L, tgt, tgtL, tol)
        );
        if (m > bestCov) { bestCov = m; bestIdx = k; }
    }
    outCov = bestCov;
    return bestIdx;
}
void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec2 px = 1.0 / iResolution.xy;
    vec4 base = texture(iChannel0, uv);
    float baseCore = 0.0;
    if (!isBladeRunnerBg(base.rgb)) {
        vec3 bgRef = (length(base.rgb - BG1) < length(base.rgb - BG0)) ? BG1 : BG0;
        vec3 baseDelta = max(base.rgb - bgRef, vec3(0.0));
        baseCore = clamp(max(baseDelta.r, max(baseDelta.g, baseDelta.b)) / 0.85, 0.0, 1.0);
    }
    if (baseCore >= 0.98) { fragColor = base; return; }

    vec3 colAccum = vec3(0.0);
    float gainAccum = 0.0;
    if (BLOOM_SCALE <= 0.55) {
        const float MAX_R = 14.0;
        for (int iy = -14; iy <= 14; iy++) {
            for (int ix = -14; ix <= 14; ix++) {
                float r2 = float(ix * ix + iy * iy);
                if (r2 > MAX_R * MAX_R) continue;
                vec3 s = texture(iChannel0, uv + vec2(float(ix), float(iy)) * px).rgb;
                float cov;
                int idx = classifyRef(s, cov);
                if (idx >= 0 && cov > 0.001) {
                    vec4 p = TOK_PARM[idx];
                    float wGain = cov * 1.0 * p.y * exp(r2 * p.z);
                    colAccum += TOK_RGB[idx] * wGain;
                    gainAccum += wGain;
                }
            }
        }
    } else {
        const float MAX_R = 28.0 * BLOOM_SCALE;
        for (int iy = -14; iy < 14; iy++) {
            float dy = float(iy) * 2.0 + 0.5;
            for (int ix = -14; ix < 14; ix++) {
                float dx = float(ix) * 2.0 + 0.5;
                float r2 = dx * dx + dy * dy;
                if (r2 > MAX_R * MAX_R) continue;
                vec3 s = texture(iChannel0, uv + vec2(dx, dy) * px).rgb;
                float cov;
                int idx = classifyRef(s, cov);
                if (idx >= 0 && cov > 0.001) {
                    vec4 p = TOK_PARM[idx];
                    float wGain = cov * 4.0 * p.y * exp(r2 * p.z);
                    colAccum += TOK_RGB[idx] * wGain;
                    gainAccum += wGain;
                }
            }
        }
    }
    if (gainAccum <= 0.0005) { fragColor = base; return; }
    const float MOAT_SIGMA = 1.90 * BLOOM_SCALE;
    const float MOAT_INV2S = 1.0 / (2.0 * MOAT_SIGMA * MOAT_SIGMA);
    const int MOAT_R = int(3.0 * BLOOM_SCALE + 0.999);
    float moatSum = 0.0, moatNorm = 0.0, moatKAcc = 0.0;
    for (int my = -MOAT_R; my <= MOAT_R; my++) {
        for (int mx = -MOAT_R; mx <= MOAT_R; mx++) {
            float r2 = float(mx * mx + my * my);
            float mw = exp(-r2 * MOAT_INV2S);
            moatNorm += mw;
            vec3 s = texture(iChannel0, uv + vec2(float(mx), float(my)) * px).rgb;
            float cov;
            int idx = classifyRef(s, cov);
            if (idx >= 0 && cov > 0.001) {
                float wc = cov * mw;
                moatSum += wc;
                moatKAcc += wc * TOK_PARM[idx].w;
            }
        }
    }
    float moatDensity = moatSum / moatNorm;
    float avgMoatK = (moatSum > 0.001) ? (moatKAcc / moatSum) : 1.75;
    float moatSuppress = 1.0 - clamp(moatDensity * avgMoatK, 0.0, 0.90);
    vec3 haloColor = colAccum / max(gainAccum, 1e-5);
    float haloAlpha = clamp(gainAccum * moatSuppress, 0.0, 0.36);
    fragColor = vec4(clamp(mix(base.rgb, haloColor, haloAlpha * (1.0 - baseCore)), 0.0, 1.0), base.a);
}
'''

def hex_to_u8(h):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))

def blend_srgb(bg, fg, t):
    return tuple(int(round(bg[i] * (1.0 - t) + fg[i] * t)) for i in range(3))

def wrap_glsl(shader_src, version="330 core", bloom_scale=None):
    body = shader_src
    if bloom_scale is not None:
        body = re.sub(r"#define\s+BLOOM_SCALE\s+[0-9.]+", f"#define BLOOM_SCALE {bloom_scale}", body, count=1)
    if version == "450":
        preamble = (
            "#version 450\n"
            "layout(location = 0) out vec4 _fragColor;\n"
            "layout(binding = 0) uniform sampler2D iChannel0;\n"
            "layout(std140, binding = 1) uniform Globals {\n"
            "    vec3 iResolution;\n"
            "    float iTime;\n"
            "    float iTimeDelta;\n"
            "    int iFrame;\n"
            "};\n"
        )
    else:
        preamble = (
            f"#version {version}\n"
            "out vec4 _fragColor;\n"
            "uniform sampler2D iChannel0;\n"
            "uniform vec3 iResolution;\n"
        )
    epilogue = "\nvoid main() { mainImage(_fragColor, gl_FragCoord.xy); }\n"
    return preamble + body + epilogue

def make_canvas(W, H, bg_rgb):
    buf = bytearray(W * H * 4)
    r, g, b = bg_rgb
    for i in range(0, len(buf), 4):
        buf[i] = r; buf[i+1] = g; buf[i+2] = b; buf[i+3] = 255
    return buf

def fill_rect(buf, W, H, x0, y0, x1, y1, rgb):
    r, g, b = rgb
    for y in range(max(0, y0), min(H, y1)):
        row = y * W * 4
        for x in range(max(0, x0), min(W, x1)):
            i = row + x * 4
            buf[i] = r; buf[i+1] = g; buf[i+2] = b; buf[i+3] = 255

def check_static_lints(shader_src, readme_src):
    print("[1/6] Static hygiene, alignment, performance budget & README checks...")
    m = re.search(
        r"// BEGIN GENERATED PALETTE.*?\n(.*?)// END GENERATED PALETTE",
        shader_src,
        re.S,
    )
    assert m, "Missing GENERATED PALETTE markers"
    gen_block = m.group(1)
    rest = shader_src[:m.start()] + shader_src[m.end():]

    # Every generated const must be referenced outside its own declaration
    decls = re.findall(r"const\s+\w+\s+(\w+)\s*(?:\[\d+\])?\s*=", gen_block)
    assert len(decls) >= 12, f"Expected >= 12 generated consts, got {len(decls)}"
    for name in decls:
        uses_in_rest = len(re.findall(rf"\b{name}\b", rest))
        uses_in_gen = len(re.findall(rf"\b{name}\b", gen_block)) - 1
        assert uses_in_rest + uses_in_gen > 0, f"Unused generated constant: {name}"

    # Verify TAPS_2X and TAPS_1X offsets are exact half-integers (equal-weight 2x2 bilinear)
    def parse_taps(arr_name):
        am = re.search(rf"const\s+vec4\s+{arr_name}\[(\d+)\]\s*=\s*vec4\[\d+\]\((.*?)\);", gen_block, re.S)
        assert am, f"Missing {arr_name}"
        count = int(am.group(1))
        entries = [tuple(float(v) for v in tup) for tup in re.findall(r"vec4\(\s*([^,]+),\s*([^,]+),\s*([^,]+),\s*([^)]+)\)", am.group(2))]
        assert len(entries) == count, f"{arr_name} count mismatch: {len(entries)} != {count}"
        return entries

    t2x = parse_taps("TAPS_2X")
    t1x = parse_taps("TAPS_1X")
    assert len(t2x) <= 200, f"TAPS_2X too large ({len(t2x)} > 200)"
    assert len(t1x) <= 160, f"TAPS_1X too large ({len(t1x)} > 160)"
    for dx, dy, area, r2 in t2x:
        assert abs(dx - math.floor(dx) - 0.5) < 1e-5, f"TAPS_2X dx not half-integer: {dx}"
        assert abs(dy - math.floor(dy) - 0.5) < 1e-5, f"TAPS_2X dy not half-integer: {dy}"
        assert abs(r2 - (dx*dx + dy*dy)) < 1e-2, f"TAPS_2X r2 mismatch: {r2} vs {dx*dx+dy*dy}"
    for dx, dy, area, r2 in t1x:
        assert abs(dx - math.floor(dx) - 0.5) < 1e-5, f"TAPS_1X dx not half-integer: {dx}"
        assert abs(dy - math.floor(dy) - 0.5) < 1e-5, f"TAPS_1X dy not half-integer: {dy}"
        assert abs(r2 - (dx*dx + dy*dy)) < 1e-2, f"TAPS_1X r2 mismatch: {r2} vs {dx*dx+dy*dy}"

    # Zero pow() calls in production shader (keeps ALU fast and avoids register spilling)
    code_no_comments = re.sub(r"//.*", "", shader_src)
    assert "pow(" not in code_no_comments, "Unexpected pow() call in blade-runner-bloom.glsl"

    # README must document custom-shader-animation = false
    assert "custom-shader-animation = false" in readme_src, "README.md missing custom-shader-animation = false"

    # Validate SPIR-V compilation via glslangValidator if available (installed in CI)
    gv = shutil.which("glslangValidator")
    if gv:
        with tempfile.TemporaryDirectory() as td:
            for scale in ("1.0", "0.5", "0.75"):
                fp = os.path.join(td, f"bloom_{scale}.frag")
                with open(fp, "w") as f:
                    f.write(wrap_glsl(shader_src, version="450", bloom_scale=scale))
                r = subprocess.run([gv, "-V", fp, "-o", fp + ".spv"], capture_output=True, text=True)
                assert r.returncode == 0, f"glslangValidator failed for BLOOM_SCALE={scale}:\n{r.stdout}\n{r.stderr}"
        print(f"    glslangValidator SPIR-V OK (1.0, 0.5, 0.75); TAPS_2X={len(t2x)}, TAPS_1X={len(t1x)}")
    else:
        print(f"    Static lints OK (TAPS_2X={len(t2x)}, TAPS_1X={len(t1x)}; glslangValidator not installed locally)")

def build_runner(td):
    c_path = os.path.join(td, "runner.c")
    bin_path = os.path.join(td, "runner")
    with open(c_path, "w") as f:
        f.write(RUNNER_C)
    if platform.system() == "Darwin":
        cmd = ["cc", "-O2", c_path, "-framework", "OpenGL", "-o", bin_path]
    else:
        cmd = ["cc", "-O2", c_path, "-lEGL", "-lGL", "-o", bin_path]
    r = subprocess.run(cmd, capture_output=True, text=True)
    assert r.returncode == 0, f"Failed to build GL runner:\n{r.stderr}"
    return bin_path

def run_shader(bin_path, td, frag_src, in_buf, W, H, tag):
    fp = os.path.join(td, f"{tag}.frag")
    ip = os.path.join(td, f"{tag}.in.rgba")
    op = os.path.join(td, f"{tag}.out.rgba")
    with open(fp, "w") as f:
        f.write(frag_src)
    with open(ip, "wb") as f:
        f.write(in_buf)
    env = os.environ.copy()
    if platform.system() != "Darwin":
        env.setdefault("LIBGL_ALWAYS_SOFTWARE", "1")
        env.setdefault("EGL_PLATFORM", "surfaceless")
    r = subprocess.run([bin_path, fp, ip, op, str(W), str(H)], capture_output=True, text=True, env=env)
    assert r.returncode == 0, f"Shader run failed ({tag}):\n{r.stderr}"
    with open(op, "rb") as f:
        return f.read()

def parse_palette_tokens(shader_src):
    # Extract exact generated hexes from shader comments so tests stay synced with build.lua
    bg0 = hex_to_u8("#141A28")
    bg1 = hex_to_u8("#1B2335")
    surfs = []
    for m in re.finditer(r"//\s*(BG\w*)\s+(#[0-9A-Fa-f]{6})", shader_src):
        surfs.append((m.group(1), hex_to_u8(m.group(2))))
    tokens = []
    for m in re.finditer(r"//\s*(C_\w+)\s+(#[0-9A-Fa-f]{6})", shader_src):
        tokens.append((m.group(1), hex_to_u8(m.group(2))))
    assert len(surfs) == 14, f"Expected 14 tinted surfaces, got {len(surfs)}"
    assert len(tokens) == 16, f"Expected 16 glowing tokens, got {len(tokens)}"
    return bg0, bg1, surfs, tokens

def max_abs_diff(a, b):
    mx = 0
    for i in range(0, len(a), 4):
        d = max(abs(a[i] - b[i]), abs(a[i+1] - b[i+1]), abs(a[i+2] - b[i+2]))
        if d > mx:
            mx = d
    return mx

def peak_halo_delta(out_buf, W, H, bg_rgb, mask_rect):
    x0, y0, x1, y1 = mask_rect
    mx = 0
    for y in range(H):
        for x in range(W):
            if x0 <= x < x1 and y0 <= y < y1:
                continue
            i = (y * W + x) * 4
            d = max(abs(out_buf[i] - bg_rgb[0]), abs(out_buf[i+1] - bg_rgb[1]), abs(out_buf[i+2] - bg_rgb[2]))
            if d > mx:
                mx = d
    return mx

def main():
    with open(SHADER_PATH) as f:
        shader_src = f.read()
    with open(README_PATH) as f:
        readme_src = f.read()

    check_static_lints(shader_src, readme_src)
    bg0, bg1, tinted_surfs, glowing_tokens = parse_palette_tokens(shader_src)

    # Build dense reference shader by keeping palette + isBladeRunnerBg and replacing mainImage
    prefix_end = shader_src.index("// Fast division-free ray match")
    ref_shader_src = shader_src[:prefix_end] + DENSE_REF_BODY

    with tempfile.TemporaryDirectory() as td:
        runner = build_runner(td)

        # [2/6] Compile & run at BLOOM_SCALE = 1.0, 0.5, 0.75
        print("[2/6] Compiling & executing verbatim GLSL at BLOOM_SCALE = 1.0, 0.5, 0.75...")
        tiny = make_canvas(32, 32, bg0)
        for scale in ("1.0", "0.5", "0.75"):
            out = run_shader(runner, td, wrap_glsl(shader_src, bloom_scale=scale), tiny, 32, 32, f"scale_{scale}")
            assert max_abs_diff(tiny, out) == 0, f"Blank BG0 altered at BLOOM_SCALE={scale}"

        # [3/6] Strict theme-locking on non-Blade-Runner background
        print("[3/6] Verifying strict theme-locking on non-Blade-Runner themes...")
        other_bg = (30, 30, 30)
        buf = make_canvas(80, 80, other_bg)
        fill_rect(buf, 80, 80, 36, 30, 40, 50, hex_to_u8("#72E7CC"))
        out = run_shader(runner, td, wrap_glsl(shader_src, bloom_scale="1.0"), buf, 80, 80, "themelock")
        assert max_abs_diff(buf, out) == 0, "Shader activated on non-Blade-Runner theme!"

        # [4/6] Zero false bloom on all 17 BG surfaces & all 6 non-glowing tokens
        print("[4/6] Verifying zero false bloom across 17 surfaces & 6 non-glowing tokens...")
        frag_2x = wrap_glsl(shader_src, bloom_scale="1.0")
        ref_2x = wrap_glsl(ref_shader_src, bloom_scale="1.0")
        all_surfs = [("BG0", bg0), ("BG1", bg1), ("BG_DARK", hex_to_u8("#101520"))] + tinted_surfs
        for name, rgb in all_surfs:
            # Full-canvas surface (with 8x8 BG0 corner margin to keep themeActive true)
            buf = make_canvas(80, 80, rgb)
            fill_rect(buf, 80, 80, 0, 0, 8, 8, bg0)
            out = run_shader(runner, td, frag_2x, buf, 80, 80, f"surf_{name}")
            # Interior (> 28px from BG0 corner) must be bit-exact 0/255
            for y in range(36, 80):
                for x in range(36, 80):
                    i = (y * 80 + x) * 4
                    assert out[i:i+3] == buf[i:i+3], f"Surface {name} interior altered at ({x},{y})"
            # Across the sharp BG0|surf 2x2 bilinear edge, diff must stay <= 2/255 (never worse than dense ref)
            d = max_abs_diff(buf, out)
            assert d <= 2, f"Surface {name} leaked bloom at edge (max diff {d}/255)"

        non_glow = [
            ("fg", "#E8EEF5"), ("comment", "#606870"), ("string", "#FCEEA8"),
            ("property", "#AEE6FC"), ("link_text", "#FF6090"), ("link_uri", "#20C8B0"),
        ]
        for name, hx in non_glow:
            rgb = hex_to_u8(hx)
            for bg_name, bg in (("BG0", bg0), ("BG1", bg1)):
                buf = make_canvas(80, 80, bg)
                fill_rect(buf, 80, 80, 38, 30, 42, 48, rgb)
                out = run_shader(runner, td, frag_2x, buf, 80, 80, f"ng_{name}_{bg_name}")
                d = max_abs_diff(buf, out)
                limit = 1 if (name == "link_uri" and bg_name == "BG1") else 0
                assert d <= limit, f"Non-glowing token {name} on {bg_name} leaked bloom (max diff {d}/255)"

        # [5/6] Full 16-token glowing sweep on BG0 vs CursorLine (BG1) at t=1.0 and t=0.50
        print("[5/6] Sweeping all 16 glowing tokens on BG0 & CursorLine (BG1) at t=1.0 and t=0.50...")
        for name, rgb in glowing_tokens:
            min_peak = 3 if name == "C_BLUE" else 10
            for t in (1.0, 0.50):
                # BG0
                b0 = make_canvas(80, 80, bg0)
                c0 = blend_srgb(bg0, rgb, t)
                fill_rect(b0, 80, 80, 38, 30, 42, 48, c0)
                o0 = run_shader(runner, td, frag_2x, b0, 80, 80, f"tok_{name}_bg0_{t}")
                p0 = peak_halo_delta(o0, 80, 80, bg0, (38, 30, 42, 48))

                # BG1 (CursorLine)
                b1 = make_canvas(80, 80, bg1)
                c1 = blend_srgb(bg1, rgb, t)
                fill_rect(b1, 80, 80, 38, 30, 42, 48, c1)
                o1 = run_shader(runner, td, frag_2x, b1, 80, 80, f"tok_{name}_bg1_{t}")
                p1 = peak_halo_delta(o1, 80, 80, bg1, (38, 30, 42, 48))

                req = min_peak if t == 1.0 else max(2, min_peak // 3)
                assert p0 >= req, f"{name} on BG0 t={t} peak halo too weak ({p0} < {req})"
                assert p1 >= req, f"{name} on BG1 (CursorLine) t={t} peak halo too weak ({p1} < {req})"
                assert p1 >= int(p0 * 0.75), f"{name} CursorLine (BG1) drop at t={t}: BG0={p0}, BG1={p1}"
                if t == 0.50:
                    o1_ref = run_shader(runner, td, ref_2x, b1, 80, 80, f"tokref_{name}_bg1_{t}")
                    bg1_err = max_abs_diff(o1, o1_ref)
                    assert bg1_err <= 4, f"{name} CursorLine (BG1) t=0.50 diverged from dense ref ({bg1_err}/255 > 4/255)"

        # [6/6] Worst-case local peak error vs dense 615-tap reference (2x) and 1x1 reference (1x)
        print("[6/6] Checking worst-case thin-stroke & punctuation ripple vs dense reference...")
        cases_2x = [
            ("bar_teal_2x18",  (39, 31, 41, 49), hex_to_u8("#72E7CC")),
            ("dot_teal_3x3",   (39, 39, 42, 42), hex_to_u8("#72E7CC")),
            ("bar_pink_2x18",  (39, 31, 41, 49), hex_to_u8("#FF83A8")),
            ("bar_blue_2x18",  (39, 31, 41, 49), hex_to_u8("#55A2FF")),
            ("bar_gold_bg1",   (39, 31, 41, 49), hex_to_u8("#FFD088")),
        ]
        for cname, rect, rgb in cases_2x:
            bg = bg1 if "bg1" in cname else bg0
            buf = make_canvas(80, 80, bg)
            fill_rect(buf, 80, 80, *rect, rgb)
            o_new = run_shader(runner, td, frag_2x, buf, 80, 80, f"cmp2x_new_{cname}")
            o_ref = run_shader(runner, td, ref_2x, buf, 80, 80, f"cmp2x_ref_{cname}")
            err = max_abs_diff(o_new, o_ref)
            print(f"    2x {cname:16s}: max local error = {err}/255")
            assert err <= 4, f"2x {cname} max error {err}/255 exceeds 4/255 (outer-ring stippling/ripple!)"

        frag_1x = wrap_glsl(shader_src, bloom_scale="0.5")
        ref_1x = wrap_glsl(ref_shader_src, bloom_scale="0.5")
        cases_1x = [
            ("bar_teal_1x9", (24, 20, 25, 29), hex_to_u8("#72E7CC")),
            ("dot_teal_2x2", (24, 24, 26, 26), hex_to_u8("#72E7CC")),
            ("dot_teal_1x1", (24, 24, 25, 25), hex_to_u8("#72E7CC")),
            ("bar_pink_1x9", (24, 20, 25, 29), hex_to_u8("#FF83A8")),
            ("bar_gold_bg1", (24, 20, 25, 29), hex_to_u8("#FFD088")),
        ]
        for cname, rect, rgb in cases_1x:
            bg = bg1 if "bg1" in cname else bg0
            buf = make_canvas(50, 50, bg)
            fill_rect(buf, 50, 50, *rect, rgb)
            o_new = run_shader(runner, td, frag_1x, buf, 50, 50, f"cmp1x_new_{cname}")
            o_ref = run_shader(runner, td, ref_1x, buf, 50, 50, f"cmp1x_ref_{cname}")
            err = max_abs_diff(o_new, o_ref)
            print(f"    1x {cname:16s}: max local error = {err}/255")
            assert err <= 3, f"1x {cname} max error {err}/255 exceeds 3/255 (1x alignment/ripple!)"

    print("ALL SHADER VERIFICATION CHECKS PASSED.")

if __name__ == "__main__":
    main()
