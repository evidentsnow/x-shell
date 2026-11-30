// Shared by x-shell's effects: the shell's motion curve and a few masks.

// Hyprland's `standard` bezier (0.2, 0, 0, 1), the curve every x-shell
// animation uses: solve x(s) = t by Newton steps, return y(s).
float lab_ease(float t) {
    t = clamp(t, 0.0, 1.0);
    const float x1 = 0.2, y1 = 0.0, x2 = 0.0, y2 = 1.0;
    float s = t;
    for (int i = 0; i < 6; i++) {
        float inv = 1.0 - s;
        float x = 3.0 * inv * inv * s * x1 + 3.0 * inv * s * s * x2 + s * s * s;
        float dx = 3.0 * inv * inv * x1 + 6.0 * inv * s * (x2 - x1) + 3.0 * s * s * (1.0 - x2);
        s = clamp(s - (x - t) / max(dx, 1e-4), 0.0, 1.0);
    }
    float inv = 1.0 - s;
    return 3.0 * inv * inv * s * y1 + 3.0 * inv * s * s * y2 + s * s * s;
}

// `emphasizedAccel` (0.3, 0, 0.8, 0.15): for things leaving
float lab_ease_in(float t) {
    t = clamp(t, 0.0, 1.0);
    const float x1 = 0.3, y1 = 0.0, x2 = 0.8, y2 = 0.15;
    float s = t;
    for (int i = 0; i < 6; i++) {
        float inv = 1.0 - s;
        float x = 3.0 * inv * inv * s * x1 + 3.0 * inv * s * s * x2 + s * s * s;
        float dx = 3.0 * inv * inv * x1 + 6.0 * inv * s * (x2 - x1) + 3.0 * s * s * (1.0 - x2);
        s = clamp(s - (x - t) / max(dx, 1e-4), 0.0, 1.0);
    }
    float inv = 1.0 - s;
    return 3.0 * inv * inv * s * y1 + 3.0 * inv * s * s * y2 + s * s * s;
}

// a crossing: slow away, quick through the middle, a long settle — (0.5, 0,
// 0.15, 1). For things that travel the whole screen, where `standard` is
// over before the eye has caught it.
float lab_sweep(float t) {
    t = clamp(t, 0.0, 1.0);
    const float x1 = 0.5, y1 = 0.0, x2 = 0.15, y2 = 1.0;
    float s = t;
    for (int i = 0; i < 8; i++) {
        float inv = 1.0 - s;
        float x = 3.0 * inv * inv * s * x1 + 3.0 * inv * s * s * x2 + s * s * s;
        float dx = 3.0 * inv * inv * x1 + 6.0 * inv * s * (x2 - x1) + 3.0 * s * s * (1.0 - x2);
        s = clamp(s - (x - t) / max(dx, 1e-4), 0.0, 1.0);
    }
    float inv = 1.0 - s;
    return 3.0 * inv * inv * s * y1 + 3.0 * inv * s * s * y2 + s * s * s;
}

// the part of a phase [a, b] that has run at t
float lab_phase(float t, float a, float b) {
    return clamp((t - a) / (b - a), 0.0, 1.0);
}

// 1 inside [lo, hi], with a half-pixel edge (`aa` in the same units)
float lab_band(float v, float lo, float hi, float aa) {
    return smoothstep(lo - aa, lo + aa, v) * (1.0 - smoothstep(hi - aa, hi + aa, v));
}

// corner brackets around a w×h rect at `p` (rect-local, origin top left):
// L shapes `len` long, `lw` thick, `off` outside the rect
float lab_brackets(vec2 p, vec2 size, float off, float len, float lw, float aa) {
    vec2 q = vec2(p.x > size.x * 0.5 ? size.x - p.x : p.x, p.y > size.y * 0.5 ? size.y - p.y : p.y);
    float h = lab_band(q.y, -off - lw, -off, aa) * lab_band(q.x, -off - lw, -off + len, aa);
    float v = lab_band(q.x, -off - lw, -off, aa) * lab_band(q.y, -off - lw, -off + len, aa);
    return max(h, v);
}

vec4 lab_over(vec4 under, vec3 rgb, float a) {
    return under * (1.0 - a) + vec4(rgb * a, a);
}
