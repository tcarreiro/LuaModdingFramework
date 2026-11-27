shader_type canvas_item;
render_mode blend_mix, unshaded;

uniform vec4 glow_color : source_color = vec4(0.47, 0.85, 1.0, 1.0);
uniform vec2 rect_size = vec2(1.0, 1.0);
uniform bool vertical = false;
uniform float thickness = 2.0;
uniform float glow_radius = 10.0;
uniform float falloff = 1.5;
uniform float peak_position : hint_range(0.01, 0.99) = 0.5;
uniform float intensity = 1.5;
uniform float pulse_speed = 2.0;
uniform bool pulsing = true;

void fragment() {
    float length_uv = vertical ? UV.y : UV.x;
    float normal_uv = vertical ? UV.x : UV.y;
    float normal_size = vertical ? rect_size.x : rect_size.y;
    // Piecewise parametric peak. The default 0.5 exactly matches sin(U * PI).
    float peak = clamp(peak_position, 0.01, 0.99);
    float progress = length_uv <= peak ? length_uv / peak : (1.0 - length_uv) / (1.0 - peak);
    float longitudinal = pow(max(sin(progress * 1.57079632679), 0.0), falloff);
    float transverse = abs(normal_uv - 0.5) * normal_size;
    float center = 1.0 - smoothstep(max(0.0, thickness * 0.5 - 0.75), thickness * 0.5 + 0.75, transverse);
    float halo = exp(-pow(transverse / max(glow_radius, 0.001), 2.0));
    float pulse = pulsing ? 0.84 + 0.16 * sin(TIME * pulse_speed) : 1.0;
    float alpha = clamp((center * 0.83 + halo * 0.42) * longitudinal * intensity * pulse, 0.0, 1.0);
    COLOR = vec4(glow_color.rgb, alpha * glow_color.a);
}
