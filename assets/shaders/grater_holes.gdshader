shader_type spatial;
render_mode diffuse_toon;

uniform vec3 steel_color : source_color = vec3(0.86, 0.85, 0.88); // bright stainless steel
uniform vec3 hole_color : source_color = vec3(0.16, 0.15, 0.18);  // dark inside of the holes
uniform float coarse_spacing = 0.011; // big holes on one side
uniform float medium_spacing = 0.008; // medium holes on the front and back
uniform float fine_spacing = 0.005;   // small holes on the other side
uniform float hole_size = 0.26;       // 0 to 0.5, how big each hole is

varying vec3 local_pos;
varying vec3 local_normal;

void vertex() {
    local_pos = VERTEX;
    local_normal = NORMAL;
}

void fragment() {
    // each side of the grater gets a different hole size, like a real one
    vec2 uv;
    float spacing;
    if (abs(local_normal.x) > 0.5) {
        uv = local_pos.zy;
        spacing = local_normal.x > 0.0 ? coarse_spacing : fine_spacing;
    } else {
        uv = local_pos.xy;
        spacing = medium_spacing;
    }

    // staggered rows of holes
    vec2 grid = uv / spacing;
    grid.x += step(0.5, fract(grid.y * 0.5)) * 0.5;
    vec2 cell = fract(grid) - 0.5;
    cell.x *= 0.75; // slightly oval holes

    float dist = length(cell);
    float hole = 1.0 - smoothstep(hole_size - 0.03, hole_size, dist);
    // lighter raised lip under each hole
    float lip = smoothstep(hole_size, hole_size + 0.05, dist)
              * (1.0 - smoothstep(hole_size + 0.05, hole_size + 0.14, dist))
              * step(cell.y, 0.0);

    // fine vertical brushed-steel streaks
    float streak = fract(sin(floor(uv.x * 900.0) * 12.9898) * 43758.5453) * 0.05;

    vec3 color = steel_color - streak;
    color = mix(color, vec3(1.0), lip * 0.45);
    color = mix(color, hole_color, hole);

    ALBEDO = color;
    METALLIC = 0.45;
    ROUGHNESS = mix(0.3, 0.9, hole);
    SPECULAR = 0.6;
}