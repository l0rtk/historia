# Browser test drivers

Headless Chrome tests against the local browser build (`tools/historia/web.sh build`, served on port 8123).
They need `playwright-core` (`npm i playwright-core` in this folder) and Chrome installed.

- `drive.js <url> <outDir> '<steps>'`: clicks, keys and screenshots; prints the page console. Step syntax is at the top of the file.
- `watch_run.sh <name>`: one full Watch run at normal speed with a screenshot at the start and end of each chapter. Prints the script's own `historia ...` log lines (date, tick, unit counts, landmark holders).

At 1600 x 900 the interface scale is 1, so page pixels are game pixels:
battle list item 800,505; Watch 800,590; Play USSR 695,640; Play Germany 905,640; chapter N button 763+36*(N-1),865; pause 543,865; in-game menu 1565,31.
