// The reading book of a battle: the story on the right page, and on the left a map that follows it through the
// calendar. Its data is made from the game's own battle files by tools/historia/make_book.py.
// The game opens it with a "historia:book:<battle>:<language>" link; the quiz adds ":<page>" (see openUrl in platform.js).
import { BattleMap, clamp, load, still } from './battle-map.js';

const TEXT = {
	en: {
		close: 'Close', smaller: 'Smaller text', larger: 'Larger text', night: 'Dark pages', day: 'Light pages', back: 'Previous page', next: 'Next page',
		play: 'Play', pause: 'Pause', before: 'Previous event', after: 'Next event', people: 'People', numbers: 'In numbers',
		myths: 'Did it really happen?', mythsText: 'Things people often say about this battle. Decide what you think first, then open the answer.',
		sources: 'See what the sources say', ending: 'How it ended', quiz: 'Take the quiz', again: 'Read from the start', to: 'to', start: 'Start reading', calendar: 'Calendar',
		months: ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'],
		names: { stalingrad: 'The Battle of Stalingrad', kursk: 'The Battle of Kursk', alamein: 'The Battle of El Alamein', bulge: 'The Battle of the Bulge' },
	},
	ka: {
		close: 'დახურვა', smaller: 'პატარა ტექსტი', larger: 'დიდი ტექსტი', night: 'მუქი ფურცლები', day: 'ღია ფურცლები', back: 'წინა გვერდი', next: 'შემდეგი გვერდი',
		play: 'გაშვება', pause: 'პაუზა', before: 'წინა მოვლენა', after: 'შემდეგი მოვლენა', people: 'ადამიანები', numbers: 'რიცხვებში',
		myths: 'მართლა ასე იყო?', mythsText: 'რას ამბობენ ხშირად ამ ბრძოლაზე. ჯერ თავად გადაწყვიტე, რას ფიქრობ, შემდეგ კი პასუხი გახსენი.',
		sources: 'ნახე, რას ამბობს წყაროები', ending: 'როგორ დასრულდა', quiz: 'გადადი ვიქტორინაზე', again: 'თავიდან წაკითხვა', to: '–', start: 'დაიწყე კითხვა', calendar: 'კალენდარი',
		months: ['იანვარი', 'თებერვალი', 'მარტი', 'აპრილი', 'მაისი', 'ივნისი', 'ივლისი', 'აგვისტო', 'სექტემბერი', 'ოქტომბერი', 'ნოემბერი', 'დეკემბერი'],
		names: { stalingrad: 'სტალინგრადის ბრძოლა', kursk: 'კურსკის ბრძოლა', alamein: 'ელ-ალამეინის ბრძოლა', bulge: 'არდენების ბრძოლა' },
	},
};
// The part of the map each chapter looks at: x, y, width, height in cells. Nothing given: the whole map.
const FOCUS = {
	stalingrad: [[0, 35, 152, 100], [88, 34, 66, 78], [92, 36, 60, 80], null, [34, 34, 118, 110]],
	kursk: [null, null, [22, 112, 92, 78], [0, 0, 112, 84], [0, 136, 120, 75]],
	bulge: [[118, 4, 78, 96], [84, 12, 98, 98], [4, 36, 132, 92], [68, 68, 74, 60], null],
	alamein: [[108, 22, 112, 129], [112, 22, 74, 66], [112, 22, 74, 66], [96, 22, 90, 78], null],
};
const store = { get: (k, d) => { try { return localStorage.getItem('historia-book-' + k) ?? d; } catch { return d; } }, set: (k, v) => { try { localStorage.setItem('historia-book-' + k, v); } catch { } } };

let root, book, s, t, frame;

function el(tag, cls, text, act) {
	const e = document.createElement(tag);
	if (cls) e.className = cls;
	if (text !== undefined) e.textContent = text;
	if (act) e.onclick = act;
	return e;
}

// ------------------------------------------------------------ calendar

function date(day, year) {
	const d = new Date(Date.UTC(book.start[0], book.start[1] - 1, book.start[2] + Math.floor(day + 1e-6)));
	return `${d.getUTCDate()} ${t.months[d.getUTCMonth()]}${year ? ' ' + d.getUTCFullYear() : ''}`;
}
const first = () => book.chapters[0].from;
const lastOf = c => c.to === book.last ? c.to : c.to - 0.02;
const events = () => book.events.filter(e => e.day >= first());

// ------------------------------------------------------------ the calendar's clock

