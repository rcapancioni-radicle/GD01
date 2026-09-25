# CLAUDE.md — GD01

Action-platform 2D stile coin-op Capcom anni '80 (gameplay alla **Black Tiger**), ambientato nel mondo aziendale e IT. Gioco **promozionale** per pubblico esterno di **Radicle** (software house di gestionali: ERP, CRM, database, backup). Protagonista: un cliente che vuole acquistare il software. Nemici: manager; boss separati e alla pari (ordine a scelta del giocatore): i soci Angelo e Roberto (Angelo: sviluppatore database-first, non DBA, consegna software, anti framework JS; Roberto: il commerciale che vive per fatturare; presa in giro affettuosa, mai offensiva). Icone della Silicon Valley solo come omaggi non nominati. Tono epico e serio, divertente ma non comico. Progetto R&D in vibe coding.
- Contesto: [project_context.md](project_context.md)
- Design e decisioni: [docs/GDD.md](docs/GDD.md) (aggiornarlo quando cambia una decisione)

## Ambiente
- Godot **4.7.x** CLI: `godot` (Homebrew). ImageMagick 7: `magick`.
- Apri l'editor: `godot -e --path .`
- Avvia il gioco: `godot --path .`
- Check sintassi/import headless: `godot --headless --path . --import`
- Test (GUT): `godot --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit`

## Parametri tecnici
- Risoluzione interna 384×224, stretch mode `viewport`, aspect `keep`, **integer scaling**, filtro texture `nearest`.
- Tile 16×16. Fisica 2D a 60 tick.
- Solo GDScript, **tipizzazione statica** ovunque (`var x: int`, `-> void`).

## Struttura cartelle
```
assets/        PNG, audio, font generati o importati (niente sorgenti)
  sprites/ tiles/ backgrounds/ fx/ audio/{music,sfx}/ fonts/
tools/         script CLI (ImageMagick, generatori SFX) che producono assets/
src/
  autoload/    EventBus, GameManager, SaveManager, AudioManager, SceneLoader
  core/        fsm/ (StateMachine, State), components/ (Health, Hitbox, Hurtbox, DropTable), juice/ (CameraShake, HitStop)
  actors/      player/ (+ states/), enemies/<nome>/ (+ states/), projectiles/
  level/       livelli, spawner, pickup, forzieri, NPC
  ui/          menu, hud, game_over, shop, pause
  data/        classi Resource (EnemyData, WeaponData, ShopItemData, LevelData) e relativi .tres
tests/         test GUT (test_*.gd)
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
- Testi di gioco via `tr()` con chiavi, per la localizzazione futura.

## Asset
- Asset placeholder generati da `tools/*.sh` con ImageMagick; rigenerabili, mai modificati a mano.
- Gli asset del brand sostituiranno i PNG mantenendo dimensioni e layout dei frame.

## Git
- Commit locali a fine milestone (o sotto-step stabili). **Nessun push** senza richiesta esplicita.
