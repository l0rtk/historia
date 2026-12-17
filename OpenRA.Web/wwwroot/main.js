import { dotnet } from './_framework/dotnet.js';
import * as platform from './platform.js';
import { landing, opened } from './landing.js';

const $ = id => document.getElementById(id);

function fail(error) {
	console.error(error);
	landing.fail(error);
}

async function download(url, progress) {
	const response = await fetch(url);
	if (!response.ok) throw new Error(`Could not download ${url} (${response.status})`);
	const total = +response.headers.get('X-Full-Size') || +response.headers.get('Content-Length');
	const chunks = [];
	let received = 0;
	for (const reader = response.body.getReader(); ;) {
		const { done, value } = await reader.read();
		if (done) break;
		chunks.push(value);
		received += value.length;
		if (total) progress(received / total);
	}
	const data = new Uint8Array(received);
	let position = 0;
	for (const c of chunks) {
		data.set(c, position);
		position += c.length;
	}
	return data;
}

async function main() {
	let gameProgress = 0, programProgress = 0;
	const show = () => landing.progress(0.5 * gameProgress + 0.5 * programProgress);

	// The game (45 MB) comes down while the page is being read. On a phone or a saving connection only once it is asked for.
	await opened;
	const net = navigator.connection, careful = net?.saveData || /2g|3g/.test(net?.effectiveType) || matchMedia('(pointer: coarse)').matches;
	await Promise.race([landing.start, careful ? new Promise(() => { }) : new Promise(resolve => setTimeout(resolve, 1500))]);

	dotnet.withModuleConfig({
		onDownloadResourceProgress: (loaded, total) => { programProgress = total ? loaded / total : 0; show(); }
	});
	const [data] = await Promise.all([download('game.data', p => { gameProgress = Math.min(p, 1); show(); }), dotnet.download()]);

	// Browsers only allow sound after a click. Starting also stops the page for a moment, so it waits for that click too.
	const chosen = await landing.start;
	landing.progress(1);
	// On a touch screen a finger drags the map (platform.js), and no mouse waits at the screen's edge
	if (matchMedia('(pointer: coarse)').matches) chosen.push('Game.MouseScroll=Standard', 'Game.ViewportEdgeScroll=False');
	await new Promise(resolve => setTimeout(resolve, 400));
	const runtime = await dotnet.create();
	runtime.setModuleImports('platform.js', platform);
	const exports = await runtime.getAssemblyExports(runtime.getConfig().mainAssemblyName);
	const program = exports.OpenRA.Platforms.Web.Program;
	await platform.prepare(data);

	platform.startPlatform($('game'), () => runtime.localHeapViewU8());

	// Let the browser show the message before the game blocks it
	await new Promise(resolve => setTimeout(resolve, 50));
	program.Start([...new URLSearchParams(location.search)].map(([k, v]) => `${k}=${v}`).concat(chosen));
	landing.close();

	window.addEventListener('pagehide', () => program.Save());
	window.addEventListener('beforeunload', e => e.preventDefault());

	const frame = () => {
		try {
			program.Frame();
			requestAnimationFrame(frame);
		} catch (e) {
			fail(e);
		}
	};
	requestAnimationFrame(frame);
}

main().catch(fail);
