// The quiz that follows a battle, set as two pages of its book. On the left is a blank map of the battlefield, like a
// school contour map: a right answer brings it to life at the day and place the question was about. On the right is the
// question, with a helper under it that gives hints and never the answer (tools/historia/tutor/server.py).
// The game opens it with a "historia:quiz:<battle>:<language>:<seconds to wait>" link (see openUrl in platform.js).
import { BattleMap, load } from './battle-map.js';

const TEXT = {
	en: {
		title: 'Quiz', close: 'Close', next: 'Next question', finish: 'See your result', again: 'Try again', letters: 'ABCD',
		right: 'Correct', wrong: 'Not that one. Try again, or ask for a hint.', blank: 'Answer correctly and the map comes to life.',
		helper: 'Stuck? I will help you find the answer, but I will not tell you.', hint: 'Give me a hint', more: 'Another hint', send: 'Send', placeholder: 'Or ask your own question', thinking: 'Thinking…',
		offline: 'The helper cannot answer right now. Try again in a minute.', resultOf: n => `of ${n} right on the first try`,
		results: [[1, 'You know this battle.'], [.6, 'A good result. Read the marked parts once more.'], [0, 'Read the story, then try again. It will be much easier.']],
		read: 'Read about it', first: 'First try', later: n => `${n + 1} tries`, book: 'Open the book', question: (i, n) => `Question ${i} of ${n}`,
		months: ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'],
	},
	ka: {
		title: 'ვიქტორინა', close: 'დახურვა', next: 'შემდეგი კითხვა', finish: 'ნახე შედეგი', again: 'სცადე თავიდან', letters: 'აბგდ',
		right: 'სწორია', wrong: 'ეს არ არის. სცადე კიდევ, ან მინიშნება ითხოვე.', blank: 'სწორად უპასუხე და რუკა გაცოცხლდება.',
		helper: 'გაგიჭირდა? პასუხის პოვნაში დაგეხმარები, მაგრამ თავად პასუხს არ გეტყვი.', hint: 'მომეცი მინიშნება', more: 'კიდევ ერთი მინიშნება', send: 'გაგზავნა', placeholder: 'ან შენი კითხვა დასვი', thinking: 'ვფიქრობ…',
		offline: 'დამხმარე ახლა ვერ გპასუხობს. ერთ წუთში სცადე.', resultOf: n => `${n}-დან პირველივე ცდაზე სწორია`,
		results: [[1, 'ეს ბრძოლა კარგად იცი.'], [.6, 'კარგი შედეგია. მონიშნული ნაწილები კიდევ ერთხელ წაიკითხე.'], [0, 'წაიკითხე ამბავი და მერე თავიდან სცადე. ბევრად გაგიადვილდება.']],
		read: 'წაიკითხე ამაზე', first: 'პირველი ცდა', later: n => `${n + 1} ცდა`, book: 'გახსენი წიგნი', question: (i, n) => `კითხვა ${i} / ${n}`,
		months: ['იანვარი', 'თებერვალი', 'მარტი', 'აპრილი', 'მაისი', 'ივნისი', 'ივლისი', 'აგვისტო', 'სექტემბერი', 'ოქტომბერი', 'ნოემბერი', 'დეკემბერი'],
	},
};

// Where the helper listens: beside a page served from this computer, or at /tutor on the site itself
const local = ['127.0.0.1', 'localhost', '[::1]'].includes(location.hostname);
const tutorUrl = () => local ? 'http://127.0.0.1:8140/tutor' : '/tutor';

let root, s, t, frame;

function el(tag, cls, text, act) {
	const e = document.createElement(tag);
	if (cls) e.className = cls;
	if (text !== undefined) e.textContent = text;
	if (act) e.onclick = act;
	return e;
}

function close() {
	cancelAnimationFrame(frame);
	window.removeEventListener('keydown', onKey);
	window.removeEventListener('resize', onResize);
	root?.remove();
	root = null;
	window.historiaOverlayOpen = false;
}

const question = () => s.questions[s.index];
const onResize = () => { if (root && s.map?.canvas.isConnected) s.map.resize(); };

function date(day) {
	const b = s.map.book.start, d = new Date(Date.UTC(b[0], b[1] - 1, b[2] + Math.floor(day + 1e-6)));
	return `${d.getUTCDate()} ${t.months[d.getUTCMonth()]} ${d.getUTCFullYear()}`;
}

function openBook(page) {
	const { battle, lang } = s;
	close();
	window.dispatchEvent(new CustomEvent('historia', { detail: `historia:book:${battle}:${lang}:${page}` }));
}

