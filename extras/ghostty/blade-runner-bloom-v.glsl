// Blade Runner 2019 — Ghostty Neon Bloom Shader (Pass 2 of 2: Vertical + Moat + Composite)
//
// Paired with blade-runner-bloom-h.glsl for locked 120+ FPS separable bloom:
//   custom-shader = shaders/blade-runner-bloom-h.glsl
//   custom-shader = shaders/blade-runner-bloom-v.glsl
//   custom-shader-animation = false
//
// Integrates packed 2x2 alpha tiles vertically via 4-way quad-cooperative
// textureGather(..., 3) (max 6 fetches/lane @ 2x with precomputed Gaussian
// weights and zero classifyPixel calls in the outer blur), skips the moat on
// rows with no nearby glowing strokes, applies a symmetric 8-tap inner bilinear
// moat around glowing glyphs so letterforms stay razor sharp, and restores alpha = 1.0.
//
// Tuning:
//   BLOOM_SCALE = 1.0  for 2x Retina / HiDPI displays (default)
//   BLOOM_SCALE = 0.5  for 1x standard-DPI displays (match in both -h and -v)

#define BLOOM_SCALE 1.0

const float TWO_PI = 6.28318530718;

// BEGIN GENERATED PALETTE — do not edit by hand; run scripts/build.lua
// Primary Blade Runner canvas surfaces (used for strict theme-locking)
const vec3 BG0     = vec3(0.07843, 0.10196, 0.15686); // #141A28 editor background
const vec3 BG1     = vec3(0.10588, 0.13725, 0.20784); // #1B2335 cursorline / active line
const vec3 BG_DARK = vec3(0.06275, 0.08235, 0.12549); // #101520 statusline / dark panel
const vec3 BG0_LIN     = vec3(0.006995, 0.010330, 0.021219); // #141A28 linear editor background
const vec3 BG1_LIN     = vec3(0.010960, 0.016807, 0.035601); // #1B2335 linear cursorline / active line
const vec3 BG_DARK_LIN = vec3(0.005182, 0.007499, 0.014444); // #101520 linear statusline / dark panel

// Tinted Blade Runner surfaces (excluded from glyph classification)
const vec3 TINTED_SURFS[14] = vec3[14](
    vec3(0.08235, 0.17647, 0.21569), // BG2         #152D37 inline code / subtle cyan tint
    vec3(0.08235, 0.14902, 0.19608), // BG_HEADING  #152632 markdown heading / info tint
    vec3(0.14510, 0.16471, 0.18824), // BG_REGEX    #252A30 regexp span tint
    vec3(0.08627, 0.19216, 0.22745), // BG_DIFF_ADD #16313A diff add / doc read
    vec3(0.20392, 0.09020, 0.18039), // BG_DIFF_DEL #34172E diff delete
    vec3(0.18824, 0.17647, 0.16863), // BG_DIFF_CHG #302D2B diff change
    vec3(0.09020, 0.25098, 0.27451), // BG_DIFF_WA  #174046 diff word add / DiffText
    vec3(0.29412, 0.08235, 0.19608), // BG_DIFF_WD  #4B1532 diff word delete
    vec3(0.18431, 0.07451, 0.19608), // BG_DIAG_ERR #2F1332 diagnostic error virtual text bg
    vec3(0.18431, 0.19608, 0.12549), // BG_DIAG_WRN #2F3220 diagnostic warning virtual text bg
    vec3(0.08627, 0.20000, 0.35686), // BG_SELECT   #16335B visual selection tint
    vec3(0.30980, 0.25882, 0.18039), // BG_SEARCH   #4F422E search highlight tint
    vec3(0.21569, 0.14118, 0.21569), // BG_DOC_WRT  #372437 LspReferenceWrite tint
    vec3(0.12941, 0.20784, 0.32549) // BG_MPAREN   #213553 MatchParen / active parameter tint
);

