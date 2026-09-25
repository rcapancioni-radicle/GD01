# CONTESTO PROGETTO: Indie 2D Action (Coin-Op Style) - R&D

## 1. Obiettivo del Progetto
* **Fase:** Ricerca e Sviluppo (R&D) / Sperimentazione di sviluppo tramite **Vibe Coding**.
* **Scopo:** Creare un videogioco di azione 2D commerciale completo di tutte le dinamiche, fasi e pattern architetturali tipici di giochi più complessi ed ambiziosi, mantenendo un perimetro di scope controllato.
* **IP/Personaggi:** Verranno utilizzati i personaggi e le risorse del brand aziendale.
* **Target & Ispirazione:** Arcade Coin-Op di fine anni '80 (riferimento di stile e gameplay: *Black Tiger*, *Ghosts 'n Goblins*, *Magic Sword* di Capcom).
* **Direzione Artistica:** Grafica 2D retrò/arcade, nitida ed efficace, orientata alla leggibilità e non inutilmente complessa, ma arricchita da effetti 2D moderni dove opportuno (luci 2D, particelle, parallasse).

## 2. Piattaforma e Ambiente di Sviluppo (Hardware & OS)
* **Hardware:** Mac M5 (Apple Silicon).
* **OS:** macOS.
* **Filosofia Strumenti:** **100% Open Source** e strumenti leggeri automatizzabili via CLI/Agenti.

## 3. Stack Tecnologico Installato & Configurato
* **Game Engine:** **Godot Engine 4.x** (versione macOS Ns/Universal).
  * *Motivo:* Architettura code-first (.gd script / C# e scene in puro testo `.tscn`), ottimo motore 2D dedicato, esportazione nativa su PC/Steam.
* **Grafica & Assets Processing (CLI):** **ImageMagick** (installato via Homebrew).
  * *Motivo:* Permette agli agenti IA di manipulate, ridimensionare, unire in sprite-sheet e pulire gli asset grafici direttamente via comandi di terminale senza intervento umano manuale.
* **IDE / Agenti IA:** Cursor / Claude Code / Windsurf.

## 4. Architettura e Pattern da Esplorare nel Gioco (R&D Roadmap)
Il gioco deve implementare i seguenti pattern standard dell'industria per servire da benchmark per progetti futuri:
1. **Core Gameplay Loop:** Movimento, attacco, gestione collisioni, hitboxes/hurtboxes e stato di invulnerabilità.
2. **State Machines (FSM):** Macchine a stati per la gestione del giocatore e delle IA dei nemici.
3. **Game Architecture:**
   * **Game Manager & Save System:** Gestione punteggi, monete, vite, salvataggi e transizioni di livello.
   * **UI/HUD System:** Menu principale, schermata Game Over, HUD retro/coin-op per punti, salute e risorse.
   * **Audio System:** Gestione di musica di sottofondo, effetti sonori (SFX) e feedback audio.
   * **Level Design & Tilemaps:** Gestione livelli via TileMap2D, sfondi a parallasse e spawn dei nemici.
4. **Juice / Game Feel:** Tremore di camera (screen shake), rallentamento all'impatto (hitstop), effetti particellari 2D.

## 5. Linee Guida per gli Agenti IA
* Salva tutti gli script in GDScript organizzati in modo modulare (separando logica, dati e interfaccia).
* Utilizza comandi ImageMagick o script generativi per gestire ed elaborare gli asset visivi nella cartella `/assets`.
* Mantieni il codice pulito, commentato e strutturato per facilitare la revisione rapida durante le sessioni di vibe coding.