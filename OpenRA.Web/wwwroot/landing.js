// The landing page, drawn over the game's canvas until the game starts. Its map is the book's (battle-map.js) in other
// colours: dragging the calendar or scrolling moves the armies. main.js downloads the game meanwhile.
import { BattleMap, clamp, load, still } from './battle-map.js';

const TEXT = {
	ka: {
		other: 'English', h1: 'დაძარი ისტორია', lead: 'გადაათრიე კალენდარი და ნახე, როგორ მოძრაობდა ფრონტის ხაზი. შემდეგ თვითონ ჩაერთე ბრძოლაში.', start: 'დაიწყე თამაში', read: 'წაიკითხე ამბავი', calendar: 'ბრძოლის კალენდარი',
		watch: 'უყურე', watchText: 'ნამდვილი ბრძოლა, ნამდვილი თარიღები. ჩამოდი ქვემოთ და დღეები წინ წავა.',
		join: 'ჩაერთე', joinText: 'აირჩიე მხარე და თვითონ უმეთაურე ჯარს. შენი ბრძოლა შეიძლება სხვანაირად დასრულდეს, ვიდრე ისტორიაში.',
		learn: 'გაიგე', learnText: 'ბოლოს ვიქტორინაა. სცადე ერთი კითხვა:', wrong: 'ეს არ არის, სცადე კიდევ. თამაშში დამხმარე მინიშნებას მოგცემს, პასუხს კი არ გეტყვის.',
		war: 'მეორე მსოფლიო ომი თორმეტ თავად', warText: 'ოთხი ბრძოლა უკვე ღიაა. დანარჩენს ვამზადებთ.', play: 'თამაში', book: 'წიგნი', quiz: 'ვიქტორინა', soon: 'მალე',
		end: 'წარსულის გაგება მომავლის უკეთ გააზრებაში გვეხმარება', foot: 'იხსნება ბრაუზერში, რეგისტრაცია არ სჭირდება. აგებულია ღია კოდის ძრავაზე ', loading: 'იტვირთება', starting: 'ირთვება…', failed: 'ვერ ჩაირთო', reload: 'სცადე თავიდან',
		sides: { ussr: 'სსრკ', germany: 'გერმანია', britain: 'ბრიტანეთი', usa: 'აშშ' },
		names: { stalingrad: 'სტალინგრადი', kursk: 'კურსკი', alamein: 'ელ-ალამეინი', bulge: 'არდენები' },
		months: ['იანვარი', 'თებერვალი', 'მარტი', 'აპრილი', 'მაისი', 'ივნისი', 'ივლისი', 'აგვისტო', 'სექტემბერი', 'ოქტომბერი', 'ნოემბერი', 'დეკემბერი'],
	},
	en: {
		other: 'ქართული', h1: 'Set history moving', lead: 'Drag the calendar and see how the front line moved. Then take command of the battle yourself.', start: 'Start the game', read: 'Read the story', calendar: 'Calendar of the battle',
		watch: 'Watch', watchText: 'A real battle on its real dates. Scroll down and the days go by.',
		join: 'Join in', joinText: 'Choose a side and lead the army yourself. Your battle may end differently from the one in history.',
		learn: 'Understand', learnText: 'At the end there is a quiz. Try one question:', wrong: 'Not that one, try again. In the game a helper gives you hints, but never the answer.',
		war: 'The Second World War in twelve chapters', warText: 'Four battles are open. We are working on the rest.', play: 'Play', book: 'Book', quiz: 'Quiz', soon: 'Soon',
		end: 'Understanding the past helps us think about the future', foot: 'Runs in the browser, no account needed. Built on the open-source engine ', loading: 'Loading', starting: 'Starting…', failed: 'It did not start', reload: 'Try again',
		sides: { ussr: 'USSR', germany: 'Germany', britain: 'Britain', usa: 'USA' },
		names: { stalingrad: 'Stalingrad', kursk: 'Kursk', alamein: 'El Alamein', bulge: 'The Bulge' },
		months: ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'],
	},
};
const RED = '#ec3323', BLUE = '#1c4fff';
// Each battle: the pencil of its first and second side, the day it opens on, and the cell the page looks at on the first
// screen and while the days go by, with how close
const BATTLES = {
	stalingrad: { pencils: [RED, BLUE], play: ['ussr', 'germany'], day: 60, hero: [108, 80, 1.2], close: [112, 84, 1.45] },
	kursk: { pencils: [RED, BLUE], play: ['ussr', 'germany'], day: 0, hero: [72, 146, 1.02], close: [72, 140, 1.02] },
	alamein: { pencils: [BLUE, RED], play: ['britain', 'germany'], day: 1, hero: [150, 62, 1.35], close: [140, 62, 1.5] },
	bulge: { pencils: [BLUE, RED], play: ['usa', 'germany'], day: 6, hero: [104, 74, 1.1], close: [100, 76, 1.25] },
};
const SKIN = { paper: '247,249,252', ink: '#0f131b', water: '#2f7384', ring: '15,19,27', font: "'Historia Sans',system-ui,sans-serif", wash: 96, pace: 30, names: 3, still: true };
const QUESTION = 4; // the question of every battle's quiz that the page asks

