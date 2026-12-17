// The landing page, drawn over the game's canvas until the game starts: one screen with a battlefield in 3D
// (landing-scene.js), the battle's name behind it, and the button that starts the game. The battle plays by its real
// dates; then the next one takes its place. main.js downloads the game meanwhile.
import { Scene, still } from './landing-scene.js';

const TEXT = {
	ka: {
		other: 'English', otherShort: 'EN', play: 'თამაში', book: 'წიგნი', loading: 'იტვირთება', starting: 'ირთვება', turn: 'გადაატრიალე ტელეფონი', failed: 'ვერ ჩაირთო', reload: 'სცადე თავიდან',
		soon: 'მალე', names: { normandy: 'ნორმანდია', alamein: 'ელ-ალამეინი', bulge: 'არდენები', stalingrad: 'სტალინგრადი', kursk: 'კურსკი' },
		months: ['იანვარი', 'თებერვალი', 'მარტი', 'აპრილი', 'მაისი', 'ივნისი', 'ივლისი', 'აგვისტო', 'სექტემბერი', 'ოქტომბერი', 'ნოემბერი', 'დეკემბერი'],
	},
	en: {
		other: 'ქართული', otherShort: 'ქარ', play: 'Play', book: 'Book', loading: 'Loading', starting: 'Starting', turn: 'Turn your phone sideways', failed: 'It did not start', reload: 'Try again',
		soon: 'Coming soon', names: { normandy: 'Normandy', alamein: 'El Alamein', bulge: 'Ardennes', stalingrad: 'Stalingrad', kursk: 'Kursk' },
		months: ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'],
	},
};
const ORDER = ['normandy', 'alamein', 'bulge', 'stalingrad', 'kursk']; // western battles first: the user's wish
const BUILT = new Set(['alamein', 'bulge', 'stalingrad', 'kursk']); // Normandy is shown, but cannot be played yet
const SECONDS = 15; // how long a battle plays
const GLANCE = 5; // the first time round each battle is only shown for this long, so that all of them are seen soon

const $ = id => document.getElementById(id);
const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
const ease = k => k < .5 ? 4 * k * k * k : 1 - (2 - 2 * k) ** 3 / 2;
const store = { get: k => { try { return localStorage.getItem('historia-' + k); } catch { return null; } }, set: (k, v) => { try { localStorage.setItem('historia-' + k, v); } catch { } } };

let root, t, refs, scene, frame, clock, lang = store.get('language') === 'en' ? 'en' : 'ka', chosenLanguage = !!store.get('language');
let now = 0, next = null, way = 1, turn = 0, played = .02, held = 0, shown = 1, progress = 0, leaving = 0, started;

function el(tag, cls, text, act) {
	const e = document.createElement(tag);
	if (cls) e.className = cls;
	if (text !== undefined) e.textContent = text;
	if (act) e.onclick = act;
	return e;
}

function date() {
	const book = scene?.battle(ORDER[next ?? now]);
	if (!book) return '';
	const from = Math.max(0, book.chapters[0].from), day = from + (next === null ? played : 0) * (book.last - from), s = book.start;
	const d = new Date(Date.UTC(s[0], s[1] - 1, s[2] + Math.floor(day + 1e-6)));
	return `${d.getUTCDate()} ${t.months[d.getUTCMonth()]} ${d.getUTCFullYear()}`;
}

// ------------------------------------------------------------ from one battle to another

function go(to, by = Math.sign(to - now) || 1) {
	to = (to + ORDER.length) % ORDER.length;
	if (to === now || next !== null || leaving || !scene?.battle(ORDER[to])) return;
	next = to; way = by; turn = 0;
}

