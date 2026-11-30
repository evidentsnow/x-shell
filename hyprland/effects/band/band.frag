// BAND — moving on the grid: a shutter crosses the screen the way you went,
// the old workspace ahead of it and the new one behind, each a little out of
// step (parallax). The shutter is the ground colour between two lit edges,
// the leading one in the accent — no bright stripe sweeping an OLED. `axis`
// comes from KGrid before every switch: 0 sideways, 1 up or down, 2 another
// activity — that one is a cut through the ground colour, and the shell's
// activity band carries the moment.
layout(location = 0) out vec4 color;

void main() {
    vec2 uv = hypr_window_uv();
    float t = hypr_progress;
    float aa = 0.0015;

    if (axis == 2) {
        float toInk = lab_ease(lab_phase(t, 0.0, 0.2));
        float fromInk = lab_ease(lab_phase(t, 0.28, 0.62));
        vec4 a = mix(hypr_sample_source(uv), vec4(fill, 1.0), toInk);
        color = fromInk > 0.0 ? mix(vec4(fill, 1.0), hypr_sample_destination(uv), fromInk) : a;
        return;
    }

    // along the move, 0 at the side the new workspace comes in from
    float dir = hypr_direction >= 0.0 ? 1.0 : -1.0;
    vec2 ax = axis == 1 ? vec2(0.0, 1.0) : vec2(1.0, 0.0);
    float u = dot(uv, ax);
    u = dir > 0.0 ? 1.0 - u : u;

    // hyprimate hands progress over linear (effects.lua sets the curve), so
    // the easing happens once, here
    float e = lab_sweep(t);
    const float bw = 0.11;
    float edge = mix(-bw, 1.0 + bw, e);        // the band's leading edge, travelling into the old
    float behind = 1.0 - smoothstep(edge - bw - aa, edge - bw + aa, u);
    float bandM = lab_band(u, edge - bw, edge, aa);
    float leadM = lab_band(u, edge - 0.003, edge, aa);
    float tailM = lab_band(u, edge - bw, edge - bw + 0.0012, aa);

    // parallax: the old drifts out, the new settles in
    vec2 shift = ax * 0.035 * dir;
    vec4 oldC = hypr_sample_source(uv + shift * e);
    vec4 newC = hypr_sample_destination(uv - shift * (1.0 - e));

    vec4 c = mix(oldC, newC, behind);
    c = lab_over(c, fill, bandM);
    c = lab_over(c, line, tailM);
    c = lab_over(c, accent, leadM);
    color = c;
}
