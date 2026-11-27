shader_type canvas_item;
render_mode blend_mix, unshaded;

uniform sampler2D noise_map : repeat_enable, filter_linear;
uniform vec2 rect_size = vec2(430.0, 132.0);
uniform float inset_px : hint_range(0.0, 64.0) = 18.0;
uniform float corner_radius : hint_range(0.0, 100.0) = 18.0;
uniform float inner_width : hint_range(1.0, 120.0) = 35.0;
uniform float outer_width : hint_range(0.0, 60.0) = 18.0;
uniform vec4 glow_color : source_color = vec4(0.32, 0.80, 1.0, 1.0);
uniform float activation : hint_range(0.0, 1.0) = 0.0;
uniform float intensity : hint_range(0.0, 3.0) = 1.0;
uniform float noise_amount : hint_range(0.0, 1.0) = 0.75;
uniform float pulse_speed : hint_range(0.0, 12.0) = 3.0;

float rounded_box_sdf(vec2 point, vec2 half_extents, float radius) {
    vec2 q = abs(point) - (half_extents - vec2(radius));
    return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - radius;
}

void fragment() {
    // The overlay is larger than the actual button. Its inset locates the button edge.
    vec2 point = (UV - vec2(0.5)) * rect_size;
    vec2 box_half_extents = max(rect_size * 0.5 - vec2(inset_px), vec2(1.0));
    float radius = min(corner_radius, min(box_half_extents.x, box_half_extents.y));
    float dist = rounded_box_sdf(point, box_half_extents, radius);

    // Inside: fades from full opacity at the edge toward the middle.
    float inside = 1.0 - smoothstep(0.0, max(inner_width, 0.001), -dist);
    // Outside: halo extending a few pixels beyond the button.
    float outside = 1.0 - smoothstep(0.0, max(outer_width, 0.001), dist);
    float mask = dist < 0.0 ? inside : outside * 0.55;
    float thin_rim = exp(-abs(dist) * 0.65);

    // Animated, smoothly tiled noise. UV animation and periodic pulse are independent.
    vec2 noise_uv = UV * vec2(3.0, 1.5) + vec2(TIME * 0.075, -TIME * 0.045);
    float noise_value = texture(noise_map, noise_uv).r;
    float distortion = mix(1.0, 0.65 + noise_value * 0.75, noise_amount);
    float pulse = 0.82 + 0.18 * sin(TIME * pulse_speed);

    float alpha = clamp((mask * distortion + thin_rim * 0.28) * pulse * activation * intensity, 0.0, 1.0);
    COLOR = vec4(glow_color.rgb, alpha * glow_color.a);
}
