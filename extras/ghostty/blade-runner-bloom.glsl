// Blade Runner — Optical Neon Bloom Shader for Ghostty
// Exact 1:1 implementation of Meslo Glow's dark-moat + outer Gaussian physics
// from build_meslo_glow.py (at 24 ppem / 12pt Retina), calibrated pixel-for-pixel
// against live Zed captures across every syntax tier:
//
//   cloud = clamp(G(core, outer_sigma) * outer_gain, 0, 1)
//   moat  = clamp(G(core, moat_sigma)  * moat_k,     0, 1)
//   halo  = cloud * (1.0 - moat)
//   out   = mix(base, haloColor, halo * (1.0 - baseCore))
//
// Sampling:
//   - Pass A (moat): exact 1 px 7x7 Gaussian kernel (radius 3 px, sigma 1.90 px)
//   - Pass B (outer cloud): complete circular 2x2 hardware-bilinear grid covering
//     100% of every pixel inside r <= 28 px using exact analytical 2D Gaussian
//     normalization (4 / (2*pi*sigma^2)) per tier, plus IGN 8-bit dithering.

const vec3 BG0 = vec3(0.07843, 0.10196, 0.15686); // #141A28 main canvas
const vec3 BG1 = vec3(0.10588, 0.13725, 0.20784); // #1B2335 active cursor line
const vec3 BG2 = vec3(0.08235, 0.17647, 0.21569); // #152D37 inline code tint
const vec3 BG_DARK     = vec3(0.06275, 0.08235, 0.12549); // #101520 statusline / floats
const vec3 BG_HEADING  = vec3(0.08235, 0.14902, 0.19608); // #152632 markdown heading tint
const vec3 BG_DIFF_ADD = vec3(0.08627, 0.19216, 0.22745); // #16313A diff add hunk
const vec3 BG_DIFF_DEL = vec3(0.20392, 0.09020, 0.18039); // #34172E diff delete hunk
const vec3 BG_DIFF_CHG = vec3(0.18824, 0.17647, 0.16863); // #302D2B diff change hunk
const vec3 BG_DIFF_WA  = vec3(0.09020, 0.25098, 0.27451); // #174046 diff inline add
const vec3 BG_DIFF_WD  = vec3(0.29412, 0.08235, 0.19608); // #4B1532 diff inline delete
const vec3 BG_DIAG_ERR = vec3(0.18431, 0.07451, 0.19608); // #2F1332 diagnostic error bg
const vec3 BG_DIAG_WRN = vec3(0.18431, 0.19608, 0.12549); // #2F3220 diagnostic warn bg
const vec3 BG_SELECT   = vec3(0.08627, 0.20000, 0.35686); // #16335B visual selection
const vec3 BG_SEARCH   = vec3(0.30980, 0.25882, 0.18039); // #4F422E search highlight

// Blade Runner glowing syntax & ANSI palette hex codes
const vec3 C_TEAL    = vec3(0.44706, 0.90588, 0.80000); // #72E7CC functions / bright green (Widest 490)
const vec3 C_GRN     = vec3(0.20392, 0.72941, 0.60392); // #34BA9A ANSI green (Widest 490)
const vec3 C_CYN     = vec3(0.12549, 0.78431, 0.81569); // #20C8D0 ANSI cyan (Widest 490)
const vec3 C_ACCENT  = vec3(0.12549, 0.78431, 0.69020); // #20C8B0 link URI / git added (Widest 490)
const vec3 C_PINK    = vec3(1.00000, 0.51373, 0.65882); // #FF83A8 keywords (Strong 475)
const vec3 C_BRTMAG  = vec3(1.00000, 0.53333, 0.70588); // #FF88B4 bright magenta (Strong 475)
const vec3 C_CORAL   = vec3(1.00000, 0.52941, 0.42745); // #FF876D built-in types / strong (Strong 475)
const vec3 C_RED     = vec3(1.00000, 0.32157, 0.40000); // #FF5266 numbers / italic (Strong 475)
const vec3 C_ANSIRED = vec3(0.94902, 0.14118, 0.36078); // #F2245C ANSI red (Strong 475)
const vec3 C_BRTRED  = vec3(1.00000, 0.39216, 0.53333); // #FF6488 bright red (Strong 475)
const vec3 C_CURSOR  = vec3(1.00000, 0.15686, 0.43922); // #FF2870 cursor / magenta (Strong 475)
const vec3 C_ERR     = vec3(1.00000, 0.00000, 0.25098); // #FF0040 diagnostic error (Strong 475)
const vec3 C_WARN    = vec3(0.92157, 0.27451, 0.07843); // #EB4614 diagnostic warning (Strong 475)
const vec3 C_YELLOW  = vec3(0.99608, 0.97647, 0.59608); // #FEF998 builtins / booleans / escapes (Strong 475)
const vec3 C_GOLD    = vec3(1.00000, 0.81569, 0.53333); // #FFD088 types / interfaces (Balanced 470)
const vec3 C_AMBER   = vec3(0.94118, 0.69020, 0.25098); // #F0B040 ANSI yellow / active line nr (Balanced 470)
const vec3 C_BLUE    = vec3(0.33333, 0.63529, 1.00000); // #55A2FF operators / brackets (Shimmer 460)

