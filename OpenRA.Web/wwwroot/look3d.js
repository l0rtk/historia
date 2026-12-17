// A trial: the battle itself in 3D. The game runs as always and draws its own menus, names, shots and explosions; this
// canvas lies under it and shows the ground and the units, from the positions HistoriaView3D.cs sends every frame.
// The camera looks from above without perspective, and a cell is exactly as wide and as high as in the flat picture,
// so the mouse points at the same place in both.
import { box, flat, look, round, shape, times, tube } from './landing-scene.js';

const rgb = v => [1, 3, 5].map(i => parseInt(v.slice(i, i + 2), 16) / 255);
const AIR = { ground: rgb('#c8743f'), high: rgb('#e7a468'), water: rgb('#17808f'), road: rgb('#f4d9ae'), sun: rgb('#ffe9c6'), shade: rgb('#8d647c'), foam: rgb('#ffe9cd') };
const SUN = (v => { const l = Math.hypot(...v); return v.map(x => x / l); })([-.62, .62, -.48]);
const LEAN = .72; // how much of a thing's height shows
const PER = 10, HEAD = 8;

const LIGHT = `
uniform highp sampler2DShadow uShadow; uniform mat4 uLight; uniform vec3 uSun, uSunCol, uShade;
float lit(vec3 w, vec3 n) {
	vec3 c = (uLight * vec4(w + n * .05, 1.)).xyz * .5 + .5;
	if (c.x < 0. || c.y < 0. || c.x > 1. || c.y > 1.) return 1.;
	float v = 0.; for (int i = -1; i <= 1; i++) for (int j = -1; j <= 1; j++) v += texture(uShadow, vec3(c.xy + vec2(i, j) * .0006, c.z - .0012));
	return v / 9.;
}
vec3 shine(vec3 base, vec3 n, float l) { return base * (uShade * (.62 + .38 * n.y) + uSunCol * (max(dot(n, uSun), 0.) * l * .9 + .04)); }`;
const VS_LAND = `#version 300 es
precision highp float; in vec2 aP; uniform vec4 uView; out vec2 vP;
void main() { vP = uView.xy + (aP * .5 + .5) * uView.zw; gl_Position = vec4(aP.x, -aP.y, .999, 1); }`;
const FS_LAND = `#version 300 es
precision highp float; in vec2 vP; out vec4 o; ${LIGHT}
uniform sampler2D uLand; uniform vec2 uSize; uniform float uTime; uniform vec3 uLow, uHigh, uWater, uRoad, uFoam;
uniform sampler2D uNoise;
float noise(vec2 p) { return texture(uNoise, p / 256.).r; } // made once: working it out for every pixel was most of the frame
float tall(vec2 p) { float ripple = sin(p.x * 2.1 + p.y * 3.4 + noise(p * .5) * 7.) * .022 * smoothstep(.35, .7, noise(p * .16)); return texture(uLand, p / uSize).r * 1.35 + noise(p * 1.7) * .07 + ripple; }
void main() {
	vec3 m = texture(uLand, vP / uSize).rgb; float e = .16;
	vec3 n = normalize(vec3(tall(vP - vec2(e, 0)) - tall(vP + vec2(e, 0)), 2. * e, tall(vP - vec2(0, e)) - tall(vP + vec2(0, e))));
	vec3 c = mix(uLow, uHigh, smoothstep(.4, 4.2, m.r) * .7 + noise(vP * .28) * .34);
	c *= .95 + .07 * noise(vP * 4.) + .04 * noise(vP * 11.);
	c = mix(c, uRoad, smoothstep(.12, .6, m.b) * (.46 + .16 * noise(vP * 3.)));
	float l = lit(vec3(vP.x, 0, vP.y), vec3(0, 1, 0));
	vec3 col = shine(c, n, l);
	float wet = smoothstep(.35, .62, m.g), shore = smoothstep(.18, .42, m.g) * (1. - smoothstep(.5, .78, m.g + .12 * sin(uTime * .9 + noise(vP * .7) * 6.)));
	vec2 q = vP * 1.3 + uTime * vec2(.22, .13); vec3 wn = normalize(vec3(noise(q) - .5, 3.2, noise(q * 1.1 + 9.) - .5));
	vec3 w = mix(uWater * 1.18, uWater * .74, smoothstep(.5, 1., m.g)) * (.75 + .25 * l) + uSunCol * pow(max(dot(reflect(-uSun, wn), normalize(vec3(0, .8, .6))), 0.), 60.) * .5;
	col = mix(col, w, wet); col = mix(col, uFoam, shore * .75);
	o = vec4(col, 1);
}`;
const VS_THING = `#version 300 es
precision highp float; in vec3 aP, aN; in vec4 aAt; in vec4 aSize; in vec3 aTint; uniform mat4 uVP; out vec3 vW, vN, vTint;
void main() {
	float c = cos(aSize.w), d = sin(aSize.w); vec3 q = aP * aSize.xyz;
	q = vec3(c * q.x + d * q.z, q.y, c * q.z - d * q.x);
	vec3 n = aN / aSize.xyz; float dark = length(aN); n = normalize(n);
	vN = vec3(c * n.x + d * n.z, n.y, c * n.z - d * n.x); vTint = aTint * dark;
	vW = aAt.xyz + q; gl_Position = uVP * vec4(vW, 1.);
}`;
const FS_THING = `#version 300 es
precision highp float; in vec3 vW, vN, vTint; out vec4 o; ${LIGHT}
void main() { vec3 n = normalize(vN); o = vec4(shine(vTint, n, lit(vW, n)) + pow(1. - max(dot(n, normalize(vec3(0, .8, .6))), 0.), 4.) * .06, 1); }`;
const FS_NONE = `#version 300 es
precision highp float; void main() { }`;

