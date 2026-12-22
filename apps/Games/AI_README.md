# Games.app — AI Developer & Deployment Guide

This is the canonical guide for editing, extending, and deploying **Games.app** (`apps/Games/`) to jailbroken **iOS 9.3.5** iPad fleet.

## 1. Architecture & Build Notes
- **No recompile needed for game changes:** The prebuilt `armv7` binary at `ios/build/Games.app/Games` loads `index.html` and `*.html` directly from `/Applications/Games.app/`.
- **Sync rule:** Always keep `public/*.html` and `ios/build/Games.app/*.html` in sync:
  ```zsh
  cp "apps/Games/public/"*.html "apps/Games/ios/build/Games.app/"
  ```
- **iOS 9 UIWebView Rules (Strict ES5):**
  - Use `var` and `function () {}` only — **no** `let`, `const`, arrow functions, template literals, `fetch()`, or CSS Grid.
  - Handle `touchstart`, `touchmove`, `touchend`, and `mousedown` with `e.preventDefault()`.
  - Use integer-scaled pixel-art canvas (`128x96` for games, `256x192` for `index.html`) with `imageSmoothingEnabled = false`.
  - Include a top-left **`GAMES`** button linking back to `index.html`.
  - Unlock Web Audio (`AudioContext || webkitAudioContext`) on first touch.

## 2. Target iPad Fleet (iOS 9.3.5, SSH `root`)

Deploy to your local kid-fleet iPads (keep IPs/host aliases out of git). Skip the dedicated Bambu/P1S kiosk.

### SSH & SCP Deployment
- iOS 9 OpenSSH requires `-o HostKeyAlgorithms=+ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa` (configured in `~/.ssh/config`).
- Always use **`scp -O`** (legacy SCP protocol) and single-quote remote globs in `zsh`.
- **Push all games to the fleet:**
  ```zsh
  # FLEET_HOSTS = local SSH host aliases or user@ip entries (not committed)
  for host in $FLEET_HOSTS; do
    echo "Updating $host..."
    scp -O "apps/Games/public/"*.html "$host:/Applications/Games.app/"
  done
  ```
- If `index.html` appears cached on an iPad, swipe **Games** closed from the app switcher and reopen it.

## 3. Current 27 Games (`index.html`, paged 3×5 shelf)

The shelf is still a 256×192 pixel canvas. Fifteen cards fill one page. Swipe left, or tap **MORE** at the top right, for later pages. Swipe right, or tap **BACK**, to return.
1. **`dragon.html` (Dragon)** — Baby dragon breathes fire at T-Rex.
2. **`mermaid.html` (Mermaid Rescue)** — Progressive Kindergarten learning puzzles (Level 1 visual star counting, number sequences, beginning letter phonics, addition, subtraction, missing vowels, skip counting) to charge the fairy's wand and free the mermaid.
3. **`seadragon.html` (Sea Dragon)** — Underwater Baby Dragon vs. Sea T-Rex + progressive 3-year-old-friendly pearl lock puzzles (Rounds 1–3 guided with bouncing arrow; Round 4+ memory with safety-net arrow).
4. **`trexcatch.html` (Trex Catch)** — 4 underwater T-Rexes (2 green good vs. 2 red bad); toss nets to catch red T-Rexes, and solve ABC/123 puzzles to escape if tagged.
5. **`unicorn.html` (Unicorn Magic Dash)** — Fairy herds unicorns into the pen; unicorns flee faster and further on higher levels.
6. **`hole.html` (Black Hole)** — Eat stars and grow.
7. **`doom.html` (Paint Blaster)** — Kid-friendly 3D raycaster with bottom-left D-pad (`^ v < >`), bottom-right `PAINT!` button, colorful critters that splatter with paint and run away, and a **5-minute/day** `localStorage` limit (`doomDailyLimit`).
8. **`flight.html` (Flight)** — Flappy Bird tap-to-fly through tree limbs with a **`1P` / `2P`** toggle (`1P`: tap anywhere; `2P`: bottom-left `FLAP P1` and bottom-right `FLAP P2` buttons).
9. **`forest.html` (Forest)** — Dinosaur with **Hunger** & **Thirst** meters; tap berry bushes or `EAT`, waterfall or `DRINK` to visibly **grow bigger**, and `TOILET` to **shrink** back down.
10. **`garage.html` (Garage)** — Drag-and-drop / tap-to-place monster truck builder (frame, welds, body, paint, decals, tires, lug nuts, wrench) + track jump race.
11. **`soccer.html` (Table Hockey)** — 2-player air/table hockey with weighted puck physics.
12. **`piano.html` (Magic Piano)** — 8-key (`DO RE MI FA SO LA TI DO`) rhythm & free-play piano with 8 public-domain classical & Christmas songs and 5 synthesized instruments (`PIANO`, `HARP`, `FLUTE`, `SYNTH`, `BELLS`).
13. **`cottoncandy.html` (Cotton Candy)** — Fairy with bow pops cotton candy into prizes while elves (at half fairy speed, spread across different targets) try to steal them around tree/mountain obstacles.
14. **`dinotree.html` (Dino Tree)** — Flying green & blue dinos (`ALL`/`GRN`/`BLU` control toggle) shoot candy from Christmas-tree guns to decorate the main tree (12 spots) while booping away candy-eating elves, with toggleable public-domain Christmas music (`MUS`/`OFF`).
15. **`snake.html` (Snake)** — Classic swipe-or-tap Snake with red apples, golden bonus berries, and saved `BEST` score.
16. **`2048.html` (2048)** — Gabriele Cirulli's 2048 (MIT), bundled into one file. Swipe to slide tiles.
17. **`memory.html` (Fruit Matcher)** — Maximo Mena's memory game (MIT). Fruit photos are embedded. Tap cards to flip.
18. **`bubbles.html` (Bubble Shooter)** — Rembound's bubble shooter (MIT). Drag to aim, lift to shoot.
19. **`tictactoe.html` (Tic-tac-toe)** — Caleb Ely's board (MIT). Tap a square. Scores stay in their own storage keys.
20. **`connectfour.html` (Connect Four)** — Bryan Braun's two-player board (MIT). Tap a column.
21. **`tangram.html` (Tangram)** — Ionică Bizău's seven pieces (MIT), redrawn without CDN libraries. Drag, tap to turn, TURN, and FLIP.
22. **`tetris.html` (Tetris)** — Dionysis Zindros's canvas tetris (MIT). On-screen LEFT, RIGHT, TURN, DOWN, DROP.
23. **`pacman.html` (Pacman)** — Dale Harvey's pacman (WTFPL). Swipe or use the arrow buttons. START begins a game.
24. **`dragonhop.html` (Dragon Hop)** — Baby-dragon river crossing. Swipe to hop across stones and crocodiles.
25. **`flamingo.html` (Flamingo Run)** — Temple-path runner.
26. **`penguin.html` (Penguin Maze)** — Ice maze.
27. **`eagle.html` (Eagle Dive)** — Fly and swoop to catch ground critters.
