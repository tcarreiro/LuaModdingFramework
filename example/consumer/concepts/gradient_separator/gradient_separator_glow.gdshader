shader_type canvas_item;
render_mode blend_mix, unshaded;

// A wide ColorRect provides enough vertical space for the glow halo.
// The central line is calculated in pixels, but the longitudinal fade is normalized.
uniform vec4 glow_color : source_color = vec4(0.53, 0.88, 1.0, 1.0);
uniform vec2 rect_size = vec2(740.0, 44.0);
uniform float line_thickness : hint_range(1.0, 16.0) = 2.0;
uniform float glow_radius : hint_range(1.0, 40.0) = 11.0;
uniform float edge_falloff : hint_range(0.2, 5.0) = 1.7;
uniform float strength : hint_range(0.1, 4.0) = 1.0;
uniform bool pulsing = true;
uniform float pulse_speed : hint_range(0.0, 12.0) = 2.3;

void fragment() {
    float distance_to_center = abs(UV.x - 0.5) * 2.0;
    float fade = pow(max(1.0 - smoothstep(0.0, 1.0, distance_to_center), 0.0), edge_falloff);

    float vertical_px = abs((UV.y - 0.5) * rect_size.y);
    float half_thickness = line_thickness * 0.5;
    float core = 1.0 - smoothstep(max(half_thickness - 0.75, 0.0), half_thickness + 0.75, vertical_px);
    float halo = exp(-pow(vertical_px / max(glow_radius, 0.001), 2.0));

    float pulse = pulsing ? (0.84 + 0.16 * sin(TIME * pulse_speed)) : 1.0;
    float amount = (core * 0.82 + halo * 0.37) * fade * strength * pulse;

    // premultiplied-looking glow on dark backdrops, without requiring HDR/bloom.
    vec3 tint = glow_color.rgb * (0.88 + 0.12 * core);
    COLOR = vec4(tint, clamp(amount, 0.0, 1.0) * glow_color.a);
}