// Per-token bloom params: x=tol, y=gain/(2*pi*s^2), z=-0.5/s^2, w=moatK (folded at compile time)
const vec4 TOK_PARM[16] = vec4[16](
    vec4(0.048, 1.60 / (TWO_PI * (12.00 * BLOOM_SCALE) * (12.00 * BLOOM_SCALE)), -0.5 / ((12.00 * BLOOM_SCALE) * (12.00 * BLOOM_SCALE)), 1.55), // C_TEAL
    vec4(0.048, 1.60 / (TWO_PI * (12.00 * BLOOM_SCALE) * (12.00 * BLOOM_SCALE)), -0.5 / ((12.00 * BLOOM_SCALE) * (12.00 * BLOOM_SCALE)), 1.55), // C_GRN
    vec4(0.048, 1.55 / (TWO_PI * (12.00 * BLOOM_SCALE) * (12.00 * BLOOM_SCALE)), -0.5 / ((12.00 * BLOOM_SCALE) * (12.00 * BLOOM_SCALE)), 1.55), // C_CYN
    vec4(0.048, 0.32 / (TWO_PI * (5.76 * BLOOM_SCALE) * (5.76 * BLOOM_SCALE)), -0.5 / ((5.76 * BLOOM_SCALE) * (5.76 * BLOOM_SCALE)), 1.45), // C_BLUE
    vec4(0.036, 1.05 / (TWO_PI * (10.80 * BLOOM_SCALE) * (10.80 * BLOOM_SCALE)), -0.5 / ((10.80 * BLOOM_SCALE) * (10.80 * BLOOM_SCALE)), 1.90), // C_YELLOW
    vec4(0.045, 0.85 / (TWO_PI * (10.08 * BLOOM_SCALE) * (10.08 * BLOOM_SCALE)), -0.5 / ((10.08 * BLOOM_SCALE) * (10.08 * BLOOM_SCALE)), 2.10), // C_GOLD
    vec4(0.045, 0.82 / (TWO_PI * (10.08 * BLOOM_SCALE) * (10.08 * BLOOM_SCALE)), -0.5 / ((10.08 * BLOOM_SCALE) * (10.08 * BLOOM_SCALE)), 2.10), // C_AMBER
    vec4(0.048, 1.10 / (TWO_PI * (11.04 * BLOOM_SCALE) * (11.04 * BLOOM_SCALE)), -0.5 / ((11.04 * BLOOM_SCALE) * (11.04 * BLOOM_SCALE)), 1.90), // C_CORAL
    vec4(0.048, 1.00 / (TWO_PI * (10.50 * BLOOM_SCALE) * (10.50 * BLOOM_SCALE)), -0.5 / ((10.50 * BLOOM_SCALE) * (10.50 * BLOOM_SCALE)), 1.90), // C_WARN
    vec4(0.045, 1.15 / (TWO_PI * (11.04 * BLOOM_SCALE) * (11.04 * BLOOM_SCALE)), -0.5 / ((11.04 * BLOOM_SCALE) * (11.04 * BLOOM_SCALE)), 1.85), // C_PINK
    vec4(0.045, 1.15 / (TWO_PI * (11.04 * BLOOM_SCALE) * (11.04 * BLOOM_SCALE)), -0.5 / ((11.04 * BLOOM_SCALE) * (11.04 * BLOOM_SCALE)), 1.85), // C_BRTMAG
    vec4(0.048, 1.10 / (TWO_PI * (11.04 * BLOOM_SCALE) * (11.04 * BLOOM_SCALE)), -0.5 / ((11.04 * BLOOM_SCALE) * (11.04 * BLOOM_SCALE)), 1.90), // C_RED
    vec4(0.048, 1.10 / (TWO_PI * (11.04 * BLOOM_SCALE) * (11.04 * BLOOM_SCALE)), -0.5 / ((11.04 * BLOOM_SCALE) * (11.04 * BLOOM_SCALE)), 1.90), // C_ANSIRED
    vec4(0.026, 1.10 / (TWO_PI * (11.04 * BLOOM_SCALE) * (11.04 * BLOOM_SCALE)), -0.5 / ((11.04 * BLOOM_SCALE) * (11.04 * BLOOM_SCALE)), 1.90), // C_BRTRED
    vec4(0.048, 1.05 / (TWO_PI * (10.50 * BLOOM_SCALE) * (10.50 * BLOOM_SCALE)), -0.5 / ((10.50 * BLOOM_SCALE) * (10.50 * BLOOM_SCALE)), 1.85), // C_CURSOR
    vec4(0.048, 1.05 / (TWO_PI * (10.50 * BLOOM_SCALE) * (10.50 * BLOOM_SCALE)), -0.5 / ((10.50 * BLOOM_SCALE) * (10.50 * BLOOM_SCALE)), 1.85) // C_ERR
);

