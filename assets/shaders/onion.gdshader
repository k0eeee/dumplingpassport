shader_type spatial;
render_mode diffuse_toon, specular_toon;

uniform vec3 root_color : source_color = vec3(0.945, 0.867, 0.682); // #F1DDAE
uniform vec3 skin_color : source_color = vec3(0.788, 0.604, 0.333); // #C99A55
uniform vec3 tip_color : source_color = vec3(0.690, 0.478, 0.271);  // #B07A45
uniform float onion_height = 0.06; // total height of the onion in metres

varying float height;

void vertex() {
    height = VERTEX.y;
}

void fragment() {
    float t = clamp(height / onion_height, 0.0, 1.0);
    vec3 c = mix(skin_color, tip_color, smoothstep(0.6, 1.0, t)); // skin fades to tip near the top
    c = mix(root_color, c, smoothstep(0.0, 0.12, t));             // root fades into skin at the bottom
    ALBEDO = c;
    ROUGHNESS = 0.7;
}