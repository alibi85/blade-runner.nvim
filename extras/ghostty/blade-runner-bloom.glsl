// Blade Runner — Optical Neon Bloom Shader for Ghostty
// Implements the exact dark-moat + outer Gaussian + source-over compositing physics
// from Blade Runner for Zed, locked strictly to Blade Runner's canvas and palette:
//
//   cloud = clamp(G(core, outer_sigma) * outer_gain, 0, 1)
//   moat  = clamp(G(core, moat_sigma)  * moat_k,     0, 1)
//   halo  = cloud * (1.0 - moat)
//   out   = mix(base, haloColor, halo * (1.0 - baseCore))
//
// Sampling:
//   - Pass A (moat): exact 1 px 7x7 Gaussian kernel (radius 3 px, sigma 1.95 px)
//   - Pass B (outer cloud): complete circular 2x2 hardware-bilinear grid covering
//     100% of every pixel inside r <= 21 px with zero gaps and zero spiral aliasing,
//     plus subtle IGN 8-bit dithering to eliminate dark-canvas contour banding.

const vec3 BG0 = vec3(0.07843, 0.10196, 0.15686); // #141A28 main canvas
const vec3 BG1 = vec3(0.10588, 0.13725, 0.20784); // #1B2335 active cursor line
const vec3 BG2 = vec3(0.08235, 0.17647, 0.21569); // #152D37 inline code / heading tint

// Blade Runner glowing syntax & ANSI palette hex codes
const vec3 C_TEAL    = vec3(0.44706, 0.90588, 0.80000); // #72E7CC functions / bright green (widest)
const vec3 C_GRN     = vec3(0.20392, 0.72941, 0.60392); // #34BA9A ANSI green (widest)
const vec3 C_CYN     = vec3(0.12549, 0.78431, 0.81569); // #20C8D0 ANSI cyan (widest)
const vec3 C_ACCENT  = vec3(0.12549, 0.78431, 0.69020); // #20C8B0 link URI / git added (widest)
const vec3 C_PINK    = vec3(1.00000, 0.51373, 0.65882); // #FF83A8 keywords (strong)
const vec3 C_BRTMAG  = vec3(1.00000, 0.53333, 0.70588); // #FF88B4 bright magenta (strong)
const vec3 C_CORAL   = vec3(1.00000, 0.52941, 0.42745); // #FF876D built-in types / strong (strong)
const vec3 C_RED     = vec3(1.00000, 0.32157, 0.40000); // #FF5266 numbers / italic (strong)
const vec3 C_ANSIRED = vec3(0.94902, 0.14118, 0.36078); // #F2245C ANSI red (strong)
const vec3 C_BRTRED  = vec3(1.00000, 0.39216, 0.53333); // #FF6488 bright red (strong)
const vec3 C_CURSOR  = vec3(1.00000, 0.15686, 0.43922); // #FF2870 cursor / magenta (strong)
const vec3 C_ERR     = vec3(1.00000, 0.00000, 0.25098); // #FF0040 diagnostic error (strong)
const vec3 C_WARN    = vec3(0.92157, 0.27451, 0.07843); // #EB4614 diagnostic warning (strong)
const vec3 C_GOLD    = vec3(1.00000, 0.81569, 0.53333); // #FFD088 types / interfaces (balanced)
const vec3 C_AMBER   = vec3(0.94118, 0.69020, 0.25098); // #F0B040 ANSI yellow / active line nr (balanced)
const vec3 C_YELLOW  = vec3(0.99608, 0.97647, 0.59608); // #FEF998 builtins / attributes / escapes (subtle)
const vec3 C_BLUE    = vec3(0.33333, 0.63529, 1.00000); // #55A2FF operators / brackets (shimmer)

bool isBladeRunnerBg(vec3 c) {
    vec3 d0 = abs(c - BG0);
    vec3 d1 = abs(c - BG1);
    vec3 d2 = abs(c - BG2);
    return max(d0.r, max(d0.g, d0.b)) < 0.014
        || max(d1.r, max(d1.g, d1.b)) < 0.014
        || max(d2.r, max(d2.g, d2.b)) < 0.014;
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
    float outerGain;  // outer cloud gain
    float outerSigma; // outer cloud sigma (Retina px at 24ppem)
    float moatK;      // inner dark moat strength
};