// ------------------------------------------------------------ models, forward is +z, about one cell for a tank

const bar = (s, from, to, r, n = 7) => { // a round bar between two points
	const d = to.map((v, i) => v - from[i]), l = Math.hypot(...d), z = d.map(v => v / l), up = Math.abs(z[1]) > .9 ? [1, 0, 0] : [0, 1, 0];
	const cr = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]], x = cr(up, z), xl = Math.hypot(...x), X = x.map(v => v / xl), Y = cr(z, X);
	const at = (p, q) => Array.from({ length: n }, (_, i) => { const a = i / n * Math.PI * 2; return p.map((v, k) => v + (X[k] * Math.cos(a) + Y[k] * Math.sin(a)) * q); });
	return tube(s, [at(from, r), at(to, r)]);
};
const ball = (s, x, y, z, r, flatter = 1, n = 9) => tube(s, Array.from({ length: 6 }, (_, i) => { const a = (i / 5 - .5) * Math.PI; return round(y + Math.sin(a) * r * flatter, Math.max(.004, Math.cos(a) * r), n).map(p => [p[0] + x, p[1], p[2] + z]); }));
const wheel = (s, x, z, r, w) => { const from = s.v.length; const at = X => Array.from({ length: 12 }, (_, i) => { const a = i / 12 * Math.PI * 2; return [X, r + Math.sin(a) * r, z + Math.cos(a) * r]; }); tube(s, [at(x - w / 2), at(x + w / 2)]); s.dark(from, .45); };
const tracks = (s, x, w, l) => { const from = s.v.length, p = [[0, -.72], [.14, -.98], [.36, -.98], [.46, -.8], [.46, .82], [.34, 1], [.15, .98], [0, .72]].map(([y, z]) => [y, z * l]); tube(s, [p.map(q => [x - w, ...q]), p.map(q => [x + w, ...q])]); s.dark(from, .5); };
const slab = (y, w, back, front) => [[-w, y, back], [-w, y, front], [w, y, front], [w, y, back]];