const float TWO_PI = 6.28318530718;

bool nearColor(vec3 a, vec3 b, float tol) {
    vec3 d = abs(a - b);
    return max(d.r, max(d.g, d.b)) < tol;
}

// Primary Blade Runner canvas check (used to lock shader strictly to Blade Runner theme)
bool isBladeRunnerCanvas(vec3 c) {
    return nearColor(c, BG0, 0.014)
        || nearColor(c, BG1, 0.014)
        || nearColor(c, BG_DARK, 0.014);
}

// Any flat Blade Runner surface tint (must never be misclassified as an antialiased glyph)
bool isBladeRunnerBg(vec3 c) {
    return isBladeRunnerCanvas(c)
        || nearColor(c, BG2,         0.018)
        || nearColor(c, BG_HEADING,  0.018)
        || nearColor(c, BG_DIFF_ADD, 0.020)
        || nearColor(c, BG_DIFF_DEL, 0.020)
        || nearColor(c, BG_DIFF_CHG, 0.020)
        || nearColor(c, BG_DIFF_WA,  0.020)
        || nearColor(c, BG_DIFF_WD,  0.020)
        || nearColor(c, BG_DIAG_ERR, 0.020)
        || nearColor(c, BG_DIAG_WRN, 0.020)
        || nearColor(c, BG_SELECT,   0.020)
        || nearColor(c, BG_SEARCH,   0.020);
}

// Exact ray match along antialiased blend segment BG -> target (sRGB or linear 2.2)
float matchRay(vec3 col, vec3 colLin, vec3 bg, vec3 bgLin, vec3 tgt, float tol) {
    vec3 ds = tgt - bg;
    float ts = dot(col - bg, ds) / dot(ds, ds);
    float distS = 9.0;
    if (ts > 0.03 && ts < 1.05) {
        vec3 ps = bg + clamp(ts, 0.0, 1.0) * ds;
        distS = length(col - ps) / max(ts, 0.12);
    }

    vec3 tgtLin = pow(tgt, vec3(2.2));
    vec3 dl = tgtLin - bgLin;
    float tl = dot(colLin - bgLin, dl) / dot(dl, dl);
    float distL = 9.0;
    if (tl > 0.02 && tl < 1.05) {
        vec3 pl = bgLin + clamp(tl, 0.0, 1.0) * dl;
        distL = length(colLin - pl) / max(tl, 0.10);
    }

    float bestDist = min(distS, distL);
    float cov = (distL < distS) ? pow(clamp(tl, 0.0, 1.0), 0.4545) : clamp(ts, 0.0, 1.0);
    return (1.0 - smoothstep(tol * 0.55, tol, bestDist)) * cov;
}

float matchHex(vec3 col, vec3 colLin, vec3 bg0Lin, vec3 bg1Lin, vec3 tgt, float tol) {
    return max(
        matchRay(col, colLin, BG0, bg0Lin, tgt, tol),
        matchRay(col, colLin, BG1, bg1Lin, tgt, tol)
    );
}