function tick(now) {
	if (!root) return;
	frame = requestAnimationFrame(tick);
	const dt = Math.min(.1, (now - (s.clock || now)) / 1000);
	s.clock = now;
	if (s.playing) {
		s.map.want = Math.min(s.playing.to, s.map.want + dt * s.playing.speed);
		if (s.map.want >= s.playing.to) s.playing = null;
	}
	if (s.map.frame(now)) showDay();
}

function showDay() {
	const span = book.last - first(), f = clamp((s.map.day - first()) / span, 0, 1);
	s.hand.style.left = `${f * 100}%`;
	s.hand.classList.toggle('end', f > .8);
	s.hand.firstChild.textContent = date(s.map.day, true);
	s.cal.setAttribute('aria-valuetext', date(s.map.day, true));
	if (!s.caption) return;
	const list = events(), i = list.findLastIndex(e => e.day <= s.map.day + 1e-6);
	s.caption.replaceChildren(el('b', '', date(i >= 0 ? list[i].day : s.map.day, true)), document.createTextNode(i >= 0 ? list[i].text[s.lang] : ''));
	s.stepBack.disabled = i <= 0;
	s.stepOn.disabled = i >= list.length - 1;
	s.playButton.textContent = s.playing ? '❚❚' : '▶';
	s.playButton.title = s.playButton.ariaLabel = s.playing ? t.pause : t.play;
}

function goDay(day) { s.playing = null; s.map.want = clamp(day, first(), book.last); showDay(); }

function startPlay() {
	const c = chapterHere() || { from: first(), to: book.last };
	if (s.map.want >= lastOf(c) - .01 || s.map.want < c.from) s.map.want = c.from;
	const count = book.events.filter(e => e.day >= c.from && e.day < c.to).length;
	s.playing = { to: lastOf(c), speed: (c.to - c.from) / clamp(count * 1.7, 9, 32) };
	showDay();
}

function stepEvent(way) {
	const list = events(), i = list.findLastIndex(e => e.day <= s.map.day + 1e-6), e = list[clamp(i + way, 0, list.length - 1)];
	goDay(e.day);
}

// ------------------------------------------------------------ pages

const chapterHere = () => book.chapters[s.page - 1];
const PAGES = () => book.chapters.length + 4;

// [words](place:key) and [words](day:12) become links to the map
function prose(text) {
	const p = el('p');
	let from = 0;
	for (const m of text.matchAll(/\[([^\]]+)\]\((place|day):([^)]+)\)/g)) {
		p.append(text.slice(from, m.index));
		p.append(el('button', 'bk-link', m[1], () => m[2] === 'day' ? goDay(+m[3]) : s.map.ping(m[3])));
		from = m.index + m[0].length;
	}
	p.append(text.slice(from));
	return p;
}

function mapPage(page) {
	page.classList.add('has-map');
	const box = el('div', 'bk-map'), key = el('div', 'bk-key'), foot = el('div', 'bk-caption');
	box.append(s.map.canvas, key);
	book.sides[s.lang].forEach((n, i) => { const k = el('span'); const dot = el('i'); dot.style.background = s.map.colours[i]; k.append(dot, n); key.append(k); });
	s.caption = el('div');
	s.caption.setAttribute('aria-live', 'off');
	const tool = (sign, label, act) => { const b = el('button', 'bk-step', sign, act); b.title = b.ariaLabel = label; return b; };
	s.playButton = tool('▶', t.play, () => { if (s.playing) { s.playing = null; showDay(); } else startPlay(); });
	s.stepBack = tool('‹', t.before, () => stepEvent(-1));
	s.stepOn = tool('›', t.after, () => stepEvent(1));
	foot.append(s.playButton, s.caption, s.stepBack, s.stepOn);
	page.append(box, foot);
}

function fill(page, parts) { const x = el('div', 'bk-text'); x.append(...parts.filter(Boolean)); page.append(x); return x; }

function number(v) { return v.toLocaleString('en-US').replaceAll(',', s.lang === 'ka' ? '\u00a0' : ','); }

