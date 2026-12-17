// Browser side of the game's platform layer. Every export here is called from Js.cs.

let memory; // Returns the program's memory as a Uint8Array. Must be re-read for each use, because it moves when it grows.
let canvas, gl, scale = 1;

// ---------- Window and input ----------

const MOVE = 0, DOWN = 1, UP = 2, WHEEL = 3, KEYDOWN = 4, KEYUP = 5, TEXT = 6, FOCUS = 7;
let events = [];
let modifiers = 0;
let mouseX = 0, mouseY = 0;
let clipboard = '';

const K = 1 << 30;
const keycodes = {
	Enter: 13, Escape: 27, Backspace: 8, Tab: 9, Space: 32, Delete: 127,
	CapsLock: 57 | K, PrintScreen: 70 | K, ScrollLock: 71 | K, Pause: 72 | K, Insert: 73 | K, Home: 74 | K, PageUp: 75 | K,
	End: 77 | K, PageDown: 78 | K, ArrowRight: 79 | K, ArrowLeft: 80 | K, ArrowDown: 81 | K, ArrowUp: 82 | K,
	NumLock: 83 | K, NumpadDivide: 84 | K, NumpadMultiply: 85 | K, NumpadSubtract: 86 | K, NumpadAdd: 87 | K, NumpadEnter: 88 | K,
	Numpad0: 98 | K, NumpadDecimal: 99 | K,
	ControlLeft: 224 | K, ShiftLeft: 225 | K, AltLeft: 226 | K, MetaLeft: 227 | K,
	ControlRight: 228 | K, ShiftRight: 229 | K, AltRight: 230 | K, MetaRight: 231 | K,
	Minus: 45, Equal: 61, BracketLeft: 91, BracketRight: 93, Backslash: 92, Semicolon: 59, Quote: 39,
	Backquote: 96, Comma: 44, Period: 46, Slash: 47
};
for (let i = 1; i <= 12; i++) keycodes['F' + i] = (57 + i) | K;
for (let i = 1; i <= 9; i++) keycodes['Numpad' + i] = (88 + i) | K;
for (let i = 0; i <= 9; i++) keycodes['Digit' + i] = 48 + i;

function keycode(e) {
	if (keycodes[e.code] !== undefined) return keycodes[e.code];

	// Letters follow the keyboard layout where it is Latin, and the physical key otherwise
	if (/^[a-z]$/i.test(e.key)) return e.key.toLowerCase().charCodeAt(0);
	if (/^Key[A-Z]$/.test(e.code)) return e.code.toLowerCase().charCodeAt(3);
	return 0;
}

function push(type, code = 0, unicode = 0, repeat = 0) {
	events.push(type, mouseX, mouseY, code, modifiers, unicode, repeat);
}

function readModifiers(e) {
	modifiers = (e.shiftKey ? 1 : 0) | (e.altKey ? 2 : 0) | (e.ctrlKey ? 4 : 0) | (e.metaKey ? 8 : 0);
}

function readMouse(e) {
	readModifiers(e);

	// The canvas may be shown at another size than it was created with
	const r = canvas.getBoundingClientRect();
	// and then keeps its shape, with empty space at two sides
	const shown = Math.min(r.width / canvas.width, r.height / canvas.height) * scale;
	mouseX = (e.clientX - r.left - (r.width - canvas.width / scale * shown) / 2) / shown;
	mouseY = (e.clientY - r.top - (r.height - canvas.height / scale * shown) / 2) / shown;
	mouseX = Math.max(0, Math.min(canvas.width / scale - 1, mouseX));
	mouseY = Math.max(0, Math.min(canvas.height / scale - 1, mouseY));
}

