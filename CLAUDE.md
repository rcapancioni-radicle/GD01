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
- Rigenera asset placeholder: `tools/gen_placeholders.sh` (grafica) e `tools/gen_audio.py` (SFX + musica chiptune)
- **Pubblicazione web:** `tools/publish_pages.sh` esporta e pubblica la build su GitHub Pages nel repository pubblico
  `rcapancioni-radicle/radicle-gioco` (solo build) → https://rcapancioni-radicle.github.io/radicle-gioco/
  (anche GD01 è pubblico: niente segreti, foto o dati personali nel repository).
- Anteprima del link (LinkedIn, Open Graph): `tools/make_social_card.sh` → `docs/promo/social_card.png`; l'export
  Web la copia accanto al gioco e scrive l'URL assoluto (`GAME_URL=https://… tools/export.sh Web`).
  Render promozionali senza etichetta di debug: aggiungere `-- --no-debug-hud`.
- Trailer promozionale di 30 s (LinkedIn/YouTube): `tools/make_trailer.sh` → `build/trailer/radicle_trailer_16x9.mp4` e
  `_1x1.mp4` (regia in `tools/trailer/trailer.gd`, serve `ffmpeg`; musica = tema zona A, SFX registrati dal gioco).
  A schermo i boss sono solo ruoli (**IL DEVELOPER**, **IL COMMERCIALE**), mai i nomi.
- Export: `tools/export.sh [macOS|Windows|Linux|Web]` (preset in `export_presets.cfg`; esclude test, tool, docs e
  GUT; servono i template di export di Godot installati una volta).
  I file letti con `FileAccess` (mappe `.txt`, `sprites.json`) non sono risorse: vanno in `include_filter`
  (lo verifica `test_export_presets.gd`). Verifica una build giocando il pacchetto esportato con l'editor:
  `godot --main-pack "<.pck della build>" res://src/level/level_1/level_1.tscn --write-movie /tmp/gd01/f.png --fixed-fps 60 --quit-after 150`
- Scontri di prova: `godot --path . res://tests/visual/boss_fight.tscn --write-movie /tmp/gd01/f.png --fixed-fps 60
  --quit-after 2000` (aggiungere `-- roberto` per il ufficio commerciale; stampa gli stati del boss).
- Rigenera la mappa dei controlli in `project.godot`: `godot --headless --path . -s tools/setup_input_map.gd`
  (non modificare a mano la sezione `[input]`: si cambia `tools/setup_input_map.gd`)
- Verifica visiva senza intervento umano (Movie Maker, un PNG per frame a 384×224):
  `godot --path . --write-movie /tmp/gd01/f.png --fixed-fps 60 --quit-after 480`
  Demo scriptata di combattimento nella stanza di prova (4 atti, ~21 s):
  `godot --path . res://tests/visual/combat_demo.tscn --write-movie /tmp/gd01/f.png --fixed-fps 60 --quit-after 1250`
  (i file sono `f00000000.png`, 8 cifre). Stessa demo con trace testuale headless di player e nemici, per tarare i tempi:
  `godot --headless --path . res://tests/visual/combat_trace.tscn --fixed-fps 60 --quit-after 1250`.
  Gli input scriptati usano `InputTimeline` (passi con `t`, `move`, `jump`, `attack`, `call`).
  Mosse (scatto, colpo caricato, punto debole, parata): `tests/visual/moves_demo.tscn` (`--quit-after 600`).
  Modalità COMMESSA (briefing, fase Logistica, modulo, arena, risultati): `tests/visual/commessa_tour.tscn`
  (`--quit-after 780`).
  Livello 1: `tests/visual/level1_tour.tscn` (12 punti chiave, `--quit-after 740`) e
  `tests/visual/level1_moments.tscn` (badge, armadio, COMMIT, icona, tally; `--quit-after 480`);
  Migrazione rapida: `tests/visual/migration_tour.tscn` (`--quit-after 460`).
  zona Legacy (vapore, Custode): `tests/visual/legacy_demo.tscn` (`--quit-after 300`; `-- <col> <riga>` per un altro punto
  del livello 1); un blocco COMMESSA: `tests/visual/chunk_preview.tscn` (`-- <id blocco>`).
  Nota: la finestra del Movie Maker riceve input reali dal sistema; per verifiche esatte usare la versione headless.

