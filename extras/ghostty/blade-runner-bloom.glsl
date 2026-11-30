// Blade Runner Optical Neon Bloom Shader for Ghostty
//
// Calibrated pixel-for-pixel against Blade Runner for Zed + Meslo Glow on macOS
// CoreText (24ppem / 12pt @ 2x Retina) for macOS and Linux:
//   - Theme-locked via Blade Runner canvas detection (BG0 / BG1 / BG_DARK),
//     leaving other dark and light themes untouched.
//   - Exact per-tier Gaussian outer sigmas (Widest 12.00px, Strong 11.04px,
//     Balanced 10.08px, Shimmer 5.76px) + exact 7x7 inner dark moat for crisp legibility.
//   - Complete circular 2x2 hardware-bilinear Gaussian grid (zero stippling/aliasing)
//     with precomputed linear-RGB constants, blank-region Pass A skip, and IGN dithering.
//   - Non-glowing palette tokens (foreground text, strings, properties, comments,
//     Markdown links, and all tinted diff/diagnostic/search surfaces) stay crisp.
//
// Set BLOOM_SCALE to 0.5 on 1x (non-Retina) displays for identical physical proportions.
#define BLOOM_SCALE 1.0

// BEGIN GENERATED PALETTE — do not edit by hand; run scripts/build.lua
// Primary Blade Runner canvas surfaces (used for strict theme-locking)
const vec3 BG0       = vec3(0.07843, 0.10196, 0.15686); // #141A28 editor background
const vec3 BG1       = vec3(0.10588, 0.13725, 0.20784); // #1B2335 cursorline / active line
const vec3 BG_DARK   = vec3(0.06275, 0.08235, 0.12549); // #101520 statusline / dark panel
const vec3 BG0_LIN       = vec3(0.00370, 0.00658, 0.01699);
const vec3 BG1_LIN       = vec3(0.00716, 0.01266, 0.03155);

// Additional Blade Runner tinted surfaces (excluded from glyph classification)
const vec3 BG2         = vec3(0.08235, 0.17647, 0.21569); // #152D37 inline code / subtle cyan tint
const vec3 BG_HEADING  = vec3(0.08235, 0.14902, 0.19608); // #152632 markdown heading / info tint
const vec3 BG_DIFF_ADD = vec3(0.08627, 0.19216, 0.22745); // #16313A diff add / doc read
const vec3 BG_DIFF_DEL = vec3(0.20392, 0.09020, 0.18039); // #34172E diff delete
const vec3 BG_DIFF_CHG = vec3(0.18824, 0.17647, 0.16863); // #302D2B diff change
const vec3 BG_DIFF_WA  = vec3(0.09020, 0.25098, 0.27451); // #174046 diff word add / DiffText
const vec3 BG_DIFF_WD  = vec3(0.29412, 0.08235, 0.19608); // #4B1532 diff word delete
const vec3 BG_DIAG_ERR = vec3(0.18431, 0.07451, 0.19608); // #2F1332 diagnostic error virtual text bg
const vec3 BG_DIAG_WRN = vec3(0.18431, 0.19608, 0.12549); // #2F3220 diagnostic warning virtual text bg
const vec3 BG_SELECT   = vec3(0.08627, 0.20000, 0.35686); // #16335B visual selection tint
const vec3 BG_SEARCH   = vec3(0.30980, 0.25882, 0.18039); // #4F422E search highlight tint
const vec3 BG_DOC_WRT  = vec3(0.21569, 0.14118, 0.21569); // #372437 LspReferenceWrite tint
const vec3 BG_MPAREN   = vec3(0.12941, 0.20784, 0.32549); // #213553 MatchParen / active parameter tint
const vec3 BG_REGEX    = vec3(0.14510, 0.16471, 0.18824); // #252A30 regexp span tint