const $ = id => document.getElementById(id);
const store = { get: k => { try { return localStorage.getItem('historia-' + k); } catch { return null; } }, set: (k, v) => { try { localStorage.setItem('historia-' + k, v); } catch { } } };
const loaded = {};
let root, t, lang = store.get('language') === 'en' ? 'en' : 'ka', chosenLanguage = !!store.get('language'), story, key, map, refs, touched, frame, quizzes = {}, clock, last = {};

function el(tag, cls, text, act) {
	const e = document.createElement(tag);
	if (cls) e.className = cls;
	if (text !== undefined) e.textContent = text;
	if (act) e.onclick = act;
	return e;
}

// The book's sheet is printed on warm paper: here the land is white and the roads grey. Water goes on a layer of its
// own, above the colours of the two sides, so that a blue army and a river never look the same.
const LAND = [247, 249, 252], ROAD = [220, 225, 234], WATER = [188, 222, 229];
function bright(sheet) {
	const canvas = () => { const c = document.createElement('canvas'); c.width = sheet.width; c.height = sheet.height; return c; };
	const land = canvas(), water = canvas(), x = land.getContext('2d', { willReadFrequently: true }), y = water.getContext('2d');
	x.drawImage(sheet, 0, 0);
	const im = x.getImageData(0, 0, land.width, land.height), wet = y.createImageData(land.width, land.height), d = im.data;
	for (let i = 0; i < d.length; i += 4) {
		const cold = (d[i + 2] - d[i] + 6) / 40, f = Math.min(1, Math.abs(cold));
		if (cold > 0) { wet.data.set(WATER, i); wet.data[i + 3] = 255 * f; }
		for (let k = 0; k < 3; k++) d[i + k] = cold > 0 ? LAND[k] : LAND[k] + (ROAD[k] - LAND[k]) * f;
	}
	x.putImageData(im, 0, 0);
	y.putImageData(wet, 0, 0);
	return { sheet: land, water };
}

const prepare = k => loaded[k] ||= load(k).then(({ book, sheet }) => ({ book, ...bright(sheet), colours: BATTLES[k].pencils }));
const events = () => map.book.events.filter(e => e.day >= map.first);
const eventAt = day => events().findLast(e => e.day <= day + 1e-6);

function date(day) {
	const s = map.book.start, d = new Date(Date.UTC(s[0], s[1] - 1, s[2] + Math.floor(day + 1e-6)));
	return `${d.getUTCDate()} ${t.months[d.getUTCMonth()]} ${d.getUTCFullYear()}`;
}

