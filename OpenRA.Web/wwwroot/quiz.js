// The quiz that follows a battle, and the helper beside it. The game asks for it by opening a "historia:" link
// (see openUrl in platform.js); the page draws it over the canvas.
// The helper is a small service (tools/historia/tutor/server.py) that gives hints and never the answer.
const TEXT = {
	en: {
		title: 'Quiz', of: 'of', close: 'Close', next: 'Next question', finish: 'See the result', again: 'Try again',
		wrong: 'Not quite. Try another answer, or ask the helper for a hint.', right: 'Correct.',
		helper: 'Helper', helperIntro: 'Stuck? Ask me. I will not tell you the answer, but I will help you find it.',
		hint: 'Give me a hint', send: 'Send', placeholder: 'Ask a question…', thinking: 'Thinking…',
		offline: 'The helper is not available here yet.', result: 'right on the first try', done: 'Well done.',
	},
	ka: {
		title: 'ვიქტორინა', of: '/', close: 'დახურვა', next: 'შემდეგი კითხვა', finish: 'შედეგის ნახვა', again: 'თავიდან',
		wrong: 'არა, ეს არ არის. სცადე სხვა პასუხი ან დამხმარეს მინიშნება სთხოვე.', right: 'სწორია.',
		helper: 'დამხმარე', helperIntro: 'გაგიჭირდა? მკითხე. პასუხს არ გეტყვი, მაგრამ მის პოვნაში დაგეხმარები.',
		hint: 'მომეცი მინიშნება', send: 'გაგზავნა', placeholder: 'დასვი კითხვა…', thinking: 'ვფიქრობ…',
		offline: 'დამხმარე აქ ჯერ არ არის ხელმისაწვდომი.', result: 'პირველივე ცდაზე სწორი', done: 'ყოჩაღ.',
	},
};

// Where the helper listens: beside a page served from this computer, or at /tutor on the site itself
const local = ['127.0.0.1', 'localhost', '[::1]'].includes(location.hostname);
const tutorUrl = () => local ? 'http://127.0.0.1:8140/tutor' : '/tutor';

let root, state;

function el(tag, cls, text) {
	const e = document.createElement(tag);
	if (cls) e.className = cls;
	if (text !== undefined) e.textContent = text;
	return e;
}

function close() {
	root?.remove();
	root = null;
	window.historiaOverlayOpen = false;
}