// Glowing Blade Runner palette tokens & precomputed linear-RGB (gamma 2.2) equivalents
const vec3 C_TEAL    = vec3(0.44706, 0.90588, 0.80000); // #72E7CC functions / methods / headings (Widest 490)
const vec3 C_GRN     = vec3(0.20392, 0.72941, 0.60392); // #34BA9A ANSI green (Widest 490)
const vec3 C_CYN     = vec3(0.12549, 0.78431, 0.81569); // #20C8D0 ANSI cyan (Widest 490)
const vec3 C_PINK    = vec3(1.00000, 0.51373, 0.65882); // #FF83A8 keywords (Strong 475)
const vec3 C_BRTMAG  = vec3(1.00000, 0.53333, 0.70588); // #FF88B4 ANSI bright magenta (Strong 475)
const vec3 C_CORAL   = vec3(1.00000, 0.52941, 0.42745); // #FF876D built-in types / bold (Strong 475)
const vec3 C_RED     = vec3(1.00000, 0.32157, 0.40000); // #FF5266 numbers / italic / crimson (Strong 475)
const vec3 C_ANSIRED = vec3(0.94902, 0.14118, 0.36078); // #F2245C ANSI red (Strong 475)
const vec3 C_BRTRED  = vec3(1.00000, 0.39216, 0.53333); // #FF6488 ANSI bright red (Strong 475)
const vec3 C_CURSOR  = vec3(1.00000, 0.15686, 0.43922); // #FF2870 cursor / ANSI magenta (Strong 475)
const vec3 C_ERR     = vec3(1.00000, 0.00000, 0.25098); // #FF0040 diagnostic error (Strong 475)
const vec3 C_WARN    = vec3(0.92157, 0.27451, 0.07843); // #EB4614 diagnostic warning (Strong 475)
const vec3 C_YELLOW  = vec3(0.99608, 0.97647, 0.59608); // #FEF998 builtins / booleans / attributes / escapes (Strong 475)
const vec3 C_GOLD    = vec3(1.00000, 0.81569, 0.53333); // #FFD088 types / interfaces (Balanced 470)
const vec3 C_AMBER   = vec3(0.94118, 0.69020, 0.25098); // #F0B040 ANSI yellow / active line nr (Balanced 470)
const vec3 C_BLUE    = vec3(0.33333, 0.63529, 1.00000); // #55A2FF operators / brackets (Shimmer 460)

const vec3 C_TEAL_LIN    = vec3(0.17014, 0.80456, 0.61207);
const vec3 C_GRN_LIN     = vec3(0.03026, 0.49951, 0.32973);
const vec3 C_CYN_LIN     = vec3(0.01040, 0.58597, 0.63878);
const vec3 C_PINK_LIN    = vec3(1.00000, 0.23100, 0.39929);
const vec3 C_BRTMAG_LIN  = vec3(1.00000, 0.25084, 0.46474);
const vec3 C_CORAL_LIN   = vec3(1.00000, 0.24680, 0.15415);
const vec3 C_RED_LIN     = vec3(1.00000, 0.08241, 0.13321);
const vec3 C_ANSIRED_LIN = vec3(0.89126, 0.01347, 0.10616);
const vec3 C_BRTRED_LIN  = vec3(1.00000, 0.12753, 0.25084);
const vec3 C_CURSOR_LIN  = vec3(1.00000, 0.01699, 0.16364);
const vec3 C_ERR_LIN     = vec3(1.00000, 0.00000, 0.04778);
const vec3 C_WARN_LIN    = vec3(0.83553, 0.05819, 0.00370);
const vec3 C_YELLOW_LIN  = vec3(0.99139, 0.94896, 0.32038);
const vec3 C_GOLD_LIN    = vec3(1.00000, 0.63878, 0.25084);
const vec3 C_AMBER_LIN   = vec3(0.87514, 0.44232, 0.04778);
const vec3 C_BLUE_LIN    = vec3(0.08919, 0.36859, 1.00000);
// END GENERATED PALETTE

const float TWO_PI = 6.28318530718;

bool nearColor(vec3 a, vec3 b, float tol) {
    vec3 d = abs(a - b);
    return max(d.r, max(d.g, d.b)) < tol;
}