// Precomputed ray vectors (tgt - bg) and inverse squared length (zero runtime divisions)
const vec4 DS0[16] = vec4[16](
    vec4(0.368627, 0.803922, 0.643137, 0.836259),
    vec4(0.125490, 0.627451, 0.447059, 1.641217),
    vec4(0.047059, 0.682353, 0.658824, 1.108809),
    vec4(0.254902, 0.533333, 0.843137, 0.943129),
    vec4(0.917647, 0.874510, 0.439216, 0.555632),
    vec4(0.921569, 0.713725, 0.376471, 0.666479),
    vec4(0.862745, 0.588235, 0.094118, 0.909746),
    vec4(0.921569, 0.427451, 0.270588, 0.904796),
    vec4(0.843137, 0.172549, -0.078431, 1.339037),
    vec4(0.921569, 0.411765, 0.501961, 0.786904),
    vec4(0.921569, 0.431373, 0.549020, 0.748059),
    vec4(0.921569, 0.219608, 0.243137, 1.045334),
    vec4(0.870588, 0.039216, 0.203922, 1.248368),
    vec4(0.921569, 0.290196, 0.376471, 0.930031),
    vec4(0.921569, 0.054902, 0.282353, 1.072931),
    vec4(0.921569, -0.101961, 0.094118, 1.151354)
);
const vec4 DS1[16] = vec4[16](
    vec4(0.341176, 0.768627, 0.592157, 0.945323),
    vec4(0.098039, 0.592157, 0.396078, 1.933714),
    vec4(0.019608, 0.647059, 0.607843, 1.268162),
    vec4(0.227451, 0.498039, 0.792157, 1.078412),
    vec4(0.890196, 0.839216, 0.388235, 0.606996),
    vec4(0.894118, 0.678431, 0.325490, 0.732247),
    vec4(0.835294, 0.552941, 0.043137, 0.994707),
    vec4(0.894118, 0.392157, 0.219608, 0.998541),
    vec4(0.815686, 0.137255, -0.129412, 1.426675),
    vec4(0.894118, 0.376471, 0.450980, 0.873698),
    vec4(0.894118, 0.396078, 0.498039, 0.830311),
    vec4(0.894118, 0.184314, 0.192157, 1.148973),
    vec4(0.843137, 0.003922, 0.152941, 1.361866),
    vec4(0.894118, 0.254902, 0.325490, 1.030540),
    vec4(0.894118, 0.019608, 0.231373, 1.171833),
    vec4(0.894118, -0.137255, 0.043137, 1.219295)
);
// END GENERATED PALETTE

bool nearColor(vec3 a, vec3 b, float tol) {
    vec3 d = abs(a - b);
    return max(d.r, max(d.g, d.b)) < tol;
}

bool isBladeRunnerCanvas(vec3 c) {
    if (nearColor(c, BG0, 0.0006)) return true;
    return nearColor(c, BG1, 0.0006) || nearColor(c, BG_DARK, 0.0006);
}

bool isBladeRunnerCanvasLin(vec3 c) {
    if (nearColor(c, BG0_LIN, 0.0007)) return true;
    return nearColor(c, BG1_LIN, 0.0007) || nearColor(c, BG_DARK_LIN, 0.0007);
}

// Zero-pow IEC 61966-2-1 sRGB <-> linear (0/255 quantized byte error across all 256 levels)
vec3 linearToSrgb(vec3 c) {
    vec3 cl = max(c, vec3(0.0));
    vec3 s1 = sqrt(cl);
    vec3 s2 = sqrt(s1);
    vec3 s3 = sqrt(s2);
    vec3 hi = -0.0012559 + 0.6480199 * s1 + 0.7027361 * s2 - 0.3303434 * s3 - 0.0191994 * cl;
    return mix(cl * 12.92, hi, step(vec3(0.0031308), cl));
}

vec3 srgbToLinear(vec3 c) {
    vec3 cs = clamp(c, 0.0, 1.0);
    vec3 c2 = cs * cs;
    vec3 hi = 0.0007323 + 0.0411910 * cs + 0.3112810 * c2 + 0.6576056 * c2 * sqrt(cs) - 0.0107855 * c2 * cs;
    return mix(cs / 12.92, hi, step(vec3(0.04045), cs));
}

