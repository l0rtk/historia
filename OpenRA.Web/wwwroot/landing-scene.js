// The landing page's battlefields in 3D, in plain WebGL 2. Rivers, roads, houses and trees come from the battle's map
// (tools/historia/make_scene.py), the armies and their front line from its calendar (book/<battle>.json). The golden
// sword of the logo stands in the middle, and its shadow turns as the days go by.
import { BattleMap, still } from './battle-map.js';
export { still };

const rgb = v => [1, 3, 5].map(i => parseInt(v.slice(i, i + 2), 16) / 255);
// The air of each battle: sky from top to horizon, the land low and high, what stands on it, and its light
const AIR = {
	normandy: { top: '#2f6fae', mid: '#86b9d3', low: '#ffe2bd', fog: '#f2dcc0', ground: '#6e9f55', high: '#cfcf78', water: '#3d87a8', road: '#e9d9ad', tree: '#35684a', house: '#fff4e2', house2: '#e3a787', sun: '#fff0cf', shade: '#6486a8', ours: '#ffffff', theirs: '#4a4560', dust: .3 },
	alamein: { top: '#d8502f', mid: '#f48a58', low: '#ffd7a2', fog: '#fcc795', ground: '#e79a5f', high: '#ffd29c', water: '#17919f', road: '#ffdfb4', tree: '#8a7a3c', house: '#fff2de', house2: '#f3c08d', sun: '#fff0cc', shade: '#b0607a', ours: '#ffffff', theirs: '#6a3140', dust: .5 },
	bulge: { top: '#4f58c0', mid: '#979de8', low: '#efe0f4', fog: '#dcd9f5', ground: '#dfe3fa', high: '#ffffff', water: '#7488d8', road: '#b4b9e2', tree: '#3c4a8c', house: '#ffffff', house2: '#d79aa8', sun: '#fff0dc', shade: '#8792e0', ours: '#5b8a5e', theirs: '#45406a', dust: 1 },
	stalingrad: { top: '#7d3a5e', mid: '#d88496', low: '#ffdcc4', fog: '#f0c3b6', ground: '#b88d78', high: '#e6c3a4', water: '#7f9fc4', road: '#ecd0b4', tree: '#6b5a4c', house: '#fbe9de', house2: '#b9788a', sun: '#ffe6cf', shade: '#8d6488', ours: '#ffffff', theirs: '#43313f', dust: .5 },
	kursk: { top: '#1d86ad', mid: '#74c3cf', low: '#fff0b8', fog: '#f3e6ae', ground: '#d8b548', high: '#f6df86', water: '#3f94b4', road: '#f7e7ba', tree: '#3f7a45', house: '#fff6e0', house2: '#d98f6a', sun: '#fff3cc', shade: '#7d8f8e', ours: '#ffffff', theirs: '#4d4538', dust: .4 },
};
for (const a of Object.values(AIR)) for (const k in a) if (typeof a[k] === 'string') a[k] = rgb(a[k]);

const APART = 6, SPEED = 7; // cells between two tanks, and the most they drive in a second
const HALF = 90, FIELD = 76; // cells from the sword to the edge of the land; samples across the front line's grid

const LAND = `
uniform sampler2D uFrom, uTo; uniform float uTurn;
float turned(vec2 p) { return smoothstep(0., 1., clamp(uTurn * 2. - length(p) / 90., 0., 1.)); }
vec4 land(vec2 p) {
	vec2 uv = p / 180. + .5; float k = turned(p);
	vec4 m = mix(texture(uFrom, uv), texture(uTo, uv), k);
	m.r += sin(k * 3.14159) * 2.6;
	return m;
}`;
const LIGHT = `
uniform highp sampler2DShadow uShadow; uniform mat4 uLight; uniform vec3 uSun, uSunCol, uShade, uFog, uEye;
float lit(vec3 w, vec3 n) {
	vec4 s = uLight * vec4(w + n * .25, 1.); vec3 c = s.xyz * .5 + .5;
	if (c.x < 0. || c.y < 0. || c.x > 1. || c.y > 1.) return 1.;
	float v = 0.; for (int i = -1; i <= 1; i++) for (int j = -1; j <= 1; j++) v += texture(uShadow, vec3(c.xy + vec2(i, j) * .0007, c.z - .0012));
	return v / 9.;
}
vec3 shine(vec3 base, vec3 n, float l) {
	float d = max(dot(n, uSun), 0.) * l, sky = n.y * .5 + .5;
	return base * (uShade * (.5 + .35 * sky) + uSunCol * (d * 1.05 + .1));
}
vec4 mist(vec3 c, vec3 w) {
	float r = length(w.xz), a = 1. - smoothstep(60., 87., r + w.y * .4);
	c = mix(c, uFog, smoothstep(26., 84., r) * .85);
	return vec4(c * a, a);
}`;

