# CLAUDE.md — GD01

Action-platform 2D stile coin-op Capcom anni '80 (gameplay alla **Black Tiger**), ambientato nel mondo aziendale e IT. Gioco **promozionale** per pubblico esterno di **Radicle** (software house di gestionali: ERP, CRM, database, backup). Protagonista: un cliente che vuole acquistare il software. Nemici: manager; boss separati e alla pari (ordine a scelta del giocatore): i soci Angelo e Roberto (Angelo: sviluppatore database-first, non DBA, consegna software, anti framework JS; Roberto: il commerciale che vive per fatturare; presa in giro affettuosa, mai offensiva). Icone della Silicon Valley solo come omaggi non nominati. Tono epico e serio, divertente ma non comico. Progetto R&D in vibe coding.
- Contesto: [project_context.md](project_context.md)
- Design e decisioni: [docs/GDD.md](docs/GDD.md) (aggiornarlo quando cambia una decisione)

## Ambiente
- Godot **4.7.x** CLI: `godot` (Homebrew). ImageMagick 7: `magick`. Test: GUT 9.7.1 in `addons/gut`.
- Apri l'editor: `godot -e --path .`
- Avvia il gioco: `godot --path .`
- Import headless (va rifatto dopo nuovi asset o nuove `class_name`): `godot --headless --path . --import`
- Test: `tools/run_tests.sh` (import + GUT headless; `-gselect=test_save_manager` per un solo file)
- Rigenera asset placeholder: `tools/gen_placeholders.sh`
- Rigenera la mappa dei controlli in `project.godot`: `godot --headless --path . -s tools/setup_input_map.gd`
  (non modificare a mano la sezione `[input]`: si cambia `tools/setup_input_map.gd`)
- Verifica visiva senza intervento umano (Movie Maker, un PNG per frame a 384×224):
  `godot --path . --write-movie /tmp/gd01/f.png --fixed-fps 60 --quit-after 480`

## Controlli (input map)
| Azione | Tastiera | Gamepad |
|---|---|---|
| move_left/right/up/down | Frecce / WASD | D-pad / stick sinistro |
| jump | Z / Spazio | A |
| attack | X / J | X |
| special (`SELECT`) | C / K | Y |
| start | Invio / 1 | Start |
| insert_coin | 5 | Back/Select |
| pause | Esc / P | Start |

## Parametri tecnici
- Risoluzione interna 384×224, stretch mode `viewport`, aspect `keep`, **integer scaling**, filtro texture `nearest`.
- Tile 16×16. Fisica 2D a 60 tick.
- Solo GDScript, **tipizzazione statica** ovunque (`var x: int`, `-> void`).

## Struttura cartelle
```
assets/        PNG, audio, font generati o importati (niente sorgenti)
  sprites/ tiles/ backgrounds/ fx/ audio/{music,sfx}/ fonts/
tools/         script CLI: gen_placeholders.sh, setup_input_map.gd, run_tests.sh
src/
  autoload/    EventBus, GameManager, SaveManager, AudioManager, SceneLoader
  core/        fsm/ (StateMachine, State), components/ (Health, Hitbox, Hurtbox, DropTable), juice/ (CameraShake, HitStop)
  actors/      player/ (+ states/), enemies/<nome>/ (+ states/), projectiles/
  level/       livelli, spawner, pickup, forzieri, NPC
  ui/          menu, hud, game_over, shop, pause
  data/        classi Resource (EnemyData, WeaponData, ShopItemData, LevelData) e relativi .tres
tests/         test GUT: unit/ (logica), integration/ (scene)
docs/          GDD e note di design
```

## Convenzioni
- File e cartelle `snake_case`; `class_name` in `PascalCase`; costanti `UPPER_SNAKE`.
- Una scena `.tscn` accanto al suo script `.gd` omonimo.
- **Separare logica, dati e UI:** valori di bilanciamento nelle Resource `.tres`, mai hard-coded negli script.
- Comunicazione tra sistemi lontani tramite segnali di `EventBus`; tra nodi vicini con segnali diretti. Evitare `get_node("../../..")`.
- Componenti per composizione (nodi figli), non ereditarietà profonda.
- FSM: ogni stato è un nodo figlio di `StateMachine`, con `enter()`, `exit()`, `update(delta)`, `physics_update(delta)`, `handle_input(event)`.
- Collision layer con nome in `project.godot`: 1 world, 2 player, 3 enemy, 4 player_hitbox, 5 enemy_hitbox, 6 pickup, 7 ladder.
- Codice e commenti in **inglese**, concisi; documentazione in italiano; testi di gioco in italiano con gergo corporate in inglese.
- Testi di brand Radicle (claim, servizi, frasi dei colleghi) solo nei file dati, mai negli script.
- **Vincolo brand:** mai citare Oracle o APEX (nomi, loghi, termini proprietari come PL/SQL), né nomi o loghi di framework JS (Angular, React…) in codice, testi o asset. Il database resta protagonista ma in forma generica (SQL standard, cilindro DB).
- Testi di gioco via `tr()` con chiavi in `src/data/i18n/strings.csv` (colonne `it`, `en`); locale di default `it`.

## Asset
- Asset placeholder generati da `tools/gen_placeholders.sh` con ImageMagick; rigenerabili, mai modificati a mano.
- **Contratto di sostituzione:** `assets/sprites/sprites.json` dichiara, per ogni sprite sheet, path, `frame_size` e
  animazioni (indici dei frame, fps, loop). `SpriteSheets.get_frames(&"id")` costruisce gli `SpriteFrames`.
  L'arte definitiva sostituisce i PNG mantenendo layout e dimensioni; `test_sprite_sheets.gd` verifica la coerenza.
- Frame: personaggi 32×48, Manager in Call 32×32, boss 64×96 (Angelo e Roberto: stesso layout e stesse animazioni).
- Logo: `assets/brand/` (`radicle_logo.png` originale, `_white`, `_pixel` 192 px, `_title` con lettere bianche e radici rosse).
- Font: Press Start 2P (OFL, licenza in `assets/fonts/`), 8 px, import senza antialiasing.
- Foto di riferimento di Angelo e Roberto: `docs/reference/`, **solo in locale** (in `.gitignore`).

## Git
- Commit locali a fine milestone (o sotto-step stabili). **Nessun push** senza richiesta esplicita.
