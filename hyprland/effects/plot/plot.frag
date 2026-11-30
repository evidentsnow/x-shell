// PLOT — a window opening is drawn before it is shown: brackets mark its
// corners, its outline runs out from them along the edges, then an ink bar
// wipes down and the window is there behind it.
layout(location = 0) out vec4 color;

void main() {
    vec2 uv = hypr_window_uv();
    vec2 s = hypr_size;
    vec2 p = uv * s;
    float t = hypr_progress;
    float aa = 0.5 / max(hypr_scale, 1.0);
    float lw = 1.5;

    float draw = lab_ease(lab_phase(t, 0.0, 0.42));
    float wipe = lab_ease(lab_phase(t, 0.26, 1.0));
    float leave = lab_phase(t, 0.82, 1.0);

    // the wipe: content above the bar, the bar, nothing below it yet
    float barH = clamp(s.y * 0.045, 10.0, 34.0);
    float edge = mix(-2.0, s.y + barH + 2.0, wipe);
    float shown = 1.0 - smoothstep(edge - barH - aa, edge - barH + aa, p.y);
    // the bar only exists once the wipe has started, and only on the window
    float onWin = step(0.0, p.x) * step(p.x, s.x) * step(0.0, p.y) * step(p.y, s.y) * smoothstep(0.0, 0.02, wipe);
    float bar = lab_band(p.y, edge - barH, edge, aa) * onWin;
    float lead = lab_band(p.y, edge - 2.5, edge, aa) * onWin;

    vec4 src = hypr_sample_source(uv);
    if (hypr_blur_mask) {
        color = vec4(src.r * shown);
        return;
    }

    // the outline, running from each corner toward the middle of its edge
    float inside = step(0.0, p.x) * step(p.x, s.x) * step(0.0, p.y) * step(p.y, s.y);
    float alongX = min(p.x, s.x - p.x) <= draw * s.x * 0.5 ? 1.0 : 0.0;
    float alongY = min(p.y, s.y - p.y) <= draw * s.y * 0.5 ? 1.0 : 0.0;
    float horiz = max(lab_band(p.y, 0.0, lw, aa), lab_band(p.y, s.y - lw, s.y, aa)) * alongX;
    float vert = max(lab_band(p.x, 0.0, lw, aa), lab_band(p.x, s.x - lw, s.x, aa)) * alongY;
    float outline = max(horiz, vert) * inside * (1.0 - leave);
    float marks = lab_brackets(p, s, 7.0, 18.0, lw, aa) * smoothstep(0.0, 0.08, t) * (1.0 - leave);

    vec4 c = src * shown;
    c = lab_over(c, line, bar * (1.0 - leave));
    c = lab_over(c, accent, lead * (1.0 - leave));
    c = lab_over(c, line, max(outline, marks));
    color = c;
}