const SHAPES = {
	hull: () => { const s = shape(); tracks(s, -.5, .16, 1.05); tracks(s, .5, .16, 1.05); tube(s, [slab(.2, .38, -.9, .86), slab(.38, .64, -.96, .96), slab(.6, .58, -.82, .5)]); box(s, 0, .6, -.62, .7, .06, .34); box(s, .3, .6, .3, .18, .05, .18); return s; },
	turret: () => { const s = shape(), at = (y, r, z = -.08) => round(y, r, 14, 1.15).map(q => [q[0], q[1], q[2] + z]); tube(s, [at(.6, .36), at(.66, .44), at(.84, .4), at(.92, .28)]); box(s, -.12, .9, -.18, .2, .1, .2, .8); bar(s, [0, .76, .28], [0, .76, .5], .09); bar(s, [0, .76, .5], [0, .79, 1.4], .045); bar(s, [0, .79, 1.4], [0, .795, 1.54], .07); return s; },
	gun: () => { const s = shape(); wheel(s, -.42, 0, .28, .12); wheel(s, .42, 0, .28, .12); box(s, 0, .22, 0, .7, .1, .16); tube(s, [slab(.16, .4, .12, .16), slab(.74, .34, .02, .06)]); bar(s, [0, .42, -.3], [0, .52, .3], .1); bar(s, [0, .5, .2], [0, .68, 1.35], .055); bar(s, [0, .68, 1.35], [0, .7, 1.48], .08); bar(s, [-.06, .24, -.05], [-.3, .05, -1.15], .045); bar(s, [.06, .24, -.05], [.3, .05, -1.15], .045); return s; },
	soldier: () => {
		const s = shape(); let from = 0;
		bar(s, [-.1, 0, -.1], [-.08, .46, 0], .075); bar(s, [.1, 0, .13], [.08, .46, .02], .075); from = s.v.length; s.dark(0, .62);
		tube(s, [[.42, .13], [.6, .16], [.82, .19], [.9, .1]].map(([y, r]) => round(y, r, 9, .72)));
		bar(s, [-.2, .8, 0], [-.14, .62, .24], .055); bar(s, [.2, .8, 0], [.1, .64, .2], .055);
		ball(s, 0, 1.0, .02, .105); from = s.v.length;
		tube(s, [[1.0, .17], [1.04, .155], [1.12, .12], [1.17, .02]].map(([y, r]) => round(y, r, 10, 1.1)));
		const rifle = s.v.length; bar(s, [.16, .56, .02], [-.16, .74, .5], .028, 5); s.dark(rifle, .35);
		return s;
	},
	house: () => { const s = shape(); box(s, 0, 0, 0, .84, .62, .8); box(s, 0, .62, -.37, .84, .08, .06); box(s, 0, .62, .37, .84, .08, .06); box(s, -.39, .62, 0, .06, .08, .8); box(s, .39, .62, 0, .06, .08, .8); let from = s.v.length; box(s, .08, 0, .4, .15, .34, .02); box(s, -.22, .3, .4, .12, .13, .02); s.dark(from, .35); box(s, .18, .62, -.1, .34, .24, .36); return s; },
	palm: () => {
		const s = shape(); let from = 0; bar(s, [0, 0, 0], [.06, .5, 0], .055, 6); bar(s, [.06, .5, 0], [.16, 1, .02], .042, 6);
		return s;
	},
	leaves: () => { const s = shape(); for (let i = 0; i < 8; i++) { const a = i / 8 * Math.PI * 2 + .2, l = .52 + (i % 3) * .06, c = Math.cos(a), d = Math.sin(a), p = (r, w, y) => [.16 + c * r - d * w, 1 + y, .02 + d * r + c * w]; const spine = [[0, 0, .02], [l * .45, .1, .13], [l * .8, .075, .02], [l, 0, -.2]]; for (let k = 0; k < 3; k++) { const [r0, w0, y0] = spine[k], [r1, w1, y1] = spine[k + 1]; for (const e of [1, -1]) { const A = p(r0, 0, y0 + .02), B = p(r0, w0 * e, y0 - .04), C = p(r1, w1 * e, y1 - .04), D = p(r1, 0, y1 + .02); if (e > 0) { s.tri(A, B, C); s.tri(A, C, D); } else { s.tri(A, C, B); s.tri(A, D, C); } } } } return s; },
	pole: () => { const s = shape(); bar(s, [0, 0, 0], [0, 1.9, 0], .035, 6); ball(s, 0, 1.93, 0, .06); tube(s, [round(0, .24, 12), round(.1, .18, 12)]); return s; },
	cloth: () => { const s = shape(), n = 8, at = (i, y, z) => [.03 + i / n * .95, y, Math.sin(i / n * 6.5) * .09 * (i / n) + z]; for (let i = 0; i < n; i++) { s.quad(at(i, 1.25, .012), at(i + 1, 1.25, .012), at(i + 1, 1.85, .012), at(i, 1.85, .012)); s.quad(at(i, 1.85, -.012), at(i + 1, 1.85, -.012), at(i + 1, 1.25, -.012), at(i, 1.25, -.012)); } return s; },
	mine: () => tube(shape(), [round(0, .2, 10), round(.06, .19, 10), round(.08, .08, 10)]),
	plane: () => { const s = shape(), at = (z, r, y = 0) => Array.from({ length: 10 }, (_, i) => { const a = -i / 10 * Math.PI * 2; return [Math.cos(a) * r, y + Math.sin(a) * r, z]; }); tube(s, [at(1, .05), at(.8, .16), at(.2, .19), at(-.9, .06, .05)].reverse()); tube(s, [slab(-.05, 1.35, -.02, .3), slab(.03, 1.3, 0, .26)]); tube(s, [slab(.04, .48, -.95, -.74), slab(.08, .46, -.93, -.76)]); box(s, 0, .06, -.86, .05, .34, .22, .6); bar(s, [-.5, -.04, .1], [-.5, -.04, .5], .09); bar(s, [.5, -.04, .1], [.5, -.04, .5], .09); return s; },
};
const SIDES = [[.88, .92, .97], [.36, .2, .25], [.8, .7, .55]], CLOTH = [[.2, .38, .72], [.33, .12, .16], [.85, .8, .7]];
// Model number from the game: the shapes it is made of, each with its size, and which turn and colour it takes
const MODELS = [null,
	[['soldier', .78]],
	[['gun', .5]],
	[['gun', .62]],
	[['hull', .5], ['turret', .5, 'turret']],
	[['hull', .56], ['turret', .56, 'turret']],
	[['house', 1]], [['palm', 1.25], ['leaves', 1.25]], [['pole', .85], ['cloth', .85]], [['mine', .8]], [['plane', 1.3]]];