## Controlli (input map)
| Azione | Tastiera | Gamepad |
|---|---|---|
| move_left/right/up/down | Frecce / WASD | D-pad / stick sinistro |
| (giù) accovacciarsi · (su/giù) scale · (giù + salto) scendere da una piattaforma | | |
| (tieni attack) colpo caricato · (attack al momento giusto) parata | | |
| jump | Z / Spazio | A |
| attack | X / J | X |
| special (`SELECT`) | C / K | Y |
| dash (scatto; anche doppio tocco su una direzione) | Shift / L | B |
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
tests/         test GUT: unit/ (logica), integration/ (scene e fisica reale), visual/ (demo per Movie Maker)
docs/          GDD e note di design
```

## Pattern condivisi (usali invece di riscrivere)
- **Colori e UI:** `Palette` (colori con nome, niente `Color("#...")` sparsi) e `UiKit` (`label`, `panel`,
  `panel_style`, `veil`, `sprite`, `background`, `SCREEN`).
- **Sprite:** `SpriteSheets.make(id, animation, at)` al posto di creare `AnimatedSprite2D` a mano.
- **Stati:** `State.elapsed` è il tempo nello stato, aggiornato dalla `StateMachine` (niente `_time += delta`).
- **Livelli:** ogni livello è una scena ereditata da `src/level/level_base.tscn` che imposta solo `level_id`,
  `map_path`, `exit_mode`, `tally_title_key`; i caratteri della mappa stanno in `src/data/entity_catalog.tres`
  (`Level.entity_scenes` solo per eccezioni). Nuovo livello = una mappa `.txt` + una scena di 10 righe.
- **Attacchi dei boss:** raffiche e piogge sono stati generici (`states/volley.gd`, `states/rain.gd`) configurati
  nella scena del boss; i proiettili di una raffica sono risorse `BossShot` in `src/data/boss_attacks/`.
  Codice dedicato solo per mosse davvero diverse (DROP TABLE, clausole, stretta di mano…).
- **HUD:** facciata sottile su componenti (`PauseMenu`, `ContinueScreen`, `BossBar`).

## Convenzioni
- File e cartelle `snake_case`; `class_name` in `PascalCase`; costanti `UPPER_SNAKE`.
- Una scena `.tscn` accanto al suo script `.gd` omonimo.
- **Separare logica, dati e UI:** valori di bilanciamento nelle Resource `.tres`, mai hard-coded negli script.
- Comunicazione tra sistemi lontani tramite segnali di `EventBus`; tra nodi vicini con segnali diretti. Evitare `get_node("../../..")`.
- Componenti per composizione (nodi figli), non ereditarietà profonda.
- FSM: ogni stato è un nodo figlio di `StateMachine`, con `enter()`, `exit()`, `update(delta)`, `physics_update(delta)`, `handle_input(event)`.
- Collision layer con nome in `project.godot` (costanti in `PhysicsLayers`): 1 world, 2 player, 3 enemy, 4 player_hitbox,
  5 enemy_hitbox, 6 pickup, 7 ladder, 8 platform (one-way). Il player collide con world + platform.
- Combattimento a componenti: `Hitbox` (danno, una volta per attivazione; `repeat_hits` per i pericoli fissi) →
  `Hurtbox` (legge le sovrapposizioni ogni frame) → `HealthComponent` (HP, i-frames, `kill()`).
  `Hitbox.kind` (`melee`, `charged`, `card`, `select`) incontra `EnemyData.weakness` (danno ×2 via
  `Hurtbox.damage_modifier`); `Hitbox.parryable = false` per i pericoli fissi; parata e scudo passano da
  `Hurtbox.blocker`. Stati del player in più: `Dash`, `Charge`.
- Player: `Player` espone primitive (movimento, salto con buffer e coyote time, scale, lancio), gli stati in
  `src/actors/player/states/` decidono. L'input passa da `PlayerInput`: dispositivi, test o `InputTimeline`.
  La StateMachine del player è in `manual_physics`: ordine input → stato → reset dei tasti premuti.
- Nemici: `enemy.tscn` è la scena base (componenti, raycast, stati Hurt/Out); ogni manager è una scena ereditata in
  `src/actors/enemies/<id>/` con i suoi stati e un `EnemyData` in `src/data/enemies/<id>.tres` (HP, velocità, raggi,
  punti, battuta del fumetto, drop). Sconfitto = "fuori dalla riunione" (`Enemy.finish_defeat`): punti, fogli, drop.
- Boss: `Boss` (estende `Enemy`) in `src/actors/bosses/`: stati comuni in `states/` (Wait, Intro, Idle, Defeated),
  attacchi per socio (`angelo/`, `roberto/`), liste `phase1_attacks`/`phase2_attacks`, `timed()` applica il
  bonus di velocità. Tutto ciò che il boss genera passa da `Boss.spawn()` (gruppo `boss_fx`, ripulito al reset).
  Arena: direttiva `@arena`, cancello e camera gestiti da `Level`; l'ascensore compare a boss battuto.
- Pickup: `Pickup` (budget / record / patch), piazzati nella mappa o lasciati dai nemici (`DropEntry`).
  Il totale dei record del livello = record piazzati + drop garantiti (`Level.count_records`).
- Game feel: `Juice.hit_stop(s)` (freeze globale a frame), `Juice.shake(trauma)` (tramite `CameraShake` sulla
  camera), `HitFlash` (shader bianco), `Fx.paper_burst/dust/sparks/score_popup` (particelle in codice, nel nodo del
  gruppo `fx_layer`), `SpeechBubble.show_line`. I test d'integrazione impostano `Juice.enabled = false`.
- Codice e commenti in **inglese**, concisi; documentazione in italiano; testi di gioco in italiano con gergo corporate in inglese.
- Testi di brand Radicle (claim, servizi, frasi dei colleghi) solo nei file dati, mai negli script.
- **Vincolo brand:** mai citare Oracle o APEX (nomi, loghi, termini proprietari come PL/SQL), né nomi o loghi di framework JS (Angular, React…) in codice, testi o asset. Il database resta protagonista ma in forma generica (SQL standard, cilindro DB).
- Testi di gioco via `tr()` con chiavi in `src/data/i18n/strings.csv` (colonne `it`, `en`); locale di default `it`.

## Livelli
- Formato testo in `src/data/levels/*.txt`, un carattere per cella 16×16 (legenda in `src/level/level_map.gd`):
  `#`/`%` solido zona A/B, `=`/`-` piattaforma one-way A/B, `H` scala, `L`/`l` piattaforma+scala, `r` radici,
  `P` spawn; ogni altro carattere è un'entità mappata in `Level.entity_scenes`: `D` sagoma, `^` cavi scoperti,
  `m` Micromanager, `c` Manager in Call, `x` Custode dell'Excel, `$` budget, `*` record, `+` patch.
- Direttive in testa alla mappa: `@name <chiave>`, `@deadline <s>`, `@theme <lobby|office|archive|legacy|radicle> <colonna>`
  (tile, luce ambiente e sfondo per tema), `@spawner <col> <riga> <carattere> <intervallo> <max>`.
- Caratteri del livello 1 in più: `B` scatoloni (solido), `b` cassetta d'archivio (si rompe con un colpo e lascia budget),
  `g` vetrata (decorazione), `k` badge, `C` armadio chiuso,
  `K` terminale COMMIT, `1`-`5` icone della Silicon Valley, `o` neon, `w` monitor, `p` pianta, `f` schedario,
  `S` insegna dello Store, `E` ascensore (fine livello), `O` caldaia (il database della sala macchine Legacy), `T` Custode del Legacy (tuba, schede perforate), `~` getto di vapore (pericolo a tempo), `Z` marchio Radicle (targa vestita sul tema della zona, `BrandMark`). Le mappe si possono generare con uno script, ma quello che
  si versiona è il `.txt`.
- `Level` costruisce tile, scale ed entità, imposta i limiti della camera e applica le regole: tema corrente
  (luce della stanza su tile, fondali e arredi con `Level._set_room_tint`, **mai sui personaggi**; fondali **spaziali** in %Backdrops: `Level._build_backdrops` stende il PNG del tema
  (`THEME_LOOK.backdrop`, in `assets/backgrounds/`) solo sulle sue colonne e mette un pilastro su ogni confine), deadline (scaduta = vita persa, riparte a ogni respawn),
  COMMIT/ROLLBACK, spawner, tally a fine livello (`end_of_level_side_effects = false` nei test).
- Le entità che possono esporre `configure_from_map(map, cell)` e `guaranteed_records()` (conteggio dei dati %).
- I personaggi hanno `light_mask = 0`: le luci additive dei props (monitor, Store, terminali) non sbiancano la pelle.
- Ordine di disegno: sfondi (Parallax2D) a `z_index = -10`, decorazioni ed entità statiche a `-1`, attori a `0`.
- **Mai lambda su timer della SceneTree o su segnali degli autoload** (`get_tree().create_timer(...).timeout.connect(func...)`,
  `EventBus.x.connect(func...)`): sopravvivono al nodo che le ha create e, dopo un cambio scena, chiamano oggetti
  distrutti, con **crash nelle build release**. Usare metodi (`sprite.play.bind(&"idle")`, `_on_evento`) o
  `Boss.spawn_later()`. Lo verifica `test_code_rules.gd`.
- Mai creare/aggiungere corpi fisici dentro un callback fisico (`body_entered`, ecc.): usare `call_deferred`
  (vedi `Pickup.spawn`, `LockedCabinet`, `LevelExit`).
- Una scala che arriva a una piattaforma deve includere la cella della piattaforma (`L`/`l`).
- Varianti di tile: `LevelMap.VARIANTS` sceglie per cella (hash stabile) tra tile con la stessa collisione, per
  spezzare le ripetizioni; una variante nuova va anche nel tileset con la collisione della sua base (lo verifica il test).

## Flusso di gioco e UI
- **Modalità COMMESSA:** `GameManager.commessa` (`CommessaRun`: seme, settore, socio, triangolo, fase, moduli; null
  nella storia). `CommessaBuilder` monta la mappa di una fase dai blocchi `src/data/commessa/chunks/*.txt` (24×15,
  soffitto in riga 0, pavimento nelle righe 13-14, neon ogni 8 colonne dalla 5; direttive relative al blocco:
  `@spawner`, `@arena`, `@theme`). `CommessaLevel` (estende `Level`, usa `map_text`) gestisce modulo e risultati.
  La configurazione si carica con `CommessaConfig.default()` (non con preload: evita cicli con il livello).
  I blocchi sono file di testo: sono nell'`include_filter` dell'export.
- **MIGRAZIONE IN 90 SECONDI** (entrata rapida, prima voce del titolo, un tocco): `MigrationLevel` su
  `src/data/levels/migration.txt` (Legacy → cloud, deadline 90 s, terminale `V` "verifica ripristino" da 2 s),
  risultati `MigrationResults` (dati migrati, tempo, ripristino, condivisione, storia completa). Link-sfida
  `?migrazione=1&punti=N`. Eventi del funnel con `Metrics.event()` (nel browser passati a `window.gd01Metrics` se la
  pagina lo definisce; il gioco non invia nulla da solo).
- Scene del flusso in `Scenes` (`src/core/scenes.gd`): titolo → livello → (CONTINUE / tally) → iniziali se record →
  classifica → titolo. COMMESSA: titolo → briefing → 3 fasi (modulo tra una e l'altra) → risultati → iniziali/classifica. Attract mode: titolo inattivo 20 s → classifica → demo (`src/ui/attract/`) → titolo.
- Menu: `MenuList` (righe = callable, cursore, `ui_*` + `start`), `OptionsPanel` (volumi, lingua, schermo; salva
  subito). Chi mette in pausa il gioco (pausa, Store, CONTINUE) gestisce anche la ripresa; `SceneLoader` toglie
  sempre la pausa al cambio scena.
- Store: `StoreItem` in `src/data/store/*.tres`, acquisti in `GameManager.buy()` → `EventBus.upgrade_bought`
  (il Player applica ERP/Firewall/Patch, il Level la Proroga). CRM = biglietti a ricerca, DB = SELECT (tasto C).
- I test che salvano usano un file separato (`SaveManager.save_path`), per non toccare la classifica reale.

## Audio
- `AudioManager.sfx(&"id")` e `AudioManager.music(&"id")`; id elencati in `SFX_IDS` / `MUSIC_FILES`
  (verificati dai test). Musica in loop via `edit/loop_mode=2` negli `.import`.
- Tutto l'audio è generato da `tools/gen_audio.py` (solo libreria standard Python). Il tema della zona A è ispirato
  al riferimento in `docs/reference/audio/` (tempo, tonalità, arco di energia), non copiato.

## Materiali di riferimento
- File forniti come riferimento (musica, immagini, foto) vanno in `docs/reference/`: esclusi da git e, grazie a
  `docs/.gdignore`, anche da Godot e dall'export. **Non vanno mai usati come asset del gioco**: si analizzano e si
  crea materiale originale con la stessa atmosfera.

## Asset
- Asset placeholder generati da `tools/gen_placeholders.sh` con ImageMagick; rigenerabili, mai modificati a mano.
- **Personaggi disegnati a mano** (stile coin-op fine anni '80) in `tools/pixelart/`: `parts.py` (teste, capelli,
  barbe, occhiali, busti, gonne, scarpe, oggetti come griglie di lettere-materiale), `figures.py` (pose per
  articolazioni, palette per personaggio, cast 32×48), `bosses.py` (Angelo e Roberto nativi 64×96), `canvas.py`
  (lettere → materiali, arti ombreggiati, contorno). Schemi corporei in `figures.BODIES`: `classic` (testa grande)
  e `heroic` (~4,5 teste, spalle larghe, guardia, colpo in 4 tempi con scia; pilota sul cliente). `gen_placeholders.sh` chiama `figures.py`; anteprima ingrandita:
  `tools/pixelart/figures.py client --preview <dir>`. Luce da destra (il lato verso cui guardano).
- **Contratto di sostituzione:** `assets/sprites/sprites.json` dichiara, per ogni sprite sheet, path, `frame_size` e
  animazioni (indici dei frame, fps, loop). `SpriteSheets.get_frames(&"id")` costruisce gli `SpriteFrames`.
  L'arte definitiva sostituisce i PNG mantenendo layout e dimensioni; `test_sprite_sheets.gd` verifica la coerenza.
- Frame: personaggi 32×48, Manager in Call 32×32, boss 64×96 (Angelo e Roberto: stesso layout e stesse animazioni:
  `idle`, `tell`, `attack`, `hurt`, `cast`, `slam`, `pull`, `special`, `offer`).
- Logo: `assets/brand/` (`radicle_logo.png` originale, `_white`, `_pixel` 192 px, `_title` con lettere bianche e radici rosse).
- Font: Press Start 2P (OFL, licenza in `assets/fonts/`), 8 px, import senza antialiasing.
- Foto di riferimento di Angelo e Roberto: `docs/reference/`, **solo in locale** (in `.gitignore`).

## Git
- Commit locali a fine milestone (o sotto-step stabili). **Nessun push** senza richiesta esplicita.
