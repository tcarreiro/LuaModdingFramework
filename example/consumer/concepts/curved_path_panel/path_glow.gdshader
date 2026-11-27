shader_type canvas_item;
render_mode blend_mix, unshaded;

// UV.x tracks cumulative arc length; UV.y tracks position across the ribbon.
// The geometry is built by curved_stroke.gd from Curve2D.
uniform sampler2D noise_map : repeat_enable, filter_linear;
uniform vec4 glow_color : source_color = vec4(0.47, 0.85, 1.0, 1.0);
uniform float ribbon_half_width = 42.0;
uniform float line_thickness : hint_range(0.5, 12.0) = 2.5;
uniform float glow_radius : hint_range(2.0, 36.0) = 16.0;
uniform float fade_power : hint_range(0.2, 4.0) = 1.2;
uniform float intensity : hint_range(0.0, 3.0) = 1.5;
uniform float noise_amount : hint_range(0.0, 1.0) = 0.62;
uniform float flow_speed : hint_range(0.0, 2.0) = 0.22;
uniform float pulse_speed : hint_range(0.0, 9.0) = 2.0;
uniform bool pulsing = true;

void fragment() {
    float longitudinal = clamp(UV.x, 0.0, 1.0);
    float transverse_px = abs((UV.y - 0.5) * 2.0 * ribbon_half_width);

    float aa = max(fwidth(transverse_px), 0.7);
    float half_core = line_thickness * 0.5;
    float core = 1.0 - smoothstep(max(0.0, half_core - aa), half_core + aa, transverse_px);
    float halo = exp(-pow(transverse_px / max(glow_radius, 0.001), 2.0));

    float fade = pow(max(sin(longitudinal * 3.14159265), 0.0), fade_power);
    vec2 moving_uv = vec2(longitudinal * 4.6 - TIME * flow_speed,
                          UV.y * 1.7 + TIME * flow_speed * 0.14);
    float n = texture(noise_map, moving_uv).r;
    float shimmer = mix(1.0, 0.52 + 0.88 * n, noise_amount);
    float heartbeat = pulsing ? (0.82 + 0.18 * sin(TIME * pulse_speed)) : 1.0;

    float alpha = (core * 0.92 + halo * 0.58) * fade * shimmer * heartbeat * intensity;
    vec3 tint = glow_color.rgb * (0.91 + 0.09 * core);
    COLOR = vec4(tint, clamp(alpha, 0.0, 1.0) * glow_color.a);
}
