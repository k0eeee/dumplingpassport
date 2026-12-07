shader_type spatial;
render_mode diffuse_toon, specular_toon;

uniform vec3 linen_light : source_color = vec3(0.953, 0.929, 0.886); // #F3EDE2
uniform vec3 linen_dark : source_color = vec3(0.867, 0.824, 0.749);  // #DDD2BF
uniform float thread_size = 0.003; // width of one thread in metres
uniform float texture_strength = 0.7; // 0 = plain, 1 = strong weave

varying vec3 local_pos;
varying vec3 local_normal;

float hash(float x) {
    return fract(sin(x * 12.9898) * 43758.5453);
}

float weave(vec2 uv) {
    vec2 g = uv / thread_size;
    float warp = abs(sin(g.x * 3.14159)); // threads going one way
    float weft = abs(sin(g.y * 3.14159)); // threads going the other way
    // alternate which thread is on top, like a real weave
    float over = step(0.5, fract((floor(g.x) + floor(g.y)) * 0.5));
    float w = mix(warp, weft, over);
    // a few thicker, uneven threads ("slubs") – the linen look
    float slub = step(0.85, hash(floor(g.y))) * 0.5 + step(0.88, hash(floor(g.x) + 37.0)) * 0.5;
    return clamp(w * 0.6 + slub * 0.4, 0.0, 1.0);
}

void vertex() {
    local_pos = VERTEX;
    local_normal = NORMAL;
}

void fragment() {
    // wrap the weave around the round bundle from all three directions
    vec3 blend = abs(local_normal);
    blend /= (blend.x + blend.y + blend.z);
    float w = weave(local_pos.zy) * blend.x
            + weave(local_pos.xz) * blend.y
            + weave(local_pos.xy) * blend.z;
    ALBEDO = mix(linen_light, linen_dark, w * texture_strength);
    ROUGHNESS = 1.0;
}