async function choose(k) {
	if (k === key) return;
	key = k;
	touched = false;
	for (const b of refs.tabs.children) b.ariaPressed = b.dataset.key === k;
	refs.map.classList.add('away');
	const [data] = await Promise.all([prepare(k), map && new Promise(r => setTimeout(r, 300))]);
	if (key !== k || !root) return;
	map = new BattleMap(data, lang, SKIN);
	map.day = map.want = BATTLES[k].day;
	refs.map.replaceChildren(map.canvas);
	size();
	map.view = { ...map.goal };
	const span = map.book.last - map.first;
	refs.rail.querySelectorAll('i').forEach(i => i.remove());
	refs.ticks = events().map(e => { const i = el('i'); i.style.left = `${(e.day - map.first) / span * 100}%`; i.day = e.day; refs.rail.prepend(i); return i; });
	refs.sides.replaceChildren(...map.book.sides[lang].map((n, i) => { const s = el('span', '', n); s.style.setProperty('--c', data.colours[i]); return s; }));
	refs.pick.replaceChildren(...BATTLES[k].play.map((n, i) => {
		const b = el('button', '', t.sides[n], () => launch(k));
		b.style.setProperty('--c', data.colours[i]);
		b.onpointerenter = b.onfocus = () => light(i);
		b.onpointerleave = b.onblur = () => light();
		return b;
	}));
	showDay();
	refs.map.classList.remove('away');
	quiz(k);
}

// ------------------------------------------------------------ the map behind the first screens

function size() {
	if (!map) return;
	const box = refs.map.getBoundingClientRect(), px = devicePixelRatio || 1;
	map.canvas.width = Math.round(box.width * px);
	map.canvas.height = Math.round(box.height * px);
	last.scene = null;
	scene();
}

// Shows one side's units and fades the other's
const light = side => { if (map) { map.side = side; map.dirty = true; } };

// Beside the words on a wide screen, below them on a narrow one
const around = (spot, down) => map.fillAround(...spot, ...root.clientWidth > 860 ? [.16, 0] : [0, down]);

// Which screen is being read decides where the map looks and what moves the calendar
function scene() {
	if (!map) return;
	const h = root.clientHeight, at = e => e.getBoundingClientRect();
	const now = at(refs.learn).top < h * .55 ? 'learn' : at(refs.join).top < h * .55 ? 'join' : at(refs.watch).top < h * .55 ? 'watch' : 'hero';
	if (now !== last.scene) {
		const b = BATTLES[key];
		refs.map.classList.toggle('low', now !== 'hero');
		map.side = undefined;
		if (now === 'hero') around(b.hero, .12);
		else if (now !== 'learn') around(b.close, .24);
		if (now === 'join') map.want = clamp(b.day, map.first, map.book.last);
		last.scene = now;
		ask();
	}
	if (now === 'watch') {
		const r = at(refs.watch), f = clamp((h * .4 - r.top) / (r.height - h * .9), 0, 1);
		map.want = map.first + f * (map.book.last - map.first);
	}
	last.seen = at(refs.war).top > 0;
}

function showDay() {
	const day = map.day, f = clamp((day - map.first) / (map.book.last - map.first), 0, 1), text = date(day), e = eventAt(day)?.text[lang] || '';
	for (const [node, value] of [[refs.date, text], [refs.date2, text], [refs.event, e], [refs.event2, e]]) if (node.textContent !== value) node.textContent = value;
	refs.knob.style.left = refs.done.style.width = `${f * 100}%`;
	for (const i of refs.ticks) i.className = i.day <= day ? 'past' : '';
	refs.rail.setAttribute('aria-valuetext', text);
	refs.rail.setAttribute('aria-valuenow', Math.round(f * 100));
}

function tick(now) {
	if (!root) return;
	frame = requestAnimationFrame(tick);
	const dt = Math.min(.05, (now - (clock || now)) / 1000);
	clock = now;
	if (!map || window.historiaOverlayOpen || !last.seen || refs.launch) return;
	// Until someone takes hold of the calendar it runs by itself, the whole battle in forty seconds
	if (last.scene === 'hero' && !touched && !still.matches) {
		map.want += dt * (map.book.last - map.first) / 40;
		if (map.want >= map.book.last) map.want = map.first;
	}
	if (map.frame(now)) showDay();
}

function rail() {
	const r = el('div', 'ld-rail');
	r.tabIndex = 0;
	for (const [k, v] of Object.entries({ role: 'slider', 'aria-label': t.calendar, 'aria-valuemin': 0, 'aria-valuemax': 100 })) r.setAttribute(k, v);
	refs.done = el('div', 'ld-done');
	refs.knob = el('div', 'ld-knob');
	r.append(refs.done, refs.knob);
	const move = e => { const b = r.getBoundingClientRect(); map.want = map.first + clamp((e.clientX - b.left) / b.width, 0, 1) * (map.book.last - map.first); };
	r.onpointerdown = e => { if (!map) return; touched = true; r.setPointerCapture(e.pointerId); move(e); };
	r.onpointermove = e => { if (map && e.buttons) move(e); };
	r.onkeydown = e => {
		const way = { ArrowRight: 1, ArrowUp: 1, ArrowLeft: -1, ArrowDown: -1 }[e.key];
		if (!way || !map) return;
		e.preventDefault();
		touched = true;
		map.want = clamp(map.want + way * (map.book.last - map.first) / 60, map.first, map.book.last);
	};
	return r;
}