// The map: blank until the question is answered, then at the day and place it was about
function showMap() {
	if (!s.map) return;
	const { day, place } = question().show, solved = s.solved;
	s.map.mute = !solved;
	s.map.named = new Set(solved && place ? [place] : []);
	s.map.look();
	if (s.finished) Object.assign(s.map, { named: new Set(), ringed: null, want: s.map.book.last, day: s.map.book.last });
	else if (solved) {
		s.map.want = s.map.day = day;
		if (place) s.map.ping(place, 1.7);
	}
	s.map.dirty = true;
}

function draw() {
	const q = question(), n = s.questions.length, L = s.lang;
	const left = el('section', 'bk-page bk-left has-map'), right = el('section', 'bk-page bk-right'), body = el('div', 'bk-text qz');
	right.append(body);
	s.steps.forEach((b, i) => { b.className = `qz-step${!s.finished && i === s.index ? ' now' : ''}${s.tries[i] === undefined ? '' : s.tries[i] ? ' helped' : ' good'}`; });

	const box = el('div', 'bk-map'), caption = el('div', 'bk-caption');
	if (s.map) {
		box.append(s.map.canvas);
		if (s.solved || s.finished) {
			const key = el('div', 'bk-key');
			s.map.book.sides[L].forEach((name, i) => { const k = el('span'), dot = el('i'); dot.style.background = s.map.colours[i]; k.append(dot, name); key.append(k); });
			box.append(key);
		}
	}
	const note = el('div', '', s.finished ? '' : s.solved ? '' : t.blank);
	if (s.map && s.solved && !s.finished) note.append(el('b', '', date(q.show.day)), q.show.place ? s.map.book.places[q.show.place].name[L] : '');
	caption.append(note);
	left.append(box, caption);

	if (s.finished) drawResult(body);
	else {
		body.append(el('div', 'bk-when', t.question(s.index + 1, n)), el('h2', 'qz-q', q.q[L]));
		const list = el('div', 'qz-options');
		q.options.forEach((o, i) => {
			const b = el('button', 'qz-option', undefined, () => choose(i));
			b.append(el('span', 'qz-letter', t.letters[i]), el('span', '', o[L]));
			if (s.wrong.includes(i)) { b.classList.add('wrong'); b.disabled = true; }
			if (s.solved) { b.disabled = true; b.classList.add(i === q.answer ? 'right' : 'rest'); }
			list.append(b);
		});
		body.append(list);
		if (s.solved) {
			const why = el('div', 'qz-why');
			why.append(el('b', '', t.right), el('p', '', q.explain[L]));
			const go = el('button', 'bk-main', s.index + 1 < n ? t.next : t.finish, advance);
			body.append(why, go);
			s.go = go;
		} else drawHelper(body);
	}
	s.spread.replaceChildren(left, right);
	if (s.map) { s.map.resize(); showMap(); }
	if (s.solved && !s.finished) s.go.focus({ preventScroll: true });
}

function drawHelper(body) {
	const box = el('div', 'qz-helper'), log = el('div', 'qz-log');
	log.setAttribute('aria-live', 'polite');
	if (s.wrong.length) box.append(el('div', 'qz-wrong', t.wrong));
	log.append(el('div', 'qz-msg', t.helper));
	for (const m of s.chat) log.append(el('div', `qz-msg ${m.role}`, m.text));
	if (s.waiting) log.append(el('div', 'qz-msg waiting', t.thinking));
	const form = el('form', 'qz-form'), input = el('input', 'qz-input');
	const hint = el('button', 'qz-hint', s.chat.some(m => m.role === 'tutor') ? t.more : t.hint, () => ask(''));
	hint.type = 'button';
	const send = el('button', 'qz-send', t.send);
	input.placeholder = t.placeholder;
	input.ariaLabel = t.placeholder;
	input.maxLength = 400;
	input.value = s.draft;
	input.oninput = () => { s.draft = input.value; send.disabled = s.waiting || !s.draft.trim(); };
	hint.disabled = input.disabled = s.waiting;
	send.disabled = s.waiting || !s.draft.trim();
	form.append(hint, input, send);
	form.onsubmit = e => { e.preventDefault(); if (s.draft.trim()) ask(s.draft.trim()); };
	box.append(log, form);
	body.append(box);
	requestAnimationFrame(() => { log.scrollTop = log.scrollHeight; if (s.typed && !input.disabled) input.focus({ preventScroll: true }); });
}

