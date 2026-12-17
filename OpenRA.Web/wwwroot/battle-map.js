// A battle's map for the web page (the book and the quiz): the armies on any day of the calendar, the ground each
// side holds and the front line between them. Data and map sheet come from tools/historia/make_book.py.
const COLOURS = { alamein: ['#2c5f9b', '#4a4a3c'], bulge: ['#4c6b2f', '#46505e'], other: ['#b23a28', '#3d4c59'] };
const CELL = 7; // picture pixels for one map cell
const BLOCK = 2; // cells in one square of the grid the front line is worked out on
export const still = matchMedia('(prefers-reduced-motion: reduce)');
export const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
const lerp = (a, b, f) => a + (b - a) * f;
// How the map looks. The book prints it on paper; the landing page passes its own.
const BOOK_SKIN = { paper: '233,237,227', ink: '#1f2a2f', water: '#2d5a6b', ring: '138,100,32', font: "'Historia Serif','Noto Serif',Georgia,serif", wash: 62, pace: 45, names: 4 };

export async function load(battle) {
	const response = await fetch(`book/${battle}.json`);
	if (!response.ok) throw new Error(`no book for ${battle}`);
	const book = await response.json(), sheet = new Image();
	sheet.src = `book/${battle}.png`;
	await sheet.decode();
	return { book, sheet, colours: COLOURS[battle] || COLOURS.other };
}

export class BattleMap {
	constructor({ book, sheet, colours, water }, lang, skin) {
		this.skin = { ...BOOK_SKIN, ...skin };
		Object.assign(this, { book, sheet, colours, water, lang, canvas: document.createElement('canvas'), day: 0, want: 0, named: new Set(), mute: false, dirty: true });
		if (!this.skin.still) this.hands();
	}

	get first() { return this.book.chapters[0].from; }

	// Where a group stands on a day: its line from x, y to x2, y2, and its strength
	where(keys, day) {
		if (day < keys[0][0]) return null;
		let a = keys[keys.length - 1], b = a;
		for (let i = 0; i < keys.length - 1; i++) if (day >= keys[i][0] && day < keys[i + 1][0]) { a = keys[i]; b = keys[i + 1]; break; }
		const f = b[0] > a[0] ? (day - a[0]) / (b[0] - a[0]) : 0;
		return [lerp(a[1], b[1], f), lerp(a[2], b[2], f), lerp(a[4] ?? a[1], b[4] ?? b[1], f), lerp(a[5] ?? a[2], b[5] ?? b[2], f), lerp(a[3], b[3], f)];
	}

	// Every unit on a day, spread along its group's line: a little uneven, but always the same way
	unitsOn(day) {
		const units = [];
		this.book.groups.forEach((g, gi) => {
			const p = this.where(g.keys, day), n = p ? Math.round(g.count * p[4]) : 0;
			const line = p && Math.hypot(p[2] - p[0], p[3] - p[1]) > 3, spread = line ? 1.3 : 1 + Math.sqrt(n) * .75;
			for (let i = 0; i < n; i++) {
				const f = n > 1 ? i / (n - 1) : .5, a = (gi * 7 + i) * 2.39996, r = spread * Math.sqrt((i % 9 + 1) / 9);
				units.push([lerp(p[0], p[2], f) + 1.5 + r * Math.cos(a), lerp(p[1], p[3], f) + 1.5 + r * Math.sin(a), g.side]);
			}
		});
		return units;
	}

	// Who holds the ground: each unit pulls the land around it to its side, as on the game's small map
	ground(units) {
		const [w, h] = this.book.size, cols = Math.ceil(w / BLOCK) + 1, rows = Math.ceil(h / BLOCK) + 1, reach = this.book.reach ** 2, sharp = this.book.sharpness > 1;
		const field = new Float32Array(cols * rows), strong = new Float32Array(cols * rows);
		for (let j = 0; j < rows; j++) for (let i = 0; i < cols; i++) {
			const x = i * BLOCK, y = j * BLOCK;
			let sum = 0, all = 0;
			for (const u of units) {
				const far = ((u[0] - x) ** 2 + (u[1] - y) ** 2) / reach, pull = 1 / (1 + (sharp ? far * far : far));
				all += pull;
				sum += u[2] ? -pull : pull;
			}
			field[j * cols + i] = sum;
			strong[j * cols + i] = all;
		}
		return { field, strong, cols, rows };
	}

