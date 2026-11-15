render_mode vertex_lighting, cull_disabled, specular_disabled;

uniform sampler2D input_texture : filter_nearest;

uniform bool black_and_white = true;
uniform vec4 black_color : source_color;
uniform vec4 red_color : source_color;

uniform float emission_mult = 0.0;

uniform vec2 uv_mult = vec2(10,10);
uniform vec2 uv_scroll = vec2(0,0);

group_uniforms Squiggle;
uniform bool squiggle = false;
/**
 * Noise texture scale
 * By default, the noise texture's size in world coordinates is set by its resolution
*/
uniform vec2 scale = vec2(1.0);
uniform float strength = 0.1;
/**
 * Number of squiggle frames per second
*/
uniform float fps = 6.0;
uniform sampler2D noise : filter_linear, repeat_enable;
group_uniforms;

varying vec4 modulate;
varying vec2 noise_uv;

float luma(vec4 color) {
  return dot(color.rgb, vec3(0.299, 0.587, 0.114));
}

void vertex() {
	// Called for every vertex the material is visible on.
	modulate = COLOR;
	if (squiggle){
		// Use world coordinates for scale-independent squiggles, offset by position to keep pattern attached to object
	noise_uv = (vec2(textureSize(noise, 0)) * scale);
	}
	
}
// Use irrational constants for unique squiggles every frame
#define offset_multiplier vec2(PI, E)

void fragment() {
	vec2 squiggle_uv = SCREEN_UV;
	if (squiggle){
		// Called for every pixel the material is visible on.
		vec2 noise_offset = vec2(floor(TIME * fps)) * offset_multiplier;
		float noise_sample = texture(noise, noise_uv + noise_offset).r * 4.0 * PI;
		vec2 direction = vec2(cos(noise_sample), sin(noise_sample));
		squiggle_uv = SCREEN_UV + direction * strength * 0.005;
		}
	
	vec4 adjusted_texture;
	
	if(black_and_white == false){
	adjusted_texture = mix(black_color, red_color, texture(input_texture, squiggle_uv * uv_mult + (uv_scroll * TIME)).x);
	ALBEDO = adjusted_texture.rgb;
	}
	
	if(black_and_white == true){
		float black_lum = luma(black_color);
		float white_lum = luma(red_color);
		ALBEDO = mix(vec4(black_lum), vec4(white_lum), texture(input_texture, squiggle_uv * uv_mult + (uv_scroll * TIME)).x).rgb;
	}
	
	//Use this if squiggle sucks
	//ALBEDO = mix(black_color, red_color, texture(input_texture, UV * uv_mult).x);
	ANISOTROPY = 0.0;
	EMISSION = ALBEDO * emission_mult;