// ------------------------------------------------------------ one question

async function quiz(k) {
	try { quizzes[k] ||= { q: (await (await fetch(`quiz/${k}.json`)).json())[QUESTION], wrong: [], done: false }; } catch { return; }
	if (k === key && root) ask();
}

function ask() {
	const z = quizzes[key];
	if (!z) return;
	const { q } = z, place = q.show.place, note = el('div', '', z.done ? q.explain[lang] : z.wrong.length ? t.wrong : '');
	note.setAttribute('aria-live', 'polite');
	refs.ask.replaceChildren(el('strong', '', q.q[lang]), ...q.options.map((o, i) => {
		const b = el('button', z.done && i === q.answer ? 'yes' : z.wrong.includes(i) ? 'no' : '', o[lang], () => { if (i === q.answer) z.done = true; else z.wrong.push(i); ask(); });
		b.disabled = z.done || z.wrong.includes(i);
		return b;
	}), note);
	if (last.scene !== 'learn') { map.named = new Set(); return; }
	map.want = clamp(q.show.day, map.first, map.book.last);
	const p = z.done && map.book.places[place];
	map.named = new Set(p ? [place] : []);
	around(p ? [p.x, p.y, 2.2] : BATTLES[key].close, .34);
	if (p) map.ping(place);
}

// ------------------------------------------------------------ the page

function war() {
	const s = el('section', 'ld-war'), from = Date.UTC(1940, 4, 1), to = Date.UTC(1945, 4, 8), at = d => (Date.parse(d) - from) / (to - from) * 100;
	const years = el('div', 'ld-years');
	const lines = [];
	for (let y = 1941; y < 1946; y++) {
		const n = el('span', '', String(y)), x = at(`${y}-01-01`);
		n.style.left = `${x}%`;
		years.append(n);
		lines.push(`linear-gradient(90deg, transparent ${x}%, #28303f ${x}% calc(${x}% + 1px), transparent calc(${x}% + 1px))`);
	}
	s.style.setProperty('--years', lines.join(','));
	s.append(el('h2', '', t.war), el('p', '', t.warText), years);
	for (const c of story) {
		const row = el('div', `ld-row${c.open ? ' open' : ''}`), name = el('div', 'ld-name', c.title[lang]), bar = el('div', 'ld-bar'), span = el('i'), acts = el('div', 'ld-acts');
		name.append(el('small', '', c.dates[lang]));
		span.style.left = `${at(c.from)}%`;
		span.style.width = `${at(c.to) - at(c.from)}%`;
		if (at(c.to) > 62) acts.style.right = `calc(${100 - at(c.from)}% + 18px)`; else acts.style.left = `calc(${at(c.to)}% + 22px)`;
		if (c.open) acts.append(el('button', '', t.play, () => launch(c.key)), el('button', '', t.book, () => overlay('book', c.key)), el('button', '', t.quiz, () => overlay('quiz', c.key)));
		else acts.append(el('span', '', t.soon));
		bar.append(span, acts);
		row.append(name, bar);
		s.append(row);
	}
	return s;
}

const overlay = (what, k) => window.dispatchEvent(new CustomEvent('historia', { detail: `historia:${what}:${k}:${lang}:0` }));

