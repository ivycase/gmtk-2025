shader_type canvas_item;

uniform vec4 mix_color : source_color;
uniform float mix_amount = 0.0;
uniform bool shaking       = false;
uniform float amplitude    = 1.0;
uniform float noise_scale  = 20.0;
uniform float noise_speed  = 20.0;
uniform int frames : hint_range(1, 10); //Frames of the effect
uniform bool do_override = false;
uniform sampler2D override_texture;

float clock(float time){
	float fframes = float(frames);
	return floor(mod(time * noise_speed, fframes)) / fframes - 0.5;
}

float hash(vec2 p) {
  return fract(sin(dot(p, vec2(127.1,311.7))) * 43758.5453123);
}

float noise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  float a = hash(i + vec2(0.0,0.0));
  float b = hash(i + vec2(1.0,0.0));
  float c = hash(i + vec2(0.0,1.0));
  float d = hash(i + vec2(1.0,1.0));
  vec2 u = f*f*(3.0-2.0*f);
  return mix(a, b, u.x) +
  (c - a) * u.y * (1.0 - u.x) +
  (d - b) * u.x * u.y;
}

void fragment() {
  vec4 tex = texture(TEXTURE, UV);
  if (do_override) {
	tex = texture(override_texture, SCREEN_UV);
  }
	
  if (shaking) {
    vec2 uv = UV;
    vec4 orig = tex;
    if (orig.a <= 0.0) {
      discard;
    }
	
	float c = clock(TIME);

    // Generate two noise values to construct a random direction.
    float nx = noise(uv * noise_scale + vec2(c * noise_speed, 0.0));
    float ny = noise(uv * noise_scale + vec2(0.0, c * noise_speed));
    // Map [0,1] to [-1,1]
    vec2 rand_dir = normalize(vec2(nx * 2.0 - 1.0, ny * 2.0 - 1.0));

    // Use another noise value to determine the jitter amplitude sign.
    float n = noise(uv * noise_scale + c * noise_speed);
    float off = (n * 2.0 - 1.0) * amplitude;

    // Offset along a random direction
    vec2 uv2 = uv + rand_dir * off * TEXTURE_PIXEL_SIZE;
    COLOR = texture(TEXTURE, uv2);
    if (do_override) {
	  uv2 = SCREEN_UV + rand_dir * off * SCREEN_PIXEL_SIZE;
	  COLOR = texture(override_texture, uv2);
    }
	
	COLOR = mix(COLOR, mix_color, mix_amount);
  }
}