function draw(way) {
	const n = book.chapters.length, i = s.page, c = chapterHere(), L = s.lang;
	const old = s.right?.firstChild;
	const left = el('section', 'bk-page bk-left'), right = el('section', 'bk-page bk-right');
	s.caption = null;
	s.map.named = new Set([...JSON.stringify(c ? c.body : i === 0 ? book.opening : '').matchAll(/\(place:([\w-]+)\)/g)].map(m => m[1]));

	if (i <= n || i === n + 3) mapPage(left);
	if (i === 0) {
		const list = el('ol', 'bk-contents');
		book.chapters.forEach((ch, k) => {
			const li = el('li'), b = el('button', '', undefined, () => turn(k + 1));
			b.append(el('span', '', ch.title[L]), el('span', '', date(ch.from)));
			li.append(b); list.append(li);
		});
		fill(right, [el('div', 'bk-when', `${date(Math.max(0, first()), true)} ${t.to === '–' ? '–' : t.to} ${date(book.last, true)}`), el('h1', '', t.names[s.battle]), ...book.opening.map(p => prose(p[L])), list]);
	} else if (c) {
		const lead = el('p', 'bk-lead', c.lead[L]);
		fill(right, [el('div', 'bk-when', `${date(c.from)} – ${date(lastOf(c), true)}`), el('h2', '', c.title[L]), ...c.body.map(p => prose(p[L])), lead]);
	} else if (i === n + 1) {
		fill(left, [el('h2', '', t.people), ...book.people.map(p => {
			const d = el('div', 'bk-person');
			d.style.setProperty('--side', s.map.colours[p.side]);
			d.append(el('h3', '', p.name[L]), el('div', 'bk-role', p.role[L]), el('p', '', p.text[L]));
			return d;
		})]);
		fill(right, [el('h2', '', t.numbers), ...book.numbers.map(q => {
			const d = el('div', 'bk-count'), most = Math.max(...q.rows.map(r => r.hi));
			d.append(el('h3', '', q.label[L]));
			for (const r of q.rows) {
				const row = el('div', 'bk-row'), bar = el('div', 'bk-bar'), sure = el('i'), maybe = el('i');
				row.style.setProperty('--side', s.map.colours[r.side]);
				sure.style.width = `${r.lo / most * 100}%`; maybe.style.width = `${(r.hi - r.lo) / most * 100}%`;
				bar.append(sure, maybe);
				row.append(el('span', '', r.name[L]), bar, el('span', 'bk-value', r.lo === r.hi ? number(r.lo) : `${number(r.lo)} – ${number(r.hi)}`));
				d.append(row);
			}
			return d;
		})]);
	} else if (i === n + 2) {
		const myth = m => { const d = el('details', 'bk-myth'), q = el('summary', '', m.claim[L]); q.append(el('span', '', t.sources)); d.append(q, el('p', '', m.fact[L])); return d; };
		const half = Math.ceil(book.myths.length / 2);
		fill(left, [el('h2', '', t.myths), el('p', '', t.mythsText), ...book.myths.slice(0, half).map(myth)]);
		fill(right, book.myths.slice(half).map(myth));
	} else {
		const quiz = el('button', 'bk-main', t.quiz, () => { const b = s.battle, l = s.lang; close(); window.dispatchEvent(new CustomEvent('historia', { detail: `historia:quiz:${b}:${l}:0` })); });
		fill(right, [el('div', 'bk-when', date(book.last, true)), el('h2', '', t.ending), el('p', '', book.ending[L]), quiz, el('button', 'bk-main', t.again, () => turn(0))]);
	}

	s.spread.replaceChildren(left, right);
	s.right = right;
	if (way && old && !still.matches) {
		const sheet = el('div', `bk-sheet${way < 0 ? ' back' : ''}`);
		if (way > 0) sheet.append(old);
		sheet.onanimationend = () => sheet.remove();
		s.spread.append(sheet);
	}
	s.back.disabled = i === 0;
	s.next.disabled = i === PAGES() - 1;
	s.segments.forEach((g, k) => g.classList.toggle('now', k === i - 1));
	if (left.classList.contains('has-map')) s.map.resize(focus());
	showDay();
}

function turn(to) {
	to = clamp(to, 0, PAGES() - 1);
	if (to === s.page) return;
	const way = Math.sign(to - s.page);
	s.page = to;
	store.set(`page-${s.battle}`, to);
	s.playing = null;
	const c = chapterHere();
	if (c) { s.map.want = c.from; if (!still.matches) s.playAfter = setTimeout(() => { if (root && chapterHere() === c) startPlay(); }, 1100); }
	else if (to === 0) s.map.want = Math.max(0, first());
	else if (to === PAGES() - 1) s.map.want = book.last;
	draw(way);
}

const focus = () => s.page >= 1 ? FOCUS[s.battle]?.[s.page - 1] : null;