function drawResult(body) {
	const n = s.questions.length, good = s.tries.filter(x => x === 0).length;
	const score = el('div', 'qz-score');
	score.append(el('strong', '', String(good)), el('span', '', t.resultOf(n)));
	const list = el('ol', 'qz-review');
	s.questions.forEach((q, i) => {
		const li = el('li', s.tries[i] ? 'helped' : 'good'), words = el('div');
		words.append(el('span', '', q.q[s.lang]), el('b', '', q.options[q.answer][s.lang]));
		li.append(words);
		if (s.tries[i]) li.append(el('button', 'bk-link', t.read, () => openBook(q.read)));
		else li.append(el('span', 'qz-try', t.first));
		list.append(li);
	});
	const ends = el('div', 'qz-ends');
	ends.append(el('button', 'bk-main', t.again, () => start(s.battle, s.lang)), el('button', 'bk-main', t.book, () => openBook(0)));
	body.append(score, el('p', '', t.results.find(([least]) => good / n >= least)[1]), list, ends);
}

function choose(i) {
	if (s.solved || s.finished || s.wrong.includes(i)) return;
	if (i === question().answer) { s.solved = true; s.tries[s.index] = s.wrong.length; } else s.wrong.push(i);
	s.typed = false;
	draw();
}

function advance() {
	if (s.index + 1 < s.questions.length) Object.assign(s, { index: s.index + 1, wrong: [], solved: false, chat: [], draft: '', waiting: false, typed: false });
	else s.finished = true;
	draw();
}

async function ask(message) {
	const asked = s.index, mine = s;
	if (message) s.chat.push({ role: 'student', text: message });
	Object.assign(s, { waiting: true, draft: '', typed: !!message });
	draw();
	let reply;
	try {
		const response = await fetch(tutorUrl(), {
			method: 'POST',
			headers: { 'Content-Type': 'application/json' },
			body: JSON.stringify({ battle: s.battle, index: asked, lang: s.lang, wrong: s.wrong, message, history: s.chat.slice(-8) }),
		});
		if (!response.ok) throw new Error(response.status);
		reply = (await response.json()).reply;
	} catch {
		reply = t.offline;
	}
	if (!root || s !== mine || s.index !== asked || s.solved) return;
	s.waiting = false;
	s.chat.push({ role: 'tutor', text: reply });
	draw();
}

function onKey(e) {
	if (!root) return;
	if (e.key === 'Escape') return close();
	if (e.target.tagName === 'INPUT' || s.finished || e.ctrlKey || e.metaKey || e.altKey) return;
	const i = '1234'.indexOf(e.key);
	if (e.key.length === 1 && i >= 0) choose(i);
}

function tick(now) {
	if (!root) return;
	frame = requestAnimationFrame(tick);
	s.map?.frame(now);
}

async function start(battle, lang) {
	let questions, data;
	try {
		const response = await fetch(`quiz/${battle}.json`);
		if (!response.ok) return;
		questions = await response.json();
	} catch { return; }
	try { data = await load(battle); } catch { /* the quiz works without its map */ }

	if (root) close();
	lang = TEXT[lang] ? lang : 'en';
	t = TEXT[lang];
	s = { battle, lang, questions, index: 0, wrong: [], tries: [], solved: false, finished: false, chat: [], draft: '', waiting: false, typed: false, map: data ? new BattleMap(data, lang) : null };
	root = el('div', 'historia-book');
	root.id = 'quiz';
	root.lang = lang;
	root.setAttribute('role', 'dialog');
	root.setAttribute('aria-label', t.title);
	// Keys and clicks here belong to the quiz, not to the game underneath
	for (const type of ['mousedown', 'mouseup', 'wheel', 'contextmenu']) root.addEventListener(type, e => e.stopPropagation());
	const top = el('div', 'bk-top'), steps = el('div', 'qz-steps'), x = el('button', 'bk-tool', '×', close);
	x.title = x.ariaLabel = t.close;
	s.steps = questions.map((_, i) => { const d = el('span', 'qz-step'); d.title = t.question(i + 1, questions.length); steps.append(d); return d; });
	top.append(el('span', 'bk-name', t.title), steps, x);
	s.spread = el('div', 'bk-spread');
	root.append(top, s.spread);
	window.historiaOverlayOpen = true;
	window.addEventListener('keydown', onKey);
	window.addEventListener('resize', onResize);
	document.body.append(root);
	draw();
	document.fonts?.ready.then(() => { if (root && s.map) s.map.dirty = true; });
	frame = requestAnimationFrame(tick);
}

window.addEventListener('historia', e => {
	const [, what, battle, lang, wait] = e.detail.split(':');
	if (what === 'quiz') setTimeout(() => start(battle, lang), 1000 * (Number(wait) || 0));
});
