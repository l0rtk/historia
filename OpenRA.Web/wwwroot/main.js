import { dotnet } from './_framework/dotnet.js';
import * as platform from './platform.js';

const $ = id => document.getElementById(id);

function fail(error) {
	console.error(error);
	$('overlay').hidden = false;
	$('play').hidden = true;
	$('bar').hidden = true;
	$('status').textContent = 'Something went wrong: ' + (error?.message ?? error).split('\n')[0];
	$('reload').hidden = false;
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
	const show = () => { $('bar').value = 0.6 * gameProgress + 0.4 * programProgress; };

	const [runtime, data] = await Promise.all([
		dotnet.withModuleConfig({
			onDownloadResourceProgress: (loaded, total) => { programProgress = total ? loaded / total : 0; show(); }
		}).create(),
		download('game.data', p => { gameProgress = Math.min(p, 1); show(); })
	]);

	runtime.setModuleImports('platform.js', platform);
	const exports = await runtime.getAssemblyExports(runtime.getConfig().mainAssemblyName);
	const program = exports.OpenRA.Platforms.Web.Program;
	await platform.prepare(data);

	// Browsers only allow sound after a click
	$('bar').hidden = true;
	$('status').textContent = '';
	$('play').hidden = false;
	await new Promise(resolve => $('play').onclick = resolve);
	$('play').hidden = true;
	$('status').textContent = 'Starting…';
	platform.startPlatform($('game'), () => runtime.localHeapViewU8());

	// Let the browser show the message before the game blocks it
	await new Promise(resolve => setTimeout(resolve, 50));
	program.Start([...new URLSearchParams(location.search)].map(([k, v]) => `${k}=${v}`));
	$('overlay').hidden = true;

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

$('reload').onclick = () => location.reload();
main().catch(fail);