// One finger drags the map (the engine's middle button), two fingers zoom. A tap reaches the game as a click.
function touch() {
	let finger = null, apart = 0;
	const between = t => Math.hypot(t[0].clientX - t[1].clientX, t[0].clientY - t[1].clientY);
	const letGo = () => { if (finger?.drags) push(UP, 1); finger = null; };
	canvas.addEventListener('touchstart', e => {
		letGo();
		if (e.touches.length === 1) finger = { from: e.touches[0], drags: false };
		else apart = between(e.touches);
	}, { passive: true });
	canvas.addEventListener('touchmove', e => {
		e.preventDefault();
		const to = e.touches[0];
		if (e.touches.length > 1) {
			const now = between(e.touches);
			if (Math.abs(now - apart) < 24) return;
			readMouse({ clientX: (to.clientX + e.touches[1].clientX) / 2, clientY: (to.clientY + e.touches[1].clientY) / 2 });
			push(MOVE); push(WHEEL, now > apart ? 1 : -1);
			apart = now;
		} else if (finger) {
			if (!finger.drags) {
				if (Math.hypot(to.clientX - finger.from.clientX, to.clientY - finger.from.clientY) < 10) return;
				finger.drags = true;
				readMouse(finger.from); push(MOVE); push(DOWN, 1);
			}
			readMouse(to); push(MOVE);
		}
	}, { passive: false });
	canvas.addEventListener('touchend', letGo);
	canvas.addEventListener('touchcancel', letGo);
}

function listen() {
	window.addEventListener('mousemove', e => { readMouse(e); push(MOVE); });
	canvas.addEventListener('mousedown', e => { e.preventDefault(); readMouse(e); push(DOWN, e.button); });
	window.addEventListener('mouseup', e => { readMouse(e); push(UP, e.button); });
	canvas.addEventListener('wheel', e => { e.preventDefault(); readMouse(e); if (e.deltaY) push(WHEEL, e.deltaY < 0 ? 1 : -1); }, { passive: false });
	window.addEventListener('contextmenu', e => {
		e.preventDefault();
		if (e.pointerType !== 'touch' || e.target !== canvas) return;

		// A long press gives an order, like the right button
		readMouse(e); push(MOVE); push(DOWN, 2); push(UP, 2);
	});
	touch();

	window.addEventListener('keydown', e => {
		// While the quiz is open the keyboard is the student's
		if (window.historiaOverlayOpen) return;
		readModifiers(e);

		// Leave fullscreen and developer tools to the browser
		if (e.code === 'F11' || e.code === 'F12') return;
		const paste = (e.ctrlKey || e.metaKey) && e.code === 'KeyV';
		if (!paste) e.preventDefault();

		const send = () => {
			push(KEYDOWN, keycode(e), 0, e.repeat ? 1 : 0);
			if (e.key.length === 1 && !e.ctrlKey && !e.metaKey && !e.altKey) push(TEXT, 0, e.key.charCodeAt(0));
		};

		// The clipboard can only be read asynchronously, so fetch it before the game sees the key
		if (paste && navigator.clipboard?.readText) navigator.clipboard.readText().then(t => clipboard = t).catch(() => { }).finally(send);
		else send();
	});
	window.addEventListener('keyup', e => { if (window.historiaOverlayOpen) return; readModifiers(e); push(KEYUP, keycode(e)); });

	window.addEventListener('blur', () => { modifiers = 0; push(FOCUS, 0); });
	window.addEventListener('focus', () => push(FOCUS, 1));
}

export const getWindow = () => [canvas.width, canvas.height, scale];

export function pollEvents() {
	const result = [0, mouseX, mouseY, 0, modifiers, 0, 0, ...events];
	events = [];
	return result;
}

export const setTitle = t => { document.title = t; };
// A link that starts with "historia:" is a message from the game to the page (the quiz, the book), not a place to go
export const openUrl = url => {
	if (url.startsWith('historia:')) window.dispatchEvent(new CustomEvent('historia', { detail: url }));
	else if (/^https?:/.test(url)) window.open(url, '_blank', 'noopener');
};
export const setClipboard = t => { clipboard = t; navigator.clipboard?.writeText(t).catch(() => { }); };
export const getClipboard = () => clipboard;

const cursors = new Map();
let nextCursor = 1;

export function createCursor(data, width, height, x, y, doubled) {
	const pixels = new Uint8ClampedArray(width * height * 4);
	const source = memory().subarray(data, data + pixels.length);

	// The game's colours are BGRA and multiplied by their opacity
	for (let i = 0; i < pixels.length; i += 4) {
		const a = source[i + 3];
		const f = a ? 255 / a : 0;
		pixels[i] = source[i + 2] * f;
		pixels[i + 1] = source[i + 1] * f;
		pixels[i + 2] = source[i] * f;
		pixels[i + 3] = a;
	}

	const small = new OffscreenCanvas(width, height);
	small.getContext('2d').putImageData(new ImageData(pixels, width, height), 0, 0);

	const size = doubled ? 2 : 1;
	const image = document.createElement('canvas');
	image.width = width * size;
	image.height = height * size;
	const context = image.getContext('2d');
	context.imageSmoothingEnabled = false;
	context.drawImage(small, 0, 0, image.width, image.height);
	cursors.set(nextCursor, `url(${image.toDataURL()}) ${x * size} ${y * size}, auto`);
	return nextCursor++;
}

