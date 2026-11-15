shader_type spatial;

render_mode blend_premul_alpha;

#include "universal_shader.gdshaderinc"
	adjusted_texture = mix(black_color, red_color, texture(input_texture, squiggle_uv * uv_mult + (uv_scroll * TIME)).x);
	ALPHA = texture(input_texture, squiggle_uv * uv_mult).a * adjusted_texture.a;
}
