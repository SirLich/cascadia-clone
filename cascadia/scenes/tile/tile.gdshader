shader_type canvas_item;
uniform sampler2D in_hex_mask;
uniform sampler2D in_half_mask;
uniform float rotate_index;
const int rot_degrees = 60;

uniform int terrain_a = 0;
uniform int terrain_b = 1;
uniform vec4 colors[5] : source_color;

vec2 imageCenter(sampler2D sampler) {
	ivec2 image_size = textureSize(sampler, 1);
	return vec2(float(image_size.x / 2), float(image_size.y / 2));
}

vec2 rotateUV(vec2 uv, vec2 pivot, float angle)
{
	angle = angle + PI/2.0f;
	mat2 rotation = mat2(vec2(sin(angle), -cos(angle)),
			vec2(cos(angle), sin(angle)));
    
    uv -= pivot;
    uv = uv * rotation;
    uv += pivot;
    return uv;
}

void fragment() {
	vec4 mask = texture(in_hex_mask, UV);
	vec2 rotated_uv = rotateUV(UV, vec2(0.5), float(rotate_index) * TAU / 6.0f);
	vec4 half_mask = texture(in_half_mask, rotated_uv);
	COLOR = mask * colors[terrain_a];
	if (half_mask.a > 0.0f && mask.a > 0.0f) {
		COLOR = colors[terrain_b];
	}
}