Emissive classifyPixel(vec3 col, vec3 bg0Lin, vec3 bg1Lin) {
    Emissive e = Emissive(vec3(0.0), 0.0, 0.0, 10.0, 0.0);
    if (isBladeRunnerBg(col)) return e;

    vec3 colLin = pow(max(col, vec3(0.0)), vec3(2.2));

    float m;
    // Widest tier (functions, headings, ANSI green/cyan)
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_TEAL,    0.048); if (m > e.cov) e = Emissive(C_TEAL,    m, 1.32, 11.5, 1.95);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_GRN,     0.048); if (m > e.cov) e = Emissive(C_GRN,     m, 1.32, 11.5, 1.95);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_CYN,     0.048); if (m > e.cov) e = Emissive(C_CYN,     m, 1.28, 11.5, 1.95);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_ACCENT,  0.048); if (m > e.cov) e = Emissive(C_ACCENT,  m, 1.28, 11.5, 1.95);

    // Strong tier (keywords, built-in types, numbers, cursor, diagnostics)
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_PINK,    0.045); if (m > e.cov) e = Emissive(C_PINK,    m, 0.88, 10.5, 2.55);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_BRTMAG,  0.045); if (m > e.cov) e = Emissive(C_BRTMAG,  m, 0.86, 10.5, 2.55);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_CORAL,   0.048); if (m > e.cov) e = Emissive(C_CORAL,   m, 0.86, 10.5, 2.55);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_RED,     0.048); if (m > e.cov) e = Emissive(C_RED,     m, 0.88, 10.5, 2.55);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_ANSIRED, 0.048); if (m > e.cov) e = Emissive(C_ANSIRED, m, 0.86, 10.5, 2.55);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_BRTRED,  0.048); if (m > e.cov) e = Emissive(C_BRTRED,  m, 0.86, 10.5, 2.55);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_CURSOR,  0.048); if (m > e.cov) e = Emissive(C_CURSOR,  m, 0.85, 10.0, 2.40);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_ERR,     0.048); if (m > e.cov) e = Emissive(C_ERR,     m, 0.85, 10.0, 2.40);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_WARN,    0.048); if (m > e.cov) e = Emissive(C_WARN,    m, 0.82, 10.0, 2.50);

    // Subtle & balanced tiers (types, amber, attributes/builtins/regex)
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_YELLOW,  0.036); if (m > e.cov) e = Emissive(C_YELLOW,  m, 0.84, 10.2, 2.50);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_GOLD,    0.045); if (m > e.cov) e = Emissive(C_GOLD,    m, 0.72,  9.6, 2.95);
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_AMBER,   0.045); if (m > e.cov) e = Emissive(C_AMBER,   m, 0.68,  9.4, 2.95);

    // Shimmer tier (operators & brackets)
    m = matchHex(col, colLin, bg0Lin, bg1Lin, C_BLUE,    0.048); if (m > e.cov) e = Emissive(C_BLUE,    m, 0.34,  5.8, 1.85);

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
        || isBladeRunnerBg(texture(iChannel0, uv + vec2( 6.0,  6.0) * px).rgb)
        || isBladeRunnerBg(texture(iChannel0, uv + vec2(-6.0,  6.0) * px).rgb)
        || isBladeRunnerBg(texture(iChannel0, uv + vec2( 6.0, -6.0) * px).rgb)
        || isBladeRunnerBg(texture(iChannel0, uv + vec2(-6.0, -6.0) * px).rgb)
        || isBladeRunnerBg(texture(iChannel0, uv + vec2( 0.0, 12.0) * px).rgb)
        || isBladeRunnerBg(texture(iChannel0, uv + vec2( 0.0,-12.0) * px).rgb);
    if (!onCanvas) {
        fragColor = base;
        return;
    }

    vec3 bg0Lin = pow(BG0, vec3(2.2));
    vec3 bg1Lin = pow(BG1, vec3(2.2));

    // Exact foreground core coverage at current pixel so crisp glyph cores never wash out
    vec3 bgRef = (length(base.rgb - BG1) < length(base.rgb - BG0)) ? BG1 : BG0;
    vec3 baseDelta = max(base.rgb - bgRef, vec3(0.0));
    float baseCore = clamp(max(baseDelta.r, max(baseDelta.g, baseDelta.b)) / 0.55, 0.0, 1.0);
    if (baseCore >= 0.98) {
        fragColor = base;
        return;
    }

    // PASS A: Exact 1px inner dark MOAT Gaussian (7x7, radius=3px, sigma=1.95px)
    float moatNum = 0.0;
    float moatDen = 0.0;
    const float MOAT_SIGMA = 1.95;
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

    // PASS B: Exact circular 2x2 hardware-bilinear Gaussian grid (r <= 21px)
    // Offsets (2*ix + 0.5, 2*iy + 0.5) land on exact 2x2 pixel corners so every single
    // pixel in the 42px disk is integrated once with hardware bilinear pre-filtering.
    const float MAX_R2 = 21.0 * 21.0;
    const float INV2S_WIDE  = 1.0 / (2.0 * 10.8 * 10.8);
    const float INV2S_TIGHT = 1.0 / (2.0 *  5.8 *  5.8);

    vec3  colAccum  = vec3(0.0);
    float alphaNumW = 0.0;
    float alphaDenW = 0.0;
    float alphaNumT = 0.0;
    float alphaDenT = 0.0;

    for (int iy = -10; iy <= 9; iy++) {
        float oy = float(iy) * 2.0 + 0.5;
        float oy2 = oy * oy;
        for (int ix = -10; ix <= 9; ix++) {
            float ox = float(ix) * 2.0 + 0.5;
            float r2 = ox * ox + oy2;
            if (r2 > MAX_R2) continue;

            float ww = exp(-r2 * INV2S_WIDE);
            float wt = exp(-r2 * INV2S_TIGHT);
            alphaDenW += ww;
            alphaDenT += wt;

            vec3 s = texture(iChannel0, uv + vec2(ox, oy) * px).rgb;
            if (!isBladeRunnerBg(s)) {
                Emissive e = classifyPixel(s, bg0Lin, bg1Lin);
                if (e.cov > 0.001) {
                    float isTight = step(e.outerSigma, 7.0);
                    float contrib = (isTight > 0.5) ? (e.cov * e.outerGain * wt) : (e.cov * e.outerGain * ww);
                    if (isTight > 0.5) {
                        alphaNumT += contrib;
                    } else {
                        alphaNumW += contrib;
                    }
                    float normW = (isTight > 0.5) ? (contrib / 5.5) : (contrib / 22.0);
                    colAccum += e.color * normW;
                }
            }
        }
    }

    float cloudW = (alphaNumW / alphaDenW) * 0.85;
    float cloudT = (alphaNumT / alphaDenT) * 0.99;
    float cloud = clamp(cloudW + cloudT, 0.0, 1.0);

    float halo = cloud * (1.0 - moat);
    float haloAlpha = halo * (1.0 - baseCore);

    float colEnergy = max(colAccum.r, max(colAccum.g, colAccum.b));
    if (haloAlpha <= 0.002 || colEnergy <= 1e-6) {
        fragColor = base;
        return;
    }

    float totalW = (alphaNumW / 22.0) + (alphaNumT / 5.5);
    vec3 haloColor = clamp(colAccum / max(totalW, 1e-5), 0.0, 1.0);
    vec3 outCol = mix(base.rgb, haloColor, clamp(haloAlpha, 0.0, 0.85));

    // Subtle +-0.5/255 IGN dithering to eliminate 8-bit banding on dark #141A28 canvas
    float dither = (ign(fragCoord) - 0.5) / 255.0;
    outCol = clamp(outCol + vec3(dither), 0.0, 1.0);

    fragColor = vec4(outCol, base.a);
}
