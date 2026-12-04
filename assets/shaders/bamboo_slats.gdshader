shader_type spatial;
render_mode diffuse_toon, specular_toon;

uniform vec3 light_color : source_color = vec3(0.902, 0.796, 0.545); // #E6CB8B bamboo
uniform vec3 dark_color : source_color = vec3(0.788, 0.651, 0.400);  // #C9A666 gaps between slats
uniform float stripe_width = 0.006; // width of one slat in metres

varying vec3 local_pos;

void vertex() {
    local_pos = VERTEX;
}

void fragment() {
    float stripe = step(0.5, fract(local_pos.x / stripe_width));
    ALBEDO = mix(light_color, dark_color, stripe * 0.6);
    ROUGHNESS = 0.8;
}