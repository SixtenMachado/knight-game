
// NOTE: Shader automatically converted from Godot Engine 4.7.1.stable's FogMaterial.

shader_type fog;
uniform vec3 noise_velocity = vec3(0.005,-10.0,0.5);
uniform float density : hint_range(-0.2, 1, 0.0001) = 1.0;
uniform vec4 albedo : source_color = vec4(1.0);
uniform vec4 emission : source_color = vec4(0, 0, 0, 1);
uniform float emission_mult : hint_range(0, 10, 0.0001) = 1.0;
uniform float emission_crunch : hint_range(0, 1, 0.0001) = 1.0;
uniform sampler3D density_texture: hint_default_white, repeat_enable, filter_nearest;
uniform float zoom = 1.0;
uniform float emission_zoom = 1.0;
uniform float height : hint_range(1, 100, 0.0001) = 1.0;
uniform float brightness_add  : hint_range(-10.0, 10.0) = 0.0;
// Contrast multiplier in RGB space. 1.0 means no change.
uniform float contrast_mult   : hint_range(0.0, 50.0) = 1.0;


vec3 hash(vec3 p) {
	p = vec3(dot(p,vec3(127.1,311.7, 74.7)),
			 dot(p,vec3(269.5,183.3,246.1)),
			 dot(p,vec3(113.5,271.9,124.6)));

	return -1.0 + 2.0 * fract(sin(p) * 43758.5453123);
}

// 3D gradient noise function
float noise(in vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);

	vec3 u = f*f*(3.0-2.0*f);

    return mix( mix( mix( dot( hash( i + vec3(0.0,0.0,0.0) ), f - vec3(0.0,0.0,0.0) ), 
                          dot( hash( i + vec3(1.0,0.0,0.0) ), f - vec3(1.0,0.0,0.0) ), u.x),
                     mix( dot( hash( i + vec3(0.0,1.0,0.0) ), f - vec3(0.0,1.0,0.0) ), 
                          dot( hash( i + vec3(1.0,1.0,0.0) ), f - vec3(1.0,1.0,0.0) ), u.x), u.y),
                mix( mix( dot( hash( i + vec3(0.0,0.0,1.0) ), f - vec3(0.0,0.0,1.0) ), 
                          dot( hash( i + vec3(1.0,0.0,1.0) ), f - vec3(1.0,0.0,1.0) ), u.x),
                     mix( dot( hash( i + vec3(0.0,1.0,1.0) ), f - vec3(0.0,1.0,1.0) ), 
                          dot( hash( i + vec3(1.0,1.0,1.0) ), f - vec3(1.0,1.0,1.0) ), u.x), u.y), u.z );
}

void fog() {
	vec3 base_pos = WORLD_POSITION * vec3(0.1, 0.5, 0.1);
	DENSITY = density;
	vec3 sos = vec3(noise_velocity.x * (0.5 - hash(WORLD_POSITION) / 100.0 ).x,1,1);
	vec3 col = texture(density_texture, UVW * zoom / vec3(1,height,1) + TIME / zoom * noise_velocity * sos).xyz;
	col = (col - 0.5) * contrast_mult + 0.5 + brightness_add;
	DENSITY *= col.r;
    ALBEDO = albedo.rgb;
	
	col = texture(density_texture, UVW * emission_zoom / vec3(1,height,1) + TIME / emission_zoom * noise_velocity * sos).xyz;
	col = (col - 0.5) * contrast_mult + 0.5 + brightness_add;
	
	col = sin((col - 0.5) * (emission_mult) + 0.5) - emission_crunch;
    EMISSION = emission.rgb * col.r * density * emission_mult;
}