let currentCursor = -1;
export function setCursor(id) {
	if (id === currentCursor) return;
	currentCursor = id;
	canvas.style.cursor = cursors.get(id) ?? 'none';
}

export const disposeCursor = id => { cursors.delete(id); };

// ---------- Files ----------

let gameData;
let saved = new Map();
let database;

const request = r => new Promise((resolve, reject) => { r.onsuccess = () => resolve(r.result); r.onerror = () => reject(r.error); });
const store = mode => database.transaction('files', mode).objectStore('files');

async function openStorage() {
	try {
		const open = indexedDB.open('historia', 1);
		open.onupgradeneeded = () => open.result.createObjectStore('files');
		database = await request(open);
		const names = await request(store('readonly').getAllKeys());
		const files = await request(store('readonly').getAll());
		names.forEach((n, i) => saved.set(n, files[i]));
	} catch (e) {
		console.warn('Saved games and settings are not available:', e);
	}
}

export function takeGameData() {
	const data = gameData;
	gameData = undefined;
	return data;
}

export const savedFileNames = () => [...saved.keys()];
export function savedFile(name) {
	const data = saved.get(name);
	saved.delete(name);
	return data;
}

export const saveFile = (name, data) => { if (database) store('readwrite').put(new Uint8Array(data), name); };
export const deleteFile = name => { if (database) store('readwrite').delete(name); };

// ---------- Fonts ----------

const fonts = [];
const glyphCanvas = new OffscreenCanvas(128, 128);
const glyphContext = glyphCanvas.getContext('2d', { willReadFrequently: true });

// The browser loads fonts asynchronously but the game doesn't, so load every font in the game data up front
async function loadFonts() {
	const view = new DataView(gameData.buffer, gameData.byteOffset);
	for (let p = 0; p < gameData.length;) {
		const nameLength = view.getInt32(p, true);
		const name = new TextDecoder().decode(gameData.subarray(p + 4, p + 4 + nameLength));
		p += 4 + nameLength;
		const length = view.getInt32(p, true);
		if (name.endsWith('.ttf')) {
			const family = 'game' + fonts.length;
			const face = new FontFace(family, gameData.slice(p + 4, p + 4 + length));
			document.fonts.add(await face.load());
			fonts.push({ family, length });
		}
		p += 4 + length;
	}
}

export const findFont = length => fonts.findIndex(f => f.length === length);

export function drawGlyph(font, text, size) {
	glyphContext.font = `${size}px ${fonts[font].family}`;
	glyphContext.textBaseline = 'alphabetic';
	const m = glyphContext.measureText(text);
	const left = Math.floor(-m.actualBoundingBoxLeft), top = Math.ceil(m.actualBoundingBoxAscent);
	const w = Math.max(0, Math.ceil(m.actualBoundingBoxRight) - left), h = Math.max(0, top + Math.ceil(m.actualBoundingBoxDescent));
	const result = new Uint8Array(10 + w * h);
	new Int16Array(result.buffer, 0, 5).set([w, h, left, -top, Math.round(m.width)]);
	if (w && h) {
		if (w > glyphCanvas.width || h > glyphCanvas.height) {
			glyphCanvas.width = Math.max(glyphCanvas.width, w);
			glyphCanvas.height = Math.max(glyphCanvas.height, h);
			glyphContext.font = `${size}px ${fonts[font].family}`;
		}
		glyphContext.clearRect(0, 0, w, h);
		glyphContext.fillStyle = '#fff';
		glyphContext.fillText(text, -left, top);
		const pixels = glyphContext.getImageData(0, 0, w, h).data;
		for (let i = 0; i < w * h; i++) result[10 + i] = pixels[4 * i + 3];
	}
	return result;
}

// ---------- Graphics ----------