const VS_LAND = `#version 300 es
precision highp float; in vec2 aP; uniform mat4 uVP; out vec3 vW; ${LAND}
void main() { vec2 p = aP * 90.; vW = vec3(p.x, land(p).r, p.y); gl_Position = uVP * vec4(vW, 1.); }`;
const FS_LAND = `#version 300 es
precision highp float; in vec3 vW; out vec4 o; ${LAND} ${LIGHT}
uniform sampler2D uField; uniform float uFront, uTime; uniform vec3 uLow[2], uHigh[2], uWater[2], uRoad[2], uTheirs;
float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float noise(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3. - 2. * f); return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + 1.), f.x), f.y); }
// A soft cubic blend of the coarse grid, so the front line has no corners
vec2 field(vec2 p) {
	float n = ${FIELD}.; vec2 x = (p / 180. + .5) * n - .5, f = fract(x), i = floor(x);
	vec2 a = f * f, b = a * f, w0 = (1. - f) * (1. - f) * (1. - f) / 6., w1 = (4. - 6. * a + 3. * b) / 6., w3 = b / 6., w2 = 1. - w0 - w1 - w3;
	vec2 g0 = w0 + w1, g1 = w2 + w3, h0 = (i - .5 + w1 / g0) / n, h1 = (i + 1.5 + w3 / g1) / n;
	return (texture(uField, h0).rg * g0.x + texture(uField, vec2(h1.x, h0.y)).rg * g1.x) * g0.y + (texture(uField, vec2(h0.x, h1.y)).rg * g0.x + texture(uField, h1).rg * g1.x) * g1.y;
}
void main() {
	vec2 p = vW.xz; float k = turned(p), e = .55; vec4 m = land(p);
	vec3 n = normalize(vec3(land(p - vec2(e, 0)).r - land(p + vec2(e, 0)).r, 2. * e, land(p - vec2(0, e)).r - land(p + vec2(0, e)).r));
	vec3 c = mix(mix(uLow[0], uLow[1], k), mix(uHigh[0], uHigh[1], k), smoothstep(.6, 6., m.r) * .8 + noise(p * .35) * .22);
	c *= .96 + .08 * noise(p * 2.3);
	c = mix(c, mix(uRoad[0], uRoad[1], k), m.b * .8);
	vec2 f = field(p); float on = uFront * smoothstep(.02, .16, f.y);
	c = mix(c, c * mix(vec3(1), uTheirs, .42), smoothstep(.02, .4, -f.x) * on);
	float l = lit(vW, n);
	vec3 col = shine(c, n, l), eye = normalize(uEye - vW);
	if (m.g > .01) {
		vec2 q = p * .9 + uTime * .25; vec3 wn = normalize(vec3(noise(q) - .5, 7., noise(q + 9.) - .5));
		float fr = pow(1. - max(dot(eye, wn), 0.), 3.);
		vec3 w = mix(mix(uWater[0], uWater[1], k) * (.72 + .28 * l), uFog, .18 + .6 * fr) + uSunCol * pow(max(dot(reflect(-uSun, wn), eye), 0.), 90.) * l * .9;
		col = mix(col, w, m.g);
	}
	float d = abs(f.x) / max(fwidth(f.x), 1e-4);
	col = mix(col, vec3(1), (exp(-d * d / 160.) * .32 + (1. - smoothstep(1.1, 2.4, d)) * .95) * on);
	o = mist(col, vW);
}`;
// Everything that stands on the land: many copies of one shape, each with a place, a size and a turn
const VS_THING = `#version 300 es
precision highp float; in vec3 aP, aN; in vec4 aAt; in vec2 aHow; uniform mat4 uVP; uniform int uWho; uniform sampler2D uField; uniform float uYield; out vec3 vW, vN; out float vMix, vDark; ${LAND}
void main() {
	float k = turned(aAt.xy), s = uWho == 0 ? 1. - k : uWho == 1 ? k : 1., c = cos(aHow.x), d = sin(aHow.x);
	s = s * s * (3. - 2. * s);
	s *= 1. - uYield * smoothstep(.25, .6, texture(uField, aAt.xy / 180. + .5).b);
	vec3 q = aP * vec3(aAt.z, aAt.w, aAt.z) * s; q = vec3(c * q.x + d * q.z, q.y, c * q.z - d * q.x);
	vDark = length(aN);
	vN = vec3(c * aN.x + d * aN.z, aN.y, c * aN.z - d * aN.x); vMix = aHow.y;
	if (uWho == 2) { q.xy = mat2(.9925, .1219, -.1219, .9925) * q.xy; vN.xy = mat2(.9925, .1219, -.1219, .9925) * vN.xy; }
	vW = vec3(aAt.x, uWho == 2 ? 0. : land(aAt.xy).r, aAt.y) + q;
	gl_Position = s < .02 ? vec4(2, 2, 2, 1) : uVP * vec4(vW, 1.);
}`;
const FS_THING = `#version 300 es
precision highp float; in vec3 vW, vN; in float vMix, vDark; out vec4 o; uniform vec3 uA, uB, uTop; uniform float uGold; ${LIGHT}
void main() {
	vec3 n = normalize(vN), c = mix(uA, uB, vMix) * vDark, eye = normalize(uEye - vW); float l = lit(vW, n);
	if (uGold < .5) { o = mist(shine(c, n, l), vW); return; }
	c *= 1.12;
	vec3 r = reflect(-eye, n), sky = mix(uTop * .55, uFog, smoothstep(-.5, .25, r.y)) * (.62 + .75 * smoothstep(-.1, .75, r.x));
	sky = mix(sky, vec3(dot(sky, vec3(.4))), .45);
	c = c * (sky * 1.25 + .2) + c * uSunCol * max(dot(n, uSun), 0.) * l * .75 + uSunCol * pow(max(dot(r, uSun), 0.), 18.) * l * .7 + pow(1. - max(dot(n, eye), 0.), 4.) * uFog * .35;
	o = vec4(c, 1);
}`;
const FS_NONE = `#version 300 es
precision highp float; out vec4 o; void main() { o = vec4(1); }`;
const VS_DUST = `#version 300 es
precision highp float; in vec3 aP; uniform mat4 uVP; uniform float uTime, uSize; out float vA;
void main() { vec3 p = aP; p.y = mod(p.y - uTime * (.5 + fract(p.x * 7.) * .7), 34.); p.x += sin(uTime * .3 + p.z) * 2.; p.xz = mod(p.xz + uTime * .6 + 45., 90.) - 45.;
	gl_Position = uVP * vec4(p, 1); gl_PointSize = uSize * (1. + fract(p.z * 3.)) / gl_Position.w; vA = smoothstep(0., 5., p.y) * smoothstep(34., 26., p.y); }`;
