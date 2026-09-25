# GDD — GD01 (titolo provvisorio)

> Game Design Document vivo. Aggiornarlo a ogni decisione di design.
> Contesto generale del progetto: [../project_context.md](../project_context.md)

## 1. Visione

Action-platform 2D a scorrimento in stile coin-op Capcom di fine anni '80 (gameplay e struttura di
_Black Tiger_), ambientato nel **mondo aziendale** e realizzato per **Radicle**.

- **Tono:** epico e serio "recitato dritto", come il cavaliere di Black Tiger. Il gioco deve essere
  **divertente ma non comico**: niente gag slapstick, l'ironia nasce dal riconoscersi nelle situazioni aziendali.
- **Pubblico:** adulti che lavorano in azienda e devono ritrovarsi nelle dinamiche (riunioni, email, deadline, budget).
- **Scopo:** intrattenere e **promuovere Radicle** (il gioco è anche uno strumento di comunicazione del brand).
- **Nemici:** sono **manager**. I boss sono **Roberto e Angelo**, i soci di Radicle, che si prestano volentieri
  a prendersi in giro. È una presa in giro affettuosa, mai offensiva.
- **Nessuno muore:** i nemici sconfitti non vengono uccisi ma "messi fuori dalla riunione"
  (spariscono in un turbine di fogli/post-it). I boss alla fine "firmano" o si convincono.

## 2. Decisioni prese

| # | Tema | Decisione |
|---|------|-----------|
| 1 | Genere | Action-platform con negozio tra i livelli e nel livello (come Black Tiger) |
| 2 | Scorrimento | Principalmente orizzontale, con scale, ascensori e brevi tratti verticali |
| 3 | Attacco | Melee (colpo di ventiquattrore) + a distanza (biglietti da visita lanciati) |
| 4 | Difficoltà | Barra **Energia** con pochi HP, invulnerabilità temporanea dopo il colpo |
| 5 | Scope M1 | **Vertical slice**: 1 livello completo, 3 tipi di nemici, 1 boss |
| 6 | Multiplayer | No |
| 7 | Insert Coin / Continue | Sì, stilistico (continue infiniti, punteggio azzerato) |
| 9 | Asset | Placeholder procedurali ImageMagick, poi arte definitiva con brand Radicle |
| 10 | Risoluzione | Interna **384×224** (CPS1), integer scaling, tile **16×16** |
| 11 | Palette | Uffici notturni e neon freddi + colori del brand Radicle per gli accenti |
| 12 | Audio | SFX generati (stile sfxr) e/o asset CC0 come placeholder |
| 13 | Linguaggio | Solo **GDScript**, tipizzazione statica |
| 14 | Input | Tastiera + gamepad da subito |
| 15 | Target | macOS; preset di export Windows/Linux predisposti |
| 16 | Salvataggi | High score table locale, impostazioni, livello raggiunto |
| 17 | Lingua | **Italiano in gioco con gergo corporate in inglese** ("call", "deadline", "KPI"), predisposto per traduzione; **codice e commenti in inglese**, documentazione in italiano |
| 18 | Test | Test automatici headless (GUT) sulle logiche core |
| 19 | Git | Commit locali a ogni milestone, nessun push senza richiesta |
| 20 | Workflow | Prima piano/architettura, poi scheletro giocabile |
| 21 | Doc | `CLAUDE.md` + questo GDD nel repo |
| 22 | Tono | Epico dritto, divertente ma non comico |
| 23 | Nemici | Manager (archetipi) + **Roberto e Angelo** come boss |
| 24 | Brand | **Radicle**; testi e nomi personalizzabili da file dati |
| 25 | Protagonista | Due skin selezionabili (uomo/donna), stesso gameplay |
| 26 | Sessione | Partite da 5–10 minuti, classifica locale (classifica online fuori scope per ora) |

## 3. Core gameplay