function tick(time) {
	if (!root) return;
	frame = requestAnimationFrame(tick);
	const dt = Math.min(.05, (time - (clock || time)) / 1000);
	clock = time;
	if (window.historiaOverlayOpen || document.hidden || !scene?.battle(ORDER[now])) return;

	if (next !== null) {
		turn = Math.min(1, turn + dt / (still.matches ? .01 : .8));
		if (turn >= 1) { now = next; next = null; turn = 0; played = held = 0; shown++; }
	} else if (!leaving && !still.matches) {
		played = Math.min(1, played + dt / SECONDS);
		held += dt / (shown <= ORDER.length ? GLANCE : SECONDS);
		if (held >= 1) { held = 1; go(now + 1, 1); }
	}
	if (leaving) leaving = Math.min(1, leaving + dt / 2.2);
	const k = ease(turn);
	ORDER.forEach((key, i) => {
		const at = i === now ? -k * way : i === next ? (1 - k) * way : null, n = refs.names[i];
		n.style.visibility = at === null ? 'hidden' : '';
		if (at === null) return;
		n.style.opacity = clamp(1 - Math.abs(at) * 1.5, 0, 1);
		n.style.transform = `translateX(${at * 46}vw)`;
		refs.bars[i].style.width = `${(i === now ? held * (next === null ? 1 : 1 - k) : 0) * 100}%`;
	});
	const text = date();
	if (refs.date.textContent !== text) refs.date.textContent = text;
	const built = BUILT.has(ORDER[next ?? now]);
	refs.soon.style.opacity = built || leaving ? 0 : 1;
	refs.book.classList.toggle('none', !built);
	root.style.background = scene.draw({ from: ORDER[now], to: next === null ? null : ORDER[next], k, way, played, leaving: ease(leaving), dt, time: time / 1000 });
}

// ------------------------------------------------------------ hands

function hands(canvas) {
	let drag = null, rest = 0;
	root.addEventListener('wheel', e => {
		e.preventDefault();
		if (Math.abs(e.deltaY) + Math.abs(e.deltaX) < 8 || e.timeStamp < rest) return;
		rest = e.timeStamp + 700;
		const by = Math.sign(Math.abs(e.deltaY) > Math.abs(e.deltaX) ? e.deltaY : e.deltaX);
		go(now + by, by);
	}, { passive: false });
	canvas.onpointerdown = e => { drag = { x: e.clientX, y: e.clientY, last: e.clientX }; canvas.setPointerCapture(e.pointerId); };
	root.onpointermove = e => {
		if (!scene) return;
		if (e.pointerType === 'mouse') scene.lean(e.clientX / innerWidth * 2 - 1, e.clientY / innerHeight * 2 - 1);
		if (drag && e.pointerType === 'mouse') { scene.spin((e.clientX - drag.last) / innerWidth * 2.6); drag.last = e.clientX; }
	};
	canvas.onpointerup = canvas.onpointercancel = e => {
		if (drag && e.pointerType !== 'mouse') {
			const x = drag.x - e.clientX, y = drag.y - e.clientY, far = Math.abs(x) > Math.abs(y) ? x : y;
			if (Math.abs(far) > 40) go(now + Math.sign(far), Math.sign(far));
		}
		drag = null;
	};
	window.addEventListener('keydown', key);
}

function key(e) {
	if (!root || root.hidden || window.historiaOverlayOpen) return;
	const by = { ArrowRight: 1, ArrowDown: 1, PageDown: 1, ArrowLeft: -1, ArrowUp: -1, PageUp: -1 }[e.key];
	if (by) { e.preventDefault(); go(now + by, by); }
}

// The name fills the width of the page, or the height it has
function fit() {
	for (const n of refs.names) {
		const tall = innerHeight * (innerWidth <= 700 ? .2 : n.classList.contains('bulge') ? .27 : .32);
		const s = n.firstChild;
		s.style.fontSize = '100px';
		s.style.fontSize = `${Math.min(innerWidth * (innerWidth > 700 ? .9 : .92) / s.offsetWidth * 100, tall / .74)}px`;
	}
}