const [HOUSE, PALM, FLAG, MINE, PLANE] = [6, 7, 8, 9, 10];

export class Look {
	static async on(canvas, battle) {
		const bin = await (await fetch(`scene/${battle}-map.bin`)).arrayBuffer();
		return new Look(canvas, bin);
	}

	constructor(canvas, bin) {
		const gl = canvas.getContext('webgl2', { alpha: false, antialias: true, powerPreference: 'high-performance' });
		Object.assign(this, { canvas, gl, seen: new Map(), last: 0 });
		const [w, h, per] = new Uint16Array(bin, 0, 3), n = w * h, tall = new Uint16Array(bin, 6, n), rest = new Uint8Array(bin, 6 + n * 2), land = new Float32Array(n * 4);
		for (let i = 0; i < n; i++) { land[i * 4] = tall[i] / 65535 * 24 - 6; land[i * 4 + 1] = rest[i] / 255; land[i * 4 + 2] = rest[n + i] / 255; }
		this.size = [w / per, h / per];
		this.land = gl.createTexture();
		gl.bindTexture(gl.TEXTURE_2D, this.land);
		gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA16F, w, h, 0, gl.RGBA, gl.FLOAT, land);
		this.smooth(gl.LINEAR);
		const grain = new Float32Array(256 * 256).map(() => Math.random());
		this.noise = gl.createTexture();
		gl.bindTexture(gl.TEXTURE_2D, this.noise);
		gl.texImage2D(gl.TEXTURE_2D, 0, gl.R16F, 256, 256, 0, gl.RED, gl.FLOAT, grain);
		this.smooth(gl.LINEAR);
		for (const way of [gl.TEXTURE_WRAP_S, gl.TEXTURE_WRAP_T]) gl.texParameteri(gl.TEXTURE_2D, way, gl.REPEAT);
		this.programs = { land: this.program(VS_LAND, FS_LAND), thing: this.program(VS_THING, FS_THING), shade: this.program(VS_THING, FS_NONE) };
		this.quad = gl.createVertexArray();
		gl.bindVertexArray(this.quad);
		gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
		gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 1, -1, -1, 1, 1, 1]), gl.STATIC_DRAW);
		gl.enableVertexAttribArray(0); gl.vertexAttribPointer(0, 2, gl.FLOAT, false, 0, 0);
		this.shapes = Object.fromEntries(Object.entries(SHAPES).map(([k, make]) => [k, this.shape(new Float32Array(make().v))]));

		this.shadeSize = 2048;
		this.shade = gl.createTexture();
		gl.bindTexture(gl.TEXTURE_2D, this.shade);
		gl.texStorage2D(gl.TEXTURE_2D, 1, gl.DEPTH_COMPONENT24, this.shadeSize, this.shadeSize);
		this.smooth(gl.LINEAR);
		gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_COMPARE_MODE, gl.COMPARE_REF_TO_TEXTURE);
		this.shadeInto = gl.createFramebuffer();
		gl.bindFramebuffer(gl.FRAMEBUFFER, this.shadeInto);
		gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.DEPTH_ATTACHMENT, gl.TEXTURE_2D, this.shade, 0);
		gl.drawBuffers([gl.NONE]);
	}

	smooth(how) { const { gl } = this; for (const [k, v] of [[gl.TEXTURE_MIN_FILTER, how], [gl.TEXTURE_MAG_FILTER, how], [gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE], [gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE]]) gl.texParameteri(gl.TEXTURE_2D, k, v); }

	program(vs, fs) {
		const { gl } = this, p = gl.createProgram();
		for (const [type, text] of [[gl.VERTEX_SHADER, vs], [gl.FRAGMENT_SHADER, fs]]) { const s = gl.createShader(type); gl.shaderSource(s, text); gl.compileShader(s); gl.attachShader(p, s); if (!gl.getShaderParameter(s, gl.COMPILE_STATUS)) throw new Error(gl.getShaderInfoLog(s)); }
		['aP', 'aN', 'aAt', 'aSize', 'aTint'].forEach((a, i) => gl.bindAttribLocation(p, i, a));
		gl.linkProgram(p);
		if (!gl.getProgramParameter(p, gl.LINK_STATUS)) throw new Error(gl.getProgramInfoLog(p));
		const at = {};
		for (let i = 0; i < gl.getProgramParameter(p, gl.ACTIVE_UNIFORMS); i++) { const u = gl.getActiveUniform(p, i); at[u.name] = gl.getUniformLocation(p, u.name); }
		return { p, at };
	}

	shape(data) {
		const { gl } = this, s = { vao: gl.createVertexArray(), many: gl.createBuffer(), count: data.length / 6, list: [] };
		gl.bindVertexArray(s.vao);
		gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer());
		gl.bufferData(gl.ARRAY_BUFFER, data, gl.STATIC_DRAW);
		for (const [i, o] of [[0, 0], [1, 12]]) { gl.enableVertexAttribArray(i); gl.vertexAttribPointer(i, 3, gl.FLOAT, false, 24, o); }
		gl.bindBuffer(gl.ARRAY_BUFFER, s.many);
		for (const [i, n, o] of [[2, 4, 0], [3, 4, 16], [4, 3, 32]]) { gl.enableVertexAttribArray(i); gl.vertexAttribPointer(i, n, gl.FLOAT, false, 44, o); gl.vertexAttribDivisor(i, 1); }
		return s;
	}

	// The game moves its units 25 times a second; between two of its steps they glide
	place(d, count, dt) {
		const soft = 1 - Math.exp(-dt * 13), turn = 1 - Math.exp(-dt * 10), now = this.now = (this.now || 0) + 1, near = (a, b) => a + Math.atan2(Math.sin(b - a), Math.cos(b - a)) * turn;
		for (const s of Object.values(this.shapes)) s.list.length = 0;
		for (let i = 0; i < count; i++) {
			const o = HEAD + i * PER, id = d[o], model = d[o + 1], x = d[o + 2], z = d[o + 3], y = d[o + 4], face = d[o + 5] + Math.PI, aim = d[o + 6] + Math.PI, side = d[o + 7];
			let u = this.seen.get(id);
			if (!u || Math.hypot(u.x - x, u.z - z) > 3) this.seen.set(id, u = { x, y, z, face, aim });
			u.x += (x - u.x) * soft; u.y += (y - u.y) * soft; u.z += (z - u.z) * soft; u.face = near(u.face, face); u.aim = near(u.aim, aim); u.now = now;
			const vary = Math.abs(Math.sin(id * 12.9)) ;
			for (const [name, size, which] of MODELS[model] || []) {
				let w = size, h = size, l = size, t = which === 'turret' ? u.aim : u.face, c = SIDES[side];
				if (model === HOUSE) { w = d[o + 8] * 1.02; l = d[o + 9] * 1.02; h = 1 + vary * .35; t = 0; c = [.93 - vary * .08, .84 - vary * .12, .7 - vary * .12]; }
				if (model === PALM) { w = h = l = size * (.85 + vary * .4); t = vary * 40; c = name === 'leaves' ? [.42, .52, .24] : [.55, .38, .26]; }
				if (model === FLAG) { t = -.25; c = name === 'cloth' ? CLOTH[side] : [.95, .9, .8]; }
				if (model === MINE) c = [.34, .24, .22];
				this.shapes[name].list.push(u.x, u.y * LEAN, u.z, 0, w, h, l, t, ...c);
			}
		}
		if (now % 120 === 0) for (const [id, u] of this.seen) if (u.now < now - 60) this.seen.delete(id);
	}

	draw(d, width, height) {
		const { gl, canvas } = this, time = performance.now() / 1000, dt = Math.min(.1, time - (this.last || time)), [left, top, w, h, count] = d;
		this.last = time;
		if (canvas.width !== width || canvas.height !== height) { canvas.width = width; canvas.height = height; }
		this.place(d, count, dt);

		// Straight from cells to the screen: no perspective, the ground undistorted, height leaning up the picture
		const view = new Float32Array([2 / w, 0, 0, 0, 0, 2 * LEAN / h, -1 / 60, 0, 0, -2 / h, -.6 / 60, 0, -2 * left / w - 1, 1 + 2 * top / h, .6 * (top + h / 2) / 60, 1]);
		const reach = Math.ceil(Math.hypot(w, h) / 2 / 4) * 4 + 2, middle = [left + w / 2, 0, top + h / 2];
		const light = times(flat(reach, 1, 160), look(SUN.map((v, i) => v * 80 + middle[i]), middle));
		// Shadows move with the ground, a whole shadow pixel at a time, or their edges would shimmer
		for (const i of [12, 13]) { const step = 2 / this.shadeSize, at = light[i]; light[i] = Math.round(at / step) * step; }

		for (const s of Object.values(this.shapes)) { gl.bindBuffer(gl.ARRAY_BUFFER, s.many); gl.bufferData(gl.ARRAY_BUFFER, new Float32Array(s.list), gl.DYNAMIC_DRAW); }
		gl.enable(gl.DEPTH_TEST);
		gl.bindFramebuffer(gl.FRAMEBUFFER, this.shadeInto);
		gl.viewport(0, 0, this.shadeSize, this.shadeSize);
		gl.clear(gl.DEPTH_BUFFER_BIT);
		this.things(this.programs.shade, light);
		gl.bindFramebuffer(gl.FRAMEBUFFER, null);
		gl.viewport(0, 0, width, height);
		gl.clear(gl.DEPTH_BUFFER_BIT);

		const common = p => {
			gl.useProgram(p.p);
			gl.uniformMatrix4fv(p.at.uLight, false, light);
			gl.uniform3fv(p.at.uSun, SUN); gl.uniform3fv(p.at.uSunCol, AIR.sun); gl.uniform3fv(p.at.uShade, AIR.shade);
			gl.activeTexture(gl.TEXTURE1); gl.bindTexture(gl.TEXTURE_2D, this.shade); gl.uniform1i(p.at.uShadow, 1);
		};
		const l = this.programs.land;
		common(l);
		gl.activeTexture(gl.TEXTURE0); gl.bindTexture(gl.TEXTURE_2D, this.land); gl.uniform1i(l.at.uLand, 0);
		gl.activeTexture(gl.TEXTURE2); gl.bindTexture(gl.TEXTURE_2D, this.noise); gl.uniform1i(l.at.uNoise, 2);
		gl.uniform4f(l.at.uView, left, top, w, h); gl.uniform2fv(l.at.uSize, this.size); gl.uniform1f(l.at.uTime, time);
		for (const [u, c] of [['uLow', 'ground'], ['uHigh', 'high'], ['uWater', 'water'], ['uRoad', 'road'], ['uFoam', 'foam']]) gl.uniform3fv(l.at[u], AIR[c]);
		gl.bindVertexArray(this.quad);
		gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
		common(this.programs.thing);
		this.things(this.programs.thing, view);
	}

	things(p, view) {
		const { gl } = this;
		gl.useProgram(p.p);
		gl.uniformMatrix4fv(p.at.uVP, false, view);
		for (const s of Object.values(this.shapes)) if (s.list.length) { gl.bindVertexArray(s.vao); gl.drawArraysInstanced(gl.TRIANGLES, 0, s.count, s.list.length / 11); }
	}

	close() { this.gl.getExtension('WEBGL_lose_context')?.loseContext(); }
}
