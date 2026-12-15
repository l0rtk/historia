# Historia

A fork of OpenRA. The game is the `ra` mod; work happens on `dev`, upstream's main branch is `bleed`.
Read `docs/how-historia-works.md` before changing engine, traits or game content: it maps each kind of change to its file.

.NET lives in `~/.dotnet`, so run `export PATH=$HOME/.dotnet:$PATH` first.
The original Red Alert art is not in git. It is in `~/.config/openra/Content`, put there by the desktop game's installer.

## Three ways it runs

| Version | Where the game runs | Code |
| --- | --- | --- |
| Desktop | Player's computer | `make`, then `./launch-game.sh Game.Mod=ra` |
| Browser | Player's browser, as WebAssembly | `OpenRA.Web/` |
| Stream | AWS server, sent as video, one player per server | `packaging/browser/` |

Browser is the one to develop. Stream came first and lagged on slow connections.

## Browser version

Same engine and mod files as desktop, so rule, map and art changes reach it with a rebuild.

- `WebPlatform.cs`, `WebGraphics.cs`, `Js.cs`: the C# half of graphics, sound and input. `wwwroot/platform.js` is the other half; a function changes in both `Js.cs` and `platform.js`.
- `Lua/Eluant.cs`: replaces the native Lua library with MoonSharp. Its public members must match the original Eluant's exactly (property stays property), because the game is compiled against the original. A mismatch only shows at runtime, as `Method not found`.
- `pack.py`: bundles the mods and original art into `game.data`.

Browsers have one thread and no sockets. A blocking wait (`Task.Wait`, `Thread.Join`, `Monitor.Wait`) freezes the page without an error. Give such code a path under `OperatingSystem.IsBrowser()`; search for that call to see the existing ones. Solo games use an in-process server through `LoopbackLink`. Online multiplayer does not work in the browser.

Build and run locally:

```
rm -rf .web/publish
dotnet publish OpenRA.Web -c Release        # add -p:Aot=true for the fast build (about 2.5 minutes, 70 MB program)
python3 OpenRA.Web/pack.py .web/publish/wwwroot/game.data
python3 -m http.server 8123 --bind 127.0.0.1 -d .web/publish/wwwroot
```

It is working when you can open the page, press Play and start a skirmish. Game errors appear in the browser console. Settings go in the URL, e.g. `?Debug.PerfText=True` shows the frame rate.

## AWS

One temporary test server in `eu-central-1`, account login through `aws login`. The same account runs unrelated servers: touch only instances named `historia-browser-*`.

`packaging/browser/deploy-aws.sh` starts a new server (about $0.20/hour) and prints the command that deletes it. The server **deletes itself after 4 hours**; set `HOURS` to change that. Its address, SSH key and login are in `~/.config/historia-aws/latest`, which stays out of git.

On the server, two Docker containers: `web` (Caddy, HTTPS) and `game` (the stream).

| Address | Serves |
| --- | --- |
| `/` | Stream |
| `/play/` | Browser version, static files from `~/site`, set up in `~/Caddyfile` |

The script only sets up `/`. `/play/` was added by hand, so a new server needs the Caddyfile route, the `~/site` mount and a password again.

Update `/play/` on a running server, after a build:

```
. ~/.config/historia-aws/latest
cd .web/publish/wwwroot
find . -type f ! -name '*.gz' ! -name '*.png' -exec gzip -kf9 {} +    # Caddy serves the .gz files, so stale ones hide an update
rsync -a --delete -e "ssh -i $key -o UserKnownHostsFile=$HOME/.config/historia-aws/known_hosts" ./ ubuntu@$ip:site/
```

## Not done yet

- The fast (`Aot`) build was only tried locally, not deployed.
- Big battles, sound and saved games are untested in the browser.
- The lobby's time limit option logs `Unknown variable: $minutes` in the browser.
