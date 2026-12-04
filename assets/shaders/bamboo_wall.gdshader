shader_type spatial;
render_mode diffuse_toon, specular_toon;

uniform vec3 light_color : source_color = vec3(0.902, 0.796, 0.545); // #E6CB8B bamboo
uniform vec3 dark_color : source_color = vec3(0.788, 0.651, 0.400);  // #C9A666 grain lines
uniform float line_spacing = 0.01;   // gap between grain lines, in metres
uniform float line_thickness = 0.12; // how thick each grain line is (0 to 1)
uniform float seam_count = 24.0;     // how many vertical seams go around

varying vec3 local_pos;

void vertex() {
    local_pos = VERTEX;
}

void fragment() {
    // thin lines running around the side
    float grain = step(1.0 - line_thickness, fract(local_pos.y / line_spacing));
    // thin vertical seams spaced around the circle
    float angle = atan(local_pos.z, local_pos.x) / 6.28318 + 0.5;
    float seam = step(0.96, fract(angle * seam_count));
    float darkness = max(grain * 0.5, seam * 0.35);
    ALBEDO = mix(light_color, dark_color, darkness);
    ROUGHNESS = 0.8;
}