	tint(g) {
		const c = document.createElement('canvas');
		c.width = g.cols; c.height = g.rows;
		const x = c.getContext('2d'), im = x.createImageData(g.cols, g.rows);
		const rgb = this.colours.map(v => [1, 3, 5].map(i => parseInt(v.slice(i, i + 2), 16)));
		for (let i = 0; i < g.field.length; i++) {
			const side = rgb[g.field[i] >= 0 ? 0 : 1], sure = Math.abs(g.field[i]) / (g.strong[i] + .02);
			// Solid colours from white on: thin see-through ones lose their steps and show as stripes
			const deep = this.skin.wash / 255 * Math.min(1, sure * 1.6) * Math.min(1, g.strong[i] * 9);
			for (let k = 0; k < 3; k++) im.data[i * 4 + k] = 255 - (255 - side[k]) * deep;
			im.data[i * 4 + 3] = 255;
		}
		x.putImageData(im, 0, 0);
		return c;
	}

	frontLine(g) {
		const path = new Path2D(), { field: f, strong, cols, rows } = g;
		for (let j = 0; j < rows - 1; j++) for (let i = 0; i < cols - 1; i++) {
			const k = j * cols + i, a = f[k], b = f[k + 1], c = f[k + cols + 1], d = f[k + cols], pts = [];
			if (strong[k] < .12) continue;
			if (a > 0 !== b > 0) pts.push([i + a / (a - b), j]);
			if (b > 0 !== c > 0) pts.push([i + 1, j + b / (b - c)]);
			if (d > 0 !== c > 0) pts.push([i + d / (d - c), j + 1]);
			if (a > 0 !== d > 0) pts.push([i, j + a / (a - d)]);
			for (let n = 0; n + 1 < pts.length; n += 2) { path.moveTo(pts[n][0] * BLOCK, pts[n][1] * BLOCK); path.lineTo(pts[n + 1][0] * BLOCK, pts[n + 1][1] * BLOCK); }
		}
		return path;
	}

	// Looks at a part of the map: [x, y, width, height] in cells, or all of it
	look(rect) {
		const [x, y, w, h] = rect || [0, 0, ...this.book.size], c = this.canvas;
		this.goal = { x: x + w / 2, y: y + h / 2, zoom: Math.min(c.width / w, c.height / h) };
		this.view ||= { ...this.goal };
		this.dirty = true;
	}

	// Fills the whole canvas around one cell. `aside` and `down` move that cell off the middle, by a part of the canvas.
	fillAround(x, y, closer = 1, aside = 0, down = 0) {
		const c = this.canvas, [w, h] = this.book.size, zoom = Math.max(c.width / w, c.height / h) * closer;
		this.goal = { x: x - aside * c.width / zoom, y: y - down * c.height / zoom, zoom };
		this.view ||= { ...this.goal };
		this.dirty = true;
	}

	// Fits the canvas to the box it sits in
	resize(rect) {
		const box = this.canvas.parentElement?.getBoundingClientRect(), px = devicePixelRatio || 1;
		if (!box?.width) return;
		this.canvas.width = Math.round(box.width * px); this.canvas.height = Math.round(box.height * px);
		this.look(rect);
	}

	// Rings a place, and moves to it if it is near the edge or out of sight
	ping(key, zoom) {
		const p = this.book.places[key], c = this.canvas, v = this.goal;
		this.ringed = { key, at: performance.now() };
		if (zoom) this.goal = { x: p.x, y: p.y, zoom: v.zoom * zoom };
		else if (Math.abs((p.x - v.x) * v.zoom) > c.width * .42 || Math.abs((p.y - v.y) * v.zoom) > c.height * .42) this.goal = { x: p.x, y: p.y, zoom: v.zoom };
	}

