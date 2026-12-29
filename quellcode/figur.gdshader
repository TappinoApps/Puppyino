shader_type canvas_item;
// Eine Figur aus mehreren Lagen (Koerper, Kleider, Augen, Mund, Hut, Brille), alles gemeinsam sanft verformt.
// Masse in Bildpunkten der 1024er-Vorlage; die Fuesse stehen bei y = 975.
uniform sampler2D t_base : filter_linear_mipmap; uniform vec4 r_base;
uniform sampler2D t_low : filter_linear_mipmap; uniform vec4 r_low; uniform bool on_low = false;
uniform sampler2D t_top : filter_linear_mipmap; uniform vec4 r_top; uniform bool on_top = false;
uniform sampler2D t_eye : filter_linear_mipmap; uniform vec4 r_eye; uniform bool on_eye = false;
uniform sampler2D t_mouth : filter_linear_mipmap; uniform vec4 r_mouth; uniform bool on_mouth = false;
uniform sampler2D t_hat : filter_linear_mipmap; uniform vec4 r_hat; uniform bool on_hat = false;
uniform sampler2D t_cut : filter_linear_mipmap; uniform vec4 r_cut; uniform bool on_cut = false;
uniform sampler2D t_glass : filter_linear_mipmap; uniform vec4 r_glass; uniform bool on_glass = false;
uniform vec2 hpos; uniform float hrot; uniform vec2 look; uniform float breath;
uniform vec2 ears; uniform float tail; uniform bool lean = false;
uniform vec2 neck; uniform vec2 band; uniform vec4 face;
uniform int kind = 0;          // 0 Baby, 1 Haengeohren, 2 Stehohren
uniform vec4 ear_at; uniform vec2 ear_y; uniform vec2 ear_x;
uniform vec2 tail_at; uniform vec2 tail_x; uniform vec2 tail_y;

vec2 rot(vec2 p, vec2 c, float r) { float s = sin(-r), q = cos(r); p -= c; return c + vec2(q * p.x - s * p.y, s * p.x + q * p.y); }
vec4 pick(sampler2D t, vec4 r, vec2 p) {
	vec2 u = (p - r.xy) / r.zw;
	vec4 c = texture(t, u);
	return (u.x < 0.0 || u.y < 0.0 || u.x > 1.0 || u.y > 1.0) ? vec4(0.0) : c;
}
vec4 over(vec4 d, vec4 s) { float a = s.a + d.a * (1.0 - s.a); return vec4((s.rgb * s.a + d.rgb * d.a * (1.0 - s.a)) / max(a, 1e-4), a); }
vec4 figure(vec2 p, vec2 pe) {
	vec4 c = pick(t_base, r_base, pe);
	if (on_low) c = over(c, pick(t_low, r_low, p));
	if (on_top) c = over(c, pick(t_top, r_top, p));
	if (on_eye) c = over(c, pick(t_eye, r_eye, p));
	if (on_mouth) c = over(c, pick(t_mouth, r_mouth, p));
	if (on_cut) c.a *= 1.0 - pick(t_cut, r_cut, p).a;
	if (on_hat) c = over(c, pick(t_hat, r_hat, p));
	if (on_glass) c = over(c, pick(t_glass, r_glass, p));
	return c;
}
vec2 body_at(vec2 p) { return vec2(512.0 + (p.x - 512.0) * (1.0 + breath * 0.006), 975.0 + (p.y - 975.0) * (1.0 - breath * 0.012)); }
vec2 head_at(vec2 p) {
	p = rot(p - hpos, neck, hrot);
	float f = 1.0 - smoothstep(0.35, 1.0, length((p - face.xy) / face.zw));
	return p - look * f;
}
vec2 ears_at(vec2 p) {
	if (kind == 1) {
		float yy = smoothstep(ear_y.x, ear_y.x + 100.0, p.y) * (1.0 - smoothstep(ear_y.y, ear_y.y + 60.0, p.y));
		p = mix(p, rot(p, ear_at.xy, ears.x), (1.0 - smoothstep(ear_x.x - 100.0, ear_x.x, p.x)) * yy);
		p = mix(p, rot(p, ear_at.zw, ears.y), smoothstep(ear_x.y, ear_x.y + 100.0, p.x) * yy);
	} else if (kind == 2) {
		float yy = 1.0 - smoothstep(ear_y.x, ear_y.y, p.y);
		p = p.x < 512.0 ? mix(p, rot(p, ear_at.xy, ears.x), yy * (1.0 - smoothstep(490.0, 512.0, p.x)))
			: mix(p, rot(p, ear_at.zw, ears.y), yy * smoothstep(512.0, 534.0, p.x));
	}
	return p;
}
vec2 tail_of(vec2 o, vec2 p) {
	if (kind == 0) return p;
	float t = smoothstep(tail_x.x, tail_x.y, o.x) * smoothstep(tail_y.x, tail_y.x + 35.0, o.y) * (1.0 - smoothstep(tail_y.y, tail_y.y + 60.0, o.y));
	return mix(p, rot(o, tail_at, tail), t);
}
void fragment() {
	vec2 o = UV * 1200.0 - vec2(88.0, 130.0);
	vec2 b = body_at(o), h = head_at(o);
	float w = 1.0 - smoothstep(band.x, band.y, o.y - hpos.y);
	if (lean) {
		// Kopf tief ueber dem Napf: der Rumpf bleibt daneben sichtbar.
		vec4 body = figure(b, tail_of(o, b));
		body.a *= smoothstep(band.x - 15.0, band.y - 35.0, o.y);
		vec4 head = figure(h, ears_at(h));
		head.a *= w;
		COLOR = over(body, head);
	} else {
		vec2 p = mix(b, h, w);
		vec2 pe = mix(tail_of(o, b), ears_at(h), w);
		if (kind != 0) pe = mix(pe, rot(o, tail_at, tail), smoothstep(tail_x.x, tail_x.y, o.x) * smoothstep(tail_y.x, tail_y.x + 35.0, o.y) * (1.0 - smoothstep(tail_y.y, tail_y.y + 60.0, o.y)));
		COLOR = figure(p, pe);
	}
}
