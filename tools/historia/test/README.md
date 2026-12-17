# Browser test drivers

Headless Chrome tests against the local browser build (`tools/historia/web.sh build`, served on port 8123).
They need `playwright-core` (`npm i playwright-core` in this folder) and Chrome installed.

- `drive.js <url> <outDir> '<steps>'`: clicks, keys and screenshots; prints the page console. Step syntax is at the top of the file.
- `watch_run.sh <name>`: one full Watch run at normal speed with a screenshot at the start and end of each chapter. Prints the script's own `historia ...` log lines (date, tick, unit counts, landmark holders).

- `play_run.sh <scenario>`: one Play game at 4x speed driven by scripted orders (two idle games and one planned win per side). Prints who won.

Both take the battle from `BATTLE` (`stalingrad`, the default, `kursk` or `bulge`): `BATTLE=kursk ./watch_run.sh run1`.
A chapter too far down the list to be on screen (the Bulge is chapter 11) is reached from Kursk's page with the Next button.
In the Bulge the first side is the USA: its Play scenarios are `usa-idle` and `usa-win`.

At 1600 x 900 the interface scale is 1, so page pixels are game pixels:

| Control | x, y |
| --- | --- |
| Chapter 5 (Stalingrad) / chapter 6 (Kursk) in the list | 700, 635 / 700, 685 |
| Watch | 800, 615 |
| Play as the USSR / Germany | 672, 662 / 927, 662 |
| Easy / Normal | 852, 704 / 987, 704 |
| Watch: pause, half, 1x, 2x, 4x, front line | 452 / 538 / 580 / 622 / 664 / 749, 865 |
| Watch: chapter N | 840 + 36 * (N - 1), 865 |
| Watch: follow the battle | 1109, 865 |
| Play: pause, half, 1x, 2x, 4x, front line | 651 / 737 / 779 / 821 / 863 / 948, 865 |
| In-game menu (gear) | 1565, 31 |
| Small map, Stalingrad: cell (x, y) | 1369 + (x - 1) * 1.25, 51 + (y - 1) * 1.25 |
| Small map, Kursk: cell (x, y) | 1398 + x * 1.033, 51 + y * 1.033 |
| Small map, Bulge: cell (x, y) | 1359 + x * 1.111, 73 + y * 1.111 |
| Battle page: next chapter / previous | 970, 758 / 815, 758 |

The small map is a 220 px square at 1359, 51; a map is drawn in it as large as fits and centred, so a map of another size has its own numbers.