// Primary Blade Runner canvas check (used to lock shader strictly to Blade Runner theme)
bool isBladeRunnerCanvas(vec3 c) {
    if (nearColor(c, BG0, 0.003)) return true;
    return nearColor(c, BG1, 0.003) || nearColor(c, BG_DARK, 0.003);
}

// Any flat Blade Runner surface tint (must never be misclassified as an antialiased glyph)
bool isBladeRunnerBg(vec3 c) {
    if (nearColor(c, BG0, 0.014)) return true;
    return nearColor(c, BG1,         0.014)
        || nearColor(c, BG_DARK,     0.014)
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
        || nearColor(c, BG_SEARCH,   0.020)
        || nearColor(c, BG_DOC_WRT,  0.020)
        || nearColor(c, BG_MPAREN,   0.020)
        || nearColor(c, BG_REGEX,    0.020);
}

// Exact ray match along antialiased blend segment BG -> target (sRGB or linear 2.2)
float matchRay(vec3 col, vec3 colLin, vec3 bg, vec3 bgLin, vec3 tgt, vec3 tgtLin, float tol) {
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

    float bestDist = min(distS, distL);
    float cov = (distL < distS) ? pow(clamp(tl, 0.0, 1.0), 0.4545) : clamp(ts, 0.0, 1.0);
    return (1.0 - smoothstep(tol * 0.55, tol, bestDist)) * cov;
}

float matchHex(vec3 col, vec3 colLin, vec3 tgt, vec3 tgtLin, float tol) {
    return max(
        matchRay(col, colLin, BG0, BG0_LIN, tgt, tgtLin, tol),
        matchRay(col, colLin, BG1, BG1_LIN, tgt, tgtLin, tol)
    );
}

struct Emissive {
    vec3  color;      // exact token color
    float cov;        // glyph stroke coverage [0..1]
    float outerGain;  // outer cloud gain (calibrated to Meslo Glow)
    float outerSigma; // outer cloud sigma in physical px
    float moatK;      // inner dark moat strength
};

