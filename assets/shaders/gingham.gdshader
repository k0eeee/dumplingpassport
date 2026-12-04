shader_type spatial;
render_mode diffuse_toon, specular_toon;

uniform vec3 base_color : source_color = vec3(1.0, 0.965, 0.969);  // #FFF6F7 Cream White
uniform vec3 check_color : source_color = vec3(0.957, 0.639, 0.698); // #F4A3B2 Rose
uniform float square_size = 0.04; // size of each check in metres

varying vec3 local_pos;
varying vec3 local_normal;

void vertex() {
    local_pos = VERTEX;
    local_normal = NORMAL;
}

void fragment() {
    // use the right two directions for the top and for the hanging sides
    vec2 uv;
    if (abs(local_normal.y) > 0.5) {
        uv = local_pos.xz;
    } else if (abs(local_normal.x) > 0.5) {
        uv = local_pos.zy;
    } else {
        uv = local_pos.xy;
    }
    float a = step(0.5, fract(uv.x / square_size));
    float b = step(0.5, fract(uv.y / square_size));
    // white where neither stripe, light pink where one, rose where both cross
    ALBEDO = mix(base_color, check_color, (a + b) * 0.5);
    ROUGHNESS = 0.9;
}