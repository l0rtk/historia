# Browser test drivers

Headless Chrome tests against the local browser build (`tools/historia/web.sh build`, served on port 8123).
They need `playwright-core` (`npm i playwright-core` in this folder) and Chrome installed.

- `drive.js <url> <outDir> '<steps>'`: clicks, keys and screenshots; prints the page console. Step syntax is at the top of the file.
- `watch_run.sh <name>`: one full Watch run at normal speed, choosing "Skip all" at El Alamein's first key moment, with a screenshot at the start and end of each chapter. Prints the script's own `historia ...` log lines (date, tick, unit counts, landmark holders).

- `play_run.sh <scenario>`: one Play game at 4x speed driven by scripted orders (two idle games and one planned win per side). Prints who won.

Both take the battle from `BATTLE` (`stalingrad`, the default, `kursk`, `alamein` or `bulge`): `BATTLE=kursk ./watch_run.sh run1`.
El Alamein's sides are Britain and Germany, so its Play scenarios are `britain-idle`, `germany-idle`, `britain-win` and `germany-win`.
In the Bulge the first side is the USA: its Play scenarios are `usa-idle` and `usa-win`.

At 1600 x 900 the interface scale is 1, so page pixels are game pixels:

| Control | x, y |
| --- | --- |
| Chapter 4 (El Alamein) / chapter 5 (Stalingrad) / chapter 6 (Kursk) in the list | 575, 605 / 575, 665 / 575, 725 (card n: column (n-1)/6, row (n-1)%6; centre 575 + column·450, 425 + row·60) |
| Watch | 1025, 620 |
| Play as the USSR (El Alamein: Britain) / Germany | 915, 665 / 1135, 665 |
| Easy / Normal | 1042, 704 / 1177, 704 |
| Watch: pause, half, 1x, 2x, 4x, 8x, front line | 431 / 517 / 559 / 601 / 643 / 685 / 770, 865 |
| Watch: chapter N | 862 + 36 * (N - 1), 865 |
| Watch: follow the battle | 1130, 865 |
| Play: pause, half, 1x, 2x, 4x, 8x, front line | 631 / 716 / 758 / 800 / 842 / 884 / 969, 865 |
| In-game menu (gear) | 1565, 31 |
| Small map, Stalingrad: cell (x, y) | 1369 + (x - 1) * 1.25, 51 + (y - 1) * 1.25 |
| Small map, Kursk: cell (x, y) | 1398 + x * 1.033, 51 + y * 1.033 |
| Small map, El Alamein: cell (x, y) | 1359 + x * 0.991, 85.2 + y * 0.991 |
| Small map, Bulge: cell (x, y) | 1359 + x * 1.111, 73 + y * 1.111 |

The small map is a 220 px square at 1359, 51; a map is drawn in it as large as fits and centred, so a map of another size has its own numbers.
