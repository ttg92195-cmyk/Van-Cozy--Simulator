// ==============================================================
// Terrain Cozy Shader — v55 (user ပေးထားသော island terrain shader ကို
// Town 1 world နဲ့ ချိတ်ဆက်အညွှိ) —
// မြေပြင်ကို texture တစ်ခုအစား paint လုပ်သည် — အစိမ်းနှစ်မျိုး drift ·
// နေကြောမြက်ခြောက် patch · တောအောက်မြေ (forest floor) · မြေကြမ်း/ကျောက်
// လမ်း · တောင်စောင်းစောင်း ကျောက်တုံး — paint_map (R=sand · G=road ·
// B=forest · A=dry) က နေရာအတိအကျ ဆုံးဖြတ် · noise က နားရေးကြွေး —
// stencil ပုံစံ မဖြစ်စေ —
//
// ချိတ်ဆက် — van_city.gd _make_terrain_material() — HillMesh +
// InnerGrass + OuterGrass ၃ ခုပေါ် (coplanar နေရာလည်း shader တူ →
// z-fight မြင်မရ) · island_size=600 (paint map ±300m ဖုံး) ·
// water zones Town 1 အပြင် ဖြစ်သဖြင့် height-sand ဖယ် — paint.r သက်သာ —
// Mobile perf — per-pixel texture ×7 သာ · geometry အပြောင်း မရှိ —
// ==============================================================
shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

group_uniforms paint;
uniform sampler2D paint_map : filter_linear, repeat_disable;
uniform float island_size = 600.0;   // paint map ဖုံးခြင်း အကွာအဝေး (±300)

group_uniforms textures;
uniform sampler2D rock_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D path_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D detail_tex : filter_linear_mipmap, repeat_enable;

group_uniforms colors;
uniform vec3 grass_dark : source_color = vec3(0.24, 0.42, 0.11);
uniform vec3 grass_light : source_color = vec3(0.45, 0.63, 0.19);
uniform vec3 grass_dry : source_color = vec3(0.66, 0.66, 0.28);
uniform vec3 forest_floor : source_color = vec3(0.19, 0.28, 0.09);
uniform vec3 sand_dry : source_color = vec3(0.90, 0.82, 0.60);
uniform vec3 sand_wet : source_color = vec3(0.60, 0.53, 0.38);
uniform vec3 road_tint : source_color = vec3(0.92, 0.84, 0.72);
uniform vec3 rock_tint : source_color = vec3(0.80, 0.78, 0.76);

group_uniforms rock;
uniform float rock_slope_lo : hint_range(0.0, 1.0) = 0.14;   // တောင်စောင်း စတင်
uniform float rock_slope_hi : hint_range(0.0, 1.0) = 0.26;   // လုံးဝ ကျောက်

varying vec3 wpos;
varying vec3 wnorm;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnorm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

vec3 triplanar(sampler2D tex, vec3 p, vec3 n, float scale) {
	vec3 w = pow(abs(n), vec3(4.0));
	w /= (w.x + w.y + w.z);
	return texture(tex, p.zy * scale).rgb * w.x
		+ texture(tex, p.xz * scale).rgb * w.y
		+ texture(tex, p.xy * scale).rgb * w.z;
}

void fragment() {
	vec2 uv = (wpos.xz + island_size * 0.5) / island_size;
	vec4 paint = texture(paint_map, uv);
	float macro = texture(noise_tex, wpos.xz / 260.0).r;
	float mid = texture(noise_tex, wpos.xz / 61.0 + vec2(0.37, 0.11)).r;
	float detail = texture(detail_tex, wpos.xz / 5.0).r;
	vec3 n = normalize(wnorm);
	float slope = 1.0 - n.y;

	// မြက် — အစိမ်းနှစ်မျိုး မြေအနှံ့ drift · paint.a နေရာများ နေကြော ခြောက် —
	vec3 col = mix(grass_dark, grass_light,
		smoothstep(0.30, 0.72, macro * 0.7 + mid * 0.3));
	float dry = smoothstep(0.60, 0.80, paint.a + (mid - 0.5) * 0.25) * 0.7;
	col = mix(col, grass_dry, dry);
	// တောအောက်မြေ — hill corner sectors + တောအုပ် cluster (paint.b) —
	col = mix(col, forest_floor,
		smoothstep(0.15, 0.85, paint.b + (mid - 0.5) * 0.3));

	// သြား/မြေကြမ်း — paint.r (gate ဝန်းရံ · dirt path ဝန်းရံ · wall band) —
	float sand = smoothstep(0.25, 0.75, paint.r + (detail - 0.5) * 0.35);
	vec3 sandc = mix(sand_wet, sand_dry, macro);
	sandc *= 0.92 + detail * 0.16;
	col = mix(col, sandc, sand);

	// လမ်း — paint.g · ပတ်ပတ်လမ်းများ ကျောက်ဖျင်း · နားများ မြေကြမ်း
	// ရောပြွန်း ပျောက်ဝင် (dirt path G=0.5 → earth သက်သာ) —
	float road = smoothstep(0.10, 0.70, paint.g + (detail - 0.5) * 0.4);
	vec3 cobbles = texture(path_tex, wpos.xz / 3.2).rgb;
	cobbles = mix(cobbles * road_tint * 1.25, vec3(0.50, 0.42, 0.32), 0.25);
	vec3 earth = vec3(0.47, 0.36, 0.23) * (0.85 + detail * 0.3);
	col = mix(col, mix(earth, cobbles, smoothstep(0.6, 0.95, paint.g)), road);

	// ကျောက် — တောင်စောင်း စောင်းနင်း များပေါ် (hill faces ပေါ် ကျပ်ကျပ်) —
	float rock = smoothstep(rock_slope_lo, rock_slope_hi,
		slope + (macro - 0.5) * 0.14);
	vec3 rockc = triplanar(rock_tex, wpos, n, 1.0 / 9.0) * rock_tint;
	col = mix(col, rockc, rock * (1.0 - road));

	// အလွန်အမင်း အလွန်အမင်း ကွဲပြားမှု — နီးစပ်သော မြေသည် အရောင်တစ်ပြားတည်း မမြင်ရ —
	col *= 0.86 + detail * 0.22 + (mid - 0.5) * 0.10;

	ALBEDO = col;
	ROUGHNESS = mix(0.92, 0.72, rock);
	SPECULAR = 0.18;
}
