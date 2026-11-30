// A pog (GDD §3.4): the +Y cap shows the face texture, the back and rim are grey.
shader_type spatial;

// The cap shows the circle inscribed in the face texture. Where that is transparent, the pog's
// colour shows through, or the outline colour at the very edge (a pixel circle's stair steps).
uniform sampler2D face_texture : source_color, hint_default_transparent, filter_nearest, repeat_disable;
uniform vec4 face_color : source_color = vec4(1.0);
uniform vec4 outline_color : source_color = vec4(0.102, 0.063, 0.125, 1.0);
uniform float radius = 0.2;
uniform vec4 back_color : source_color = vec4(0.65, 0.65, 0.65, 1.0);
uniform vec4 rim_color : source_color = vec4(0.38, 0.38, 0.38, 1.0);

varying float up;
varying float height;
// Position on the cap, 1.0 at its edge.
varying vec2 cap;

void vertex() {
	up = NORMAL.y;
	height = VERTEX.y;
	cap = VERTEX.xz / radius;
}

void fragment() {
	// The rim is two-toned so stacked pogs can be told apart.
	vec3 rim = height > 0.0 ? rim_color.rgb : rim_color.rgb * 0.4;
	vec4 art = texture(face_texture, cap * 0.5 + 0.5);
	vec3 under = length(cap) > 0.9 ? outline_color.rgb : face_color.rgb;
	vec3 face = mix(under, art.rgb, art.a);
	ALBEDO = up > 0.5 ? face : (up < -0.5 ? back_color.rgb : rim);
}