function draw() {
	t = TEXT[lang];
	refs = { tabs: el('div', 'ld-tabs'), map: el('div', 'ld-map'), sides: el('div', 'ld-sides'), date: el('div', 'ld-date'), event: el('div', 'ld-event'), date2: el('div', 'ld-date'), event2: el('div', 'ld-event'), pick: el('div', 'ld-pick'), ask: el('div', 'ld-ask'), ticks: [] };
	root.lang = lang;
	const top = el('header', 'ld-top'), logo = el('div', 'ld-logo');
	logo.append(el('i'), 'Historia');
	top.append(logo, el('button', 'ld-lang', t.other, () => { lang = lang === 'ka' ? 'en' : 'ka'; chosenLanguage = true; store.set('language', lang); const k = key; key = null; map = null; draw(); choose(k); }));

	const hero = el('section', 'ld-screen ld-hero'), say = el('div', 'ld-say'), go = el('div', 'ld-go'), time = el('div', 'ld-time'), now = el('div', 'ld-now');
	const start = el('button', 'ld-start', t.start, () => launch());
	start.id = 'play';
	go.append(start, el('button', 'ld-text', t.read, () => overlay('book', key)));
	say.append(el('h1', '', t.h1), el('p', '', t.lead), go);
	for (const k of Object.keys(BATTLES)) { const b = el('button', '', t.names[k], () => choose(k)); b.dataset.key = k; refs.tabs.append(b); }
	refs.rail = rail();
	now.append(refs.date, refs.event, refs.sides);
	time.append(refs.tabs, now, refs.rail);
	hero.append(say, time);

	const step = (cls, title, text, ...more) => { const s = el('section', `ld-screen ld-step ${cls}`), c = el('div', 'ld-card'); c.append(el('h2', '', title), el('p', '', text), ...more); s.append(c); return s; };
	refs.watch = step('long', t.watch, t.watchText, refs.date2, refs.event2);
	refs.join = step('', t.join, t.joinText, refs.pick);
	refs.learn = step('', t.learn, t.learnText, refs.ask);
	const story4 = el('div');
	story4.append(refs.map, hero, refs.watch, refs.join, refs.learn);

	refs.war = war();
	const end = el('section', 'ld-end'), foot = el('div', 'ld-foot', t.foot), engine = el('a', '', 'OpenRA'), endGo = el('div', 'ld-go');
	engine.href = 'https://www.openra.net';
	engine.target = '_blank'; engine.rel = 'noopener';
	foot.append(engine);
	endGo.append(el('button', 'ld-start', t.start, () => launch()));
	end.append(el('h2', '', t.end), endGo, foot);
	root.replaceChildren(top, story4, refs.war, end);
	last = { seen: true };
}

// ------------------------------------------------------------ starting the game

let started;
const start = new Promise(resolve => started = resolve);

function launch(k) {
	if (refs.launch) return;
	const box = refs.launch = el('div'), words = el('div', 'ld-load'), status = el('div'), again = el('button', '', t.reload, () => location.reload());
	box.id = 'launch'; status.id = 'status'; again.id = 'reload'; again.hidden = true;
	refs.front = el('div', 'ld-front');
	words.append(el('h2', '', k ? t.names[k] : 'Historia'), status, again);
	box.append(refs.front, words);
	root.append(box);
	showProgress();
	const args = k ? [`Historia.Open=${k}`] : [];
	if (chosenLanguage) args.push(`Game.Language=${lang}`);
	started(args);
}

let progress = 0;
function showProgress() {
	if (!refs?.launch) return;
	refs.front.style.width = `${progress * 100}%`;
	$('status').textContent = progress < 1 ? `${t.loading} ${Math.floor(progress * 100)}%` : t.starting;
}

// What main.js needs: the download's progress, the click that starts the game, its failure, and the end of the page
export const landing = {
	start,
	progress(p) { progress = p; showProgress(); },
	fail(error) {
		root.hidden = false;
		if (!refs.launch) launch();
		$('status').textContent = `${t.failed}: ${(error?.message ?? error).split('\n')[0]}`;
		$('reload').hidden = false;
	},
	close() { root.hidden = true; cancelAnimationFrame(frame); window.removeEventListener('resize', size); refs.map.replaceChildren(); map = null; },
};

async function open() {
	root = $('overlay');
	story = await (await fetch('book/story.json')).json();
	draw();
	root.addEventListener('scroll', scene, { passive: true });
	window.addEventListener('resize', size);
	frame = requestAnimationFrame(tick);
	await choose('stalingrad');
	document.fonts?.ready.then(() => { if (map) map.dirty = true; });
}
export const opened = open();