### Protagonista
Da definire (vedi §10): proposta di default **"il/la Consulente Radicle"**, in abito scuro, postura
eroica, ventiquattrore in pugno.
- **Movimento:** cammina, salta (altezza variabile), si accovaccia, sale e scende le scale.
- **Attacco primario:** colpo di ventiquattrore (hitbox corta, danno alto).
- **Attacco secondario:** biglietti da visita Radicle lanciati insieme al colpo, munizioni infinite, danno basso.
- **Energia:** 5 HP iniziali (aumentabili con l'abito migliore). Colpito → knockback + ~1 s di invulnerabilità.
- **Game over:** Energia a zero, caduta nel vuoto, **deadline scaduta**.

### Trasposizione di Black Tiger

| Black Tiger | GD01 |
|---|---|
| Vitality | **Energia**; la pozione diventa un **espresso** |
| Monete (Zenny) | **Budget** |
| Chiavi e forzieri | **Badge di accesso** e armadi/casseforti chiusi |
| Saggi pietrificati | **Colleghi bloccati** in un loop di riunioni: liberati danno consigli, budget o oggetti |
| Mercante | **Ufficio acquisti / distributore automatico**: abito (armatura), laptop (arma), caffè |
| Timer | **La deadline** |
| Dungeon | **La sede aziendale**, piano dopo piano |
| Game Over | "INSERT COIN / CONTINUE?" |

### Promozione di Radicle (integrata nel gameplay, non invasiva)
- **Attract mode** stile coin-op: logo Radicle, demo automatica, claim e high score in loop (adatto a stand e eventi).
- **Power-up e oggetti del negozio** con i nomi di servizi/prodotti Radicle.
- **Colleghi liberati:** frasi brevi che raccontano come lavora Radicle (valori, metodo, servizi).
- **Biglietti da visita** Radicle come arma secondaria; logo sulla ventiquattrore.
- **Fine livello:** "PROGETTO CONSEGNATO" con tally del punteggio e messaggio Radicle.
- Tutti i testi vivono in un file dati (`src/data/`) per poterli rivedere senza toccare il codice.

## 4. Nemici (vertical slice)

Archetipi di manager riconoscibili, trattati con serietà (sono avversari, non macchiette).

| Nemico | Ruolo | Comportamento (FSM) |
|--------|-------|---------------------|
| **Il Micromanager** | Melee a terra | Patrol → Chase quando vede il player → "Hai un minuto?" (presa che rallenta) → Hurt → Out |
| **Il Manager in Call** | Volante | Finestra di videochiamata fluttuante: Idle → Swoop sinusoidale verso il player → Return |
| **Il Reply-All** | Distanza | Idle → Aim → lancia email/buste in ventaglio → Cooldown; si allontana se il player è vicino |
| **Boss: Roberto & Angelo** | Fine livello | Scontro a coppia nella sala del CdA, a fasi, con mosse "firma" dei due soci (vedi §10) |

Tutti i nemici condividono componenti (Health, Hitbox, Hurtbox, DropTable) e sono configurati via Resource `.tres`.

## 5. Livello 1 (vertical slice) — "Head Office"
1. **Lobby**: tornelli, primi Micromanager, primo badge per aprire un armadio.
2. **Open space**: scrivanie come piattaforme, Manager in Call, primo collega bloccato in riunione.
3. **Area break / distributore** a metà livello (negozio + checkpoint).
4. **Archivio e sala server**: scale, ascensori, Reply-All, percorso alternativo con budget extra.
5. **Sala del CdA** (boss Roberto & Angelo) → tally "PROGETTO CONSEGNATO" → negozio di fine livello.

Deadline del livello: ~300 s. Parallasse a 3 strati: skyline notturno di grattacieli, vetrate/uffici, primo piano.

## 6. Game feel ("juice")
- **Hitstop:** 40–80 ms di freeze all'impatto (più lungo sui colpi forti e sui boss).
- **Screen shake:** a trauma (decadimento quadratico), su colpi subiti e sulle mosse dei boss.
- **Particelle:** fogli e post-it all'impatto, polvere su salto e atterraggio, budget che schizza.
- **Luci 2D:** neon a strisce e monitor con `PointLight2D`, `CanvasModulate` notturno.
- **Flash bianco** del nemico colpito (shader), popup dei punti.

## 7. Direzione artistica & pipeline asset
- Pixel art a 384×224, tile 16×16, sprite del protagonista ~32×48.
- Palette: uffici notturni blu/grigio freddo, neon bianchi e ciano, **accenti nei colori Radicle**, rosso per pericolo e danno.
- **Roberto e Angelo** in pixel art riconoscibile (tratti distintivi da fornire, vedi §10).
- Asset placeholder generati da script in `tools/` (ImageMagick) → output in `assets/`.
- **Contratto di sostituzione:** dimensioni dei frame, numero di frame e nomi delle animazioni fissati in un file dati;
  l'arte definitiva sostituisce solo i PNG.

## 8. Architettura (sintesi)
Dettagli in [../CLAUDE.md](../CLAUDE.md).

- **Autoload:** `EventBus`, `GameManager` (punti, budget, vite, stato partita), `SaveManager` (JSON in `user://`),
  `AudioManager` (bus Music/SFX), `SceneLoader` (transizioni con fade).
- **Componenti riutilizzabili:** `StateMachine`/`State`, `HealthComponent`, `Hitbox`/`Hurtbox`, `DropTable`, `CameraShake`, `HitStop`.
- **Dati separati dalla logica:** Resource `.tres` per nemici, armi, oggetti del negozio, livelli; testi e brand in file dati.

## 9. Roadmap milestone

| Milestone | Contenuto | Pattern R&D coperti |
|-----------|-----------|---------------------|
| **M0 – Scaffolding** | `project.godot`, risoluzione/scaling, input map, cartelle, autoload vuoti, pipeline placeholder, test headless | Setup, CLI automation |
| **M1 – Player core** | Movimento, salto, scale, melee + biglietti, FSM del player, Hitbox/Hurtbox, invulnerabilità, camera | Core loop, FSM, collisioni |
| **M2 – Nemici & juice** | 3 manager con FSM, drop, hitstop, screen shake, particelle, flash | FSM IA, game feel |
| **M3 – Livello** | TileMapLayer, parallasse, spawner, armadi/badge, budget, colleghi, deadline, checkpoint, luci | Level design, tilemap |
| **M4 – Architettura di gioco** | Attract mode, HUD coin-op, menu, pausa, game over/continue, high score, save, audio, negozio | Game manager, UI, save, audio |
| **M5 – Boss & rifinitura** | Roberto & Angelo multi-fase, fine livello, bilanciamento, preset export | Boss FSM, export |

## 10. Domande aperte
1. **Radicle:** di cosa si occupa (settore, servizi/prodotti, clienti tipo), claim, valori, colori e logo (file)?
2. **Pubblico:** il gioco è per uso interno, per i clienti o per eventi e fiere?
3. **Roberto & Angelo:** tratti fisici (barba, occhiali, capelli, abbigliamento), tic, frasi tipiche e mosse "firma" per il boss.
   Scontro a coppia o due boss separati (Angelo a metà livello, Roberto alla fine)?
4. **Protagonista:** va bene il/la "Consulente Radicle"? Chi è rispetto ai manager (un dipendente, un cliente)?
5. **Altri colleghi reali** come nemici o NPC? (default: no, solo archetipi, più Roberto e Angelo)