const objects = [null];
const add = o => objects.push(o) - 1;
let screenWidth, screenHeight;

export const glVersion = () => gl.getParameter(gl.VERSION);

export function createBuffer(index, data, bytes, dynamic) {
	const b = { target: index ? gl.ELEMENT_ARRAY_BUFFER : gl.ARRAY_BUFFER, buffer: gl.createBuffer(), bytes };
	gl.bindBuffer(b.target, b.buffer);
	const usage = dynamic ? gl.DYNAMIC_DRAW : gl.STATIC_DRAW;
	if (data) gl.bufferData(b.target, memory(), usage, data, bytes);
	else gl.bufferData(b.target, bytes, usage);
	return add(b);
}

export function bufferData(id, data, offset, bytes, replace) {
	const b = objects[id];
	gl.bindBuffer(b.target, b.buffer);

	// Throwing away the old contents avoids waiting for the GPU to finish with them
	if (replace) gl.bufferData(b.target, b.bytes, gl.DYNAMIC_DRAW);
	if (bytes) gl.bufferSubData(b.target, offset, memory(), data, bytes);
}

export const bindBuffer = id => gl.bindBuffer(objects[id].target, objects[id].buffer);
export function deleteBuffer(id) {
	if (objects[id]) gl.deleteBuffer(objects[id].buffer);
	objects[id] = null;
}

export function createTexture() {
	const t = gl.createTexture();
	gl.bindTexture(gl.TEXTURE_2D, t);
	for (const p of [gl.TEXTURE_MIN_FILTER, gl.TEXTURE_MAG_FILTER]) gl.texParameteri(gl.TEXTURE_2D, p, gl.NEAREST);
	for (const p of [gl.TEXTURE_WRAP_S, gl.TEXTURE_WRAP_T]) gl.texParameteri(gl.TEXTURE_2D, p, gl.CLAMP_TO_EDGE);
	gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAX_LEVEL, 0);
	return add(t);
}

export function textureFilter(id, linear) {
	gl.bindTexture(gl.TEXTURE_2D, objects[id]);
	for (const p of [gl.TEXTURE_MIN_FILTER, gl.TEXTURE_MAG_FILTER]) gl.texParameteri(gl.TEXTURE_2D, p, linear ? gl.LINEAR : gl.NEAREST);
}

let pixelBuffer = new Uint32Array(0);

// WebGL has no BGRA textures, so swap red and blue while copying out of the program's memory
function swapColors(data, stride, x, y, width, height) {
	const size = width * height;
	if (pixelBuffer.length < size) pixelBuffer = new Uint32Array(size);
	const source = new Uint32Array(memory().buffer, data, stride * (y + height));
	for (let j = 0, k = 0; j < height; j++) {
		let i = (y + j) * stride + x;
		for (const end = i + width; i < end; i++) {
			const c = source[i];
			pixelBuffer[k++] = (c & 0xff00ff00) | ((c >>> 16) & 0xff) | ((c & 0xff) << 16);
		}
	}
	return new Uint8Array(pixelBuffer.buffer, 0, size * 4);
}

export function textureData(id, data, width, height) {
	const pixels = data ? swapColors(data, width, 0, 0, width, height) : null;
	gl.bindTexture(gl.TEXTURE_2D, objects[id]);
	gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA8, width, height, 0, gl.RGBA, gl.UNSIGNED_BYTE, pixels);
}

export function textureSubData(id, data, stride, x, y, width, height) {
	gl.bindTexture(gl.TEXTURE_2D, objects[id]);
	gl.texSubImage2D(gl.TEXTURE_2D, 0, x, y, width, height, gl.RGBA, gl.UNSIGNED_BYTE, swapColors(data, stride, x, y, width, height));
}

export function textureFloatData(id, data, width, height) {
	gl.bindTexture(gl.TEXTURE_2D, objects[id]);
	gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA16F, width, height, 0, gl.RGBA, gl.FLOAT, new Float32Array(memory().buffer, data, width * height * 4));
}

export function textureFromScreen(id, x, y, width, height) {
	gl.bindTexture(gl.TEXTURE_2D, objects[id]);
	gl.copyTexImage2D(gl.TEXTURE_2D, 0, gl.RGBA8, x, y, width, height, 0);
}

let currentFrameBuffer = null;