Emissive classifyPixel(vec3 col) {
    Emissive e = Emissive(vec3(0.0), 0.0, 0.0, 10.0, 0.0);
    if (isBladeRunnerBg(col)) return e;

    vec3 colLin = pow(max(col, vec3(0.0)), vec3(2.2));

    float m;
    // Widest tier (490): outer_r=0.500 (12.00px @ 2x)
    m = matchHex(col, colLin, C_TEAL,    C_TEAL_LIN,    0.048); if (m > e.cov) e = Emissive(C_TEAL,    m, 1.60, 12.00 * BLOOM_SCALE, 1.55);
    m = matchHex(col, colLin, C_GRN,     C_GRN_LIN,     0.048); if (m > e.cov) e = Emissive(C_GRN,     m, 1.60, 12.00 * BLOOM_SCALE, 1.55);
    m = matchHex(col, colLin, C_CYN,     C_CYN_LIN,     0.048); if (m > e.cov) e = Emissive(C_CYN,     m, 1.55, 12.00 * BLOOM_SCALE, 1.55);

    // Strong tier (475): outer_r=0.460 (11.04px @ 2x)
    m = matchHex(col, colLin, C_PINK,    C_PINK_LIN,    0.045); if (m > e.cov) e = Emissive(C_PINK,    m, 1.15, 11.04 * BLOOM_SCALE, 1.85);
    m = matchHex(col, colLin, C_BRTMAG,  C_BRTMAG_LIN,  0.045); if (m > e.cov) e = Emissive(C_BRTMAG,  m, 1.15, 11.04 * BLOOM_SCALE, 1.85);
    m = matchHex(col, colLin, C_CORAL,   C_CORAL_LIN,   0.048); if (m > e.cov) e = Emissive(C_CORAL,   m, 1.10, 11.04 * BLOOM_SCALE, 1.90);
    m = matchHex(col, colLin, C_RED,     C_RED_LIN,     0.048); if (m > e.cov) e = Emissive(C_RED,     m, 1.10, 11.04 * BLOOM_SCALE, 1.90);
    m = matchHex(col, colLin, C_ANSIRED, C_ANSIRED_LIN, 0.048); if (m > e.cov) e = Emissive(C_ANSIRED, m, 1.10, 11.04 * BLOOM_SCALE, 1.90);
    // Tightened tolerance (0.026) keeps #FF6488 glowing while keeping Markdown link_text #FF6090 crisp
    m = matchHex(col, colLin, C_BRTRED,  C_BRTRED_LIN,  0.026); if (m > e.cov) e = Emissive(C_BRTRED,  m, 1.10, 11.04 * BLOOM_SCALE, 1.90);
    m = matchHex(col, colLin, C_CURSOR,  C_CURSOR_LIN,  0.048); if (m > e.cov) e = Emissive(C_CURSOR,  m, 1.05, 10.50 * BLOOM_SCALE, 1.85);
    m = matchHex(col, colLin, C_ERR,     C_ERR_LIN,     0.048); if (m > e.cov) e = Emissive(C_ERR,     m, 1.05, 10.50 * BLOOM_SCALE, 1.85);
    m = matchHex(col, colLin, C_WARN,    C_WARN_LIN,    0.048); if (m > e.cov) e = Emissive(C_WARN,    m, 1.00, 10.50 * BLOOM_SCALE, 1.90);
    m = matchHex(col, colLin, C_YELLOW,  C_YELLOW_LIN,  0.036); if (m > e.cov) e = Emissive(C_YELLOW,  m, 1.05, 10.80 * BLOOM_SCALE, 1.90);

    // Balanced tier (470): outer_r=0.420 (10.08px @ 2x)
    m = matchHex(col, colLin, C_GOLD,    C_GOLD_LIN,    0.045); if (m > e.cov) e = Emissive(C_GOLD,    m, 0.85, 10.08 * BLOOM_SCALE, 2.10);
    m = matchHex(col, colLin, C_AMBER,   C_AMBER_LIN,   0.045); if (m > e.cov) e = Emissive(C_AMBER,   m, 0.82, 10.08 * BLOOM_SCALE, 2.10);

    // Shimmer tier (460): outer_r=0.240 (5.76px @ 2x)
    m = matchHex(col, colLin, C_BLUE,    C_BLUE_LIN,    0.048); if (m > e.cov) e = Emissive(C_BLUE,    m, 0.32,  5.76 * BLOOM_SCALE, 1.45);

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

    // Strict Blade Runner theme-lock: verify primary canvas (#141A28 / #1B2335 / #101520)
    // via viewport margins (keeps tall diff/selection/search blocks seamless) or local probes.
    bool themeActive = isBladeRunnerCanvas(base.rgb)
        || isBladeRunnerCanvas(texture(iChannel0, vec2(4.0, 4.0) * px).rgb)
        || isBladeRunnerCanvas(texture(iChannel0, vec2(iResolution.x - 4.0, 4.0) * px).rgb)
        || isBladeRunnerCanvas(texture(iChannel0, vec2(4.0, iResolution.y - 4.0) * px).rgb)
        || isBladeRunnerCanvas(texture(iChannel0, vec2(iResolution.x - 4.0, iResolution.y - 4.0) * px).rgb)
        || isBladeRunnerCanvas(texture(iChannel0, uv + vec2( 6.0,  6.0) * px).rgb)
        || isBladeRunnerCanvas(texture(iChannel0, uv + vec2(-6.0,  6.0) * px).rgb)
        || isBladeRunnerCanvas(texture(iChannel0, uv + vec2( 6.0, -6.0) * px).rgb)
        || isBladeRunnerCanvas(texture(iChannel0, uv + vec2(-6.0, -6.0) * px).rgb);
    if (!themeActive) {
        fragColor = base;
        return;
    }

    // Local surface check: allows seamless bloom over multi-line diff/selection/search blocks
    bool onSurface = isBladeRunnerBg(base.rgb)
        || isBladeRunnerBg(texture(iChannel0, uv + vec2( 6.0,  6.0) * px).rgb)
        || isBladeRunnerBg(texture(iChannel0, uv + vec2(-6.0,  6.0) * px).rgb)
        || isBladeRunnerBg(texture(iChannel0, uv + vec2( 6.0, -6.0) * px).rgb)
        || isBladeRunnerBg(texture(iChannel0, uv + vec2(-6.0, -6.0) * px).rgb);
    if (!onSurface) {
        fragColor = base;
        return;
    }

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

    // PASS B first: Complete circular 2x2 hardware-bilinear Gaussian grid (r <= 28px * BLOOM_SCALE)
    // Running Pass B first lets blank canvas regions with zero nearby emissive tokens skip Pass A.
    const float MAX_R  = 28.0 * BLOOM_SCALE;
    const float MAX_R2 = MAX_R * MAX_R;
    const int HALF_CELLS = int(MAX_R * 0.5 + 0.999);

    vec3  colAccum  = vec3(0.0);
    float gainAccum = 0.0;

    for (int iy = -HALF_CELLS; iy < HALF_CELLS; iy++) {
        float dy = float(iy) * 2.0 + 0.5;
        float dy2 = dy * dy;
        if (dy2 > MAX_R2) continue;

        for (int ix = -HALF_CELLS; ix < HALF_CELLS; ix++) {
            float dx = float(ix) * 2.0 + 0.5;
            float r2 = dx * dx + dy2;
            if (r2 > MAX_R2) continue;

            vec3 s = texture(iChannel0, uv + vec2(dx, dy) * px).rgb;
            if (isBladeRunnerBg(s)) continue;

            Emissive e = classifyPixel(s);
            if (e.cov > 0.001) {
                float s2 = e.outerSigma * e.outerSigma;
                float g = (4.0 / (TWO_PI * s2)) * exp(-r2 / (2.0 * s2));
                float wGain = e.cov * g * e.outerGain;
                colAccum  += e.color * wGain;
                gainAccum += wGain;
            }
        }
    }

    if (gainAccum <= 0.0005) {
        fragColor = base;
        return;
    }

    // PASS A: Exact 1px inner moat (scales with BLOOM_SCALE) — only runs when emissive glow is present
    const float MOAT_SIGMA = 1.90 * BLOOM_SCALE;
    const float MOAT_INV2S = 1.0 / (2.0 * MOAT_SIGMA * MOAT_SIGMA);
    const int MOAT_R = int(3.0 * BLOOM_SCALE + 0.999);

    float moatSum = 0.0;
    float moatNorm = 0.0;
    float moatKAcc = 0.0;

    for (int my = -MOAT_R; my <= MOAT_R; my++) {
        for (int mx = -MOAT_R; mx <= MOAT_R; mx++) {
            float r2 = float(mx * mx + my * my);
            float mw = exp(-r2 * MOAT_INV2S);
            moatNorm += mw;

            vec3 s = texture(iChannel0, uv + vec2(float(mx), float(my)) * px).rgb;
            if (isBladeRunnerBg(s)) continue;

            Emissive e = classifyPixel(s);
            if (e.cov > 0.001) {
                float wc = e.cov * mw;
                moatSum  += wc;
                moatKAcc += wc * e.moatK;
            }
        }
    }

    float moatDensity = moatSum / moatNorm;
    float avgMoatK = (moatSum > 0.001) ? (moatKAcc / moatSum) : 1.75;

    // Smooth moat suppression near emissive glyph strokes so letter edges stay razor sharp
    float moatSuppress = 1.0 - clamp(moatDensity * avgMoatK, 0.0, 0.90);

    vec3 haloColor = colAccum / max(gainAccum, 1e-5);
    float haloAlpha = clamp(gainAccum * moatSuppress, 0.0, 0.36);

    // Subtle IGN dither (+/- 0.5/255) eliminates 8-bit banding in the dark glow tail
    float dither = (ign(fragCoord) - 0.5) / 255.0;
    vec3 outRgb = mix(base.rgb, haloColor, haloAlpha * (1.0 - baseCore));
    outRgb += vec3(dither) * step(0.003, haloAlpha);
    fragColor = vec4(clamp(outRgb, 0.0, 1.0), base.a);
}