bool isBladeRunnerBg(vec3 c) {
    if (nearColor(c, BG0, 0.012)) return true;
    if (nearColor(c, BG1, 0.014)) return true;
    if (nearColor(c, BG_DARK, 0.012)) return true;
    if (max(c.r, max(c.g, c.b)) > 0.36) return false;
    for (int i = 0; i < 14; i++) {
        if (nearColor(c, TINTED_SURFS[i], 0.020)) return true;
    }
    return false;
}

// Fast division-free ray match for bilinear moat samples (sRGB rays on BG0/BG1)
float matchRayAlg(vec3 dCol, float dLen2, vec4 ds, float tol) {
    float dps = dot(dCol, ds.xyz);
    float ts = dps * ds.w;
    if (ts <= 0.03 || ts >= 1.05) return 0.0;
    float tc = min(ts, 1.0);
    float vv = (ts <= 1.0) ? max(dLen2 - ts * dps, 0.0) : dot(dCol - ds.xyz, dCol - ds.xyz);
    float dm = max(ts, 0.12);
    float tol2 = tol * tol;
    float dm2 = dm * dm;
    if (vv >= tol2 * dm2) return 0.0;
    float d2 = vv / dm2;
    if (d2 <= tol2 * 0.3025) return tc;
    return (1.0 - smoothstep(tol * 0.55, tol, sqrt(d2))) * tc;
}

int classifyPixel(vec3 col, out float outCov) {
    outCov = 0.0;

    vec3 d0 = col - BG0;
    float mx = max(d0.r, max(d0.g, d0.b));
    if (mx < 0.025) return -1;
    float mn = min(d0.r, min(d0.g, d0.b));
    if ((mx - mn) < 0.18 * mx) return -1;

    if (nearColor(col, BG1, 0.014)) return -1;
    if (max(col.r, max(col.g, col.b)) <= 0.36) {
        for (int i = 0; i < 14; i++) {
            if (nearColor(col, TINTED_SURFS[i], 0.020)) return -1;
        }
    }

    int k0, k1;
    if (d0.b > d0.r && d0.b > d0.g) {
        k0 = (d0.b > d0.g + 0.018 && d0.b > 0.08) ? 3 : 2;
        k1 = 4;
    } else if (d0.g >= d0.r - 0.015) {
        bool pureTeal = (d0.g > d0.r + 0.015 && d0.r < 0.65 * d0.g);
        k0 = 0;
        k1 = pureTeal ? 3 : 5;
    } else if (d0.g > d0.b + 0.01) {
        if (d0.r > 0.18 && d0.g > 0.56 * d0.r)      { k0 = 4; k1 = 7; }
        else if (d0.r > 0.18 && d0.g < 0.50 * d0.r) { k0 = 7; k1 = 9; }
        else                                         { k0 = 4; k1 = 9; }
    } else {
        k0 = (d0.g < d0.b - 0.010 && d0.r > 0.12) ? 9 : 7;
        k1 = 16;
    }

    float d0Len2 = dot(d0, d0);
    int bestIdx = -1;
    float bestCov = 0.0;
    for (int k = k0; k < k1; k++) {
        float m = matchRayAlg(d0, d0Len2, DS0[k], TOK_PARM[k].x);
        if (m > bestCov) {
            bestCov = m;
            bestIdx = k;
            if (m > 0.40) { outCov = bestCov; return bestIdx; }
        }
    }
    vec3 d1 = col - BG1;
    if (max(d1.r, max(d1.g, d1.b)) >= 0.020) {
        float d1Len2 = dot(d1, d1);
        for (int k = k0; k < k1; k++) {
            float m = matchRayAlg(d1, d1Len2, DS1[k], TOK_PARM[k].x);
            if (m > bestCov) {
                bestCov = m;
                bestIdx = k;
                if (m > 0.40) break;
            }
        }
    }
    outCov = bestCov;
    return bestIdx;
}

float ign(vec2 p) {
    return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715))));
}

const float PACK_SCALE = 10.0;
const float INV_PACK   = 1.0 / PACK_SCALE;
const float SIGMA_V    = 11.10 * BLOOM_SCALE;
const float V_INV2S    = -0.5 / (SIGMA_V * SIGMA_V);

