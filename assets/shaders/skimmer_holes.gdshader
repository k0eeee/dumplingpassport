shader_type spatial;
render_mode diffuse_toon;

uniform vec3 steel_color : source_color = vec3(0.86, 0.85, 0.88);
uniform vec3 hole_color : source_color = vec3(0.16, 0.15, 0.18);
uniform float hole_spacing = 0.009;
uniform float hole_size = 0.25;

varying vec3 local_pos;

void vertex() {
    local_pos = VERTEX;
}

void fragment() {
    // holes seen from above, on the flat head
    vec2 grid = local_pos.xz / hole_spacing;
    grid.x += step(0.5, fract(grid.y * 0.5)) * 0.5; // staggered rows
    vec2 cell = fract(grid) - 0.5;
    float hole = 1.0 - smoothstep(hole_size - 0.03, hole_size, length(cell));
    ALBEDO = mix(steel_color, hole_color, hole);
    METALLIC = 0.45;
    ROUGHNESS = mix(0.3, 0.9, hole);
    SPECULAR = 0.6;
}