function frameOf() {
	const top = el('div', 'bk-top'), foot = el('div', 'bk-foot');
	const tool = (text, label, act) => { const b = el('button', 'bk-tool', text, act); b.title = b.ariaLabel = label; return b; };
	const size = by => { s.size = clamp(s.size + by, 14, 26); root.style.setProperty('--size', s.size + 'px'); store.set('size', s.size); };
	const night = tool('', '', () => { s.night = !s.night; store.set('night', +s.night); dress(); });
	const dress = () => { root.classList.toggle('night', s.night); night.textContent = s.night ? '☀' : '☾'; night.title = night.ariaLabel = s.night ? t.day : t.night; };
	top.append(el('span', 'bk-name', t.names[s.battle]), tool('A−', t.smaller, () => size(-1)), tool('A+', t.larger, () => size(1)), night, tool('×', t.close, close));
	dress();
	s.spread = el('div', 'bk-spread');
	s.back = el('button', 'bk-turn', `‹ ${t.back}`, () => turn(s.page - 1));
	s.next = el('button', 'bk-turn', `${t.next} ›`, () => turn(s.page + 1));

	// The calendar: every chapter as long as it really was
	s.cal = el('div', 'bk-cal');
	s.cal.tabIndex = 0;
	s.cal.setAttribute('role', 'slider');
	s.cal.setAttribute('aria-label', t.calendar);
	const span = book.last - first(), place = d => `${clamp((d - first()) / span, 0, 1) * 100}%`;
	s.segments = book.chapters.map((c, k) => {
		const g = el('div', 'bk-seg', c.title[s.lang]);
		g.title = c.title[s.lang];
		g.style.left = place(c.from); g.style.width = `${(c.to - c.from) / span * 100}%`;
		s.cal.append(g);
		return g;
	});
	for (const e of events()) { const k = el('div', 'bk-tick'); k.style.left = place(e.day); s.cal.append(k); }
	s.hand = el('div', 'bk-hand');
	s.hand.append(el('span'));
	s.cal.append(s.hand);
	let moved = false;
	const seek = e => {
		const r = s.cal.getBoundingClientRect(), day = first() + clamp((e.clientX - r.left) / r.width, 0, 1) * span, k = book.chapters.findIndex(c => day < c.to);
		if (k >= 0 && s.page !== k + 1 && !moved) { turn(k + 1); clearTimeout(s.playAfter); }
		goDay(day);
	};
	s.cal.onpointerdown = e => { moved = false; s.cal.setPointerCapture(e.pointerId); seek(e); moved = true; };
	s.cal.onpointermove = e => { if (e.buttons) seek(e); };
	foot.append(s.back, s.cal, s.next);
	root.append(top, s.spread, foot);
}

function onKey(e) {
	if (!root) return;
	if (e.key === 'Escape') close();
	else if (e.target === s.cal && (e.key === 'ArrowRight' || e.key === 'ArrowLeft')) stepEvent(e.key === 'ArrowRight' ? 1 : -1);
	else if (e.key === 'ArrowRight' || e.key === 'PageDown') turn(s.page + 1);
	else if (e.key === 'ArrowLeft' || e.key === 'PageUp') turn(s.page - 1);
	else return;
	e.preventDefault();
}

export function close() {
	cancelAnimationFrame(frame);
	clearTimeout(s?.playAfter);
	window.removeEventListener('keydown', onKey);
	window.removeEventListener('resize', onResize);
	root?.remove();
	root = null;
	window.historiaOverlayOpen = false;
}
function onResize() { if (root && s.map.canvas.isConnected) s.map.resize(focus()); }

async function open(battle, lang, at) {
	let data;
	try { data = await load(battle); } catch { return; }
	if (root) close();
	book = data.book;
	lang = TEXT[lang] ? lang : 'en';
	t = TEXT[lang];
	const page = clamp(+(at || store.get(`page-${battle}`, 0)) || 0, 0, book.chapters.length + 3);
	s = { battle, lang, page, map: new BattleMap(data, lang), size: clamp(+store.get('size', 18) || 18, 14, 26), night: store.get('night', '0') === '1' };
	s.map.want = s.map.day = page === book.chapters.length + 3 ? book.last : chapterHere() ? chapterHere().from : Math.max(0, first());
	root = el('div');
	root.id = 'book';
	root.className = 'historia-book';
	root.lang = lang;
	root.setAttribute('role', 'dialog');
	root.setAttribute('aria-label', t.names[battle]);
	root.style.setProperty('--size', s.size + 'px');
	for (const type of ['mousedown', 'mouseup', 'wheel', 'contextmenu']) root.addEventListener(type, e => e.stopPropagation());
	window.historiaOverlayOpen = true;
	window.addEventListener('keydown', onKey);
	window.addEventListener('resize', onResize);
	frameOf();
	document.body.append(root);
	draw(0);
	s.next.focus({ preventScroll: true, focusVisible: false });
	document.fonts?.ready.then(() => { if (root) s.map.dirty = true; });
	frame = requestAnimationFrame(tick);
}

window.addEventListener('historia', e => {
	const [, what, battle, lang, at] = e.detail.split(':');
	if (what === 'book') open(battle, lang, at);
});