const FS_DUST = `#version 300 es
precision highp float; in float vA; out vec4 o; uniform float uA; void main() { float a = smoothstep(.5, .1, length(gl_PointCoord - .5)) * vA * uA; o = vec4(a); }`;

// ------------------------------------------------------------ shapes: lists of flat triangles with their normals

const shape = () => ({ v: [], tri(a, b, c) {
	const u = b.map((x, i) => x - a[i]), w = c.map((x, i) => x - a[i]), n = [u[1] * w[2] - u[2] * w[1], u[2] * w[0] - u[0] * w[2], u[0] * w[1] - u[1] * w[0]], l = Math.hypot(...n) || 1;
	for (const p of [a, b, c]) this.v.push(...p, ...n.map(x => x / l));
}, dark(from, by) { for (let i = from; i < this.v.length; i += 6) for (let k = 3; k < 6; k++) this.v[i + k] *= by; }, quad(a, b, c, d) { this.tri(a, b, c); this.tri(a, c, d); return this; } });

// A bar through rings of corners, closed at both ends
function tube(s, rings) {
	for (let r = 0; r + 1 < rings.length; r++) for (let i = 0, n = rings[r].length; i < n; i++) s.quad(rings[r][i], rings[r][(i + 1) % n], rings[r + 1][(i + 1) % n], rings[r + 1][i]);
	const a = rings[0], b = rings.at(-1);
	for (let i = 1; i + 1 < a.length; i++) { s.tri(a[0], a[i + 1], a[i]); s.tri(b[0], b[i], b[i + 1]); }
	return s;
}
const ring = (y, x, z) => [[-x, y, -z], [-x, y, z], [x, y, z], [x, y, -z]];
const box = (s, x, y, z, w, h, d, taper = 1) => tube(s, [ring(y, w / 2, d / 2), ring(y + h, w / 2 * taper, d / 2 * taper)].map(r => r.map(p => [p[0] + x, p[1], p[2] + z])));
const round = (y, r, n = 10, q = 1) => Array.from({ length: n }, (_, i) => { const a = -i / n * Math.PI * 2; return [Math.cos(a) * r, y, Math.sin(a) * r * q]; });

const SHAPES = {
	block: () => box(shape(), 0, -1, 0, 1.15, 2, 1.15),
	house: () => { const s = box(shape(), 0, -.5, 0, 1.2, 1.1, .95); return tube(s, [ring(.6, .72, .6), [[-.72, 1.15, -.01], [-.72, 1.15, .01], [.72, 1.15, .01], [.72, 1.15, -.01]]]); },
	tree: () => { const s = shape(); tube(s, [round(-.2, .12, 5), round(.5, .12, 5)]); tube(s, [round(.35, .78, 7), round(2.5, .02, 7)]); return s; },
	// A tank that reads from far away: dark tracks, a sloped hull, a round turret and one long gun
	tank: () => {
		const s = shape(), side = (x, w) => { const at = (y, z) => [[x - w, y, z], [x + w, y, z]], p = [[0, -.95], [.18, -1.3], [.46, -1.3], [.6, -1.05], [.6, 1.1], [.44, 1.36], [.2, 1.3], [0, .95]].map(q => at(...q)); tube(s, [p.map(q => q[0]), p.map(q => q[1])]); };
		side(-.66, .2); side(.66, .2);
		s.dark(0, .5);
		const hull = (y, w, back, front) => [[-w, y, back], [-w, y, front], [w, y, front], [w, y, back]], from = s.v.length;
		tube(s, [hull(.26, .5, -1.15, 1.1), hull(.5, .84, -1.22, 1.22), hull(.8, .74, -1.02, .72)]);
		const ringAt = (y, r, z = -.18) => round(y, r, 12, 1.12).map(q => [q[0], q[1], q[2] + z]);
		tube(s, [ringAt(.8, .5), ringAt(.88, .58), ringAt(1.1, .52), ringAt(1.22, .34)]);
		const gun = (z, r) => Array.from({ length: 8 }, (_, i) => { const a = i / 8 * Math.PI * 2; return [Math.cos(a) * r, .99 + Math.sin(a) * r, z]; });
		tube(s, [gun(.3, .13), gun(.5, .075), gun(1.85, .06), gun(1.86, .1), gun(2.05, .1)]);
		return s;
	},
	ship: () => {
		const s = shape(), deck = (y, w, l) => [[-w, y, -l], [-w, y, l * .45], [0, y, l], [w, y, l * .45], [w, y, -l]];
		tube(s, [deck(-.5, .5, 2.500), deck(.62, .78, 3)]);
		box(s, 0, .62, -.5, .95, .6, 1.700); box(s, 0, 1.2, -.1, .7, .5, .7); box(s, 0, 1.2, -.95, .34, .8, .34);
		return s;
	},
	// The sword of the logo, 31 cells tall, its point in the ground: a blade with a ridge, a guard with pointed ends
	sword: () => {
		const s = shape(), blade = (y, w, d) => [[-w, y, 0], [0, y, d], [w, y, 0], [0, y, -d]];
		tube(s, [blade(-2.5, .02, .02), blade(4.5, 1, .42), blade(19, 1.32, .5)]);
		const guard = (y, k) => [[-6.6, y, 0], [-5.9, y, .62 * k], [5.9, y, .62 * k], [6.6, y, 0], [5.9, y, -.62 * k], [-5.9, y, -.62 * k]];
		tube(s, [guard(18.8, .7), guard(19.05, 1), guard(19.85, 1), guard(20.1, .7)]);
		tube(s, [[20, .5], [20.6, .62], [21.2, .5], [23.2, .6], [25.4, .46]].map(([y, r]) => round(y, r, 14)));
		tube(s, Array.from({ length: 11 }, (_, i) => { const a = (i / 10 - .5) * Math.PI; return round(26.4 + Math.sin(a) * 1.15, Math.max(.02, Math.cos(a) * 1.15), 18); }));
		return s;
	},
};

