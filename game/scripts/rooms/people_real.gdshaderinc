// Scanned weave and real skin (tools/build_real.py), laid on by place: p is where a point was on the first body.
uniform sampler2D cloth_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D cloth_d : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D skin_n : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D skin_d : repeat_enable, filter_linear_mipmap_anisotropic;
// Which two of the three directions a point lies in.
vec2 lies(vec3 p) { vec3 g = abs(cross(dFdx(p), dFdy(p))); return g.z > max(g.x, g.y) ? p.xy : (g.x > g.y ? p.zy : p.xz); }
// A normal picture without a tangent in the mesh.
vec3 woven(vec3 up, vec3 v, vec2 uv, vec3 map, float deep) {
	vec3 a = dFdx(v), b = dFdy(v); vec2 c = dFdx(uv), d = dFdy(uv);
	vec3 bp = cross(b, up), ap = cross(up, a), t = bp * c.x + ap * d.x, o = bp * c.y + ap * d.y;
	float k = inversesqrt(max(max(dot(t, t), dot(o, o)), 1e-14));
	map = map * 2. - 1.; map.z = sqrt(max(0., 1. - dot(map.xy, map.xy)));
	return normalize(t * k * map.x * deep + o * k * map.y * deep + up * map.z);
}
// What real skin has besides its colour: blotches, spots, small veins. 1 is nothing.
vec3 blotched(vec3 p, vec2 at, float much) { vec3 s = texture(skin_d, at * 3.1).rgb * .62 + texture(skin_d, at.yx * 7.3 + p.z).rgb * .38; return mix(vec3(1.), .5 + s, much); }
