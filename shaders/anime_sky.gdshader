// ==============================================================
// Painted Sky Shader — v55 (user ပေးထားသော sky shader algorithm) —
// zenith→horizon gradient · နေ disc + ကျယ် glow (နေအနိမ့် ပိုပူ) ·
// လေနဲ့ ပြေးသော layered တိမ် (နေဘက် အနား တောက်) · မှောင်ရင် ကြယ် —
//
// ချိတ်ဆက် — day_night.gd keyframe API အတိအကျ ထိန်းထား (uniform
// နာမည်များ မပြောင်း) — back_color_top/bottom = zenith/horizon ·
// cloud_color_bright/dark = lit/shade · sun_color = disc+tint ·
// sun_glow_color.a = glow အား · hor_color_add = မိုးကုန်း အရောင်ထည့် —
// night ကို zenith luminance ကနေ shader ထဲ တွက် (ည → ကြယ် + တိမ်မှိန်) —
// နေ disc threshold = 1.0 − sun_size (day_night ss 0.001..0.004) —
// ညဘက် disc = လ (day_night က LIGHT0_DIRECTION လထောင့် ပြောင်းသုံး) —
// cloud_noise = assets/textures/sky/cloud_noise.png (day_night._ready
// မှာ bind) — cubemap pass (ambient/reflection) မှာ တိမ်/ကြယ် ကျော် —
// radiance ပေါ့ — main.tscn ရဲ့ cloud_hor_tex/cloud_top_tex params က
// shader မှာ မလိုတော့ဘူး (ignored — ဘဲ့ဘဲ့) —
// ==============================================================
shader_type sky;
render_mode use_debanding;

group_uniforms background;
	uniform vec4 back_color_top : source_color = vec4(0.20, 0.42, 0.82, 1.0);   // zenith
	uniform vec4 back_color_bottom : source_color = vec4(0.68, 0.83, 0.95, 1.0); // horizon
	uniform vec3 below_color : source_color = vec3(0.30, 0.42, 0.52);   // မိုးကုန်းအောက်

group_uniforms sun;
	uniform float sun_size : hint_range(0.0, 0.1, 0.0001) = 0.001;   // disc = 1−sun_size
	uniform float sun_softness : hint_range(0.0, 1.0) = 0.25;        // disc နား အပြော
	uniform float sun_glow_size : hint_range(0.0, 0.9) = 0.2;        // glow ကျယ်
	uniform vec3 sun_color : source_color = vec3(1.0, 0.95, 0.85);
	uniform vec4 sun_glow_color : source_color = vec4(1.0, 1.0, 1.0, 0.15);

group_uniforms horizon;
	uniform float hor_height_min : hint_range(0.0, 0.8) = 0.03;
	uniform float hor_height_max : hint_range(0.05, 0.9) = 0.22;
	uniform vec4 hor_color_mix : source_color = vec4(1.0, 1.0, 1.0, 0.0);
	uniform vec4 hor_color_add : source_color = vec4(1.0, 1.0, 1.0, 0.25);

group_uniforms cloud_shape;
	uniform sampler2D cloud_noise : filter_linear_mipmap, repeat_enable;
	uniform float cloud_hor_start : hint_range(0.0, 1.0) = 0.30;   // cover စတင်
	uniform float cloud_hor_end : hint_range(0.0, 1.0) = 0.46;     // cover ပြည့်
	uniform float cloud_top_start : hint_range(0.0, 1.0) = 0.55;   // belly စတင်
	uniform float cloud_top_end : hint_range(0.0, 1.0) = 0.68;
	uniform float clouds_power : hint_range(0.5, 10.0) = 2.2;      // contrast
	uniform float cloud_hor_scale = 1.0;                           // flat-plane uv scale

group_uniforms cloud_colors;
	uniform vec3 cloud_color_bright : source_color = vec3(1.0, 0.98, 0.95);  // lit
	uniform vec3 cloud_color_dark : source_color = vec3(0.62, 0.68, 0.80);   // belly
	uniform vec3 cloud_color_edges_mix : source_color = vec3(1.0, 1.0, 1.0);
	uniform vec3 cloud_color_edges_add : source_color = vec3(1.0, 1.0, 1.0); // rim add
	uniform float cloud_edges : hint_range(0.1, 1.0) = 0.72;

group_uniforms cloud_motion;
	uniform float cloud_time = 0.0;   // day_night.gd တိုးပေး (GLES3 TIME quirk ရှောင်)
	uniform float hor_speed = 0.1;
	uniform float hor_layer0_speed_mult : hint_range(-1.0, 1.0) = 0.05;
	uniform float hor_layer1_speed_mult : hint_range(-1.0, 1.0) = 0.10;
	uniform float top_speed = 0.05;   // drift အားလုံး မြှောက်