	// Moves everything on by one frame and paints if anything changed. Returns true when the day moved.
	frame(now) {
		const dt = Math.min(.1, (now - (this.clock || now)) / 1000);
		this.clock = now;
		let moved = false;
		if (this.view && this.goal) {
			const f = still.matches ? 1 : 1 - Math.exp(-dt * 4.2);
			for (const k of ['x', 'y', 'zoom']) {
				const gap = this.goal[k] - this.view[k];
				if (Math.abs(gap) > .004 * Math.max(1, Math.abs(this.goal[k]) * .02)) { this.view[k] += gap * f; this.dirty = true; } else this.view[k] = this.goal[k];
			}
		}
		// Working out the front takes a few milliseconds, so the calendar moves about twenty times a second
		if (this.want !== this.day && now - (this.movedAt || 0) >= this.skin.pace) { this.day = this.want; this.movedAt = now; this.dirty = moved = true; }
		if ((this.dirty || this.ringed) && this.view && this.canvas.isConnected) { this.dirty = false; this.paint(); }
		return moved;
	}

	paint() {
		const c = this.canvas, x = c.getContext('2d'), v = this.view, px = devicePixelRatio || 1, size = this.book.size;
		x.setTransform(1, 0, 0, 1, 0, 0);
		x.fillStyle = `rgb(${this.skin.paper})`;
		x.fillRect(0, 0, c.width, c.height);
		x.setTransform(v.zoom, 0, 0, v.zoom, c.width / 2 - v.x * v.zoom, c.height / 2 - v.y * v.zoom);
		x.imageSmoothingQuality = 'high';
		x.drawImage(this.sheet, 0, 0, this.sheet.width / CELL, this.sheet.height / CELL);
		if (this.mute) return;

		if (this.drawnDay !== this.day) {
			this.units = this.unitsOn(this.day);
			const g = this.ground(this.units);
			Object.assign(this, { wash: this.tint(g), line: this.frontLine(g), grid: [g.cols * BLOCK, g.rows * BLOCK], drawnDay: this.day });
		}
		x.save();
		x.beginPath(); x.rect(0, 0, ...size); x.clip();
		x.globalCompositeOperation = 'multiply';
		x.drawImage(this.wash, -BLOCK / 2, -BLOCK / 2, ...this.grid);
		x.globalCompositeOperation = 'source-over';
		if (this.water) x.drawImage(this.water, 0, 0, this.water.width / CELL, this.water.height / CELL);
		x.lineJoin = x.lineCap = 'round';
		x.strokeStyle = `rgba(${this.skin.paper},.95)`; x.lineWidth = 7 * px / v.zoom; x.stroke(this.line);
		x.strokeStyle = this.skin.ink; x.lineWidth = 2.6 * px / v.zoom; x.stroke(this.line);
		x.restore();
		const r = clamp(.42, 1.7 * px / v.zoom, 3.6 * px / v.zoom);
		for (const u of this.units) { x.globalAlpha = this.side === undefined || this.side === u[2] ? 1 : .18; x.fillStyle = this.colours[u[2]]; x.beginPath(); x.arc(u[0], u[1], r, 0, 7); x.fill(); }
		x.globalAlpha = 1;
		this.names(x, c, v, px);
	}

