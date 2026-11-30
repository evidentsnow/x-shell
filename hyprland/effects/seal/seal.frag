// SEAL — a window closing goes the way the lock's doors shut: it turns into
// a plain block in the ground colour with a lit outline, the block closes
// onto its middle line, the line runs in to a point, and the brackets that
// marked its corners go with it. No bright flash: on an ink desktop a
// window-sized light block on every close would glare.
layout(location = 0) out vec4 color;

void main() {
    vec2 uv = hypr_window_uv();
    vec2 s = hypr_size;
    vec2 p = uv * s;
    float t = hypr_progress;
    float aa = 0.5 / max(hypr_scale, 1.0);
    float lw = 1.5;

    float flash = lab_phase(t, 0.0, 0.14);
    float shut = lab_ease_in(lab_phase(t, 0.14, 0.58));
    float run = lab_ease_in(lab_phase(t, 0.58, 0.86));
    float gone = lab_phase(t, 0.86, 1.0);

    // the block: full height, then down to a line, then in to a point
    vec2 c = s * 0.5;
    float hh = max(mix(s.y * 0.5, lw * 0.5, shut), lw * 0.5);
    float hw = max(mix(s.x * 0.5, lw, run), lw);
    float block = lab_band(p.y, c.y - hh, c.y + hh, aa) * lab_band(p.x, c.x - hw, c.x + hw, aa) * (1.0 - gone);

    vec4 src = hypr_sample_source(uv);
    if (hypr_blur_mask) {
        color = vec4(t < 0.14 ? src.r : block);
        return;
    }

    // the outline of the shrinking block, lit; the block itself in the ground colour
    float frameIn = lab_band(p.y, c.y - hh, c.y - hh + lw, aa) + lab_band(p.y, c.y + hh - lw, c.y + hh, aa)
                  + lab_band(p.x, c.x - hw, c.x - hw + lw, aa) + lab_band(p.x, c.x + hw - lw, c.x + hw, aa);
    float rim = clamp(frameIn, 0.0, 1.0) * block;
    // once it is a line, the whole of it is lit
    float lit = max(rim, block * smoothstep(0.85, 1.0, shut));

    // until the turn completes the window is still there under it
    vec4 col = src * (1.0 - flash);
    col = lab_over(col, fill, block * (1.0 - lit) * (t < 0.14 ? flash : 1.0));
    col = lab_over(col, line, lit * (t < 0.14 ? flash : 1.0));
    // a lit point where the line ends up
    float point = lab_band(p.x, c.x - 3.0, c.x + 3.0, aa) * lab_band(p.y, c.y - 3.0, c.y + 3.0, aa) * run * (1.0 - gone);
    col = lab_over(col, accent, point);
    float marks = lab_brackets(p, s, 7.0, 18.0, lw, aa) * smoothstep(0.02, 0.1, t) * (1.0 - lab_phase(t, 0.5, 0.8));
    col = lab_over(col, line, marks);
    color = col;
}
