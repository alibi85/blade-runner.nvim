// Blade Runner 2019 — Ghostty Neon Bloom Shader (Pass 2 of 2: Vertical + Moat + Composite)
//
// Paired with blade-runner-bloom-h.glsl for locked 120 FPS separable bloom:
//   custom-shader = shaders/blade-runner-bloom-h.glsl
//   custom-shader = shaders/blade-runner-bloom-v.glsl
//   custom-shader-animation = false
//
// Integrates the packed 2x2 alpha tiles vertically with zero classifyPixel calls
// in the outer blur, applies a symmetric 13-tap exact-coverage inner moat near
// glowing strokes so glyph edges stay razor sharp, and restores alpha = 1.0.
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
const vec3 BG0_SQ  = BG0 * BG0;
const vec3 BG1_SQ  = BG1 * BG1;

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
const vec4 DL0[16] = vec4[16](
    vec4(0.193710, 0.810227, 0.615394, 0.932226),
    vec4(0.035433, 0.521646, 0.340115, 2.570377),
    vec4(0.009596, 0.604752, 0.640738, 1.288058),
    vec4(0.104960, 0.393203, 0.975394, 0.895240),
    vec4(0.986021, 0.943099, 0.330704, 0.507347),
    vec4(0.993849, 0.654948, 0.259839, 0.673760),
    vec4(0.879662, 0.465975, 0.038385, 1.007648),
    vec4(0.993849, 0.269881, 0.158108, 0.921176),
    vec4(0.843137, 0.064960, -0.018454, 1.397740),
    vec4(0.993849, 0.253518, 0.409443, 0.819908),
    vec4(0.993849, 0.274048, 0.473664, 0.776883),
    vec4(0.993849, 0.093010, 0.135394, 0.985496),
    vec4(0.894487, 0.009535, 0.105559, 1.232529),
    vec4(0.993849, 0.143391, 0.259839, 0.929531),
    vec4(0.993849, 0.014210, 0.168304, 0.983997),
    vec4(0.993849, -0.010396, 0.038385, 1.010799)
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
const vec4 DL1[16] = vec4[16](
    vec4(0.188651, 0.801784, 0.596801, 0.966540),
    vec4(0.030373, 0.513203, 0.321522, 2.719785),
    vec4(0.004537, 0.596309, 0.622145, 1.346493),
    vec4(0.099900, 0.384760, 0.956801, 0.931542),
    vec4(0.980961, 0.934656, 0.312111, 0.517256),
    vec4(0.988789, 0.646505, 0.241246, 0.687818),
    vec4(0.874602, 0.457532, 0.019792, 1.026003),
    vec4(0.988789, 0.261438, 0.139516, 0.938511),
    vec4(0.838078, 0.056517, -0.037047, 1.414546),
    vec4(0.988789, 0.245075, 0.390850, 0.839963),
    vec4(0.988789, 0.265606, 0.455071, 0.796597),
    vec4(0.988789, 0.084567, 0.116801, 1.001505),
    vec4(0.889427, 0.001092, 0.086967, 1.252121),
    vec4(0.988789, 0.134948, 0.241246, 0.948664),
    vec4(0.988789, 0.005767, 0.149712, 0.999850),
    vec4(0.988789, -0.018839, 0.019792, 1.022024)
);
// END GENERATED PALETTE

bool nearColor(vec3 a, vec3 b, float tol) {
    vec3 d = abs(a - b);
    return max(d.r, max(d.g, d.b)) < tol;
}

// Primary Blade Runner canvas check (locks shader strictly to Blade Runner theme)
bool isBladeRunnerCanvas(vec3 c) {
    if (nearColor(c, BG0, 0.003)) return true;
    return nearColor(c, BG1, 0.003) || nearColor(c, BG_DARK, 0.003);
}

// Any flat Blade Runner surface tint (must never be misclassified as an antialiased glyph)
bool isBladeRunnerBg(vec3 c) {
    if (nearColor(c, BG0, 0.014)) return true;
    if (nearColor(c, BG1, 0.014) || nearColor(c, BG_DARK, 0.014)) return true;
    if (max(c.r, max(c.g, c.b)) > 0.38) return false;
    for (int i = 0; i < 14; i++) {
        if (nearColor(c, TINTED_SURFS[i], 0.020)) return true;
    }
    return false;
}

// Fast division-free ray match along antialiased blend segment BG -> target (sRGB or gamma-2.0 linear)
float matchRayFast(vec3 dCol, vec3 dColSq, vec4 ds, vec4 dl, float tol) {
    float tol2 = tol * tol;
    float best2 = tol2;
    float bestCov = 0.0;

    float ts = dot(dCol, ds.xyz) * ds.w;
    if (ts > 0.03 && ts < 1.05) {
        float tc = clamp(ts, 0.0, 1.0);
        vec3 v = dCol - tc * ds.xyz;
        float dm = max(ts, 0.12);
        float dm2 = dm * dm;
        float vv = dot(v, v);
        if (vv < best2 * dm2) {
            best2 = vv / dm2;
            bestCov = tc;
            if (best2 <= tol2 * 0.3025) return bestCov;
        }
    }

    float tl = dot(dColSq, dl.xyz) * dl.w;
    if (tl > 0.02 && tl < 1.05) {
        float tc = clamp(tl, 0.0, 1.0);
        vec3 v = dColSq - tc * dl.xyz;
        float dm = max(tl, 0.10);
        float dm2 = dm * dm;
        float vv = dot(v, v);
        if (vv < best2 * dm2) {
            best2 = vv / dm2;
            bestCov = sqrt(tc);
        }
    }

    if (best2 >= tol2) return 0.0;
    return (1.0 - smoothstep(tol * 0.55, tol, sqrt(best2))) * bestCov;
}

// Returns matching token index [0..15] or -1, writing stroke coverage [0..1] to outCov.
int classifyPixel(vec3 col, out float outCov) {
    outCov = 0.0;

    // Fast reject BG0, BG_DARK, white foreground (#E8EEF5), and neutral comments (#606870)
    vec3 d0 = col - BG0;
    float mx = max(d0.r, max(d0.g, d0.b));
    if (mx < 0.025) return -1;
    float mn = min(d0.r, min(d0.g, d0.b));
    if ((mx - mn) < 0.18 * mx) return -1;

    // Fast reject BG1 and all 14 tinted surfaces (bright glyphs skip the loop via max > 0.38)
    if (nearColor(col, BG1, 0.014)) return -1;
    if (max(col.r, max(col.g, col.b)) <= 0.38) {
        for (int i = 0; i < 14; i++) {
            if (nearColor(col, TINTED_SURFS[i], 0.020)) return -1;
        }
    }

    // Hue-sector range narrowing into the sorted TOK_RGB array
    int k0, k1;
    if (d0.b > d0.r && d0.b > d0.g) {
        k0 = 2; k1 = 4;   // C_CYN, C_BLUE
    } else if (d0.g >= d0.r - 0.015) {
        k0 = 0; k1 = 5;   // C_TEAL, C_GRN, C_CYN, C_BLUE, C_YELLOW
    } else if (d0.g > d0.b + 0.01) {
        k0 = 4; k1 = 9;   // C_YELLOW, C_GOLD, C_AMBER, C_CORAL, C_WARN
    } else {
        k0 = 7; k1 = 16;  // C_CORAL, C_WARN, C_PINK..C_ERR
    }

    vec3 colSq = col * col;
    vec3 d0Sq = colSq - BG0_SQ;
    vec3 d1 = col - BG1;
    vec3 d1Sq = colSq - BG1_SQ;

    int bestIdx = -1;
    float bestCov = 0.0;
    for (int k = k0; k < k1; k++) {
        float tol = TOK_PARM[k].x;
        float m = matchRayFast(d0, d0Sq, DS0[k], DL0[k], tol);
        // Check CursorLine (BG1) ray whenever BG0 isn't already a strong match
        if (m < 0.40) {
            m = max(m, matchRayFast(d1, d1Sq, DS1[k], DL1[k], tol));
        }
        if (m > bestCov) {
            bestCov = m;
            bestIdx = k;
            if (m > 0.40) break;
        }
    }
    outCov = bestCov;
    return bestIdx;
}

// Interleaved Gradient Noise (Jimenez 2014) for subtle 8-bit dark-tail dithering
float ign(vec2 p) {
    return fract(52.9829189 * fract(dot(p, vec2(0.06711056, 0.00583715))));
}

const float SIGMA_V = 11.10 * BLOOM_SCALE;
const float V_INV2S = -1.0 / (2.0 * SIGMA_V * SIGMA_V);
const float INV_PACK = 1.0 / 10.0;

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec2 px = 1.0 / iResolution.xy;
    vec4 base = texture(iChannel0, uv);

    // Strict Blade Runner theme-lock: leave non-Blade-Runner themes (including alpha) untouched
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
        fragColor = vec4(base.rgb, 1.0);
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
        fragColor = vec4(base.rgb, 1.0);
        return;
    }

    // Vertical Gaussian pass reading packed 2x2 alpha tiles from Pass 1 (zero classifyPixel calls!)
    vec2 maxOrg = max(floor((iResolution.xy - 2.0) * 0.5) * 2.0, vec2(0.0));
    vec2 blockOrg = min(floor(fragCoord * 0.5) * 2.0, maxOrg);

    const int HALF_TAPS = (BLOOM_SCALE <= 0.55) ? 7 : ((BLOOM_SCALE <= 1.05) ? 12 : 18);
    vec3 colAccum = vec3(0.0);
    float gainAccum = 0.0;

    for (int m = -HALF_TAPS; m <= HALF_TAPS; m++) {
        float dy = float(m) * 2.0;
        float by = clamp(blockOrg.y + dy, 0.0, maxOrg.y);
        float wq = texture(iChannel0, vec2(blockOrg.x + 1.5, by + 1.5) * px).a;
        if (wq > 0.0) {
            float vw = 2.0 * INV_PACK * exp(dy * dy * V_INV2S);
            float rq = texture(iChannel0, vec2(blockOrg.x + 0.5, by + 0.5) * px).a;
            float gq = texture(iChannel0, vec2(blockOrg.x + 1.5, by + 0.5) * px).a;
            float bq = texture(iChannel0, vec2(blockOrg.x + 0.5, by + 1.5) * px).a;
            colAccum += vec3(rq * rq, gq * gq, bq * bq) * vw;
            gainAccum += (wq * wq) * vw;
        }
    }

    if (gainAccum <= 0.0005) {
        fragColor = vec4(base.rgb, 1.0);
        return;
    }

    // Symmetric 13-tap exact-coverage circular inner moat (covers all 29 pixels in r <= 3 @ 2x)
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
                vec3 s = texture(iChannel0, uv + vec2(float(mx), float(my)) * px).rgb;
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
        const vec4 MOAT_TAPS[13] = vec4[13](
            vec4( 0.0,  0.0, 1.0, 0.00),
            vec4(-1.5,  0.0, 2.0, 2.25), vec4( 1.5,  0.0, 2.0, 2.25),
            vec4( 0.0, -1.5, 2.0, 2.25), vec4( 0.0,  1.5, 2.0, 2.25),
            vec4(-1.5, -1.5, 4.0, 4.50), vec4( 1.5, -1.5, 4.0, 4.50),
            vec4(-1.5,  1.5, 4.0, 4.50), vec4( 1.5,  1.5, 4.0, 4.50),
            vec4(-3.0,  0.0, 1.0, 9.00), vec4( 3.0,  0.0, 1.0, 9.00),
            vec4( 0.0, -3.0, 1.0, 9.00), vec4( 0.0,  3.0, 1.0, 9.00)
        );
        for (int i = 0; i < 13; i++) {
            vec4 mt = MOAT_TAPS[i];
            float mw = mt.z * exp(-mt.w * MOAT_INV2S);
            moatNorm += mw;
            vec3 s = texture(iChannel0, uv + mt.xy * px).rgb;
            float cov;
            int idx = classifyPixel(s, cov);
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

    // Subtle IGN dither (+/- 0.5/255) eliminates 8-bit banding in the dark glow tail
    float dither = (ign(fragCoord) - 0.5) / 255.0;
    vec3 outRgb = mix(base.rgb, haloColor, haloAlpha * (1.0 - baseCore));
    outRgb += vec3(dither) * step(0.003, haloAlpha);
    fragColor = vec4(clamp(outRgb, 0.0, 1.0), 1.0);
}