function render() {
	const t = TEXT[state.lang], q = state.questions[state.index];
	root.replaceChildren();
	const box = el('div', 'quiz-box');
	root.append(box);

	const head = el('div', 'quiz-head');
	head.append(el('span', 'quiz-title', t.title), el('span', 'quiz-count', state.finished ? '' : `${state.index + 1} ${t.of} ${state.questions.length}`));
	const x = el('button', 'quiz-x', '×');
	x.title = t.close;
	x.onclick = close;
	head.append(x);
	box.append(head);

	if (state.finished) {
		const main = el('div', 'quiz-main');
		main.append(el('div', 'quiz-score', `${state.firstTry} / ${state.questions.length}`), el('div', 'quiz-note', t.result), el('div', 'quiz-note', t.done));
		const row = el('div', 'quiz-row');
		const again = el('button', 'quiz-btn', t.again), done = el('button', 'quiz-btn', t.close);
		again.onclick = () => start(state.battle, state.lang);
		done.onclick = close;
		row.append(again, done);
		main.append(row);
		box.append(main);
		return;
	}

	const body = el('div', 'quiz-body'), main = el('div', 'quiz-main'), side = el('div', 'quiz-side');
	body.append(main, side);
	box.append(body);

	main.append(el('div', 'quiz-q', q.q[state.lang]));
	q.options.forEach((o, i) => {
		const b = el('button', 'quiz-opt', o[state.lang]);
		if (state.wrong.includes(i)) { b.classList.add('wrong'); b.disabled = true; }
		if (state.solved) { b.disabled = true; if (i === q.answer) b.classList.add('right'); }
		b.onclick = () => choose(i);
		main.append(b);
	});

	if (state.solved) {
		main.append(el('div', 'quiz-explain', `${t.right} ${q.explain[state.lang]}`));
		const next = el('button', 'quiz-btn primary', state.index + 1 < state.questions.length ? t.next : t.finish);
		next.onclick = () => {
			if (state.index + 1 < state.questions.length) Object.assign(state, { index: state.index + 1, wrong: [], solved: false, chat: [] });
			else state.finished = true;
			render();
		};
		main.append(next);
	} else if (state.wrong.length) main.append(el('div', 'quiz-feedback', t.wrong));

	side.append(el('div', 'quiz-side-title', t.helper));
	const log = el('div', 'quiz-log');
	log.append(el('div', 'quiz-msg tutor', t.helperIntro));
	for (const m of state.chat) log.append(el('div', `quiz-msg ${m.role}`, m.text));
	if (state.waiting) log.append(el('div', 'quiz-msg tutor waiting', t.thinking));
	side.append(log);

	const hint = el('button', 'quiz-btn', t.hint);
	hint.disabled = state.waiting || state.solved;
	hint.onclick = () => ask('');
	const form = el('form', 'quiz-form'), input = el('input', 'quiz-input');
	input.placeholder = t.placeholder;
	input.maxLength = 400;
	input.disabled = state.waiting || state.solved;
	const send = el('button', 'quiz-btn', t.send);
	send.disabled = state.waiting || state.solved;
	form.append(input, send);
	form.onsubmit = e => { e.preventDefault(); if (input.value.trim()) ask(input.value.trim()); };
	side.append(hint, form);
	log.scrollTop = log.scrollHeight;
	if (state.focusInput && !input.disabled) input.focus();
}

function choose(i) {
	const q = state.questions[state.index];
	if (i === q.answer) {
		state.solved = true;
		if (!state.wrong.length) state.firstTry++;
	} else state.wrong.push(i);
	state.focusInput = false;
	render();
}

async function ask(message) {
	const t = TEXT[state.lang], asked = state.index;
	if (message) state.chat.push({ role: 'student', text: message });
	state.waiting = true;
	state.focusInput = true;
	render();
	let reply;
	try {
		const response = await fetch(tutorUrl(), {
			method: 'POST',
			headers: { 'Content-Type': 'application/json' },
			body: JSON.stringify({ battle: state.battle, index: asked, lang: state.lang, wrong: state.wrong, message, history: state.chat.slice(-8) }),
		});
		if (!response.ok) throw new Error(response.status);
		reply = (await response.json()).reply;
	} catch {
		reply = t.offline;
	}
	if (!root || state.index !== asked) return;
	state.waiting = false;
	state.chat.push({ role: 'tutor', text: reply });
	render();
}

async function start(battle, lang) {
	let questions;
	try {
		const response = await fetch(`quiz/${battle}.json`);
		if (!response.ok) return;
		questions = await response.json();
	} catch { return; }

	lang = TEXT[lang] ? lang : 'en';
	state = { battle, lang, questions, index: 0, wrong: [], solved: false, finished: false, firstTry: 0, chat: [], waiting: false, focusInput: false };
	if (!root) {
		root = el('div');
		root.id = 'quiz';
		// Keys and clicks here belong to the quiz, not to the game underneath
		for (const type of ['mousedown', 'mouseup', 'wheel', 'contextmenu']) root.addEventListener(type, e => e.stopPropagation());
		document.body.append(root);
	}
	window.historiaOverlayOpen = true;
	render();
}

// "historia:quiz:<battle>:<language>:<seconds to wait>"
window.addEventListener('historia', e => {
	const [, what, battle, lang, wait] = e.detail.split(':');
	if (what === 'quiz') setTimeout(() => start(battle, lang), 1000 * (Number(wait) || 0));
});
