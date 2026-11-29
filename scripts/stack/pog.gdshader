// Grey-box pog (GDD §3.4): the +Y cap shows the face colour, the back and rim are grey.
shader_type spatial;

uniform vec4 face_color : source_color = vec4(1.0);
uniform vec4 back_color : source_color = vec4(0.65, 0.65, 0.65, 1.0);
uniform vec4 rim_color : source_color = vec4(0.38, 0.38, 0.38, 1.0);

varying float up;
varying float height;

void vertex() {
	up = NORMAL.y;
	height = VERTEX.y;
}

void fragment() {
	// The rim is two-toned so stacked pogs can be told apart.
	vec3 rim = height > 0.0 ? rim_color.rgb : rim_color.rgb * 0.4;
	ALBEDO = up > 0.5 ? face_color.rgb : (up < -0.5 ? back_color.rgb : rim);
}