struct Emissive {
    vec3  color;      // exact token color
    float cov;        // glyph stroke coverage [0..1]
    float outerGain;  // outer cloud gain (calibrated to build_meslo_glow.py)
    float outerSigma; // outer cloud sigma in Retina px at 24ppem (outer_r * 24)
    float moatK;      // inner dark moat strength
};

Emissive classifyPixel(vec3 col, vec3 bg0Lin, vec3 bg1Lin) {
    Emissive e = Emissive(vec3(0.0), 0.0, 0.0, 10.0, 0.0);
    if (isBladeRunnerBg(col)) return e;

    vec3 colLin = pow(max(col, vec3(0.0)), vec3(2.2));

    float m;
    // Widest tier (490): outer_r=0.500 (12.00px)
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_TEAL,    0.048); if (m > e.cov) e = Emissive(C_TEAL,    m, 1.60, 12.00, 1.55);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_GRN,     0.048); if (m > e.cov) e = Emissive(C_GRN,     m, 1.60, 12.00, 1.55);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_CYN,     0.048); if (m > e.cov) e = Emissive(C_CYN,     m, 1.55, 12.00, 1.55);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_ACCENT,  0.048); if (m > e.cov) e = Emissive(C_ACCENT,  m, 1.55, 12.00, 1.55);

    // Strong tier (475): outer_r=0.460 (11.04px)
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_PINK,    0.045); if (m > e.cov) e = Emissive(C_PINK,    m, 1.15, 11.04, 1.85);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_BRTMAG,  0.045); if (m > e.cov) e = Emissive(C_BRTMAG,  m, 1.15, 11.04, 1.85);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_CORAL,   0.048); if (m > e.cov) e = Emissive(C_CORAL,   m, 1.10, 11.04, 1.90);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_RED,     0.048); if (m > e.cov) e = Emissive(C_RED,     m, 1.10, 11.04, 1.90);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_ANSIRED, 0.048); if (m > e.cov) e = Emissive(C_ANSIRED, m, 1.10, 11.04, 1.90);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_BRTRED,  0.048); if (m > e.cov) e = Emissive(C_BRTRED,  m, 1.10, 11.04, 1.90);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_CURSOR,  0.048); if (m > e.cov) e = Emissive(C_CURSOR,  m, 1.05, 10.50, 1.85);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_ERR,     0.048); if (m > e.cov) e = Emissive(C_ERR,     m, 1.05, 10.50, 1.85);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_WARN,    0.048); if (m > e.cov) e = Emissive(C_WARN,    m, 1.00, 10.50, 1.90);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_YELLOW,  0.036); if (m > e.cov) e = Emissive(C_YELLOW,  m, 1.05, 10.80, 1.90);

    // Balanced tier (470): outer_r=0.420 (10.08px)
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_GOLD,    0.045); if (m > e.cov) e = Emissive(C_GOLD,    m, 0.85, 10.08, 2.10);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_AMBER,   0.045); if (m > e.cov) e = Emissive(C_AMBER,   m, 0.82, 10.08, 2.10);

    // Shimmer tier (460): outer_r=0.240 (5.76px)
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_BLUE,    0.048); if (m > e.cov) e = Emissive(C_BLUE,    m, 0.32,  5.76, 1.45);

    return e;
}

