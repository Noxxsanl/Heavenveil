shader_type spatial;
// Xoáy nước của Hà Bá trên mặt đất (actors/enemies/ha_ba/whirl.gd), vẽ trên một PlaneMesh vuông: các vệt
// nước xoắn vào tâm, càng vào trong càng nhanh và dày. Mảng màu cắt bậc cho ra nét pixel.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://shaders/noise.gdshaderinc"

uniform vec4 foam_color : source_color = vec4(0.85, 0.93, 0.88, 0.85);
uniform vec4 body_color : source_color = vec4(0.36, 0.62, 0.62, 0.6);
uniform vec4 deep_color : source_color = vec4(0.14, 0.34, 0.4, 0.5);
uniform float arms = 5.0;
uniform float spin = 1.4;
uniform float twist = 1.5;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float radius = length(p);
	if (radius > 1.0) {
		discard;
	}
	float angle = atan(p.y, p.x) / TAU;
	float phase = angle * arms + log(max(radius, 0.03)) * twist + TIME * spin;
	float band = abs(fract(phase) * 2.0 - 1.0);
	float n = value_noise(vec2(angle * 40.0, radius * 9.0 + TIME * 1.5));
	// Ra ngoài thì vệt mảnh và thưa dần
	float strength = band + n * 0.35 - radius * 0.75;
	if (strength < 0.2) {
		discard;
	}
	vec4 color = strength > 0.78 ? foam_color : (strength > 0.42 ? body_color : deep_color);
	ALBEDO = color.rgb;
	ALPHA = color.a * (1.0 - smoothstep(0.8, 1.0, radius));
}