function draw() {
	t = TEXT[lang];
	const canvas = refs?.canvas || el('canvas');
	canvas.setAttribute('aria-hidden', 'true');
	refs = { canvas, names: ORDER.map(k => { const n = el('div', `ld-name ${k}`); n.append(el('span', '', t.names[k])); n.style.visibility = k === ORDER[now] ? '' : 'hidden'; return n; }), date: el('div', 'ld-date') };
	root.lang = lang;
	const logo = el('img', 'ld-logo'), other = el('button', 'ld-lang', t.otherShort, () => { lang = lang === 'ka' ? 'en' : 'ka'; chosenLanguage = true; store.set('language', lang); draw(); });
	logo.src = 'logo.png'; logo.alt = 'Historia';
	other.ariaLabel = other.title = t.other;

	const play = el('button', 'ld-play', undefined, launch), book = el('button', 'ld-book', undefined, () => window.dispatchEvent(new CustomEvent('historia', { detail: `historia:book:${ORDER[now]}:${lang}` })));
	play.id = 'play';
	play.append(el('b', '', t.play));
	book.ariaLabel = book.title = t.book;
	book.innerHTML = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 6.5C10 5 7 4.5 3 4.5v14c4 0 7 .5 9 2 2-1.500 5-2 9-2v-14c-4 0-7 .5-9 2zm0 0v14"/></svg>';

	const bottom = el('div', 'ld-bottom'), line = el('div', 'ld-line'), buttons = el('div', 'ld-go'), bars = el('div', 'ld-bars');
	buttons.append(play, book);
	refs.book = book;
	refs.soon = el('div', 'ld-soon', t.soon);
	line.append(refs.date, buttons, refs.soon);
	refs.bars = ORDER.map((k, i) => { const b = el('button', '', undefined, () => go(i)), fill = el('i'); b.ariaLabel = b.title = t.names[k]; b.append(fill); bars.append(b); return fill; });
	bottom.append(line, bars);
	const load = el('div', 'ld-load'), words = el('div'), bar = el('div', 'ld-bar');
	refs.word = el('span'); refs.dots = el('span', 'ld-dots'); refs.dots.append(el('i', '', '.'), el('i', '', '.'), el('i', '', '.')); refs.percent = el('span'); refs.fill = el('i');
	const left = el('span'); left.append(refs.word, refs.dots);
	words.append(left, refs.percent);
	bar.append(refs.fill);
	load.append(el('div', 'ld-turn', t.turn), words, bar);
	bottom.append(load);
	root.replaceChildren(...refs.names, canvas, logo, other, bottom);
	fit();
	if (leaving) showProgress();
}

// ------------------------------------------------------------ starting the game

const start = new Promise(resolve => started = resolve);

function launch() {
	if (leaving) return;
	leaving = .001;
	root.classList.add('leaving');
	showProgress();
	const here = ORDER[next ?? now], args = BUILT.has(here) ? [`Historia.Open=${here}`] : []; // otherwise the whole list
	if (chosenLanguage) args.push(`Game.Language=${lang}`);
	// A phone held upright is too narrow for the game: ask the browser for the whole screen, sideways. Where it cannot
	// (iPhone), the page asks the player to turn the phone.
	if (matchMedia('(pointer: coarse)').matches) document.documentElement.requestFullscreen?.().then(() => screen.orientation.lock('landscape')).catch(() => { });
	document.body.dataset.turn = $('turn').dataset.text = t.turn;
	started(args);
}

function showProgress() {
	if (!leaving || !refs) return;
	refs.fill.style.transform = `scaleX(${progress})`;
	refs.word.textContent = progress < 1 ? t.loading : t.starting;
	refs.percent.textContent = progress < 1 ? `${Math.floor(progress * 100)}%` : '';
	root.classList.toggle('starting', progress >= 1);
}

// What main.js needs: the download's progress, the click that starts the game, its failure, and the end of the page
export const landing = {
	start,
	progress(p) { progress = p; showProgress(); },
	fail(error) {
		root.hidden = false;
		const status = el('div', '', `${t.failed}: ${(error?.message ?? error).split('\n')[0]}`), again = el('button', '', t.reload, () => location.reload());
		status.id = 'status'; again.id = 'reload';
		root.append(status, again);
		$('play')?.remove();
	},
	close() {
		cancelAnimationFrame(frame);
		window.removeEventListener('resize', size);
		window.removeEventListener('keydown', key);
		root.classList.add('gone');
		setTimeout(() => { root.hidden = true; scene?.close(); scene = null; root.replaceChildren(); }, 700);
	},
};

function size() { fit(); scene?.size(); }

async function open() {
	root = $('overlay');
	draw();
	document.fonts?.load("100px 'Historia Poster'", 'აA').then(fit);
	window.addEventListener('resize', size);
	hands(refs.canvas);
	scene = Scene.on(refs.canvas);
	if (!scene) return; // without WebGL the names and the button still work
	await scene.load(ORDER[0]);
	refs.canvas.classList.add('on');
	frame = requestAnimationFrame(tick);
	(async () => { for (const k of ORDER.slice(1)) await scene?.load(k); })().catch(console.error);
}
export const opened = open().catch(console.error);
