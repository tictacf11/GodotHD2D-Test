shader_type canvas_item;

uniform vec4 tint : source_color = vec4(.1, .05, .02, 1.0);
uniform float strength : hint_range(0.0, 1.0) = .5;
uniform float raduis : hint_range(0.0, 1.0) = .5;
uniform float softness : hint_range(0.0, 1.0) = .6;

void fragment() {
	float dist = distance(UV, vec2(.5)) * 1.4142;
	COLOR = vec4(tint.rgb, smoothstep(raduis, raduis + softness, dist) * strength);
}