export function readTexture(id, data, width, height) {
	const f = gl.createFramebuffer();
	gl.bindFramebuffer(gl.FRAMEBUFFER, f);
	gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, objects[id], 0);
	const pixels = memory().subarray(data, data + width * height * 4);
	gl.readPixels(0, 0, width, height, gl.RGBA, gl.UNSIGNED_BYTE, pixels);
	for (let i = 0; i < pixels.length; i += 4) [pixels[i], pixels[i + 2]] = [pixels[i + 2], pixels[i]];
	gl.bindFramebuffer(gl.FRAMEBUFFER, currentFrameBuffer);
	gl.deleteFramebuffer(f);
}

export function deleteTexture(id) {
	gl.deleteTexture(objects[id]);
	objects[id] = null;
}

export function createFrameBuffer(texture, width, height) {
	const f = { buffer: gl.createFramebuffer(), depth: gl.createRenderbuffer(), width, height };
	gl.bindFramebuffer(gl.FRAMEBUFFER, f.buffer);
	gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, objects[texture], 0);
	gl.bindRenderbuffer(gl.RENDERBUFFER, f.depth);
	gl.renderbufferStorage(gl.RENDERBUFFER, gl.DEPTH_COMPONENT16, width, height);
	gl.framebufferRenderbuffer(gl.FRAMEBUFFER, gl.DEPTH_ATTACHMENT, gl.RENDERBUFFER, f.depth);
	const status = gl.checkFramebufferStatus(gl.FRAMEBUFFER);
	if (status !== gl.FRAMEBUFFER_COMPLETE) throw new Error('Incomplete frame buffer: ' + status);
	gl.bindFramebuffer(gl.FRAMEBUFFER, currentFrameBuffer);
	return add(f);
}

export function bindFrameBuffer(id, r, g, b, a) {
	const f = objects[id];
	currentFrameBuffer = f.buffer;
	gl.bindFramebuffer(gl.FRAMEBUFFER, f.buffer);
	gl.viewport(0, 0, f.width, f.height);
	gl.clearColor(r, g, b, a);
	gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
}

export function unbindFrameBuffer() {
	currentFrameBuffer = null;
	gl.bindFramebuffer(gl.FRAMEBUFFER, null);
	gl.viewport(0, 0, screenWidth, screenHeight);
}

export function deleteFrameBuffer(id) {
	if (!objects[id]) return;
	gl.deleteFramebuffer(objects[id].buffer);
	gl.deleteRenderbuffer(objects[id].depth);
	objects[id] = null;
}

function compile(type, code, name) {
	const s = gl.createShader(type);
	gl.shaderSource(s, code.replace('{VERSION}', '300 es').replace('precision mediump float;', 'precision highp float;'));
	gl.compileShader(s);
	if (!gl.getShaderParameter(s, gl.COMPILE_STATUS)) throw new Error(`Shader ${name}: ${gl.getShaderInfoLog(s)}`);
	return s;
}

export function createShader(name, vertex, fragment, stride, attributes, layout) {
	const program = gl.createProgram();
	gl.attachShader(program, compile(gl.VERTEX_SHADER, vertex, name));
	gl.attachShader(program, compile(gl.FRAGMENT_SHADER, fragment, name));
	attributes.forEach((a, i) => gl.bindAttribLocation(program, i, a));
	gl.linkProgram(program);
	if (!gl.getProgramParameter(program, gl.LINK_STATUS)) throw new Error(`Shader ${name}: ${gl.getProgramInfoLog(program)}`);

	const s = { program, stride, layout, uniforms: {}, units: {}, textures: [] };
	useProgram(program);
	for (let i = 0; i < gl.getProgramParameter(program, gl.ACTIVE_UNIFORMS); i++) {
		const u = gl.getActiveUniform(program, i);
		s.uniforms[u.name] = gl.getUniformLocation(program, u.name);
		if (u.type === gl.SAMPLER_2D) {
			s.units[u.name] = s.textures.length;
			gl.uniform1i(s.uniforms[u.name], s.textures.length);
			s.textures.push(0);
		}
	}
	return add(s);
}

let currentProgram;
function useProgram(p) {
	if (p !== currentProgram) gl.useProgram(currentProgram = p);
}