// ------------------------------------------------------------ small matrices, column by column

const times = (a, b) => { const o = new Float32Array(16); for (let i = 0; i < 4; i++) for (let j = 0; j < 4; j++) for (let k = 0; k < 4; k++) o[i * 4 + j] += a[k * 4 + j] * b[i * 4 + k]; return o; };
const unit = v => { const l = Math.hypot(...v); return v.map(x => x / l); };
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
function look(eye, at) {
	const z = unit(eye.map((x, i) => x - at[i])), x = unit(cross([0, 1, 0], z)), y = cross(z, x);
	return new Float32Array([x[0], y[0], z[0], 0, x[1], y[1], z[1], 0, x[2], y[2], z[2], 0, -dot(x, eye), -dot(y, eye), -dot(z, eye), 1]);
}
const lens = (fov, aspect, near, far) => { const f = 1 / Math.tan(fov / 2); return new Float32Array([f / aspect, 0, 0, 0, 0, f, 0, 0, 0, 0, (far + near) / (near - far), -1, 0, 0, 2 * far * near / (near - far), 0]); };
const flat = (r, near, far) => new Float32Array([1 / r, 0, 0, 0, 0, 1 / r, 0, 0, 0, 0, -2 / (far - near), 0, 0, 0, -(far + near) / (far - near), 1]);
const mix = (a, b, k) => a.map((x, i) => x + (b[i] - x) * k);
const css = c => `rgb(${c.map(v => Math.round(v * 255)).join(' ')})`;

export class Scene {
	static on(canvas) {
		const gl = canvas.getContext('webgl2', { alpha: true, premultipliedAlpha: true, antialias: true, powerPreference: 'high-performance' });
		return gl && new Scene(canvas, gl);
	}

	constructor(canvas, gl) {
		Object.assign(this, { canvas, gl, battles: {}, sharp: Math.min(devicePixelRatio || 1, 1.75), yaw: 0, turnBy: 0, leanX: 0, leanY: 0, toX: 0, toY: 0, slow: 0, frames: 0 });
		gl.getExtension('EXT_color_buffer_float');
		const thing = VS_THING, names = { land: [VS_LAND, FS_LAND], landShadow: [VS_LAND, FS_NONE], thing: [thing, FS_THING], thingShadow: [thing, FS_NONE], dust: [VS_DUST, FS_DUST] };
		this.programs = Object.fromEntries(Object.entries(names).map(([k, v]) => [k, this.program(...v)]));
		this.shapes = Object.fromEntries(Object.entries(SHAPES).map(([k, make]) => { const v = new Float32Array(make().v); return [k, { buffer: this.buffer(v), count: v.length / 6 }]; }));

		const n = 200, grid = new Float32Array((n + 1) ** 2 * 2), index = new Uint32Array(n * n * 6);
		for (let j = 0, i = 0; j <= n; j++) for (let k = 0; k <= n; k++) { grid[i++] = k / n * 2 - 1; grid[i++] = j / n * 2 - 1; }
		for (let j = 0, i = 0; j < n; j++) for (let k = 0; k < n; k++) { const a = j * (n + 1) + k, b = a + n + 1; index.set([a, b, a + 1, a + 1, b, b + 1], i); i += 6; }
		this.ground = { vao: gl.createVertexArray(), count: index.length };
		gl.bindVertexArray(this.ground.vao);
		this.buffer(grid);
		gl.enableVertexAttribArray(0); gl.vertexAttribPointer(0, 2, gl.FLOAT, false, 0, 0);
		gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, gl.createBuffer());
		gl.bufferData(gl.ELEMENT_ARRAY_BUFFER, index, gl.STATIC_DRAW);

		this.dust = { vao: gl.createVertexArray(), count: 260 };
		gl.bindVertexArray(this.dust.vao);
		this.buffer(Float32Array.from({ length: 260 * 3 }, (_, i) => i % 3 === 1 ? Math.random() * 34 : Math.random() * 90));
		gl.enableVertexAttribArray(0); gl.vertexAttribPointer(0, 3, gl.FLOAT, false, 0, 0);
		gl.bindVertexArray(null);