	names(x, c, v, px) {
		x.setTransform(1, 0, 0, 1, 0, 0);
		const places = this.book.places, taken = [];
		const at = p => [(p.x + .5 - v.x) * v.zoom + c.width / 2, (p.y + .5 - v.y) * v.zoom + c.height / 2];
		const rank = k => this.ringed?.key === k ? 0 : this.named.has(k) ? 1 : places[k].kind === 'landmark' ? 2 : places[k].kind === 'water' ? 3 : 4;
		// Towns and landmarks keep their squares clear of other names
		for (const key in places) if (rank(key) < 3) { const [X, Y] = at(places[key]), q = 4 * px; taken.push([X - q, Y - q, X + q, Y + q]); }
		for (const key of Object.keys(places).sort((a, b) => rank(a) - rank(b))) {
			if (rank(key) > this.skin.names) continue;
			const p = places[key], [X, Y] = at(p), level = rank(key), water = p.kind === 'water', size = (level < 2 ? 15 : level < 4 ? 13.5 : 12) * px;
			if (X < 0 || Y < 0 || X > c.width || Y > c.height) continue;
			x.font = `${water ? 'italic ' : ''}${level < 2 ? 700 : 400} ${size}px ${this.skin.font}`;
			const name = p.name[this.lang], w = x.measureText(name).width, h = size * 1.25;
			const tries = water ? [[X - w / 2, Y]] : [[X + 8 * px, Y], [X - w - 8 * px, Y], [X - w / 2, Y - h], [X - w / 2, Y + h]];
			const free = ([a, b]) => a > 2 && a + w < c.width - 2 && b - h / 2 > 0 && b + h / 2 < c.height && !taken.some(q => a < q[2] && a + w > q[0] && b - h / 2 < q[3] && b + h / 2 > q[1]);
			const spot = tries.find(free) || (level < 2 ? tries[0] : null);
			if (!spot) continue;
			taken.push([spot[0] - 3, spot[1] - h / 2, spot[0] + w + 3, spot[1] + h / 2], [X - 4 * px, Y - 4 * px, X + 4 * px, Y + 4 * px]);
			x.textBaseline = 'middle'; x.lineJoin = 'round';
			x.lineWidth = 3.5 * px; x.strokeStyle = `rgba(${this.skin.paper},.92)`; x.strokeText(name, ...spot);
			x.fillStyle = water ? this.skin.water : this.skin.ink; x.fillText(name, ...spot);
			if (!water) { const q = (level < 3 ? 3.4 : 2.4) * px; x.strokeStyle = `rgb(${this.skin.paper})`; x.lineWidth = 1.5 * px; x.strokeRect(X - q, Y - q, 2 * q, 2 * q); x.fillRect(X - q, Y - q, 2 * q, 2 * q); }
		}
		if (!this.ringed) return;
		const [X, Y] = at(places[this.ringed.key]), age = (performance.now() - this.ringed.at) / 2600;
		if (age >= 1) { this.ringed = null; this.dirty = true; return; }
		for (const o of [0, .33, .66]) { const f = (age * 2 + o) % 1; x.strokeStyle = `rgba(${this.skin.ring},${(1 - f) * (1 - age * age)})`; x.lineWidth = 3 * px; x.beginPath(); x.arc(X, Y, (8 + 34 * f) * px, 0, 7); x.stroke(); }
	}

	// Dragging moves the map, the wheel brings it closer
	hands() {
		const c = this.canvas, px = () => devicePixelRatio || 1;
		let drag = null;
		c.onpointerdown = e => { drag = [e.clientX, e.clientY]; c.setPointerCapture(e.pointerId); };
		c.onpointermove = e => {
			if (!drag) return;
			const z = this.goal.zoom;
			this.goal = { zoom: z, x: clamp(this.goal.x - (e.clientX - drag[0]) * px() / z, 0, this.book.size[0]), y: clamp(this.goal.y - (e.clientY - drag[1]) * px() / z, 0, this.book.size[1]) };
			this.view.x = this.goal.x; this.view.y = this.goal.y;
			drag = [e.clientX, e.clientY]; this.dirty = true;
		};
		c.onpointerup = c.onpointercancel = () => drag = null;
		c.addEventListener('wheel', e => {
			e.preventDefault();
			const least = Math.min(c.width / this.book.size[0], c.height / this.book.size[1]);
			this.goal = { ...this.goal, zoom: clamp(this.goal.zoom * (e.deltaY < 0 ? 1.2 : 1 / 1.2), least, least * 9) };
		}, { passive: false });
	}
}