export function bindShaderAttributes(id) {
	const { stride, layout } = objects[id];
	for (let i = 0; i < layout.length / 3; i++) {
		const [type, components, offset] = layout.slice(3 * i, 3 * i + 3);
		gl.enableVertexAttribArray(i);
		if (type === gl.FLOAT) gl.vertexAttribPointer(i, components, type, false, stride, offset);
		else gl.vertexAttribIPointer(i, components, type, stride, offset);
	}
}

export function useShader(id) {
	const s = objects[id];
	useProgram(s.program);
	for (let i = 0; i < s.textures.length; i++) {
		gl.activeTexture(gl.TEXTURE0 + i);
		gl.bindTexture(gl.TEXTURE_2D, objects[s.textures[i]] ?? null);
	}
}

export function shaderTexture(id, name, texture) {
	const unit = objects[id].units[name];
	if (unit !== undefined) objects[id].textures[unit] = texture;
}

export function shaderBool(id, name, value) {
	useProgram(objects[id].program);
	gl.uniform1i(objects[id].uniforms[name], value ? 1 : 0);
}

export function shaderVec(id, name, length, x, y, z, w) {
	useProgram(objects[id].program);
	const u = objects[id].uniforms[name];
	if (length === 1) gl.uniform1f(u, x);
	else if (length === 2) gl.uniform2f(u, x, y);
	else if (length === 3) gl.uniform3f(u, x, y, z);
	else gl.uniform4f(u, x, y, z, w);
}

export function shaderMatrix(id, name, data) {
	useProgram(objects[id].program);
	gl.uniformMatrix4fv(objects[id].uniforms[name], false, new Float32Array(memory().buffer, data, 16));
}

export function scissor(enabled, x, y, width, height) {
	if (enabled) {
		gl.scissor(x, y, width, height);
		gl.enable(gl.SCISSOR_TEST);
	} else gl.disable(gl.SCISSOR_TEST);
}

export const drawArrays = (mode, first, count) => gl.drawArrays(mode, first, count);
export const drawElements = (count, offset) => gl.drawElements(gl.TRIANGLES, count, gl.UNSIGNED_INT, offset);

export function clear(color) {
	if (color) gl.clearColor(0, 0, 0, 1);
	gl.clear(color ? gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT : gl.DEPTH_BUFFER_BIT);
}

export function depthTest(enabled) {
	if (enabled) {
		gl.enable(gl.DEPTH_TEST);
		gl.depthFunc(gl.LEQUAL);
	} else gl.disable(gl.DEPTH_TEST);
}

let blends;
export function blendMode(mode) {
	// Same order as the BlendMode enum
	blends ??= [
		null,
		[gl.ONE, gl.ONE_MINUS_SRC_ALPHA],
		[gl.ONE, gl.ONE],
		[gl.ONE, gl.ONE],
		[gl.DST_COLOR, gl.ONE_MINUS_SRC_ALPHA],
		[gl.ZERO, gl.SRC_COLOR],
		[gl.DST_COLOR, gl.SRC_COLOR],
		[gl.DST_COLOR, gl.ONE],
		[gl.SRC_COLOR, gl.ONE_MINUS_SRC_COLOR],
		[gl.DST_COLOR, gl.ONE_MINUS_DST_COLOR]
	];

	if (!mode) {
		gl.disable(gl.BLEND);
		return;
	}

	gl.enable(gl.BLEND);
	gl.blendEquationSeparate(mode === 3 ? gl.FUNC_REVERSE_SUBTRACT : gl.FUNC_ADD, gl.FUNC_ADD);
	gl.blendFunc(...blends[mode]);
}

// ---------- Sound ----------

let audio, master;
const sounds = new Map();
const playing = new Map();
let nextSound = 1;

export function addSound(data, bytes, channels, bits, rate) {
	const frames = Math.max(1, Math.floor(bytes / channels / (bits / 8)));
	const buffer = audio.createBuffer(channels, frames, rate);
	const view = new DataView(memory().buffer, data, bytes);
	for (let c = 0; c < channels; c++) {
		const out = buffer.getChannelData(c);
		for (let i = 0; i < Math.floor(bytes / channels / (bits / 8)); i++)
			out[i] = bits === 16 ? view.getInt16(2 * (i * channels + c), true) / 32768 : (view.getUint8(i * channels + c) - 128) / 128;
	}
	sounds.set(nextSound, buffer);
	return nextSound++;
}

