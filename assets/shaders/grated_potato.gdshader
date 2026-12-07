shader_type spatial;
render_mode diffuse_toon, specular_toon;

uniform vec3 shred_color : source_color = vec3(0.957, 0.925, 0.824); // #F4ECD2 fresh potato
uniform vec3 gap_color : source_color = vec3(0.824, 0.765, 0.627);   // #D2C3A0 shadows between shreds
uniform float shred_size = 0.008; // length of one shred in metres

varying vec3 local_pos;
varying vec3 local_normal;

vec2 hash2(vec2 c) {
    return fract(sin(vec2(dot(c, vec2(127.1, 311.7)), dot(c, vec2(269.5, 183.3)))) * 43758.5453);
}

// lots of thin shreds pointing in random directions
float shreds(vec2 uv) {
    float result = 0.0;
    for (int layer = 0; layer < 3; layer++) {
        vec2 g = uv / shred_size + vec2(float(layer) * 0.37, float(layer) * 0.61);
        vec2 cell = floor(g);
        vec2 f = fract(g) - 0.5;
        vec2 r = hash2(cell + float(layer) * 17.0);
        float angle = r.x * 3.14159;
        vec2 dir = vec2(cos(angle), sin(angle));
        float along = dot(f, dir);
        float across = dot(f, vec2(-dir.y, dir.x)) + (r.y - 0.5) * 0.3;
        float s = (1.0 - smoothstep(0.38, 0.48, abs(along)))
                * (1.0 - smoothstep(0.1, 0.16, abs(across)));
        result = max(result, s);
    }
    return result;
}

void vertex() {
    local_pos = VERTEX;
    local_normal = NORMAL;
}

void fragment() {
    // wrap the shreds around the mound from all three directions
    vec3 blend = abs(local_normal);
    blend /= (blend.x + blend.y + blend.z);
    float s = shreds(local_pos.zy) * blend.x
            + shreds(local_pos.xz) * blend.y
            + shreds(local_pos.xy) * blend.z;
    ALBEDO = mix(gap_color, shred_color, s);
    ROUGHNESS = mix(0.8, 0.35, s); // shreds are a bit wet and shiny
}