		this.sword = this.copies('sword', new Float32Array([0, 0, 1, 1, 0, 0]));
		this.shade = gl.createTexture();
		this.shadeSize = 2048;
		gl.bindTexture(gl.TEXTURE_2D, this.shade);
		gl.texStorage2D(gl.TEXTURE_2D, 1, gl.DEPTH_COMPONENT24, this.shadeSize, this.shadeSize);
		for (const [k, v] of [[gl.TEXTURE_MIN_FILTER, gl.LINEAR], [gl.TEXTURE_MAG_FILTER, gl.LINEAR], [gl.TEXTURE_COMPARE_MODE, gl.COMPARE_REF_TO_TEXTURE], [gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE], [gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE]]) gl.texParameteri(gl.TEXTURE_2D, k, v);
		this.shadeInto = gl.createFramebuffer();
		gl.bindFramebuffer(gl.FRAMEBUFFER, this.shadeInto);
		gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.DEPTH_ATTACHMENT, gl.TEXTURE_2D, this.shade, 0);
		gl.drawBuffers([gl.NONE]);
		gl.bindFramebuffer(gl.FRAMEBUFFER, null);

		this.fieldMap = this.texture(gl.RGBA16F, gl.RGBA, FIELD, new Float32Array(FIELD * FIELD * 4));
		gl.enable(gl.DEPTH_TEST);
		this.size();
	}

	buffer(data) { const { gl } = this, b = gl.createBuffer(); gl.bindBuffer(gl.ARRAY_BUFFER, b); gl.bufferData(gl.ARRAY_BUFFER, data, gl.STATIC_DRAW); return b; }

	texture(inside, format, n, data) {
		const { gl } = this, t = gl.createTexture();
		gl.bindTexture(gl.TEXTURE_2D, t);
		gl.texImage2D(gl.TEXTURE_2D, 0, inside, n, n, 0, format, gl.FLOAT, data);
		for (const [k, v] of [[gl.TEXTURE_MIN_FILTER, gl.LINEAR], [gl.TEXTURE_MAG_FILTER, gl.LINEAR], [gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE], [gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE]]) gl.texParameteri(gl.TEXTURE_2D, k, v);
		return t;
	}

	program(vs, fs) {
		const { gl } = this, p = gl.createProgram();
		for (const [type, text] of [[gl.VERTEX_SHADER, vs], [gl.FRAGMENT_SHADER, fs]]) { const s = gl.createShader(type); gl.shaderSource(s, text); gl.compileShader(s); gl.attachShader(p, s); if (!gl.getShaderParameter(s, gl.COMPILE_STATUS)) throw new Error(gl.getShaderInfoLog(s)); }
		['aP', 'aN', 'aAt', 'aHow'].forEach((a, i) => gl.bindAttribLocation(p, i, a));
		gl.linkProgram(p);
		if (!gl.getProgramParameter(p, gl.LINK_STATUS)) throw new Error(gl.getProgramInfoLog(p));
		const at = {};
		for (let i = 0; i < gl.getProgramParameter(p, gl.ACTIVE_UNIFORMS); i++) { const u = gl.getActiveUniform(p, i); at[u.name.replace('[0]', '')] = gl.getUniformLocation(p, u.name); }
		return { p, at };
	}

	// Many copies of a shape: for each x, z, width, height, turn, and which of two colours
	copies(name, data) {
		const { gl } = this, c = { vao: gl.createVertexArray(), shape: this.shapes[name], buffer: gl.createBuffer(), count: data.length / 6 };
		gl.bindVertexArray(c.vao);
		gl.bindBuffer(gl.ARRAY_BUFFER, c.shape.buffer);
		for (const [i, o] of [[0, 0], [1, 12]]) { gl.enableVertexAttribArray(i); gl.vertexAttribPointer(i, 3, gl.FLOAT, false, 24, o); }
		gl.bindBuffer(gl.ARRAY_BUFFER, c.buffer);
		gl.bufferData(gl.ARRAY_BUFFER, data, gl.DYNAMIC_DRAW);
		for (const [i, n, o] of [[2, 4, 0], [3, 2, 16]]) { gl.enableVertexAttribArray(i); gl.vertexAttribPointer(i, n, gl.FLOAT, false, 24, o); gl.vertexAttribDivisor(i, 1); }
		gl.bindVertexArray(null);
		return c;
	}

	refill(c, data) { const { gl } = this; c.count = data.length / 6; gl.bindBuffer(gl.ARRAY_BUFFER, c.buffer); gl.bufferData(gl.ARRAY_BUFFER, data, gl.DYNAMIC_DRAW); }

	battle(key) { return this.battles[key]?.book; }

	async load(key) {
		const [bin, scene, written] = await Promise.all([fetch(`scene/${key}.bin`).then(r => r.arrayBuffer()), fetch(`scene/${key}.json`).then(r => r.json()), key === 'normandy' ? null : fetch(`book/${key}.json`).then(r => r.json())]);
		if (this.closed) return;
		const { gl } = this, book = written || scene.book, n = scene.size, tall = new Uint16Array(bin, 0, n * n), rest = new Uint8Array(bin, n * n * 2), land = new Float32Array(n * n * 4);
		for (let i = 0; i < n * n; i++) { land[i * 4] = tall[i] / 65535 * scene.top - scene.top / 4; land[i * 4 + 1] = rest[i] / 255; land[i * 4 + 2] = rest[n * n + i] / 255; }
		const pick = (kind, make) => this.copies(kind, new Float32Array(scene.things.filter(x => x[3] === ['block', 'house', 'tree', 'ship'].indexOf(kind)).flatMap(make)));
		const chance = x => { const s = Math.sin(x[0] * 12.9 + x[1] * 78.2) * 43758; return s - Math.floor(s); };
		this.battles[key] = {
			book, focus: scene.focus, air: AIR[key], land: this.texture(gl.RGBA16F, gl.RGBA, n, land),
			armies: new BattleMap({ book, colours: [] }, 'en'),
			blocks: pick('block', x => [x[0], x[1], x[2] > 4 ? 1.7 : 1.1, x[2] > 4 ? 2.1 : x[2] * .78, 0, chance(x) * .7]),
			houses: pick('house', x => [x[0], x[1], x[2] * 1.15, x[2], Math.round(chance(x) * 4) * Math.PI / 2, chance(x)]),
			trees: pick('tree', x => key === 'alamein' ? [x[0], x[1], x[2] * .75, x[2] * .26, chance(x) * 6, chance(x) * .3] : [x[0], x[1], x[2] * .62, x[2] * .66, chance(x) * 6, chance(x) * .25]),
			ships: pick('ship', x => [x[0], x[1], x[2], x[2], Math.PI * (.94 + chance(x) * .12), 0]),
			tanks: this.copies('tank', new Float32Array(6)), figures: new Map(), homes: scene.things.filter(x => x[3] < 2),
			room: this.free(scene.things.filter(x => x[3] < 2), (x, z) => { const at = v => Math.max(0, Math.min(n - 1, Math.round((v + HALF) / (2 * HALF) * n))); return land[(at(z) * n + at(x)) * 4 + 1] > .3; }),
		};
	}

	// Where a tank may stand: not in a house, in water or at the sword. For every cell, the nearest free one.
	free(homes, wet) {
		const n = HALF * 2, shut = new Uint8Array(n * n), near = new Int32Array(n * n), at = (x, z) => z * n + x;
		for (let z = 0; z < n; z++) for (let x = 0; x < n; x++) if (wet(x - HALF + .5, z - HALF + .5) || Math.hypot(x - HALF, z - HALF) < 5) shut[at(x, z)] = 1;
		for (const h of homes) for (let z = -3; z <= 3; z++) for (let x = -3; x <= 3; x++) {
			const X = Math.floor(h[0] + HALF) + x, Z = Math.floor(h[1] + HALF) + z;
			if (X >= 0 && Z >= 0 && X < n && Z < n && Math.hypot(X + .5 - HALF - h[0], Z + .5 - HALF - h[1]) < 2.500) shut[at(X, Z)] = 1;
		}
		for (let z = 0; z < n; z++) for (let x = 0; x < n; x++) {
			let best = shut[at(x, z)] ? 1e9 : 0;
			near[at(x, z)] = best ? -1 : at(x, z);
			for (let r = 1; best && r < 14 && r * r < best; r++) for (let j = -r; j <= r; j++) for (let i = -r; i <= r; i += Math.abs(j) === r ? 1 : 2 * r) {
				const X = x + i, Z = z + j, d = i * i + j * j;
				if (d < best && X >= 0 && Z >= 0 && X < n && Z < n && !shut[at(X, Z)]) { best = d; near[at(x, z)] = at(X, Z); }
			}
		}
		const cell = (x, z) => at(Math.max(0, Math.min(n - 1, Math.floor(x + HALF))), Math.max(0, Math.min(n - 1, Math.floor(z + HALF))));
		return { shut: (x, z) => shut[cell(x, z)] === 1, spot: (x, z) => { const c = near[cell(x, z)]; return c === cell(x, z) ? [x, z] : c < 0 ? null : [c % n - HALF + .5, Math.floor(c / n) - HALF + .5]; } };
	}

	// The armies on a day. The front line is worked out from all units; what is drawn is one to three tanks for each
	// army group, standing in line. Each drives to the nearest free spot at a limited speed. Where two would meet, or
	// one would cross a house, it fades out and comes back when there is room.
	march(b, part, dt) {
		const { book, focus, armies, figures, room } = b, from = Math.max(0, book.chapters[0].from), day = from + part * (book.last - from), soft = 1 - Math.exp(-dt * 3);
		b.units = armies.unitsOn(day);
		for (const f of figures.values()) f.here = false;
		book.groups.forEach((g, i) => {
			const p = !g.ships && armies.where(g.keys, day), strong = p ? g.count * p[4] : 0;
			if (strong < 1.500) return;
			const long = Math.hypot(p[2] - p[0], p[3] - p[1]), many = Math.max(1, Math.min(3, Math.round(strong / 5), 1 + Math.floor(long / APART)));
			for (let k = 0; k < many; k++) {
				const at = many > 1 ? k / (many - 1) : .5, spot = room.spot(p[0] + (p[2] - p[0]) * at + 1 - focus[0], p[1] + (p[3] - p[1]) * at + 1 - focus[1]), id = i * 4 + k;
				if (!spot || Math.hypot(...spot) > 78) continue;
				let f = figures.get(id);
				if (!f) figures.set(id, f = { x: spot[0], z: spot[1], speed: 0, size: 0, turn: null, side: g.side, seen: false });
				Object.assign(f, { here: true, to: spot });
			}
		});
		const list = [], shown = [];
		for (const [id, f] of figures) {
			if (!f.here && f.size < .02) { figures.delete(id); continue; }
			const dx = f.to[0] - f.x, dz = f.to[1] - f.z, d = Math.hypot(dx, dz);
			f.speed += (Math.min(SPEED, d * 1.2) - f.speed) * soft;
			const step = Math.min(d, f.speed * dt);
			if (d > .01) { f.x += dx / d * step; f.z += dz / d * step; }
			f.seen = f.here && !room.shut(f.x, f.z) && !shown.some(o => Math.hypot(o.x - f.x, o.z - f.z) < (f.seen ? APART * .8 : APART));
			if (f.seen) shown.push(f);
			f.size += ((f.seen ? 1 : 0) - f.size) * (1 - Math.exp(-dt * (f.seen ? 3 : 7)));
			const g = this.slope(f.x, f.z), to = Math.atan2(g[0], g[1]) + (f.side ? 0 : Math.PI);
			const by = f.turn === null ? 0 : Math.atan2(Math.sin(to - f.turn), Math.cos(to - f.turn));
			f.turn = f.turn === null ? to : f.turn + Math.max(-.8 * dt, Math.min(.8 * dt, by * dt));
			if (f.size > .02) list.push(f.x, f.z, 1.35 * f.size, 1.35 * f.size, f.turn, f.side);
		}
		this.refill(b.tanks, new Float32Array(list));
	}

	slope(x, z) {
		const f = this.shown;
		if (!f) return [0, 1];
		const at = (i, j) => f[(Math.max(0, Math.min(FIELD - 1, j)) * FIELD + Math.max(0, Math.min(FIELD - 1, i))) * 2], i = Math.round((x / 180 + .5) * FIELD - .5), j = Math.round((z / 180 + .5) * FIELD - .5);
		return [at(i + 5, j) - at(i - 5, j), at(i, j + 5) - at(i, j - 5) + 1e-6];
	}

	// Who holds the ground, a few rows each frame; what is shown glides from one finished grid to the next
	ground4(b) {
		if (this.fieldOf !== b) Object.assign(this, { fieldOf: b, row: 0, before: null, after: null, work: new Float32Array(FIELD * FIELD * 2), glide: 0 });
		const { book, focus } = b, reach = book.reach ** 2, sharp = book.sharpness > 1, rows = this.after ? FIELD / 4 : FIELD;
		if (this.row === 0) this.seen = b.units;
		for (let end = this.row + rows; this.row < end; this.row++) for (let i = 0; i < FIELD; i++) {
			const x = ((i + .5) / FIELD - .5) * 180 + focus[0], y = ((this.row + .5) / FIELD - .5) * 180 + focus[1];
			let sum = 0, all = 0;
			for (const u of this.seen) { const far = ((u[0] - x) ** 2 + (u[1] - y) ** 2) / reach, pull = 1 / (1 + (sharp ? far * far : far)); all += pull; sum += u[2] ? -pull : pull; }
			const at = (this.row * FIELD + i) * 2;
			this.work[at] = sum / (all + .02); this.work[at + 1] = all;
		}
		this.glide = Math.min(1, this.glide + .25);
		if (this.row >= FIELD) { this.row = 0; this.before = this.after || this.work; this.after = this.work; this.work = new Float32Array(this.work.length); this.glide = 0; }
		this.shown = this.before.map((v, i) => v + (this.after[i] - v) * this.glide);
		const { gl } = this;
		gl.bindTexture(gl.TEXTURE_2D, this.fieldMap);
		const map = this.map ||= new Float32Array(FIELD * FIELD * 4);
		for (let i = 0; i < FIELD * FIELD; i++) { map[i * 4] = this.shown[i * 2]; map[i * 4 + 1] = this.shown[i * 2 + 1]; map[i * 4 + 2] = 0; }
		for (const f of b.figures.values()) {
			const x = (f.x / 180 + .5) * FIELD - .5, z = (f.z / 180 + .5) * FIELD - .5;
			for (let j = Math.floor(z) - 1; j <= z + 2; j++) for (let i = Math.floor(x) - 1; i <= x + 2; i++) if (i >= 0 && j >= 0 && i < FIELD && j < FIELD) { const at = (j * FIELD + i) * 4 + 2; map[at] = Math.max(map[at], f.size * Math.max(0, 1 - Math.hypot(i - x, j - z) * .42)); }
		}
		gl.texSubImage2D(gl.TEXTURE_2D, 0, 0, 0, FIELD, FIELD, gl.RGBA, gl.FLOAT, map);
	}

	lean(x, y) { this.toX = x; this.toY = y; }
	spin(by) { this.turnBy += by; }

	size() {
		this.canvas.width = Math.round(innerWidth * this.sharp);
		this.canvas.height = Math.round(innerHeight * this.sharp);
	}

	// A slow computer gets fewer pixels rather than fewer frames. If that does not help, the pixels were not the reason.
	pace(dt) {
		this.slow = this.slow * .95 + dt * .05;
		if (++this.frames < 70 || this.paced) return;
		this.frames = 0;
		if (this.tried && this.slow > this.tried * .88) { this.sharp = this.full; this.paced = true; this.size(); return; }
		if (this.slow < .021 || this.sharp <= .6) { this.paced = true; return; }
		this.full ||= this.sharp; this.tried = this.slow;
		this.sharp = Math.max(.6, this.sharp * .72);
		this.size();
	}

	// Draws the moment and returns the sky, for the page behind the land
	draw({ from, to, k, way, played, leaving, dt, time }) {
		const { gl } = this, a = this.battles[from], b = this.battles[to] || a, swing = Math.sin(Math.PI * k), air = {};
		for (const c of ['top', 'mid', 'low', 'fog', 'sun', 'shade']) air[c] = mix(a.air[c], b.air[c], k);
		if (!still.matches || this.drawnKey !== from) { this.march(a, played, dt); if (b !== a) this.march(b, 0, dt); this.ground4(k > .5 ? b : a); this.drawnKey = from; }
		if (dt) this.pace(dt);

		// The camera breathes a little, leans with the pointer, and steps back while one land turns into another
		const soft = 1 - Math.exp(-dt * 3);
		this.leanX += (this.toX - this.leanX) * soft; this.leanY += (this.toY - this.leanY) * soft;
		this.yaw += (this.turnBy - this.yaw) * (1 - Math.exp(-dt * 6));
		const aspect = innerWidth / innerHeight, yaw = this.yaw - this.leanX * .13 + Math.sin(time * .11) * .05 + swing * way * .35, pitch = .27 + this.leanY * .04 + swing * .12 - leaving * .12;
		const far = (aspect > 1 ? 90 : 104) + swing * 16 - leaving * 62, at = [0, aspect > 1 ? 15.5 - leaving * 3 : 15, 0];
		const eye = [Math.sin(yaw) * Math.cos(pitch) * far, at[1] + Math.sin(pitch) * far, Math.cos(yaw) * Math.cos(pitch) * far];
		const view = times(lens(aspect > 1 ? .5 : .68, aspect, 1, 400), look(eye, at));
		// The sun goes round behind the land: the sword's shadow is the hand of the clock
		const round = (b === a ? played : played * (1 - k)) * 2.3 - 1.15, high = .42 + .12 * Math.cos(round), sun = [Math.sin(round) * Math.cos(high), Math.sin(high), -Math.cos(round) * Math.cos(high)];
		const light = times(flat(66, 1, 260), look(sun.map(v => v * 130), [0, 0, 0]));

		gl.bindFramebuffer(gl.FRAMEBUFFER, this.shadeInto);
		gl.viewport(0, 0, this.shadeSize, this.shadeSize);
		gl.clear(gl.DEPTH_BUFFER_BIT);
		this.everything('Shadow', light, a, b, k);

		gl.bindFramebuffer(gl.FRAMEBUFFER, null);
		gl.viewport(0, 0, this.canvas.width, this.canvas.height);
		gl.clearColor(0, 0, 0, 0);
		gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
		const shared = p => {
			for (const [n, v] of [['uSun', sun], ['uSunCol', air.sun], ['uShade', air.shade], ['uFog', air.fog], ['uEye', eye], ['uTop', air.mid]]) if (p.at[n]) gl.uniform3fv(p.at[n], v);
			gl.uniformMatrix4fv(p.at.uLight, false, light);
			gl.activeTexture(gl.TEXTURE3); gl.bindTexture(gl.TEXTURE_2D, this.shade); gl.uniform1i(p.at.uShadow, 3);
		};
		this.everything('', view, a, b, k, shared, time);

		gl.useProgram(this.programs.dust.p);
		gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA); gl.depthMask(false);
		gl.uniformMatrix4fv(this.programs.dust.at.uVP, false, view);
		gl.uniform1f(this.programs.dust.at.uTime, time); gl.uniform1f(this.programs.dust.at.uSize, this.canvas.height * .22);
		gl.uniform1f(this.programs.dust.at.uA, (a.air.dust + (b.air.dust - a.air.dust) * k) * .75);
		gl.bindVertexArray(this.dust.vao);
		gl.drawArrays(gl.POINTS, 0, this.dust.count);
		gl.disable(gl.BLEND); gl.depthMask(true);
		return `linear-gradient(${css(air.top)}, ${css(air.mid)} 34%, ${css(air.low)} 60%, ${css(air.fog)} 72%)`;
	}

	everything(pass, view, a, b, k, shared, time) {
		const { gl } = this, use = name => {
			const p = this.programs[name + pass];
			gl.useProgram(p.p);
			gl.uniformMatrix4fv(p.at.uVP, false, view);
			gl.activeTexture(gl.TEXTURE0); gl.bindTexture(gl.TEXTURE_2D, a.land); gl.uniform1i(p.at.uFrom, 0);
			gl.activeTexture(gl.TEXTURE1); gl.bindTexture(gl.TEXTURE_2D, b.land); gl.uniform1i(p.at.uTo, 1);
			gl.uniform1f(p.at.uTurn, b === a ? 0 : k);
			shared?.(p);
			return p.at;
		};
		let at = use('land');
		if (shared) {
			const two = n => new Float32Array([...a.air[n], ...b.air[n]]);
			gl.activeTexture(gl.TEXTURE2); gl.bindTexture(gl.TEXTURE_2D, this.fieldMap); gl.uniform1i(at.uField, 2);
			gl.uniform1f(at.uFront, b === a ? 1 : Math.abs(k * 2 - 1) ** 3); gl.uniform1f(at.uTime, time);
			gl.uniform3fv(at.uTheirs, (k > .5 ? b : a).air.theirs);
			for (const [u, n] of [['uLow', 'ground'], ['uHigh', 'high'], ['uWater', 'water'], ['uRoad', 'road']]) gl.uniform3fv(at[u], two(n));
		}
		gl.bindVertexArray(this.ground.vao);
		gl.drawElements(gl.TRIANGLES, this.ground.count, gl.UNSIGNED_INT, 0);

		at = use('thing');
		gl.activeTexture(gl.TEXTURE2); gl.bindTexture(gl.TEXTURE_2D, this.fieldMap); gl.uniform1i(at.uField, 2);
		const put = (c, who, one, other, gold = 0) => {
			if (!c.count) return;
			gl.uniform1i(at.uWho, who); gl.uniform1f(at.uYield, c.shape === this.shapes.tree ? 1 : 0);
			if (shared) { gl.uniform3fv(at.uA, one); gl.uniform3fv(at.uB, other); gl.uniform1f(at.uGold, gold); }
			gl.bindVertexArray(c.vao);
			gl.drawArraysInstanced(gl.TRIANGLES, 0, c.shape.count, c.count);
		};
		for (const [x, who] of b === a ? [[a, 0]] : [[a, 0], [b, 1]]) {
			put(x.blocks, who, x.air.house, x.air.house2);
			put(x.houses, who, x.air.house, x.air.house2);
			put(x.trees, who, x.air.tree, x.air.high);
			put(x.tanks, who, x.air.ours, x.air.theirs);
			put(x.ships, who, x.air.house, x.air.house);
		}
		put(this.sword, 2, [1, .75, .32], [1, .75, .32], 1);
		gl.bindVertexArray(null);
	}

	close() { this.closed = true; this.gl.getExtension('WEBGL_lose_context')?.loseContext(); }
}
