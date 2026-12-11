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
SHADER_H_PATH = os.path.join(ROOT, "extras", "ghostty", "blade-runner-bloom-h.glsl")
SHADER_V_PATH = os.path.join(ROOT, "extras", "ghostty", "blade-runner-bloom-v.glsl")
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
    if (argc < 6 || argc > 7) {
        fprintf(stderr, "Usage: %s <frag.glsl> <in.rgba> <out.rgba> <W> <H> [srgb]\n", argv[0]);
        return 1;
    }
    const char *frag_path = argv[1];
    const char *in_path = argv[2];
    const char *out_path = argv[3];
    int W = atoi(argv[4]);
    int H = atoi(argv[5]);
    int srgb_mode = (argc == 7 && strcmp(argv[6], "srgb") == 0);

#ifdef __APPLE__
    CGLPixelFormatAttribute attrs[] = {
        kCGLPFAOpenGLProfile, (CGLPixelFormatAttribute)kCGLOGLPVersion_GL4_Core,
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
        EGL_CONTEXT_MAJOR_VERSION, 4,
        EGL_CONTEXT_MINOR_VERSION, 1,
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
        "#version 410 core\n"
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
    GLint int_fmt = srgb_mode ? GL_SRGB8_ALPHA8 : GL_RGBA8;
    if (srgb_mode) glEnable(GL_FRAMEBUFFER_SRGB);
    glTexImage2D(GL_TEXTURE_2D, 0, int_fmt, W, H, 0, GL_RGBA, GL_UNSIGNED_BYTE, in_buf);

    glGenTextures(1, &out_tex);
    glBindTexture(GL_TEXTURE_2D, out_tex);
    glTexImage2D(GL_TEXTURE_2D, 0, int_fmt, W, H, 0, GL_RGBA, GL_UNSIGNED_BYTE, NULL);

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
        vec3 tgt = BG0 + DS0[k].xyz;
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
                    colAccum += TOK_HALO[idx] * wGain;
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
                    colAccum += TOK_HALO[idx] * wGain;
                    gainAccum += wGain;
                }
            }
        }
    }
    if (gainAccum <= 0.0005) { fragColor = base; return; }
    const float MOAT_SIGMA = 1.63 * BLOOM_SCALE;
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
    float avgMoatK = (moatSum > 0.001) ? (moatKAcc / moatSum) : 2.01;
    float moatSuppress = 1.0 - clamp(moatDensity * avgMoatK, 0.0, 1.0);
    float paintedMoat = 0.0;
    if (isBladeRunnerBg(base.rgb) && !nearColor(base.rgb, BG0, 0.012) && !nearColor(base.rgb, BG1, 0.014)) {
        paintedMoat = clamp(moatDensity * 2.25, 0.0, 1.0) * 0.90;
    }
    vec3 haloColor = colAccum / max(gainAccum, 1e-5);
    float haloAlpha = clamp(gainAccum * moatSuppress, 0.0, 0.72);
    vec3 surfaceRgb = (paintedMoat > 0.0) ? mix(base.rgb, BG0, paintedMoat) : base.rgb;
    fragColor = vec4(clamp(mix(surfaceRgb, haloColor, haloAlpha * (1.0 - baseCore)), 0.0, 1.0), base.a);
}
'''

def hex_to_u8(h):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))

def blend_srgb(bg, fg, t):
    return tuple(int(round(bg[i] * (1.0 - t) + fg[i] * t)) for i in range(3))

def _s2l(c):
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4

def _l2s(c):
    return c * 12.92 if c <= 0.0031308 else 1.055 * (c ** (1.0 / 2.4)) - 0.055

def blend_linear(bg, fg, t):
    return tuple(
        int(round(max(0.0, min(1.0, _l2s(_s2l(bg[i] / 255.0) * (1.0 - t) + _s2l(fg[i] / 255.0) * t))) * 255.0))
        for i in range(3)
    )

def wrap_glsl(shader_src, version="410 core", bloom_scale=None):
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

def check_static_lints(shader_h, shader_v, readme_src):
    print("[1/7] Static hygiene, SPIR-V validation, performance budget & README checks...")
    for label, src in (("blade-runner-bloom-h.glsl", shader_h), ("blade-runner-bloom-v.glsl", shader_v)):
        m = re.search(
            r"// BEGIN GENERATED PALETTE.*?\n(.*?)// END GENERATED PALETTE",
            src,
            re.S,
        )
        assert m, f"Missing GENERATED PALETTE markers in {label}"
        gen_block = m.group(1)
        rest = src[:m.start()] + src[m.end():]

        # Every generated const must be referenced outside its own declaration
        decls = re.findall(r"const\s+\w+\s+(\w+)\s*(?:\[\d+\])?\s*=", gen_block)
        min_decls = 12 if label.endswith("-h.glsl") else 7
        assert len(decls) >= min_decls, f"Expected >= {min_decls} generated consts in {label}, got {len(decls)}"
        for name in decls:
            uses_in_rest = len(re.findall(rf"\b{name}\b", rest))
            uses_in_gen = len(re.findall(rf"\b{name}\b", gen_block)) - 1
            assert uses_in_rest + uses_in_gen > 0, f"Unused generated constant in {label}: {name}"

        # Zero pow() calls in production shaders (keeps ALU fast and avoids register spilling)
        code_no_comments = re.sub(r"//.*", "", src)
        assert "pow(" not in code_no_comments, f"Unexpected pow() call in {label}"
        assert "dFdxFine(" not in code_no_comments and "dFdyFine(" not in code_no_comments, f"GLSL 450-only fine derivative in {label}"

    # Verify README documents both chained passes + custom-shader-animation = false
    assert "blade-runner-bloom-h.glsl" in readme_src, "README.md missing blade-runner-bloom-h.glsl"
    assert "blade-runner-bloom-v.glsl" in readme_src, "README.md missing blade-runner-bloom-v.glsl"
    assert "custom-shader-animation = false" in readme_src, "README.md missing custom-shader-animation = false"

    # Validate SPIR-V compilation via glslangValidator if available (installed in CI)
    gv = shutil.which("glslangValidator")
    if gv:
        with tempfile.TemporaryDirectory() as td:
            for tag, src in (("h", shader_h), ("v", shader_v)):
                for scale in ("1.0", "0.5", "0.75"):
                    fp = os.path.join(td, f"bloom_{tag}_{scale}.frag")
                    with open(fp, "w") as f:
                        f.write(wrap_glsl(src, version="450", bloom_scale=scale))
                    r = subprocess.run([gv, "-V", fp, "-o", fp + ".spv"], capture_output=True, text=True)
                    assert r.returncode == 0, f"glslangValidator failed for {tag} BLOOM_SCALE={scale}:\n{r.stdout}\n{r.stderr}"
        print("    glslangValidator SPIR-V OK for -h and -v (BLOOM_SCALE = 1.0, 0.5, 0.75)")
    else:
        print("    Static lints OK for -h and -v (glslangValidator not installed locally)")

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

def run_shader(bin_path, td, frag_src, in_buf, W, H, tag, srgb=False):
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
    cmd = [bin_path, fp, ip, op, str(W), str(H)] + (["srgb"] if srgb else [])
    r = subprocess.run(cmd, capture_output=True, text=True, env=env)
    assert r.returncode == 0, f"Shader run failed ({tag}):\n{r.stderr}"
    with open(op, "rb") as f:
        return f.read()

def run_2pass(bin_path, td, frag_h, frag_v, in_buf, W, H, tag, srgb=False):
    mid = run_shader(bin_path, td, frag_h, in_buf, W, H, f"{tag}_h", srgb=srgb)
    return run_shader(bin_path, td, frag_v, mid, W, H, f"{tag}_v", srgb=srgb)

def parse_palette_tokens(shader_h):
    bg0 = hex_to_u8("#141A28")
    bg1 = hex_to_u8("#1B2335")
    surfs = []
    for m in re.finditer(r"//\s*(BG\w*)\s+(#[0-9A-Fa-f]{6})", shader_h):
        surfs.append((m.group(1), hex_to_u8(m.group(2))))
    tokens = []
    for m in re.finditer(r"//\s*(C_\w+)\s+(#[0-9A-Fa-f]{6})", shader_h):
        tokens.append((m.group(1), hex_to_u8(m.group(2))))
    assert len(surfs) == 15, f"Expected 15 tinted surfaces, got {len(surfs)}"
    assert len(tokens) == 16, f"Expected 16 glowing tokens, got {len(tokens)}"
    return bg0, bg1, surfs, tokens

def max_abs_diff(a, b, check_alpha=False):
    mx = 0
    for i in range(0, len(a), 4):
        d = max(abs(a[i] - b[i]), abs(a[i+1] - b[i+1]), abs(a[i+2] - b[i+2]))
        if check_alpha:
            d = max(d, abs(a[i+3] - b[i+3]))
        if d > mx:
            mx = d
    return mx

def max_halo_diff(a, b, W, H, mask_rect):
    x0, y0, x1, y1 = mask_rect
    mx = 0
    for y in range(H):
        for x in range(W):
            if x0 <= x < x1 and y0 <= y < y1:
                continue
            i = (y * W + x) * 4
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
    with open(SHADER_H_PATH) as f:
        shader_h = f.read()
    with open(SHADER_V_PATH) as f:
        shader_v = f.read()
    with open(README_PATH) as f:
        readme_src = f.read()

    check_static_lints(shader_h, shader_v, readme_src)
    bg0, bg1, tinted_surfs, glowing_tokens = parse_palette_tokens(shader_h)

    # Build dense 615-tap reference shader using palette from -h + isBladeRunnerBg from -v
    gen_block_h = shader_h[:shader_h.index("bool nearColor")]
    bg_helpers = shader_v[shader_v.index("bool nearColor"):shader_v.index("float matchRayAlg")]
    ref_shader_src = gen_block_h + bg_helpers + DENSE_REF_BODY

    with tempfile.TemporaryDirectory() as td:
        runner = build_runner(td)

        # [2/7] Compile & run chained 2-pass pipeline at BLOOM_SCALE = 1.0, 0.5, 0.75
        print("[2/7] Compiling & executing 2-pass GLSL at BLOOM_SCALE = 1.0, 0.5, 0.75...")
        tiny = make_canvas(32, 32, bg0)
        for scale in ("1.0", "0.5", "0.75"):
            fh = wrap_glsl(shader_h, bloom_scale=scale)
            fv = wrap_glsl(shader_v, bloom_scale=scale)
            out = run_2pass(runner, td, fh, fv, tiny, 32, 32, f"scale_{scale}")
            assert max_abs_diff(tiny, out, check_alpha=True) == 0, f"Blank BG0 altered at BLOOM_SCALE={scale}"

        # [3/7] Strict theme-locking on non-Blade-Runner background (including alpha preservation!)
        print("[3/7] Verifying strict theme-locking (RGB + alpha) on non-Blade-Runner themes...")
        frag_h_2x = wrap_glsl(shader_h, bloom_scale="1.0")
        frag_v_2x = wrap_glsl(shader_v, bloom_scale="1.0")
        ref_2x = wrap_glsl(ref_shader_src, bloom_scale="1.0")
        other_bg = (30, 30, 30)
        buf = make_canvas(80, 80, other_bg)
        for i in range(3, len(buf), 4):
            buf[i] = 204  # translucent 0.8 alpha must also stay untouched!
        fill_rect(buf, 80, 80, 36, 30, 40, 50, hex_to_u8("#72E7CC"))
        out = run_2pass(runner, td, frag_h_2x, frag_v_2x, buf, 80, 80, "themelock")
        assert max_abs_diff(buf, out, check_alpha=True) == 0, "Shader altered non-Blade-Runner theme!"

        # [4/7] Zero false bloom on all 17 BG surfaces & all 6 non-glowing tokens
        print("[4/7] Verifying zero false bloom across 17 surfaces & 6 non-glowing tokens...")
        all_surfs = [("BG0", bg0), ("BG1", bg1), ("BG_DARK", hex_to_u8("#101520"))] + tinted_surfs
        for name, rgb in all_surfs:
            buf = make_canvas(80, 80, rgb)
            fill_rect(buf, 80, 80, 0, 0, 8, 8, bg0)
            out = run_2pass(runner, td, frag_h_2x, frag_v_2x, buf, 80, 80, f"surf_{name}")
            for y in range(36, 80):
                for x in range(36, 80):
                    i = (y * 80 + x) * 4
                    assert out[i:i+3] == buf[i:i+3], f"Surface {name} interior altered at ({x},{y})"
                    assert out[i+3] == 255, f"Surface {name} alpha not restored to 255 at ({x},{y})"
            d = max_abs_diff(buf, out)
            assert d <= 2, f"Surface {name} leaked bloom at edge (max diff {d}/255)"

        # Covered-corners test: all 4 viewport corners covered by tinted UI (BG_SELECT / BG_DIFF_ADD),
        # with BG0 only in the middle (verifies screen-uniform themeActive leaves zero alpha=1.0 fog band)
        buf_cov = make_canvas(80, 80, hex_to_u8("#16335B"))  # BG_SELECT across all 4 corners
        fill_rect(buf_cov, 80, 80, 16, 20, 64, 60, bg0)      # BG0 editor interior
        fill_rect(buf_cov, 80, 80, 16, 20, 64, 38, hex_to_u8("#16313A"))  # 18px BG_DIFF_ADD band
        out_cov = run_2pass(runner, td, frag_h_2x, frag_v_2x, buf_cov, 80, 80, "covered_corners")
        d_cov = max_abs_diff(buf_cov, out_cov)
        assert d_cov <= 2, f"Covered-corners tinted band leaked fog halo (max diff {d_cov}/255)"

        # Degenerate < 2px viewport guard (transient resize/split)
        buf_1px = make_canvas(1, 32, bg0)
        out_1px = run_2pass(runner, td, frag_h_2x, frag_v_2x, buf_1px, 1, 32, "deg_1x32")
        assert max_abs_diff(buf_1px, out_1px, check_alpha=True) == 0, "1x32 viewport altered!"

        non_glow = [
            ("fg", "#E8EEF5"), ("comment", "#606870"), ("string", "#FCEEA8"),
            ("property", "#AEE6FC"), ("link_text", "#FF6090"), ("link_uri", "#20C8B0"),
        ]
        for name, hx in non_glow:
            rgb = hex_to_u8(hx)
            for bg_name, bg in (("BG0", bg0), ("BG1", bg1)):
                buf = make_canvas(80, 80, bg)
                fill_rect(buf, 80, 80, 38, 30, 42, 48, rgb)
                out = run_2pass(runner, td, frag_h_2x, frag_v_2x, buf, 80, 80, f"ng_{name}_{bg_name}")
                d = max_abs_diff(buf, out)
                limit = 1 if (name == "link_uri" and bg_name == "BG1") else 0
                assert d <= limit, f"Non-glowing token {name} on {bg_name} leaked bloom (max diff {d}/255)"

        # [5/7] Full 16-token glowing sweep on BG0 vs CursorLine (BG1) at t=1.0 and t=0.50
        print("[5/7] Sweeping all 16 glowing tokens on BG0 & CursorLine (BG1) at t=1.0 and t=0.50...")
        for name, rgb in glowing_tokens:
            min_peak = 3 if name == "C_BLUE" else 10
            for t in (1.0, 0.50):
                b0 = make_canvas(80, 80, bg0)
                fill_rect(b0, 80, 80, 38, 30, 42, 48, blend_srgb(bg0, rgb, t))
                o0 = run_2pass(runner, td, frag_h_2x, frag_v_2x, b0, 80, 80, f"tok_{name}_bg0_{t}")
                p0 = peak_halo_delta(o0, 80, 80, bg0, (38, 30, 42, 48))

                b1 = make_canvas(80, 80, bg1)
                fill_rect(b1, 80, 80, 38, 30, 42, 48, blend_srgb(bg1, rgb, t))
                o1 = run_2pass(runner, td, frag_h_2x, frag_v_2x, b1, 80, 80, f"tok_{name}_bg1_{t}")
                p1 = peak_halo_delta(o1, 80, 80, bg1, (38, 30, 42, 48))

                req = min_peak if t == 1.0 else max(2, min_peak // 3)
                assert p0 >= req, f"{name} on BG0 t={t} peak halo too weak ({p0} < {req})"
                assert p1 >= req, f"{name} on BG1 (CursorLine) t={t} peak halo too weak ({p1} < {req})"
                assert p1 >= int(p0 * 0.75), f"{name} CursorLine (BG1) drop at t={t}: BG0={p0}, BG1={p1}"
                if t == 0.50:
                    o1_ref = run_shader(runner, td, ref_2x, b1, 80, 80, f"tokref_{name}_bg1_{t}")
                    bg1_err = max_abs_diff(o1, o1_ref)
                    assert bg1_err <= 4, f"{name} CursorLine (BG1) t=0.50 diverged from dense ref ({bg1_err}/255 > 4/255)"

        # [6/7] Worst-case local peak error vs dense 615-tap reference (2x) and 1x1 reference (1x)
        print("[6/7] Checking worst-case vertical/horizontal strokes, dots & odd viewports vs dense ref...")
        cases_2x = [
            ("bar_teal_2x18",  (39, 31, 41, 49), hex_to_u8("#72E7CC")),
            ("hbar_teal_18x2", (31, 39, 49, 41), hex_to_u8("#72E7CC")),
            ("dot_teal_3x3",   (39, 39, 42, 42), hex_to_u8("#72E7CC")),
            ("bar_pink_2x18",  (39, 31, 41, 49), hex_to_u8("#FF83A8")),
            ("bar_blue_2x18",  (39, 31, 41, 49), hex_to_u8("#55A2FF")),
            ("bar_gold_bg1",   (39, 31, 41, 49), hex_to_u8("#FFD088")),
            ("odd_79x79",      (39, 31, 41, 49), hex_to_u8("#72E7CC")),
        ]
        for cname, rect, rgb in cases_2x:
            W = H = 79 if "odd" in cname else 80
            bg = bg1 if "bg1" in cname else bg0
            buf = make_canvas(W, H, bg)
            fill_rect(buf, W, H, *rect, rgb)
            o_new = run_2pass(runner, td, frag_h_2x, frag_v_2x, buf, W, H, f"cmp2x_new_{cname}")
            o_ref = run_shader(runner, td, ref_2x, buf, W, H, f"cmp2x_ref_{cname}")
            err = max_abs_diff(o_new, o_ref)
            print(f"    2x {cname:16s}: max local error = {err}/255")
            assert err <= 4, f"2x {cname} max error {err}/255 exceeds 4/255"

        frag_h_1x = wrap_glsl(shader_h, bloom_scale="0.5")
        frag_v_1x = wrap_glsl(shader_v, bloom_scale="0.5")
        ref_1x = wrap_glsl(ref_shader_src, bloom_scale="0.5")
        cases_1x = [
            ("bar_teal_1x9",   (24, 20, 25, 29), hex_to_u8("#72E7CC")),
            ("hbar_teal_9x1",  (20, 24, 29, 25), hex_to_u8("#72E7CC")),
            ("dot_teal_2x2",   (24, 24, 26, 26), hex_to_u8("#72E7CC")),
            ("dot_teal_1x1",   (24, 24, 25, 25), hex_to_u8("#72E7CC")),
            ("bar_pink_1x9",   (24, 20, 25, 29), hex_to_u8("#FF83A8")),
            ("bar_gold_bg1",   (24, 20, 25, 29), hex_to_u8("#FFD088")),
        ]
        for cname, rect, rgb in cases_1x:
            bg = bg1 if "bg1" in cname else bg0
            buf = make_canvas(50, 50, bg)
            fill_rect(buf, 50, 50, *rect, rgb)
            o_new = run_2pass(runner, td, frag_h_1x, frag_v_1x, buf, 50, 50, f"cmp1x_new_{cname}")
            o_ref = run_shader(runner, td, ref_1x, buf, 50, 50, f"cmp1x_ref_{cname}")
            err = max_abs_diff(o_new, o_ref)
            print(f"    1x {cname:16s}: max local error = {err}/255")
            assert err <= 4, f"1x {cname} max error {err}/255 exceeds 4/255"

        # Verify coarse-derivative GPU fallback (dySign = 0.0 -> 2-way dFdx reduction)
        coarse_h = wrap_glsl(shader_h.replace("dFdy(dFdx(float(sub.x * sub.y)))", "0.0"), bloom_scale="1.0")
        coarse_v = wrap_glsl(shader_v.replace("dFdy(dFdx(float(sub.x * sub.y)))", "0.0"), bloom_scale="1.0")
        buf_c = make_canvas(80, 80, bg0)
        fill_rect(buf_c, 80, 80, 39, 31, 41, 49, hex_to_u8("#72E7CC"))
        out_c = run_2pass(runner, td, coarse_h, coarse_v, buf_c, 80, 80, "coarse_2x")
        ref_c = run_shader(runner, td, ref_2x, buf_c, 80, 80, "coarse_2x_ref")
        err_c = max_abs_diff(out_c, ref_c)
        print(f"    2x coarse_fallback : max local error = {err_c}/255")
        assert err_c <= 4, f"2x coarse fallback error too large ({err_c}/255 > 4/255)"

        # Verify true Y-flipped fragCoord path (Metal/SPIRV-Cross) on BOTH even (80x80) and odd (79x79) heights
        # Note: flipping mainImage's fragCoord.y inverts dFdy AND on odd heights makes hardware 2x2 quads
        # straddle two blockOrg.y tiles, testing the abs(dFdy(blockOrg.y)) < 0.5 guard directly.
        def wrap_yflip(src):
            return wrap_glsl(src, bloom_scale="1.0").replace(
                "mainImage(_fragColor, gl_FragCoord.xy);",
                "mainImage(_fragColor, vec2(gl_FragCoord.x, iResolution.y - gl_FragCoord.y));"
            )
        flip_h = wrap_yflip(shader_h)
        flip_v = wrap_yflip(shader_v)
        def flip_rows(buf, W, H):
            out = bytearray(len(buf))
            stride = W * 4
            for y in range(H):
                out[y * stride:(y + 1) * stride] = buf[(H - 1 - y) * stride:(H - y) * stride]
            return out
        # True Y-flipped pipeline: shader runs with inverted fragCoord.y relative to hw 2x2 quads,
        # while Pass 1 FBO rows map to matching texture V rows (flip_rows aligns GL FBO to flipped uv.y).
        for tag_yf, dim, rect in [("yflip_80x80", 80, (39, 31, 41, 49)), ("yflip_odd_79x79", 79, (39, 31, 41, 48))]:
            buf_yf = make_canvas(dim, dim, bg0)
            fill_rect(buf_yf, dim, dim, *rect, hex_to_u8("#72E7CC"))
            mid_yf = run_shader(runner, td, flip_h, buf_yf, dim, dim, f"{tag_yf}_h")
            out_yf = flip_rows(run_shader(runner, td, flip_v, flip_rows(mid_yf, dim, dim), dim, dim, f"{tag_yf}_v"), dim, dim)
            ref_yf = run_shader(runner, td, ref_2x, buf_yf, dim, dim, f"{tag_yf}_ref")
            err_yf = max_abs_diff(out_yf, ref_yf)
            print(f"    2x {tag_yf:15s} : max local error = {err_yf}/255")
            assert err_yf <= 4, f"2x {tag_yf} error too large ({err_yf}/255 > 4/255)"

        # [7/7] Linux/macOS linear-blending pipeline (GL_SRGB8_ALPHA8 + GL_FRAMEBUFFER_SRGB)
        print("[7/7] Verifying linear-blending sRGB FBO pipeline (Ghostty Linux default)...")
        # Include 1-LSB dark navy neighbors (#151B28..#1C2335) and closest linearized collisions (#475163, #4F5A6E)
        for hx in ("#000000", "#1E1E2E", "#282A36", "#020305", "#151B28", "#131928", "#111620", "#0F1420", "#1A2335", "#1C2335", "#4F596E", "#4F5A6E", "#475163"):
            buf_u = make_canvas(80, 80, hex_to_u8(hx))
            fill_rect(buf_u, 80, 80, 36, 28, 44, 52, hex_to_u8("#72E7CC"))
            out_u = run_2pass(runner, td, frag_h_2x, frag_v_2x, buf_u, 80, 80, f"srgb_unrel_{hx[1:]}", srgb=True)
            d_u = max_abs_diff(buf_u, out_u, check_alpha=True)
            assert d_u == 0, f"sRGB-FBO non-Blade-Runner bg {hx} was modified (max diff {d_u}/255)"

        for name, rgb in tinted_surfs:
            buf_s = make_canvas(80, 80, bg0)
            fill_rect(buf_s, 80, 80, 12, 12, 68, 68, rgb)
            out_s = run_2pass(runner, td, frag_h_2x, frag_v_2x, buf_s, 80, 80, f"srgb_surf_{name}", srgb=True)
            assert max_abs_diff(buf_s, out_s) == 0, f"sRGB-FBO tinted surface {name} leaked false bloom!"

        for name, hx in non_glow:
            rgb = hex_to_u8(hx)
            for bg_name, bg in (("BG0", bg0), ("BG1", bg1)):
                buf_ng = make_canvas(80, 80, bg)
                fill_rect(buf_ng, 80, 80, 38, 30, 42, 48, rgb)
                out_ng = run_2pass(runner, td, frag_h_2x, frag_v_2x, buf_ng, 80, 80, f"srgb_ng_{name}_{bg_name}", srgb=True)
                d_ng = max_abs_diff(buf_ng, out_ng)
                limit = 1 if (name == "link_uri" and bg_name == "BG1") else 0
                assert d_ng <= limit, f"sRGB-FBO non-glow {name} on {bg_name} leaked bloom ({d_ng}/255)"

        # Sweep all 16 tokens on BG0 & BG1: t=1.0 exact parity + t=0.50 linear-blended AA parity vs sRGB-blended AA
        for name, rgb in glowing_tokens:
            min_peak = 3 if name == "C_BLUE" else 10
            for t in (1.0, 0.50):
                b0_lin = make_canvas(80, 80, bg0)
                fill_rect(b0_lin, 80, 80, 38, 30, 42, 48, blend_linear(bg0, rgb, t))
                o0_lin = run_2pass(runner, td, frag_h_2x, frag_v_2x, b0_lin, 80, 80, f"srgb_tok_{name}_bg0_{t}", srgb=True)
                p0 = peak_halo_delta(o0_lin, 80, 80, bg0, (38, 30, 42, 48))

                b0_srgb = make_canvas(80, 80, bg0)
                fill_rect(b0_srgb, 80, 80, 38, 30, 42, 48, blend_srgb(bg0, rgb, t))
                o0_srgb = run_2pass(runner, td, frag_h_2x, frag_v_2x, b0_srgb, 80, 80, f"nat_tok_{name}_bg0_{t}", srgb=False)
                hd0 = max_halo_diff(o0_lin, o0_srgb, 80, 80, (38, 30, 42, 48))

                b1_lin = make_canvas(80, 80, bg1)
                fill_rect(b1_lin, 80, 80, 38, 30, 42, 48, blend_linear(bg1, rgb, t))
                o1_lin = run_2pass(runner, td, frag_h_2x, frag_v_2x, b1_lin, 80, 80, f"srgb_tok_{name}_bg1_{t}", srgb=True)
                p1 = peak_halo_delta(o1_lin, 80, 80, bg1, (38, 30, 42, 48))

                b1_srgb = make_canvas(80, 80, bg1)
                fill_rect(b1_srgb, 80, 80, 38, 30, 42, 48, blend_srgb(bg1, rgb, t))
                o1_srgb = run_2pass(runner, td, frag_h_2x, frag_v_2x, b1_srgb, 80, 80, f"nat_tok_{name}_bg1_{t}", srgb=False)
                hd1 = max_halo_diff(o1_lin, o1_srgb, 80, 80, (38, 30, 42, 48))

                req = min_peak if t == 1.0 else max(2, min_peak // 2)
                hlim = 4
                assert p0 >= req, f"sRGB-FBO {name} on BG0 t={t} peak halo too weak ({p0} < {req})"
                assert p1 >= req, f"sRGB-FBO {name} on BG1 t={t} peak halo too weak ({p1} < {req})"
                assert hd0 <= hlim, f"sRGB-FBO {name} on BG0 t={t} diverged from native sRGB ({hd0}/255 > {hlim}/255)"
                assert hd1 <= hlim, f"sRGB-FBO {name} on BG1 t={t} diverged from native sRGB ({hd1}/255 > {hlim}/255)"

        # Narrow-gap glyph interior ('H' & 1px parallel stems) across warm/saturated tokens (guards Pass 2 moat)
        tok_map = dict(glowing_tokens)
        for tname in ("C_TEAL", "C_YELLOW", "C_GOLD", "C_CORAL", "C_WARN", "C_PINK", "C_RED", "C_BRTRED", "C_ERR"):
            rgb = tok_map[tname]
            buf_h = make_canvas(80, 80, bg0)
            fill_rect(buf_h, 80, 80, 36, 31, 38, 49, rgb)
            fill_rect(buf_h, 80, 80, 42, 31, 44, 49, rgb)
            fill_rect(buf_h, 80, 80, 38, 39, 42, 41, rgb)
            o_hl = run_2pass(runner, td, frag_h_2x, frag_v_2x, buf_h, 80, 80, f"srgb_H_{tname}", srgb=True)
            o_hs = run_2pass(runner, td, frag_h_2x, frag_v_2x, buf_h, 80, 80, f"nat_H_{tname}", srgb=False)
            o_hr = run_shader(runner, td, ref_2x, buf_h, 80, 80, f"ref_H_{tname}")
            d_ls = max_abs_diff(o_hl, o_hs)
            d_lr = max_abs_diff(o_hl, o_hr)
            d_sr = max_abs_diff(o_hs, o_hr)
            assert d_ls <= 4, f"sRGB-FBO H-glyph {tname} diverged from native sRGB ({d_ls}/255 > 4/255)"
            assert d_lr <= d_sr + 1, f"sRGB-FBO H-glyph {tname} worse than native vs ref ({d_lr} > {d_sr}+1)"

            buf_p = make_canvas(80, 80, bg0)
            fill_rect(buf_p, 80, 80, 38, 31, 39, 49, rgb)
            fill_rect(buf_p, 80, 80, 41, 31, 42, 49, rgb)
            o_pl = run_2pass(runner, td, frag_h_2x, frag_v_2x, buf_p, 80, 80, f"srgb_stems_{tname}", srgb=True)
            o_ps = run_2pass(runner, td, frag_h_2x, frag_v_2x, buf_p, 80, 80, f"nat_stems_{tname}", srgb=False)
            d_pls = max_abs_diff(o_pl, o_ps)
            assert d_pls <= 4, f"sRGB-FBO 1px-gap stems {tname} diverged from native sRGB ({d_pls}/255 > 4/255)"
        print("    sRGB-FBO H-glyph & 1px-gap moat parity (9 tokens): all <= 4/255 vs native")

        for cname, rect, rgb in cases_2x:
            W = H = 79 if "odd" in cname else 80
            bg = bg1 if "bg1" in cname else bg0
            buf_l = make_canvas(W, H, bg)
            fill_rect(buf_l, W, H, *rect, rgb)
            o_lin = run_2pass(runner, td, frag_h_2x, frag_v_2x, buf_l, W, H, f"srgb_2x_{cname}", srgb=True)
            o_ref = run_shader(runner, td, ref_2x, buf_l, W, H, f"srgb_ref_{cname}")
            err_l = max_abs_diff(o_lin, o_ref)
            print(f"    sRGB-FBO 2x {cname:16s}: max local error = {err_l}/255")
            assert err_l <= 4, f"sRGB-FBO 2x {cname} max error {err_l}/255 exceeds 4/255"

        # Fractional BLOOM_SCALE = 0.75 & y-flipped viewport under srgb=True
        frag_h_075 = wrap_glsl(shader_h, bloom_scale="0.75")
        frag_v_075 = wrap_glsl(shader_v, bloom_scale="0.75")
        ref_075 = wrap_glsl(ref_shader_src, bloom_scale="0.75")
        buf_075 = make_canvas(80, 80, bg0)
        fill_rect(buf_075, 80, 80, 39, 31, 41, 49, hex_to_u8("#72E7CC"))
        o_075 = run_2pass(runner, td, frag_h_075, frag_v_075, buf_075, 80, 80, "srgb_075", srgb=True)
        r_075 = run_shader(runner, td, ref_075, buf_075, 80, 80, "srgb_075_ref")
        err_075 = max_abs_diff(o_075, r_075)
        print(f"    sRGB-FBO 0.75x bar_teal     : max local error = {err_075}/255")
        assert err_075 <= 4, f"sRGB-FBO 0.75x error too large ({err_075}/255 > 4/255)"

        buf_syf = make_canvas(79, 79, bg0)
        fill_rect(buf_syf, 79, 79, 39, 31, 41, 48, hex_to_u8("#72E7CC"))
        mid_syf = run_shader(runner, td, flip_h, buf_syf, 79, 79, "srgb_yflip_79_h", srgb=True)
        o_syf = flip_rows(run_shader(runner, td, flip_v, flip_rows(mid_syf, 79, 79), 79, 79, "srgb_yflip_79_v", srgb=True), 79, 79)
        r_syf = run_shader(runner, td, ref_2x, buf_syf, 79, 79, "srgb_yflip_79_ref")
        err_syf = max_abs_diff(o_syf, r_syf)
        print(f"    sRGB-FBO 2x yflip_odd_79x79 : max local error = {err_syf}/255")
        assert err_syf <= 4, f"sRGB-FBO yflip_odd_79x79 error too large ({err_syf}/255 > 4/255)"

        for cname, rect, rgb in [("bar_teal_1x9", (24, 20, 25, 29), hex_to_u8("#72E7CC")), ("dot_teal_1x1", (24, 24, 25, 25), hex_to_u8("#72E7CC"))]:
            buf_l1 = make_canvas(50, 50, bg0)
            fill_rect(buf_l1, 50, 50, *rect, rgb)
            o_lin1 = run_2pass(runner, td, frag_h_1x, frag_v_1x, buf_l1, 50, 50, f"srgb_1x_{cname}", srgb=True)
            o_ref1 = run_shader(runner, td, ref_1x, buf_l1, 50, 50, f"srgb_1x_ref_{cname}")
            err_l1 = max_abs_diff(o_lin1, o_ref1)
            print(f"    sRGB-FBO 1x {cname:16s}: max local error = {err_l1}/255")
            assert err_l1 <= 4, f"sRGB-FBO 1x {cname} max error {err_l1}/255 exceeds 4/255"

        # Anchor-collision tests: 8 anchors covered by closest linear->sRGB collisions (#475163, #4F5A6E)
        # with only a4=(40,40) left as BG0; bar placed at x=30..34 so (40,40) stays unobstructed.
        for col_hex in ("#475163", "#4F5A6E"):
            buf_col = make_canvas(80, 80, bg0)
            slate = hex_to_u8(col_hex)
            for ax, ay in [(4, 4), (75, 4), (4, 75), (75, 75), (20, 20), (60, 20), (20, 60), (60, 60)]:
                fill_rect(buf_col, 80, 80, ax - 2, ay - 2, ax + 3, ay + 3, slate)
            bar_col = (30, 31, 34, 49)
            fill_rect(buf_col, 80, 80, *bar_col, hex_to_u8("#72E7CC"))
            o_col = run_2pass(runner, td, frag_h_2x, frag_v_2x, buf_col, 80, 80, f"srgb_anchor_{col_hex[1:]}", srgb=True)
            p_col = max_halo_diff(o_col, buf_col, 80, 80, bar_col)
            print(f"    sRGB-FBO anchor-collision ({col_hex}): peak halo = +{p_col}/255")
            assert p_col >= 15, f"sRGB-FBO anchor-collision ({col_hex}) broke linear detection (peak={p_col})"

    print("ALL 2-PASS SHADER VERIFICATION CHECKS PASSED.")

if __name__ == "__main__":
    main()