export const deleteSound = id => { sounds.delete(id); };

function startSound(s) {
	s.node = audio.createBufferSource();
	s.node.buffer = s.buffer;
	s.node.loop = s.loop;
	s.node.connect(s.gain);
	const node = s.node;
	node.onended = () => { if (s.node === node && !s.paused) finish(s); };
	s.startTime = audio.currentTime - s.offset;
	node.start(0, s.offset % s.buffer.duration);
}

function finish(s) {
	s.gain.disconnect();
	s.panner?.disconnect();
	playing.delete(s.id);
}

export function playSound(sound, loop, relative, x, y, z, volume) {
	const s = { id: nextSound++, buffer: sounds.get(sound), loop, gain: audio.createGain(), offset: 0, paused: false };
	s.gain.gain.value = volume;

	// Like OpenAL, only mono sounds have a position
	if (!relative && s.buffer.numberOfChannels === 1) {
		s.panner = new PannerNode(audio, {
			panningModel: 'equalpower', distanceModel: 'inverse', refDistance: 6826, maxDistance: 136533,
			positionX: x, positionY: y, positionZ: z
		});
		s.gain.connect(s.panner).connect(master);
	} else s.gain.connect(master);

	playing.set(s.id, s);
	startSound(s);
	return s.id;
}

export const soundComplete = id => !playing.has(id);
export function soundPosition(id) {
	const s = playing.get(id);
	return s ? s.paused ? s.offset : audio.currentTime - s.startTime : NaN;
}

export function soundVolume(id, volume) {
	const s = playing.get(id);
	if (s) s.gain.gain.value = volume;
}

export function soundMove(id, x, y, z) {
	const p = playing.get(id)?.panner;
	if (p) [p.positionX.value, p.positionY.value, p.positionZ.value] = [x, y, z];
}

export function soundLoop(id, loop) {
	const s = playing.get(id);
	if (s) s.loop = s.node.loop = loop;
}

export function soundPause(id, paused) {
	const s = playing.get(id);
	if (!s || s.paused === paused) return;
	s.paused = paused;
	if (paused) {
		s.offset = audio.currentTime - s.startTime;
		s.node.stop();
	} else startSound(s);
}

export function soundStop(id) {
	const s = playing.get(id);
	if (!s) return;
	s.node.stop();
	finish(s);
}

export const masterVolume = v => { master.gain.value = v; };

export function listener(x, y, z) {
	const l = audio.listener;
	if (l.positionX) [l.positionX.value, l.positionY.value, l.positionZ.value] = [x, y, z];
	else l.setPosition(x, y, z);
}

// ---------- Setup, called from main.js ----------

export async function prepare(data) {
	gameData = data;
	await Promise.all([openStorage(), loadFonts()]);
}

export function startPlatform(target, getMemory) {
	canvas = target;
	memory = getMemory;

	// A phone held upright will be turned: the game is made for its long side. On a small screen everything is drawn
	// smaller, so that the widest menu still fits.
	const dots = window.devicePixelRatio || 1, upright = matchMedia('(pointer: coarse)').matches && window.innerHeight > window.innerWidth;
	const [wide, high] = upright ? [window.innerHeight, window.innerWidth] : [window.innerWidth, window.innerHeight];
	screenWidth = canvas.width = Math.round(wide * dots);
	screenHeight = canvas.height = Math.round(high * dots);
	scale = Math.min(dots, screenWidth / 1000, screenHeight / 720);

	gl = canvas.getContext('webgl2', { alpha: true, antialias: false, depth: true, premultipliedAlpha: true, powerPreference: 'high-performance' });
	if (!gl) throw new Error('This browser does not support WebGL 2.');
	gl.bindVertexArray(gl.createVertexArray());
	gl.viewport(0, 0, screenWidth, screenHeight);

	audio = new AudioContext();
	master = audio.createGain();
	master.connect(audio.destination);
	const l = audio.listener;
	if (l.forwardX) {
		[l.forwardX.value, l.forwardY.value, l.forwardZ.value] = [0, 0, 1];
		[l.upX.value, l.upY.value, l.upZ.value] = [0, -1, 0];
	} else l.setOrientation(0, 0, 1, 0, -1, 0);

	listen();
}