float hash(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.1, 0.2, 0.3));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float clouds_f(vec2 uv) {
	float sp = hor_speed * top_speed * 40.0;
	vec2 drift = vec2(cloud_time * sp * (1.0 + hor_layer0_speed_mult),
		cloud_time * sp * 0.375);
	float n = texture(cloud_noise, uv * 0.11 * cloud_hor_scale + drift).r * 0.6;
	n += texture(cloud_noise, uv * 0.31 * cloud_hor_scale - drift * 1.7).r * 0.3;
	n += texture(cloud_noise, uv * 0.93 * cloud_hor_scale + drift * 2.3).r * 0.1;
	return n;
}

void sky() {
	vec3 d = normalize(EYEDIR);
	float up = d.y;
	float t = pow(clamp(up, 0.0, 1.0), 0.45);
	vec3 col = mix(back_color_bottom.rgb, back_color_top.rgb, t);
	col = mix(col, below_color, smoothstep(0.0, -0.25, up));

	// night — zenith luminance ကနေ (ည sky မှောင် → ကြယ်/တိမ်မှိန်) —
	float lum = dot(back_color_top.rgb, vec3(0.3, 0.55, 0.15));
	float night = 1.0 - smoothstep(0.10, 0.28, lum);

	vec3 sun_dir = LIGHT0_DIRECTION;
	float sd = dot(d, sun_dir);
	// နေဘက် မိုးကုန်း glow — နေအနိမ့် ပိုပူ · sun_glow_color.a = အား —
	float low = 1.0 - clamp(sun_dir.y * 2.5, 0.0, 1.0);
	float ga = sun_glow_color.a;
	col += sun_color * pow(max(sd, 0.0),
		mix(64.0, 6.0, clamp(sun_glow_size * 3.0, 0.0, 1.0)))
		* (0.25 + low * 0.6) * ga * 2.2 * (1.0 - night);
	col += sun_color * pow(max(sd, 0.0), 64.0) * 0.6 * ga * (1.0 - night);

	if (!AT_CUBEMAP_PASS) {
		// နေ disc — day_night sun_size (0.001..0.004) · ည = လ disc —
		float disc_thr = 1.0 - sun_size;
		float disc = smoothstep(disc_thr - 0.0002 - sun_softness * 0.0008,
			disc_thr + 0.0002, sd);
		col = mix(col, sun_color * 6.0, disc * mix(1.0, 0.5, night));

		// ကြယ် — hash အချက်အလက် · တောက်ခြင်း · night + up မြင့်မှ —
		if (night > 0.01 && up > 0.0) {
			vec3 cell = floor(d * 240.0);
			float s = hash(cell);
			float star = step(0.9965, s)
				* smoothstep(0.9, 0.2, length(fract(d * 240.0) - 0.5) * 2.0);
			star *= 0.6 + 0.4 * sin(cloud_time * (1.0 + s * 4.0) + s * 40.0);
			col += vec3(star) * night * smoothstep(0.0, 0.25, up);
		}

		// တိမ် — ခေါင်မိုးပေါ် flat layer · နေဘက် အနား တောက် · belly အမှောင် —
		if (up > 0.0) {
			vec2 uv = d.xz / (up + 0.08);
			float c = clouds_f(uv);
			c = pow(c, mix(1.0, 1.8, clamp(clouds_power * 0.25, 0.0, 0.6)));
			float cover = smoothstep(cloud_hor_start, cloud_hor_end, c);
			float thick = smoothstep(cloud_top_start, cloud_top_end, c);
			float toward = clamp(sd * 0.5 + 0.5, 0.0, 1.0);
			vec3 cc = mix(cloud_color_bright, cloud_color_dark, thick * 0.85);
			cc += sun_color * pow(toward, 4.0) * (1.0 - thick) * 0.5
				* (1.0 - night);
			cc += cloud_color_edges_add.rgb * (1.0 - thick) * 0.55;
			cc = mix(cc, cloud_color_edges_mix, smoothstep(cloud_edges, 1.0, cover) * 0.4);
			cc = mix(cc, back_color_bottom.rgb * 0.9,
				1.0 - smoothstep(0.0, 0.35, up));
			cc *= mix(1.0, 0.75, night);
			col = mix(col, cc, cover * smoothstep(0.0, 0.12, up) * 0.95);
		}
	}

	// မိုးကုန်း haze (day_night hor_color_add — နေဝင် လျှောက်ရောင်) —
	float hband = 1.0 - smoothstep(hor_height_min, hor_height_max, up);
	col = mix(col, hor_color_mix.rgb, hor_color_mix.a * hband);
	col += hor_color_add.rgb * hor_color_add.a * hband * (1.0 - night * 0.5);

	COLOR = col;
}
