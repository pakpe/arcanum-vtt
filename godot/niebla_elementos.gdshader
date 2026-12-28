shader_type canvas_item;
render_mode unshaded;

uniform sampler2D niebla : filter_nearest, repeat_disable;
uniform vec2 origen;
uniform vec2 medida;

void fragment() {
	vec2 uv = (SCREEN_UV / SCREEN_PIXEL_SIZE - origen) / medida;
	if (any(lessThan(uv,vec2(0.0))) || any(greaterThanEqual(uv,vec2(1.0)))) {
		COLOR.a = 0.0;
	} else {
		COLOR.a *= 1.0 - texture(niebla,uv).a;
	}
}
