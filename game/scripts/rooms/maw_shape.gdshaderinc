// How the jaw goes, for the skin (people_skin.gdshader) and for what is inside (maw_lining.gdshader). Lengths from the middle of the
// lips on the resting head, +y up, +z out of the face. A jaw turns about its hinge before the ears, and then it slips out of it:
// the same numbers are in maw.gd (HINGE, TURN, SLIP).
const vec3 HINGE = vec3(0.0, .042, -.108);
const float TURN = .56;
const vec3 SLIP = vec3(0.0, -.024, .016);
uniform float maw = 0.0;
vec3 jaw_turn(vec3 r, float w, float open) {
	vec3 h = r - HINGE;
	float a = TURN * open * w, s = sin(a), c = cos(a);
	return HINGE + vec3(h.x, h.y * c - h.z * s, h.z * c + h.y * s) + SLIP * open * w;
}
// 0 stays with the skull, 1 goes with the jaw. Between the lips it changes at once, in the cheeks slowly: there the skin is pulled.
float jaw_weight(vec3 r) {
	// the folds behind the lips go with the lip before them
	if (r.z > -.07 && abs(r.x) < .046 && r.y > -.046 && r.y < .03) r.z = max(r.z, -r.x * r.x * 12.5 + min(0.0, r.y + .01) * (.3 + 22.0 * abs(r.x)));
	vec3 h = r - HINGE;
	float f = atan(-h.y, h.z), k = mix(.034, .40, smoothstep(.010, .062, abs(r.x)));
	return smoothstep(.371 - k, .371 + k, f) * (1.0 - smoothstep(.80, 1.28, f));
}
float slit_wide(float open) { return mix(.008, .034, smoothstep(0.0, .30, open)); }
float slit_high(float open) { return mix(.0005, .0046, smoothstep(0.0, .22, open)); }
float face_at(float x, float y) { return -x * x * 12.0 + min(0.0, y) * .26; }