// Interleaved Gradient Noise (Jimenez 2014) for subtle 8-bit dark-tail dithering
float ign(vec2 p) {
    return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715))));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec2 px = 1.0 / iResolution.xy;

    vec4 base = texture(iChannel0, uv);

    // Canvas lock: instantly exit on any non-Blade-Runner theme
    bool onCanvas = isBladeRunnerBg(base.rgb)
        || isBladeRunnerCanvas(texture(iChannel0, uv + vec2( 6.0,  6.0) * px).rgb)
        || isBladeRunnerCanvas(texture(iChannel0, uv + vec2(-6.0,  6.0) * px).rgb)
        || isBladeRunnerCanvas(texture(iChannel0, uv + vec2( 6.0, -6.0) * px).rgb)
        || isBladeRunnerCanvas(texture(iChannel0, uv + vec2(-6.0, -6.0) * px).rgb)
        || isBladeRunnerCanvas(texture(iChannel0, uv + vec2( 0.0, 12.0) * px).rgb)
        || isBladeRunnerCanvas(texture(iChannel0, uv + vec2( 0.0,-12.0) * px).rgb);
    if (!onCanvas) {
        fragColor = base;
        return;
    }

    vec3 bg0Lin = pow(BG0, vec3(2.2));
    vec3 bg1Lin = pow(BG1, vec3(2.2));

    // Exact foreground core coverage at current pixel so crisp glyph cores never wash out
    float baseCore = 0.0;
    if (!isBladeRunnerBg(base.rgb)) {
        vec3 bgRef = (length(base.rgb - BG1) < length(base.rgb - BG0)) ? BG1 : BG0;
        vec3 baseDelta = max(base.rgb - bgRef, vec3(0.0));
        baseCore = clamp(max(baseDelta.r, max(baseDelta.g, baseDelta.b)) / 0.85, 0.0, 1.0);
    }
    if (baseCore >= 0.98) {
        fragColor = base;
        return;
    }

    // PASS A: Exact 1px inner dark MOAT Gaussian (7x7, radius=3px, sigma=1.90px)
    float moatNum = 0.0;
    float moatDen = 0.0;
    const float MOAT_SIGMA = 1.90;
    const float MOAT_INV2S2 = 1.0 / (2.0 * MOAT_SIGMA * MOAT_SIGMA);

    for (int dy = -3; dy <= 3; dy++) {
        for (int dx = -3; dx <= 3; dx++) {
            vec2 offPx = vec2(float(dx), float(dy));
            float w = exp(-dot(offPx, offPx) * MOAT_INV2S2);
            moatDen += w;
            vec3 s = texture(iChannel0, uv + offPx * px).rgb;
            if (!isBladeRunnerBg(s)) {
                Emissive e = classifyPixel(s, bg0Lin, bg1Lin);
                moatNum += e.cov * e.moatK * w;
            }
        }
    }
    float moat = clamp(moatNum / moatDen, 0.0, 1.0);
    if (moat >= 0.995) {
        fragColor = base;
        return;
    }

    // PASS B: Exact circular 2x2 hardware-bilinear Gaussian grid (r <= 28px)
    const float MAX_R2 = 28.0 * 28.0;

    vec3  colAccum  = vec3(0.0);
    float cloudSum  = 0.0;

    for (int iy = -14; iy <= 13; iy++) {
        float oy = float(iy) * 2.0 + 0.5;
        float oy2 = oy * oy;
        for (int ix = -14; ix <= 13; ix++) {
            float ox = float(ix) * 2.0 + 0.5;
            float r2 = ox * ox + oy2;
            if (r2 > MAX_R2) continue;

            vec3 s = texture(iChannel0, uv + vec2(ox, oy) * px).rgb;
            if (!isBladeRunnerBg(s)) {
                Emissive e = classifyPixel(s, bg0Lin, bg1Lin);
                if (e.cov > 0.001) {
                    float s2 = e.outerSigma * e.outerSigma;
                    float g  = (4.0 / (TWO_PI * s2)) * exp(-r2 / (2.0 * s2));
                    float contrib = e.cov * e.outerGain * g;
                    cloudSum += contrib;
                    colAccum += e.color * contrib;
                }
            }
        }
    }

    float cloud = clamp(cloudSum, 0.0, 1.0);
    float halo = cloud * (1.0 - moat);
    float haloAlpha = halo * (1.0 - baseCore);

    if (haloAlpha <= 0.0015 || cloudSum <= 1e-6) {
        fragColor = base;
        return;
    }

    vec3 haloColor = clamp(colAccum / cloudSum, 0.0, 1.0);
    vec3 outCol = mix(base.rgb, haloColor, clamp(haloAlpha, 0.0, 0.88));

    // Subtle +-0.5/255 IGN dithering to eliminate 8-bit banding on dark #141A28 canvas
    float dither = (ign(fragCoord) - 0.5) / 255.0;
    outCol = clamp(outCol + vec3(dither), 0.0, 1.0);

    fragColor = vec4(outCol, base.a);
}