// Compile-time folded vertical Gaussian weights: 2 * INV_PACK * exp((2*m)^2 * V_INV2S)
const float VW_TAB[19] = float[19](
    2.0 * INV_PACK,
    2.0 * INV_PACK * exp(   4.0 * V_INV2S),
    2.0 * INV_PACK * exp(  16.0 * V_INV2S),
    2.0 * INV_PACK * exp(  36.0 * V_INV2S),
    2.0 * INV_PACK * exp(  64.0 * V_INV2S),
    2.0 * INV_PACK * exp( 100.0 * V_INV2S),
    2.0 * INV_PACK * exp( 144.0 * V_INV2S),
    2.0 * INV_PACK * exp( 196.0 * V_INV2S),
    2.0 * INV_PACK * exp( 256.0 * V_INV2S),
    2.0 * INV_PACK * exp( 324.0 * V_INV2S),
    2.0 * INV_PACK * exp( 400.0 * V_INV2S),
    2.0 * INV_PACK * exp( 484.0 * V_INV2S),
    2.0 * INV_PACK * exp( 576.0 * V_INV2S),
    2.0 * INV_PACK * exp( 676.0 * V_INV2S),
    2.0 * INV_PACK * exp( 784.0 * V_INV2S),
    2.0 * INV_PACK * exp( 900.0 * V_INV2S),
    2.0 * INV_PACK * exp(1024.0 * V_INV2S),
    2.0 * INV_PACK * exp(1156.0 * V_INV2S),
    2.0 * INV_PACK * exp(1296.0 * V_INV2S)
);

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec2 px = 1.0 / iResolution.xy;
    vec4 base = textureLod(iChannel0, uv, 0.0);
    if (min(iResolution.x, iResolution.y) < 2.0) {
        fragColor = base;
        return;
    }

    vec2 maxOrg = max(floor((iResolution.xy - 2.0) * 0.5) * 2.0, vec2(0.0));
    vec2 blockOrg = min(floor(fragCoord * 0.5) * 2.0, maxOrg);
    vec2 blockCenter = blockOrg + vec2(1.0, 1.0);

    // Detect fine quad derivatives & Y-derivative sign (uniform across all pixels)
    ivec2 sub = ivec2(mod(floor(fragCoord), 2.0));
    float dySign = dFdy(dFdx(float(sub.x * sub.y)));
    bool fineQuad = (abs(dySign) > 0.5) && (abs(dFdy(blockOrg.y)) < 0.5);

    // Strictly screen-uniform theme-lock & color-space check on texel-centered anchors.
    // Supports both sRGB (macOS alpha-blending = native) and linear RGB (Linux Ghostty
    // default alpha-blending = linear-corrected with GL_SRGB8_ALPHA8 + GL_FRAMEBUFFER_SRGB).
    // isBladeRunnerCanvas (tol 0.0006) and isBladeRunnerCanvasLin (tol 0.0007) are
    // mathematically disjoint across all 16.7M 24-bit colors, so a single fast-path fetch
    // at (4.5, 4.5) resolves 99.9% of frames in 1 texture tap on both macOS and Linux.
    vec3 a0 = textureLod(iChannel0, vec2(4.5, 4.5) * px, 0.0).rgb;
    bool isLinear = isBladeRunnerCanvasLin(a0);
    bool isSrgb = !isLinear && isBladeRunnerCanvas(a0);
    if (!isLinear && !isSrgb) {
        vec2 p25 = floor(iResolution.xy * 0.25) + 0.5;
        vec2 p50 = floor(iResolution.xy * 0.50) + 0.5;
        vec2 p75 = floor(iResolution.xy * 0.75) + 0.5;
        vec3 a1 = textureLod(iChannel0, vec2(iResolution.x - 4.5, 4.5) * px, 0.0).rgb;
        vec3 a2 = textureLod(iChannel0, vec2(4.5, iResolution.y - 4.5) * px, 0.0).rgb;
        vec3 a3 = textureLod(iChannel0, vec2(iResolution.x - 4.5, iResolution.y - 4.5) * px, 0.0).rgb;
        vec3 a4 = textureLod(iChannel0, p50 * px, 0.0).rgb;
        vec3 a5 = textureLod(iChannel0, p25 * px, 0.0).rgb;
        vec3 a6 = textureLod(iChannel0, vec2(p75.x, p25.y) * px, 0.0).rgb;
        vec3 a7 = textureLod(iChannel0, vec2(p25.x, p75.y) * px, 0.0).rgb;
        vec3 a8 = textureLod(iChannel0, p75 * px, 0.0).rgb;
        isLinear = isBladeRunnerCanvasLin(a1) || isBladeRunnerCanvasLin(a2)
            || isBladeRunnerCanvasLin(a3) || isBladeRunnerCanvasLin(a4) || isBladeRunnerCanvasLin(a5)
            || isBladeRunnerCanvasLin(a6) || isBladeRunnerCanvasLin(a7) || isBladeRunnerCanvasLin(a8);
        isSrgb = !isLinear && (isBladeRunnerCanvas(a1) || isBladeRunnerCanvas(a2)
            || isBladeRunnerCanvas(a3) || isBladeRunnerCanvas(a4) || isBladeRunnerCanvas(a5)
            || isBladeRunnerCanvas(a6) || isBladeRunnerCanvas(a7) || isBladeRunnerCanvas(a8));
        if (!isLinear && !isSrgb) {
            fragColor = base;
            return;
        }
    }

    // 4-way quad-cooperative vertical Gaussian via textureGather(..., 3) (max 6 fetches/lane @ 2x!)
    // textureGather at blockCenter returns: .w=(0,0)=rq, .z=(1,0)=gq, .x=(0,1)=bq, .y=(1,1)=wq
    const int HALF_TAPS = (BLOOM_SCALE <= 0.55) ? 7 : ((BLOOM_SCALE <= 1.05) ? 11 : 17);
    int q = sub.y * 2 + sub.x;
    int lane = fineQuad ? q : sub.x;
    int stride = fineQuad ? 4 : 2;

    vec4 part = vec4(0.0);
    float nearPart = 0.0;
    float bxU = (blockOrg.x + 1.0) * px.x;

    for (int m = -HALF_TAPS + lane; m <= HALF_TAPS; m += stride) {
        float by = clamp(blockOrg.y + float(m) * 2.0, 0.0, maxOrg.y);
        vec4 g = textureGather(iChannel0, vec2(bxU, (by + 1.0) * px.y), 3);
        if (g.y > 0.0) {
            float vw = VW_TAB[abs(m)];
            vec4 sq = g * g;
            part += vec4(sq.w, sq.z, sq.x, sq.y) * vw;
            if (abs(m) <= 2) nearPart += g.y;
        }
    }

    vec4 total = -dFdx((sub.x == 0) ? part : -part);
    float nearTotal = -dFdx((sub.x == 0) ? nearPart : -nearPart);
    if (fineQuad) {
        total = (-dySign) * dFdy((sub.y == 0) ? total : -total);
        nearTotal = (-dySign) * dFdy((sub.y == 0) ? nearTotal : -nearTotal);
    }

    vec3 colAccum = total.rgb;
    float gainAccum = total.a;
    if (gainAccum <= 0.0005) {
        fragColor = vec4(base.rgb, 1.0);
        return;
    }

    vec3 baseSrgb = isLinear ? linearToSrgb(base.rgb) : base.rgb;
    bool baseIsBg = isBladeRunnerBg(baseSrgb);
    bool onSurface = baseIsBg;
    if (!onSurface) {
        vec3 s0 = textureLod(iChannel0, uv + vec2( 6.0,  6.0) * px, 0.0).rgb;
        vec3 s1 = textureLod(iChannel0, uv + vec2(-6.0,  6.0) * px, 0.0).rgb;
        vec3 s2 = textureLod(iChannel0, uv + vec2( 6.0, -6.0) * px, 0.0).rgb;
        vec3 s3 = textureLod(iChannel0, uv + vec2(-6.0, -6.0) * px, 0.0).rgb;
        if (isLinear) {
            s0 = linearToSrgb(s0); s1 = linearToSrgb(s1);
            s2 = linearToSrgb(s2); s3 = linearToSrgb(s3);
        }
        onSurface = isBladeRunnerBg(s0) || isBladeRunnerBg(s1) || isBladeRunnerBg(s2) || isBladeRunnerBg(s3);
    }
    if (!onSurface) {
        fragColor = vec4(base.rgb, 1.0);
        return;
    }

    // Exact foreground core coverage at current pixel so crisp glyph cores never wash out
    float baseCore = 0.0;
    if (!baseIsBg) {
        vec3 d1b = baseSrgb - BG1;
        vec3 d0b = baseSrgb - BG0;
        vec3 bgRef = (dot(d1b, d1b) < dot(d0b, d0b)) ? BG1 : BG0;
        vec3 baseDelta = max(baseSrgb - bgRef, vec3(0.0));
        baseCore = clamp(max(baseDelta.r, max(baseDelta.g, baseDelta.b)) / 0.85, 0.0, 1.0);
        if (baseCore >= 0.98) {
            fragColor = vec4(base.rgb, 1.0);
            return;
        }
    }

    // Exact-coverage inner moat (skipped mathematically when no glowing stroke is within +/-4px vertically)
    float moatSuppress = 1.0;
    if (nearTotal > 0.0) {
        const float MOAT_SIGMA = 1.90 * BLOOM_SCALE;
        const float MOAT_INV2S = 1.0 / (2.0 * MOAT_SIGMA * MOAT_SIGMA);
        float moatSum = 0.0, moatNorm = 0.0, moatKAcc = 0.0;

        if (BLOOM_SCALE <= 0.55) {
            for (int my = -2; my <= 2; my++) {
                for (int mx = -2; mx <= 2; mx++) {
                    float r2 = float(mx * mx + my * my);
                    if (r2 > 4.5) continue;
                    float mw = exp(-r2 * MOAT_INV2S);
                    moatNorm += mw;
                    vec3 s = (mx == 0 && my == 0) ? baseSrgb : textureLod(iChannel0, uv + vec2(float(mx), float(my)) * px, 0.0).rgb;
                    if (isLinear && !(mx == 0 && my == 0)) s = linearToSrgb(s);
                    float cov;
                    int idx = classifyPixel(s, cov);
                    if (idx >= 0 && cov > 0.001) {
                        float wc = cov * mw;
                        moatSum += wc;
                        moatKAcc += wc * TOK_PARM[idx].w;
                    }
                }
            }
        } else {
            // Symmetric 8-tap bilinear moat + cached center covers all 25 pixels of [-2,+2]x[-2,+2]
            const float MW1 = 2.0 * exp(-2.25 * MOAT_INV2S);
            const float MW2 = 4.0 * exp(-4.50 * MOAT_INV2S);
            moatNorm = 1.0 + 4.0 * (MW1 + MW2);
            if (!baseIsBg) {
                float cov;
                int idx = classifyPixel(baseSrgb, cov);
                if (idx >= 0 && cov > 0.001) {
                    moatSum += cov;
                    moatKAcc += cov * TOK_PARM[idx].w;
                }
            }
            const vec3 MOAT_8[8] = vec3[8](
                vec3(-1.5,  0.0, MW1), vec3( 1.5,  0.0, MW1),
                vec3( 0.0, -1.5, MW1), vec3( 0.0,  1.5, MW1),
                vec3(-1.5, -1.5, MW2), vec3( 1.5, -1.5, MW2),
                vec3(-1.5,  1.5, MW2), vec3( 1.5,  1.5, MW2)
            );
            for (int i = 0; i < 8; i++) {
                vec3 mt = MOAT_8[i];
                vec3 s = textureLod(iChannel0, uv + mt.xy * px, 0.0).rgb;
                if (isLinear) s = linearToSrgb(s);
                float cov;
                int idx = classifyPixel(s, cov);
                if (idx >= 0 && cov > 0.001) {
                    if (isLinear) cov *= cov;
                    float wc = cov * mt.z;
                    moatSum += wc;
                    moatKAcc += wc * TOK_PARM[idx].w;
                }
            }
        }

        float moatDensity = moatSum / moatNorm;
        float avgMoatK = (moatSum > 0.001) ? (moatKAcc / moatSum) : 1.75;
        moatSuppress = 1.0 - clamp(moatDensity * avgMoatK, 0.0, 0.90);
    }

    vec3 haloColor = colAccum / max(gainAccum, 1e-5);
    float haloAlpha = clamp(gainAccum * moatSuppress, 0.0, 0.36);

    // Subtle IGN dither (+/- 0.5/255) in sRGB space eliminates 8-bit banding in the dark glow tail
    float dither = (ign(fragCoord) - 0.5) / 255.0;
    vec3 outRgb = mix(baseSrgb, haloColor, haloAlpha * (1.0 - baseCore));
    outRgb += vec3(dither) * step(0.003, haloAlpha);
    outRgb = clamp(outRgb, 0.0, 1.0);
    fragColor = vec4(isLinear ? srgbToLinear(outRgb) : outRgb, 1.0);
}
