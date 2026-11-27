shader_type canvas_item;
render_mode blend_mix, unshaded;

// Only the panel fill. The curved clipping of its CHILDREN belongs to
// CurvedPanelMask.clip_children, not to this shader.
uniform vec4 dark_color : source_color = vec4(0.035, 0.060, 0.125, 1.0);
uniform vec4 near_color : source_color = vec4(0.09, 0.16, 0.26, 1.0);

void fragment() {
    float x = UV.x;
    float opacity = mix(0.52, 0.975, smoothstep(0.02, 0.83, x));
    float sheen = exp(-x * 7.2) * 0.14;
    vec3 rgb = mix(near_color.rgb, dark_color.rgb, smoothstep(0.0, 0.95, x));
    rgb += vec3(0.12, 0.27, 0.37) * sheen;
    COLOR = vec4(rgb, opacity);
}
