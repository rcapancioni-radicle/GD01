# GDD — GD01 (titolo provvisorio)

> Game Design Document vivo. Aggiornarlo a ogni decisione di design.
> Contesto generale del progetto: [../project_context.md](../project_context.md)

## 1. Visione

Action-platform 2D a scorrimento, in stile coin-op Capcom di fine anni '80.
**Tono di riferimento: _Black Tiger_** (non _Ghosts 'n Goblins_):

- fantasy **cupo e serio**, niente comicità grottesca;
- dungeon, rovine, caverne, fortezze; torce e luce calda contro ambienti scuri;
- eroe barbaro solido e "pesante", nemici che sembrano pericolosi;
- progressione economica: **monete → negozio → equipaggiamento migliore**;
- esplorazione leggera: forzieri, chiavi, prigionieri da liberare, percorsi alternativi.

Personaggi del brand: **non ancora disponibili**. Si usano placeholder generati via
ImageMagick, progettati per essere sostituiti senza toccare il codice (vedi §7).

## 2. Decisioni prese (default approvati)

| # | Tema | Decisione |
|---|------|-----------|
| 1 | Genere | Action-platform con negozio semplice tra i livelli (e mercanti nel livello, come Black Tiger) |
| 2 | Scorrimento | Principalmente orizzontale, con scale, piattaforme e brevi tratti verticali |
| 3 | Attacco | Arma melee (mazza/flagello) + arma secondaria a distanza (pugnali da lancio) |
| 4 | Difficoltà | Barra salute con pochi HP (Vitality), invulnerabilità temporanea dopo il colpo |
| 5 | Scope M1 | **Vertical slice**: 1 livello completo, 3 tipi di nemici, 1 boss |
| 6 | Multiplayer | No |
| 7 | Insert Coin / Continue | Sì, come elemento stilistico (continue infiniti, punteggio azzerato) |
| 9 | Asset | Placeholder procedurali ImageMagick |
| 10 | Risoluzione | Interna **384×224** (CPS1), integer scaling, tile **16×16** |
| 11 | Palette | Libera, coerente, poi allineata ai colori del brand |
| 12 | Audio | SFX generati (stile sfxr) e/o asset CC0 come placeholder |
| 13 | Linguaggio | Solo **GDScript**, tipizzazione statica |
| 14 | Input | Tastiera + gamepad da subito |
| 15 | Target | macOS; preset di export Windows/Linux predisposti |
| 16 | Salvataggi | High score table locale, impostazioni, livello raggiunto |
| 17 | Lingua | Testi di gioco in inglese, predisposti per traduzione (CSV/`tr()`); **codice e commenti in inglese**, documentazione in italiano |
| 18 | Test | Test automatici headless (GUT) sulle logiche core: FSM, Health, GameManager, Save |
| 19 | Git | Commit locali a ogni milestone, nessun push senza richiesta |
| 20 | Workflow | Prima piano/architettura, poi scheletro giocabile |
| 21 | Doc | `CLAUDE.md` + questo GDD nel repo |

## 3. Core gameplay

### Giocatore (eroe barbaro)
- **Movimento:** cammina, salta (altezza variabile), si accovaccia, sale e scende le scale.
- **Attacco primario:** colpo melee di mazza/flagello davanti a sé (hitbox breve, danno alto).
- **Attacco secondario:** pugnali lanciati insieme al colpo (come Black Tiger), munizioni infinite, danno basso.
- **Vitality:** 5 HP iniziali (aumentabili con l'armatura). Colpito → knockback + ~1 s di invulnerabilità (lampeggio).
- **Morte:** caduta nel vuoto, HP a zero, **timer esaurito**.

### Economia (stile Black Tiger)
- **Monete (Zenny-like):** droppate dai nemici, nei forzieri, e da raccogliere nel livello.
- **Chiavi:** aprono i forzieri.
- **Prigionieri pietrificati (Saggi):** liberati colpendoli, danno monete, un consiglio o un oggetto.
- **Mercante:** nel livello e a fine livello. Vende: arma melee migliore (danno/raggio), armatura (+HP max e riduzione danno), pozione (cura), chiave, tempo extra.

### Punteggio & continue
- Punti per nemici, monete, tempo residuo a fine livello.
- Game Over → schermata "CONTINUE? 9…0 / INSERT COIN": continuando si riparte dal checkpoint con punteggio azzerato.
- High score table (top 10, iniziali a 3 lettere).

## 4. Nemici (vertical slice)

| Nemico | Ruolo | Comportamento (FSM) |
|--------|-------|---------------------|
| **Scheletro guerriero** | Melee a terra | Patrol → Chase quando vede il player → Attack a distanza ravvicinata → Hurt → Die (a volte si ricompone) |
| **Pipistrello / spirito** | Volante, disturbo | Idle appeso → Swoop a onda sinusoidale verso il player → Return |
| **Arciere/stregone** | Distanza | Idle → Aim → Shoot proiettile → Cooldown; si allontana se il player è vicino |
| **Boss: Drago** | Fine livello | Fasi multiple: soffio di fuoco, testa che si muove a segmenti, fase 2 più veloce sotto il 50% HP |

Tutti i nemici condividono componenti (Health, Hitbox, Hurtbox, DropTable) e sono configurati via Resource `.tres`.

## 5. Livello 1 (vertical slice) — "The Sunken Keep"
1. **Ingresso** (tutorial implicito): scheletri isolati, prime monete, primo forziere con chiave.
2. **Cripta verticale**: scale, pipistrelli, primo prigioniero pietrificato.
3. **Mercante** a metà livello (checkpoint).
4. **Sala degli arcieri**: piattaforme, proiettili, percorso alternativo con tesoro.
5. **Arena del Drago** (boss) → tally del punteggio → negozio di fine livello.

Timer di livello: ~300 s. Sfondo con parallasse a 3 strati (muro lontano, colonne, primo piano).

## 6. Game feel ("juice")
- **Hitstop:** 40–80 ms di freeze all'impatto (più lungo sui colpi forti e sul boss).
- **Screen shake:** a trauma (decadimento quadratico), su colpi subiti, esplosioni, passi del boss.
- **Particelle:** scintille all'impatto, polvere su salto/atterraggio, monete che schizzano, ossa che si sparpagliano.
- **Luci 2D:** torce `PointLight2D` con flicker, `CanvasModulate` scuro per l'atmosfera da dungeon.
- **Flash bianco** del nemico colpito (shader), numeri/lampi dei punti.

## 7. Direzione artistica & pipeline asset
- Pixel art a 384×224, tile 16×16, sprite eroe ~32×48.
- Palette dungeon: pietra blu-grigia fredda, luce di torcia arancio/oro, oro brillante per monete e tesori, rosso per pericolo/danno.
- Asset placeholder generati da script in `tools/` (ImageMagick) → output in `assets/`.
- **Contratto di sostituzione:** ogni sprite sheet ha dimensioni del frame, numero di frame e nomi di animazione fissati in un file dati; gli asset del brand andranno solo a sostituire i PNG.

## 8. Architettura (sintesi)
Dettagli in [../CLAUDE.md](../CLAUDE.md).

- **Autoload:** `EventBus` (segnali globali), `GameManager` (punti, monete, vite, stato partita), `SaveManager` (JSON in `user://`), `AudioManager` (bus Music/SFX, pool di player), `SceneLoader` (transizioni con fade).
- **Componenti riutilizzabili:** `StateMachine`/`State`, `HealthComponent`, `Hitbox`/`Hurtbox`, `DropTable`, `CameraShake`, `HitStop`.
- **Dati separati dalla logica:** Resource `.tres` per nemici, armi, oggetti del negozio, livelli.

## 9. Roadmap milestone

| Milestone | Contenuto | Pattern R&D coperti |
|-----------|-----------|---------------------|
| **M0 – Scaffolding** | `project.godot`, risoluzione/scaling, input map (tastiera+pad), struttura cartelle, autoload vuoti, pipeline ImageMagick placeholder, test runner headless | Setup, CLI automation |
| **M1 – Player core** | Movimento, salto, scale, melee + pugnali, FSM del player, Hitbox/Hurtbox, invulnerabilità, camera | Core loop, FSM, collisioni |
| **M2 – Nemici & juice** | 3 nemici con FSM, drop, hitstop, screen shake, particelle, flash | FSM IA, game feel |
| **M3 – Livello** | TileMapLayer, parallasse, spawner, forzieri/chiavi, monete, prigionieri, timer, checkpoint, luci | Level design, tilemap |
| **M4 – Architettura di gioco** | HUD coin-op, menu, pausa, game over/continue, high score, save, audio manager, negozio | Game manager, UI, save, audio |
| **M5 – Boss & rifinitura** | Drago multi-fase, fine livello con tally, bilanciamento, preset export | Boss FSM, export |
