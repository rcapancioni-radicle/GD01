# GDD — GD01 (titolo provvisorio)

> Game Design Document vivo. Aggiornarlo a ogni decisione di design.
> Contesto generale del progetto: [../project_context.md](../project_context.md)

## 1. Visione

Action-platform 2D a scorrimento in stile coin-op Capcom di fine anni '80 (gameplay e struttura di
_Black Tiger_), ambientato nel **mondo aziendale e IT**. È un **gioco promozionale di Radicle**, la software
house che sviluppa **gestionali** (ERP, CRM, database, backup…), pensato per un **pubblico esterno**:
clienti, prospect, visitatori di fiere ed eventi.

- **Tono:** epico e serio "recitato dritto", come il cavaliere di Black Tiger. **Divertente ma non comico**:
  l'ironia nasce dal riconoscersi nelle situazioni aziendali (Excel condivisi, reply-all, riunioni infinite).
- **Protagonista:** un **cliente** che vuole acquistare un software gestionale.
- **Nemici:** **manager** che ostacolano il progetto.
- **Villain:** **Angelo e Roberto**, i soci di Radicle, da sconfiggere **separatamente**, **alla pari e senza gerarchia**:
  il giocatore **sceglie chi affrontare per primo**. Sono villain
  "da arcade": gli ultimi e più duri guardiani del miglior software. È una presa in giro affettuosa e mai offensiva.
- **Personaggi di supporto:** icone della Silicon Valley (vedi §4.3), bloccate in riunione e da liberare.
- **Nessuno muore:** i nemici sconfitti "escono dalla riunione" in un turbine di fogli e post-it.
  Angelo e Roberto, battuti, stringono la mano al cliente.

### Premessa narrativa (proposta)
L'azienda del protagonista affoga nel caos: Excel condivisi, dati persi, email infinite, backup mai fatti.
Il cliente ha deciso: vuole **il gestionale Radicle**. Prima però deve farsi strada tra i manager della sua
azienda, che resistono al cambiamento ("abbiamo sempre fatto così"), poi arrivare in Radicle e **superare la prova
dei due soci**, nell'ordine che preferisce:
- **Angelo**, lo sviluppatore, lo mette alla prova sul piano tecnico: lo **sviluppo e il rilascio del software**;
- **Roberto** lo sfida sul piano commerciale: la **trattativa**.

Servono entrambe le vittorie: il software **rilasciato** da Angelo **e** il contratto **firmato** da Roberto.

Filo conduttore: **i dati**. Nella zona A i dati del cliente sono sparsi e corrotti (fogli Excel, faldoni,
chiavette USB). Il cliente li raccoglie come **record** lungo il livello; nella zona B li porta al cuore di Radicle,
**il Database**, dove confluiscono e finalmente si mettono in ordine.

Battuti entrambi, nel **finale congiunto** i due soci compaiono insieme davanti al Database: Angelo **consegna il
software** (i dati del cliente vi confluiscono lungo le radici), Roberto consegna il contratto (e la fattura). **"PROGETTO CONSEGNATO… E FATTURATO"**, poi il messaggio promozionale e il sito di Radicle.

## 2. Decisioni prese

| # | Tema | Decisione |
|---|------|-----------|
| 1 | Genere | Action-platform con negozio nel livello e tra i livelli (come Black Tiger) |
| 2 | Scorrimento | Principalmente orizzontale, con scale, ascensori e brevi tratti verticali |
| 3 | Attacco | Melee (colpo di ventiquattrore) + a distanza (biglietti da visita lanciati) |
| 4 | Difficoltà | Barra **Energia** con pochi HP, invulnerabilità temporanea dopo il colpo |
| 5 | Scope | **Vertical slice**: 1 livello in 2 zone, 3 tipi di manager, **2 boss** (Angelo, Roberto) |
| 6 | Multiplayer | No |
| 7 | Insert Coin / Continue | Sì, stilistico (continue infiniti, punteggio azzerato) |
| 9 | Asset | Placeholder procedurali ImageMagick, poi arte definitiva con brand Radicle |
| 10 | Risoluzione | Interna **384×224** (CPS1), integer scaling, tile **16×16** |
| 11 | Palette | Uffici notturni e neon freddi + **rosso Radicle `#AF2318`** per gli accenti di brand |
| 12 | Audio | SFX generati (stile sfxr) e/o asset CC0 come placeholder |
| 13 | Linguaggio | Solo **GDScript**, tipizzazione statica |
| 14 | Input | Tastiera + gamepad da subito |
| 15 | Target | macOS; preset di export Windows/Linux predisposti |
| 16 | Salvataggi | High score table locale, impostazioni, livello raggiunto |
| 17 | Lingua | **Italiano in gioco con gergo IT/corporate in inglese**, predisposto per traduzione; **codice e commenti in inglese**, documentazione in italiano |
| 18 | Test | Test automatici headless (GUT) sulle logiche core |
| 19 | Git | Commit locali a ogni milestone, nessun push senza richiesta |
| 20 | Workflow | Prima piano/architettura, poi scheletro giocabile |
| 21 | Doc | `CLAUDE.md` + questo GDD nel repo |
| 22 | Tono | Epico dritto, divertente ma non comico |
| 23 | Nemici | Archetipi di manager |
| 24 | Brand | **Radicle**, software house di gestionali; testi e nomi personalizzabili da file dati |
| 25 | Protagonista | **Il cliente o la cliente**, scelta dopo GIOCA ("SCEGLI CHI GIOCA"), stesso gameplay |
| 26 | Sessione | Partite da 5–10 minuti, classifica locale; ideale per stand ed eventi |
| 27 | Pubblico | **Esterno** (gioco promozionale) |
| 28 | Villain | **Angelo e Roberto**, due boss separati **di pari importanza**; il giocatore sceglie l'ordine |
| 29 | NPC | Icone della Silicon Valley come **omaggi/parodie non nominate** (vedi §4.3), confermato |
| 30 | Ruoli boss | **Angelo = sviluppatore** (database-first, non DBA: consegna software), **Roberto = commerciale**; nessuna gerarchia (§4.2) |
| 31 | Prodotti | Nomi generici: **Radicle CRM, Radicle ERP, Radicle DB, Radicle Backup, Radicle Low-Code**… |
| 32 | Database protagonista | Il **database** è l'elemento centrale di storia, meccaniche e grafica (§3.1) |
| 33 | Vincolo brand | **Mai citare Oracle o APEX** (né nomi, né loghi, né termini proprietari come PL/SQL; il rosso è quello di Radicle, usato con il suo logo); solo SQL e concetti DB generici |

## 3. Core gameplay

### Protagonista: il cliente
In giacca, postura eroica, ventiquattrore in pugno: un imprenditore o manager deciso a digitalizzare la sua azienda.
- **Movimento:** cammina, salta (altezza variabile), si accovaccia, sale e scende le scale.
- **Attacco primario:** colpo di ventiquattrore (hitbox corta, danno alto).
- **Attacco secondario:** biglietti da visita lanciati insieme al colpo, munizioni infinite, danno basso.
- **Energia:** 5 HP iniziali. Colpito → knockback + ~1 s di invulnerabilità.
- **Game over:** Energia a zero, caduta nel vuoto, **deadline scaduta**.

### 3.0 Controlli e movimento (implementati in M1)
- Salto ad **altezza variabile** (rilasciando il tasto si interrompe la salita), con **coyote time** (80 ms) e
  **jump buffer** (100 ms). Controllo in aria ridotto rispetto al suolo.
- **Accovacciarsi** abbassa la hurtbox (si schivano i proiettili alti) e il colpo; **giù + salto** fa scendere da una
  piattaforma one-way.
- **Scale:** su/giù per salire e scendere, attraversando le piattaforme; salto per staccarsi.
- **Attacco:** a terra il colpo di ventiquattrore blocca il movimento (colpo "pesante" alla Black Tiger), in aria mantiene lo slancio;
  ogni colpo lancia anche un biglietto da visita (cooldown 0,2 s, più corto del colpo: **ogni colpo lancia un
  biglietto**; gittata ~140 px).
- **Colpito:** contraccolpo, 0,35 s senza controllo, 1 s di invulnerabilità lampeggiante. Caduta nel vuoto = morte.
- Tutti i valori sono in `src/data/player_stats.tres`.

### 3.0bis Profondità del combattimento
Tre mosse in più, senza aggiungere tasti obbligatori (vanno bene anche sul touch):
- **Scatto:** tasto dedicato (Shift/L, gamepad B, tasto SCATTO sul touch). Il **doppio tocco** è spento di default
  (`double_tap_on_keys`): tocchi rapidi o uno scatto del joystick farebbero scattare per sbaglio. 0,16 s veloce con
  invulnerabilità (si passa attraverso una presa o un proiettile), uno per salto in aria, cooldown 0,45 s.
  Finisce con un colpo se si attacca a metà scatto.
- **Colpo caricato (alla R-Type):** tenendo premuto l'attacco dopo il colpo la ventiquattrore si carica mentre si
  cammina (più piano) e si salta. Livello 1 dopo 0,35 s (luce dorata), livello 2 dopo 0,9 s (luce bianco-azzurra e
  scintille). Al rilascio: colpo di ventiquattrore potenziato e la **"proposta irrinunciabile"**, un biglietto
  gigante che attraversa lo schermo e **trapassa tutti i manager** (danno 4 / 8), fermandosi solo sui muri.
  Rilasciato prima del livello 1 non succede niente.
- **Parata, "Obiezione gestita!":** un colpo nemico che arriva nei primi 0,12 s di un attacco **partito dopo almeno
  0,35 s senza colpire** viene annullato (premere l'attacco di continuo non para: la parata è una scelta di tempo):
  il manager barcolla, i proiettili spariscono, combo e 100 punti. Non si parano i pericoli fissi (cavi, onde
  di DEPLOY, crateri); i boss non barcollano ma il colpo è comunque annullato.
- **Punti deboli, legati ai moduli Radicle** (danno doppio, scritta "PUNTO DEBOLE!"):
  | Manager | Punto debole | Perché |
  |---|---|---|
  | Micromanager (tutte le varianti) | colpo caricato | ERP: processi e decisioni nette battono il microcontrollo |
  | Custode dell'Excel | SELECT | DB: i dati stanno nel database, non nel foglio |
  | Manager in Call | biglietti da visita | CRM: il contatto giusto chiude la call |

### 3.1 Il Database come protagonista
Radicle sviluppa su database relazionale e low-code, quindi il DB è il cuore del gioco, trattato in modo **generico**
(SQL standard, concetti universali, nessun vendor citato).
- **Record:** frammenti di dati raccolti nel livello, sparsi nel caos (celle Excel, fogli, chiavette). Danno punti e
  riempiono l'indicatore **Integrità dati** nell'HUD. A fine livello c'è un bonus "Dati migrati: 97%".
- **COMMIT = checkpoint:** i terminali nel livello salvano la posizione. Se il cliente muore c'è un
  **ROLLBACK** all'ultimo COMMIT, con la scritta a schermo in stile coin-op.
- **Query SQL come arma speciale:** `SELECT` è un raggio che colpisce tutti i nemici sulla linea, con cooldown.
- **Il Database, cuore di Radicle:** il classico cilindro del DB, gigante e luminoso, al centro della zona B. È il fondale
  dell'arena di Angelo e l'immagine del finale, quando i record raccolti vi confluiscono.
- **Radicle Low-Code:** power-up che "costruisce" all'istante una piattaforma o un ponte (costruire applicazioni velocemente).

### 3.2 Oggetti e power-up (gergo IT e gestionali)

| Black Tiger | GD01 | Effetto |
|---|---|---|
| Monete (Zenny) | **Budget** | Valuta per il negozio |
| Pozione | **Patch** (o espresso) | Recupera Energia |
| Vita extra | **Radicle Backup** | Vita extra |
| Armatura | **Firewall** | +HP max e riduzione del danno |
| Arma migliore | **Radicle ERP / Radicle CRM** | ERP = colpo più potente, CRM = biglietti che inseguono il nemico |
| — | **Radicle DB** | Potenzia la Query `SELECT` (più raggio, meno cooldown) |
| — | **Radicle Low-Code** | Crea al volo una piattaforma o un ponte |
| Checkpoint | **Terminale COMMIT** | Salva la posizione; alla morte ROLLBACK qui |
| Chiavi | **Credenziali / badge** | Aprono armadi e server rack chiusi |
| Timer | **La deadline** | Tempo del livello; "Proroga" = tempo extra |
| Mercante | **Area break / Radicle Store** | Negozio a metà e a fine livello |
| Saggi pietrificati | **Icone della Silicon Valley bloccate in riunione** | Liberate, danno budget, un oggetto o un consiglio |

### Promozione di Radicle (integrata nel gameplay, non invasiva)
- **Attract mode** stile coin-op: logo Radicle, demo automatica, claim e high score in loop (per stand ed eventi).
- **Negozio = catalogo Radicle:** Radicle CRM, Radicle ERP, Radicle DB, Radicle Backup, Radicle Low-Code.
- **Il Database al centro:** i dati del cliente, raccolti e messi in ordine, sono il vero premio della partita.
- **Messaggio di fondo:** il caos (Excel, carta, dati persi) è il vero nemico; database e gestionali Radicle sono la soluzione.
- **Biglietti da visita** Radicle come arma secondaria.
- **Finale:** contratto firmato, "PROGETTO CONSEGNATO… E FATTURATO", tally del punteggio, claim e sito di Radicle.
- Tutti i testi vivono in un file dati (`src/data/`) per poterli rivedere senza toccare il codice.

## 4. Personaggi

### 4.1 Manager (nemici comuni)
Archetipi riconoscibili, trattati con serietà: sono avversari, non macchiette.

| Nemico | Ruolo | Comportamento (FSM) |
|--------|-------|---------------------|
| **Il Micromanager** | Melee a terra | Patrol → Chase quando vede il player → "Hai un minuto?" (presa che rallenta) → Hurt → Out |
| **Il Manager in Call** | Volante | Finestra di videochiamata fluttuante: Idle → Swoop sinusoidale verso il player → Return |
| **Il Custode dell'Excel** | Distanza | Idle → Aim → lancia fogli Excel/email in ventaglio → Cooldown; si allontana se il player è vicino |

Implementato in M2 (valori in `src/data/enemies/*.tres`):

| Nemico | HP | Punti | Drop | Come si affronta |
|---|---|---|---|---|
| Micromanager | 4 | 200 | 2 budget, patch 15% | Pausa di preavviso con "HAI UN MINUTO?": è la finestra per colpirlo. La presa toglie 1 Energia e **rallenta il cliente del 50% per 2 s** (tinta fredda) |
| Manager in Call | 2 | 150 | 1 record | Picchiata ad arco all'altezza del petto: **accovacciandosi si schiva**, oppure lo si colpisce mentre arriva. A volte dice "MI SENTITE?" |
| Custode dell'Excel | 3 | 250 | 2 record, budget 50% | Lancia un ventaglio di 3 fogli (alto, medio, basso), arretra se il cliente è vicino. A volte: "CHI HA TOCCATO IL FILE?" |

Pickup: **Budget** (+10 budget, +10 punti), **Record** (dati per il Database, +50 punti), **Patch** (+1 Energia,
1000 punti se l'Energia è piena). L'HUD mostra Energia, punti, budget e percentuale di dati raccolti.

### 4.1bis Donne nel cast
- **La cliente** (protagonista selezionabile): tailleur petrolio, coda di cavallo.
- **Manager donne:** la Micromanager (caschetto, gonna), la Custode dell'Excel (capelli lunghi biondi), la Manager in
  Call (in videochiamata), la **Micromanager senior** (chignon grigio: 7 HP, più veloce, più drop).
  Caratteri mappa: `u`, `y`, `v`, `M`.
- **Icone dell'informatica** (omaggi non nominati): **L'Ammiraglia del codice** ("il primo bug era una falena vera")
  e **La Prima Programmatrice** ("il primo programma l'ho scritto su carta"). Caratteri `6` e `7`; le icone sono 7.
- La demo attract alterna il cliente e la cliente.

### 4.2 Villain: Angelo e Roberto

#### Parità tra i due boss (regola di design)
- **Nessuna gerarchia:** stessa importanza narrativa, stessa durata dello scontro, stessi HP di base, stesso numero di fasi (2).
- **Ordine libero:** il giocatore sceglie chi affrontare per primo (vedi §5, "Atrio Radicle").
- **Difficoltà bilanciata sull'ordine:** chi viene affrontato **per secondo** riceve lo stesso potenziamento
  (+velocità degli attacchi); vale per entrambi, così nessuno dei due è "il boss finale".
- **Ricompense incrociate** (stile Mega Man): ogni vittoria dà un potenziamento utile contro l'altro.
  - Battere **Angelo** → **Radicle DB**: `SELECT` potenziata, efficace contro preventivi e fatture di Roberto.
  - Battere **Roberto** → **Contratto firmato**: scudo che blocca un proiettile, efficace contro le API di Angelo.
- **Presentazione paritaria:** ritratti della stessa dimensione, nomi in ordine alfabetico (Angelo, Roberto),
  stesse schermate di intro e di vittoria.

#### Angelo, lo sviluppatore: "Tutto nel database"
**Chi è:** uno **sviluppatore software**, **non un DBA**. Il suo lavoro è **consegnare software funzionante**;
il database è lo strumento su cui lo costruisce, non il fine.
**Filosofia:** sviluppo database-first, con la logica applicativa dentro il DB esposta via API; è contrario ai frontend JavaScript
pesanti (framework, `node_modules` infiniti). Combatte nel **Data Center**, davanti al grande Database con le radici rosse.

Moveset:
- **API REST**: lancia endpoint come proiettili, ognuno con un comportamento diverso e leggibile:
  - `GET`: va e torna come un boomerang;
  - `POST`: traiettoria a parabola, esplode a terra;
  - `PUT`: sostituisce una piattaforma con un'altra in un punto diverso;
  - `DELETE`: cancella per qualche secondo la piattaforma su cui sta il giocatore.
- **"La logica sta nel DB"**: il Database risucchia il giocatore verso di sé, e bisogna correre in direzione opposta.
- `DROP TABLE`: porzioni del pavimento (tabelle) crollano e vanno evitate.
- **`node_modules`** (fase 2): una valanga di pacchetti cade e riempie l'arena, da distruggere o scavalcare.
  È la sua frecciata al mondo JavaScript: "Tutto questo… per un bottone?"
- **DEADLOCK** (fase 2, sotto il 50%): due blocchi si chiudono sul giocatore da lati opposti.
- **Rilascio in produzione** (fase 2): un countdown `DEPLOY 3…2…1` a schermo, poi un'onda d'urto su tutta l'arena da
  schivare saltando.
- **Hotfix**: una volta per fase, quando scende sotto una soglia di HP, applica un hotfix che gli ripristina un po' di vita.
  La finestra per interromperlo è breve.
- **Tell:** prima di ogni attacco passa dall'espressione calma a quella scettica, con il sopracciglio alzato.
- **Sconfitto:** **rilascia il software**: compare "RELEASE 1.0", le radici si accendono e si torna all'atrio.

Battute (proposte, da validare con Angelo):
- Pre-scontro: *"Frontend in JavaScript? Vediamo se sopravvive a una query vera."*
- *"La logica sta nel database. Il resto è un'API."*
- *"Un altro framework? Aspetta la prossima settimana, ne esce uno nuovo."*
- *"Sei sicuro della tua query?"*
- *"Il bug? In produzione non c'era."*
- Sconfitto: *"Ok, hai superato i test. Il software è pronto: te lo consegno."*

> **Nota brand:** framework e librerie JavaScript restano **generici** ("il framework del mese", `node_modules`,
> `npm install`), senza loghi né nomi commerciali (Angular, React…), come vale per Oracle.

#### Roberto, il commerciale: "Parliamo di numeri"
**Filosofia:** lo stereotipo del commerciale che vive per **fatturare**. Sempre sorridente, sempre con un'offerta pronta. Combatte nella **sala riunioni**.

Moveset:
- **Preventivi**: lanciati come proiettili a raffica.
- **Stretta di mano**: presa a distanza ravvicinata che immobilizza il giocatore e **gli sottrae Budget**,
  oltre all'Energia. È l'unico boss che ti prende i soldi.
- **Upselling**: evoca moduli aggiuntivi ("…e ci mettiamo anche il CRM?") che inseguono il giocatore.
- **Clausole contrattuali**: barriere di pergamena da rompere per raggiungerlo; il tell è che **si infila gli occhiali**
  per "leggere bene il contratto".
- **Canone annuale**: un'ondata che si ripete a ritmo fisso, prevedibile, da imparare a schivare.
- **Pranzo di lavoro**: si siede a mangiare per poco meno di 2 s: non attacca e si può colpire, e compare una patch (la pausa del boss da coin-op).
- **"Ti chiamo io"**: sparisce e ricompare in un altro punto dell'arena.
- **Ultima offerta** (fase 2): occhiali sempre indossati, attacchi più rapidi, pioggia di **fatture**.
- **Sconfitto:** firma il contratto, stringe la mano al cliente e… **emette subito la fattura**.
  Il finale diventa: **"PROGETTO CONSEGNATO… E FATTURATO"**.

Battute (tono: il commerciale B2B di una software house, niente cliché da venditore):
- Pre-scontro: *"Prima del codice, il perimetro. Vediamo se il tuo regge."*
- In battaglia: *"Ogni requisito ha un costo."*, *"Il perimetro è tutto."*, *"Rivediamo le priorità."*
- Mosse: preventivi *"Tre opzioni. Una è giusta."*; stretta di mano *"Parola data, niente mail."*;
  sparisce *"Allineiamoci offline."*; clausole *"Articolo 7, comma 2."*; pranzo *"Se ne parla a pranzo."*;
  pioggia di fatture *"SAL al 50%."*; upselling *"Già che ci siamo: CRM?"*
- Sconfitto: *"Perimetro chiaro, obiettivi chiari. Possiamo partire."*
- Finale: *"Benvenuto in Radicle. Da qui in poi, il problema è nostro."*

#### Scheda aspetto — Roberto
Foto di riferimento locali in `docs/reference/roberto.png`, `roberto_2.png` e `roberto_3.png` (escluse da git).
- **Capelli:** grigi, testa tonda, **stempiato** (fronte alta, tempie a M): corti sopra e **rasati ai lati**.
- **Occhiali:** montatura rettangolare nera spessa. È il **tratto distintivo n.1**, da tenere leggibile anche a 32 px.
- **Barba:** **sottile lungo la mascella**, una linea unita dalle basette al **pizzo** sul mento; guance rasate, niente baffi.
- **Abbigliamento:** **spezzato**: blazer **blu navy** con pochette rosso Radicle, camicia **azzurra** aperta al collo,
  **senza cravatta**, pantaloni **tortora** e scarpe marroni. Il look da commerciale sicuro di sé, elegante ma informale.
- **Espressione:** sorriso sicuro e un po' sornione, **denti in vista e occhi socchiusi dal sorriso**; pelle abbronzata.
- **In pixel art:** blazer navy con il triangolo azzurro della camicia e la pochette rossa, pantaloni chiari, occhiali neri, lati rasati, barba sottile sulla mascella e pizzo.
  In battaglia sorride sempre; quando incassa un colpo si aggiusta gli occhiali.
- **Tic degli occhiali** (dalla seconda foto, con gli occhiali agganciati alla camicia): li **toglie e li rimette**.
  In gioco diventa una meccanica leggibile:
  - **occhiali agganciati alla camicia** = fase "cordiale": sorriso largo, occhi socchiusi, attacchi lenti;
  - **si infila gli occhiali** = "leggiamo bene il contratto": parte l'attacco delle **clausole** ed è il segnale (tell) per il giocatore;
  - fase 2 ("ultima offerta"): occhiali sempre indossati.
- **Varianti di abbigliamento:** blazer nero + camicia bianca (look principale da boss) oppure camicia azzurra a
  microfantasia con badge (look "evento"). Il boss usa il blazer; il look evento resta per un eventuale cameo.

#### Scheda aspetto — Angelo
Foto di riferimento locali in `docs/reference/angelo.png`, `angelo_2.png` e `angelo_3.png` (escluse da git).
- **Capelli:** corti, **castano molto scuro / quasi nero**, **stempiato** (tempie scoperte, fronte alta, un ciuffo al centro), sopracciglia scure e marcate. È il tratto distintivo n.1.
- **Barba:** solo un **pizzo leggero** sul mento, il resto rasato.
- **Occhiali:** nessuno, un contrasto netto con Roberto.
- **Abbigliamento:** da sviluppatore: **felpa grigio melange aperta** con le maniche tirate su, **t-shirt bianca con le radici
  Radicle**, jeans e sneakers, **badge al collo con lanyard**.
  È il tecnico sul campo, sempre operativo.
- **Espressione:** due registri, utili per il boss:
  - **calmo:** sorriso tranquillo con gli occhi socchiusi, da chi sa già che il rilascio andrà liscio (idle, vittoria);
  - **scettico:** sguardo di sbieco con un sopracciglio alzato e un mezzo sorriso, da "sei sicuro della tua query?"
    (battuta prima dello scontro, taunt tra un attacco e l'altro).
- **In pixel art:** felpa grigia e t-shirt bianca (leggono bene sui fondali scuri del data center), naso sottile, pizzo leggero e attaccatura molto alta con il ciuffo, badge che
  oscilla durante i movimenti. Il lanyard è **rosso Radicle** con il logo.
  Quando incassa un colpo si tira su ancora di più le maniche.
- **Variante "trasferta"** (opzionale, per ora fuori scope): giacca scura e zaino sopra la felpa, per
  un'apparizione nelle cutscene o come cameo in un livello futuro.

- **Bilanciamento alla pari con Angelo:** fase 1 con 3 attacchi (preventivi, stretta di mano, pranzo), fase 2 con 6;
  raffica di preventivi 2/3 colpi ogni 0,4 s come le API di Angelo; stretta di mano con 0,6 s di preavviso e 0,9 s di
  recupero (si può parare).

#### Contrasto visivo tra i due boss
| | Angelo (tecnico) | Roberto (commerciale) |
|---|---|---|
| Colore dominante | Grigio felpa + t-shirt bianca | Navy blazer + azzurro + tortora |
| Viso | Pizzo leggero, molto stempiato con ciuffo, niente occhiali | Occhiali neri (che toglie e rimette), lati rasati, barba sottile sulla mascella e pizzo |
| Stile | Felpa aperta, maniche tirate su, badge, jeans | Spezzato, camicia aperta, pochette |
| Arena | Davanti al Database (luce ciano) | Sala riunioni (luce calda) |

### 4.3 Icone della Silicon Valley (NPC da liberare)
Sono bloccate in una riunione infinita; liberate, danno un consiglio o un oggetto.
Poiché il gioco è **promozionale e pubblico**, le icone sono rese come **omaggi riconoscibili ma non nominati**:
- nessun nome reale o storpiato, nessun ritratto fedele, nessun logo di altre aziende;
- nessuna frase che faccia pensare a un endorsement di Radicle.

Proposte di archetipo:
- **Il Visionario** (dolcevita nero, jeans, occhiali tondi);
- **Il Fondatore in felpa** (felpa con cappuccio, sandali);
- **Il Pioniere del PC** (maglione, occhiali grandi anni '80);
- **Il Garage Founder** (camicia, due amici in un garage);
- **Il Visionario dei razzi** (giacca di pelle).

Per il pubblico il rimando resta chiaro, ma si evitano problemi di diritti d'immagine e di marchio.

## 4bis. Flusso arcade, Store e audio (implementati in M4)
- **Titolo:** menu GIOCA / CLASSIFICA / OPZIONI / ESCI; senza crediti (free play spento) lampeggia INSERT COIN.
- **Attract mode:** 20 s di inattività → classifica → demo giocata da sola (22 s, con claim Radicle) → titolo.
- **Pausa:** RIPRENDI / OPZIONI / TORNA AL TITOLO. **Opzioni:** volume musica ed effetti, lingua IT/EN, schermo intero.
- **CONTINUE? 9…0:** all'ultima vita; continuando si riparte dal COMMIT con punteggio azzerato (arcade).
  Allo scadere: GAME OVER → iniziali (se record) → classifica.
- **Radicle Store** (atrio, SU davanti all'insegna): Radicle ERP 150 (+1 danno), Radicle CRM 120 (biglietti a
  ricerca), Radicle DB 200 (sblocca SELECT, raggio su tutta la riga, tasto C), Firewall 100 (+1 Energia max, ×2),
  Radicle Backup 250 (vita), Patch 40 (Energia piena), Proroga 60 (+60 s). Gli acquisti valgono per la partita.
- **Audio:** 31 effetti e 3 temi chiptune generati. Il tema della zona A (La minore, 96 bpm, minore armonico,
  intro soffusa → pausa a metà → climax) si ispira al brano di riferimento "Il Dorso del Mostro", senza usarlo.
- Brand a schermo: claim **SOFTWARE GESTIONALI** e sito **radicle.it** (`game_config.tres`), nella demo, nel titolo, in classifica e nel finale.

## 4ter. I soci e il finale (implementati in M5)
- **Flusso:** livello 1 → ascensore → tally → **SCEGLI IL TUO AVVERSARIO** (Angelo / Roberto, stessa dimensione,
  ordine alfabetico) → piano del socio → scontro → tally ("SOFTWARE RILASCIATO" / "CONTRATTO FIRMATO") →
  **atrio Radicle** (hub: Store, COMMIT, ascensore) → l'altro socio → **finale insieme** → iniziali → classifica.
- **Parità:** 48 HP ciascuno, seconda fase sotto il 50%, 0,35 s di invulnerabilità dopo ogni colpo, chi viene
  affrontato per secondo è più veloce del 15% (qualunque sia l'ordine). Morire nell'arena azzera lo scontro.
- **Angelo (Data Center, davanti al Database):** API REST (`GET` a boomerang, `POST` a parabola), DROP TABLE
  (cratere con scintille, poi il pavimento torna), "la logica sta nel DB" (risucchio); fase 2: DEPLOY 3-2-1 con
  onda d'urto da saltare, pioggia di `node_modules`, Hotfix sotto il 30% (interrompibile colpendolo).
- **Roberto (ufficio commerciale, sala riunioni):** preventivi a raffica, stretta di mano (danno + ruba 30 di budget),
  "ti chiamo io" (sparisce e ricompare dall'altro lato), clausole (si infila gli occhiali: due pergamene da rompere,
  intoccabile finché stanno in piedi), pranzo di lavoro (non attacca, si può colpire, lascia una patch); fase 2: fatture dal cielo.
- **Ricompense incrociate:** battere Angelo dà Radicle DB (SELECT); battere Roberto dà il **Contratto firmato**
  (scudo che para un colpo, si ricarica in 8 s).
- **Finale:** i record risalgono le radici nel Database, Angelo consegna il software, Roberto la fattura:
  "PROGETTO CONSEGNATO… E FATTURATO!". Bonus finale: dati % ×100, icone ×1000. Logo, claim, sito, grazie.
- **Aggiunte nel pacchetto 2:** `DELETE` di Angelo (fase 2: sparisce la piattaforma più vicina al cliente) e
  **upselling** di Roberto ("E CI METTIAMO ANCHE IL CRM?": due moduli +CRM/+ERP che inseguono il cliente).
- **QR code verso la pagina contatti** (`radicle.it/contatti/`, con parametri UTM `utm_source=gioco&utm_medium=qr&
  utm_campaign=gd01`) nel finale e in classifica, con l'invito **PARLIAMONE** (`tools/gen_qr.py`, verificato con il
  lettore di macOS anche dal fotogramma renderizzato). Nella **build Web** QR e scritta sono anche un **link** che apre
  la pagina in una nuova scheda (`contact_url` in `game_config.tres`, `utm_medium=link` per distinguerlo dal QR); sul
  desktop il link è spento (allo stand non si esce dal gioco), si accende con `contact_link_on_desktop`.
- **Canale principale: la build Web condivisa con un post LinkedIn** (spesso da telefono, nel browser di LinkedIn):
  ha molta più diffusione dello stand. Priorità: caricamento veloce, touch, primo minuto che aggancia, link e
  condivisione; kiosk e attract mode vengono dopo.
- **Telefono:** comandi touch automatici: **joystick flottante** nella parte sinistra (compare dove si appoggia il
  pollice, 8 direzioni: scale, accovacciarsi, diagonali), a destra **ATTACCO e SALTO grandi**, **SCATTO** e SELECT
  più piccoli, bassi sulla fascia del pavimento; il doppio tocco è spento (ogni ingresso ha il tasto SCATTO); build Web senza thread (nessuna intestazione
  speciale sul server: va anche nel browser interno di LinkedIn), circa 11,6 MB compressi. Tenuto in verticale
  compare **"RUOTA IL TELEFONO"** e il gioco resta in pausa finché non si gira (`RotateHint`). Sul web il ritorno
  automatico al titolo del kiosk è spento.
- **Rimandate (idee per un seguito):** `PUT` e DEADLOCK di Angelo; canone annuale di Roberto; Radicle Low-Code.

## 4quater. Migliorie per lo stand (pacchetto 1)
- **Kiosk:** 60 s senza toccare i comandi durante una partita → "SEI ANCORA LÌ?" a 10 s dalla fine, poi titolo
  (`idle_return_seconds` in `game_config.tres`, 0 = disattivato).
- **COME SI GIOCA:** comandi, oggetti e obiettivo; nel menu del titolo e nel ciclo attract
  (titolo → classifica → come si gioca → demo).
- **Combo:** ogni 5 colpi di fila senza essere colpiti il moltiplicatore sale (fino a ×4) e vale sui punti dei
  manager, dei soci e delle sagome; si azzera se il cliente viene colpito o dopo 3 s senza colpi.
- **Grafica:** contorno scuro di 1 px su personaggi, oggetti e proiettili; ombre a due toni sugli abiti.

## 4quater-ter. HUD essenziale (prova su telefono: "troppe informazioni")
Sempre a schermo solo **energia** (indicatori più grandi, senza scritta) e **punti**. La **deadline** compare
nell'ultimo minuto; **vite**, **budget** e **dati %** compaiono 2 s quando cambiano (le vite anche a inizio
livello); badge, SELECT e combo solo quando contano. Il record resta in classifica.

## 4quater-quater. Cosa è interattivo (una regola sola)
**Interattivo = contorno scuro + luccichio dorato periodico** (`Glint`): cassette, armadi chiusi, terminali COMMIT
non ancora salvati, icone da liberare, Store, ascensore (oltre ai pickup, già contornati e animati); il luccichio
si spegne quando l'oggetto è stato usato. **Arredo = più scuro, senza contorno né luccichio** (`Deco.decor`: monitor,
piante, schedari); restano accesi i riferimenti (insegna dello Store, Database, neon).

## 4quater-quinquies. Aiuti per il touch (prova su telefono)
Con i comandi touch visibili (`GameManager.touch_mode`) vale il profilo `src/data/touch_assist.tres`:
- **biglietti a ricerca** del manager più vicino, anche in alto (al posto di "sparare in alto": sul telefono un
  comando di mira in più peggiorerebbe le cose, e "su" serve già per le scale);
- **proiettili nemici e dei soci al 75% della velocità**, stessa traiettoria (il tempo del proiettile rallenta);
- **parata** con finestra di 0,2 s e senza pausa obbligatoria prima del colpo.
Desktop e stand restano come sono.

## 4quater-bis. Aiuto invisibile (per lo stand)
Dopo **2 morti dallo stesso COMMIT** (`mercy_deaths` in `game_config.tres`, 0 = spento) i manager ancora in giro
perdono 1 energia e il socio riparte con il **25% di vita in meno** (`mercy_boss_damage`; la barra lo mostra).
Nessun messaggio: chi gioca bene non se ne accorge, il visitatore occasionale arriva in fondo.

## 4quinquies. Modalità COMMESSA (rigiocabilità)
La storia arcade resta com'è (per lo stand); dal titolo si sceglie anche **COMMESSA** o **SFIDA DEL GIORNO**.
- **Il cliente e il settore:** il seme decide il settore (Manifattura, **Logistica** con il nuovo tema Magazzino,
  Servizi), il socio che aspetta al go-live (Angelo o Roberto) e tutto il resto. Sfida del giorno: il seme è la data
  (AAAAMMGG), uguale per tutti; il record del giorno si azzera il giorno dopo.
- **Tre fasi:** ANALISI, SVILUPPO, GO-LIVE. Ogni fase è montata da **blocchi di stanze** 24×15 scritti a mano
  (`src/data/commessa/chunks/`): partenza, 3-4 blocchi intermedi estratti senza ripetizioni, poi Store + ascensore;
  il GO-LIVE finisce nell'arena del socio. Deadline = 35 s per blocco.
- **Triangolo di progetto, "tempo, budget, qualità: scegline due":**
  | Scelta | Si paga in | Effetto | Punti |
  |---|---|---|---|
  | Tempo + Budget | qualità | manager con +1 energia | ×1,30 |
  | Tempo + Qualità | budget | metà budget dai bonus | ×1,20 |
  | Budget + Qualità | tempo | deadline −30% | ×1,25 |
- **Moduli Radicle** (1 tra 3 dopo ogni fase, offerte dal seme): ERP (colpo +1), CRM (biglietti a ricerca), DB
  (SELECT), Firewall (energia +1, fino a 2), Workflow (scatto pronto in metà tempo), API (i biglietti trapassano),
  Backup (una vita), Cloud (+30 s di deadline).
- **Tipo di progetto** (dal seme), ognuno premia un modo diverso di giocare le stesse stanze; il bonus si somma
  prima del triangolo:
  | Progetto | Obiettivo | Bonus |
  |---|---|---|
  | App low-code | finire prima: secondi di deadline avanzati | 40 punti/s |
  | ERP in cloud | zero regressioni: fasi senza perdere vite | 4.000 a fase |
  | Migrazione in cloud | nessun dato perso: % di record raccolti | 120 punti/% |
- **Consegna:** obiettivo + punti delle fasi × triangolo; migliori punteggi (sempre e del giorno) salvati; poi
  iniziali e classifica.
- **Passaparola (solo web):** nei risultati, menu **SFIDA UN COLLEGA** (link con seme, punteggio da battere e
  versione: `?sfida=…&punti=…&v=…`; sul telefono il foglio di condivisione nativo, altrove copia negli appunti),
  **SEGNALA RADICLE AL TUO MANAGER** (testo pronto con i servizi e la pagina contatti, `utm_medium=manager`;
  email sul desktop) e CONTINUA. Chi apre un link vede **SFIDA DI UN COLLEGA** nel titolo; nel briefing
  "DA BATTERE", nei risultati "SFIDA VINTA!" o "MANCANO N PUNTI". Pensato per gli specialisti che giocano e poi
  girano il gioco ai colleghi e ai manager.
- **Link versionati:** lo stesso seme deve dare la stessa commessa. `challenge_version` nella configurazione va
  alzata a ogni cambio di blocchi, settori, progetti o moduli (un test confronta l'impronta del contenuto); un link
  di una versione vecchia mostra "SFIDA SCADUTA: OGGI" e fa giocare la sfida del giorno.
- Dati in `src/data/commessa/commessa_config.tres`; logica in `src/level/commessa/` (`CommessaRun`, `CommessaBuilder`,
  `CommessaLevel`), schermate in `src/ui/commessa/`.

## 4sexies. MIGRAZIONE IN 90 SECONDI (entrata web)
Valutazione con Codex: su LinkedIn da telefono il gioco completo chiede troppo prima di divertire, e il mestiere di
Radicle resta sullo sfondo. L'entrata rapida risolve entrambe le cose.
- **Un tocco dal titolo** (prima voce, niente scelta del personaggio), 90 secondi, una mappa uguale per tutti:
  dalla sala Legacy al cloud di Radicle, raccogliendo i record (i dati da migrare); suggerimenti dei primi passi.
- **La scelta:** il terminale **VERIFICA RIPRISTINO** chiede 2 secondi fermi (barra che si riempie): costa tempo,
  vale +3.000 punti e "RIPRISTINO VERIFICATO" nel risultato. Cutover veloce o sicuro, come nella realtà.
- **Risultato da girare:** dati migrati %, tempo, ripristino sì/no, punti e record, la frase "Radicle porta dati e
  gestionali in cloud", QR dei contatti; menu SFIDA UN COLLEGA (`?migrazione=1&punti=N`), SEGNALA RADICLE AL TUO
  MANAGER, GIOCA LA STORIA COMPLETA, CONTINUA.
- **Misure:** `Metrics.event()` per avvio, fine, condivisioni, clic sul contatto, storia dalla migrazione; il gioco non
  invia dati, la pagina che lo ospita decide lo strumento e il consenso (`window.gd01Metrics`).

## 5. Livello 1 (vertical slice) — "Il Progetto"

**Zona A — L'azienda del cliente** (il caos da cui fuggire)
1. **Lobby**: tornelli, primi Micromanager, primo badge per aprire un armadio.
2. **Open space**: scrivanie come piattaforme, Manager in Call, prima icona della Silicon Valley bloccata in riunione.
3. **Archivio cartaceo**: pile di faldoni, scale, Custodi dell'Excel, percorso alternativo con budget extra.

**Zona B — Radicle** (la meta, struttura a hub)
4. **Atrio Radicle** (hub): Radicle Store, terminale COMMIT e un **ascensore** con due destinazioni.
   Entrando nell'ascensore compare la schermata coin-op **"SCEGLI IL TUO AVVERSARIO"**, con i ritratti di Angelo e
   Roberto affiancati e della stessa dimensione. Il boss già sconfitto appare con il timbro "RILASCIATO" o "FIRMATO".
5. **Ramo Angelo: Data Center**: rack come piattaforme, radici luminose, COMMIT → **boss Angelo** davanti al grande Database.
   Vittoria → "SOFTWARE RILASCIATO" e ritorno all'atrio.
6. **Ramo Roberto: ufficio commerciale**: corridoi vetrati, sale d'attesa, COMMIT → **boss Roberto** nella sala riunioni.
   Vittoria → "CONTRATTO FIRMATO" e ritorno all'atrio.
7. **Finale congiunto** (dopo entrambe le vittorie): i due soci insieme davanti al Database, i record raccolti
   scorrono lungo le radici, "PROGETTO CONSEGNATO… E FATTURATO", tally (punti, budget, dati migrati %) e messaggio promozionale.

I due rami hanno **lunghezza e difficoltà equivalenti**.

Deadline del livello: ~300 s. Parallasse a 3 strati: skyline notturno, vetrate e uffici, primo piano.

**Implementato in M3** (`src/data/levels/level_1.txt`, 216×15 celle):
- Zona A in tre ambienti con tile, luce e sfondo propri: **lobby** in marmo (bancone, soppalco con il badge,
  armadio chiuso), **open space** (scrivanie con monitor, passerella con il Visionario, cavi, scatoloni col Custode),
  **archivio** nel seminterrato (cemento, scaffali, neon che sfarfallano, burrone, Pioniere del PC e Fondatore in felpa).
- **Atrio Radicle**: radici rosse luminose, rack, insegna dello Store (negozio in M4), Garage Founder, COMMIT e
  l'**ascensore**, che per ora chiude il livello con il tally (la scelta dei soci arriva in M5).
- 4 COMMIT (checkpoint): alla morte ROLLBACK all'ultimo, con deadline che riparte. Deadline scaduta = vita persa.
- 2 armadi con badge (budget, record, proroga +30 s, patch); 2 spawner (inviti a riunioni che continuano ad arrivare).
- Icone liberate: dialogo in basso con la loro battuta, 500 punti e un premio (Backup, budget, patch, proroga).
- Tally: tempo residuo ×10, dati migrati % ×50, icone liberate ×1000.
Le due zone hanno palette diverse: zona A grigia e caotica, zona B pulita e nei colori Radicle.

## 6. Game feel ("juice")
- **Hitstop:** 40–80 ms di freeze all'impatto (più lungo sui colpi forti e sui boss).
- **Screen shake:** a trauma (decadimento quadratico), su colpi subiti e sulle mosse dei boss.
- **Particelle:** fogli, post-it e celle Excel all'impatto; polvere su salto e atterraggio; budget che schizza.
- **Luci 2D:** neon, monitor e LED dei server con `PointLight2D`, `CanvasModulate` notturno.
- **Flash bianco** del nemico colpito (shader), popup dei punti.

## 7. Direzione artistica & pipeline asset
- Pixel art a 384×224, tile 16×16, sprite del protagonista ~32×48.
- Palette: zona A grigio/beige da ufficio con luce al neon; zona B pulita, con gli **accenti in rosso Radicle**.
  Poiché il rosso è il colore del brand (il "buono"), **pericolo e danno usano arancio, giallo e flash bianco**, mai il rosso Radicle.
- **Angelo e Roberto** in pixel art riconoscibile (schede aspetto in §4.2), con sprite di pari dettaglio e dimensione.
- **Stile coin-op fine anni '80** (riferimento: dettaglio e volumi di Black Tiger, Strider, Final Fight): contorno
  scuro, 3-4 toni per materiale, luce da destra, retini ordinati nei gradienti dei fondali.
- Tutta la grafica è **disegnata a mano come testo** in `tools/pixelart/` (niente artista esterno, niente
  generatori AI): personaggi a pezzi (teste, capelli, busti, scarpe, oggetti) montati su pose ad articolazioni,
  boss nativi 64×96, tile 16×16, arredi e oggetti, fondali di parallasse. Rigenerabile e versionato in git;
  per ritocchi manuali si può usare un editor open source (LibreSprite, Pixelorama) e ridisegnare la griglia.
- Resta generato con ImageMagick solo ciò che usa il font o forme semplici (insegna Store, cilindro del
  Database, pulsanti touch, logo).
- **Contratto di sostituzione:** dimensioni dei frame, numero di frame e nomi delle animazioni fissati in un file dati;
  l'arte definitiva sostituisce solo i PNG.

### 7.1 Guida di stile degli ambienti (stanza pilota: l'archivio)
Confronto con Black Tiger: i personaggi erano già in linea, gli ambienti no (pochi tile, metà alta dello schermo
vuota, personaggi della stessa luminosità del fondale). Regole ricavate dalla stanza pilota, da estendere agli altri ambienti:
- **Piani di valore:** soffitto scuro in alto (travi, condotti; fa anche da fondo all'HUD), parete a **luminosità
  diversa da quella dei completi** dove stanno i personaggi, zoccolo scuro. I completi scuri e il loro contorno devono
  staccare: nell'archivio la parete è un cemento caldo e chiaro, a **basso contrasto interno**.
- **Primo piano saturo, fondo spento:** le piattaforme (scaffali con i raccoglitori colorati) restano sature; gli
  scaffali dipinti sul fondale usano gli stessi oggetti ma spenti e più scuri.
- **Densità:** ogni schermata ha struttura anche in alto e almeno un punto d'interesse (porta, lampada, quadro
  elettrico, segnaletica); i fondali alternano campate diverse separate da pilastri.
- **Luce:** un accento caldo per ambiente (lampade), dipinto come un tono più chiaro della parete con il retino solo
  sul bordo, mai a puntini traslucidi. La luce ambiente del tema segue il colore delle lampade.
- **Varianti di tile:** pavimenti e piattaforme lunghi alternano 2-3 varianti (`LevelMap.VARIANTS`), mai due varianti
  rare uguali affiancate.
- **Oggetti da rompere:** come i vasi dei coin-op, le **cassette d'archivio** (`b`) si rompono con un colpo (anche il
  biglietto) e lasciano 2 budget, a volte una patch. Color crema con contorno: non si confondono con gli scatoloni solidi.
- **Fondali spaziali e confini:** ogni fondale copre solo le colonne del suo tema (come le tile) e su ogni confine c'è
  un pilastro: il cambio di ambiente è un taglio netto d'architettura, non una dissolvenza a schermo intero.
- **Applicata a:** archivio (cemento caldo, scaffali, porta con lampada), **lobby** (finestre alte, cornice in bronzo,
  marmo caldo, applique, opera d'arte, orologi), **open space** (vetrate in alto, parete chiara con lavagna, bacheca,
  orologio e distributore illuminato come accento; lo stesso fondale, con luce calda, fa la sala di Roberto).
- Da fare: atrio e Data Center di Radicle (oggi con un solo fondale), magazzino di COMMESSA.

### 7.2 Sprite dei personaggi: proporzioni eroiche (pilota sul cliente)
Confronto con Black Tiger: tecnica corretta (contorno, luce da destra, 3-4 toni) ma proporzioni "carine" (testa di
1/3), pose rigide, colpo in 2 fotogrammi, nemici con la stessa sagoma del cliente. Il cliente passa allo schema
**heroic** (`tools/pixelart/figures.py`, `BODIES`), sempre in 32×48:
- testa più piccola con mascella più marcata (~4,5 teste), busto a V con spalle larghe, gambe più lunghe;
- **guardia** a gambe larghe e peso in avanti al posto della posa da sportello; falcata più lunga;
- **colpo in 4 tempi**: carica (valigetta dietro la testa), colpo con **scia a mezzaluna**, coda, ritorno
  (animazione `attack` a 14 fps sui 0,28 s del colpo; il colpo caricato parte dal fotogramma del colpo);
- colpito con il corpo sbalzato all'indietro e le braccia aperte, salto raccolto;
- **cravatta rosso Radicle**: il segno che distingue sempre il cliente dai manager; blu del completo con una scala
  più ampia, per ombre più nette.
- **La cliente** usa lo stesso schema (blazer sciancrato, gonna sopra il ginocchio, coda, **spilla rosso Radicle**
  sul bavero al posto della cravatta): i due protagonisti restano alla pari.
- **Manager con sagome proprie** (stesso schema eroico, stessi 7 fotogrammi):
  - **Micromanager** (e varianti): chino in avanti, **dito puntato**, cartellina nell'altra mano; il preavviso
    "HAI UN MINUTO?" è il dito alzato, la presa un affondo a mano aperta (dentro la sua hitbox);
  - **Custode dell'Excel** (e variante): avanza **riparandosi dietro un foglio Excel gigante**, lo alza sopra la
    testa prima del lancio, poi lo scaglia in affondo.
- **Tutto il cast a figura intera** usa lo schema eroico, comprese le icone della Silicon Valley e la sagoma di prova
  (busti convertiti da `parts.heroize_torso`: due righe in meno, spalle più larghe). Resta a parte solo il Manager in
  Call, che è una finestra di videochiamata.
- **Boss** (`tools/pixelart/bosses.py`): **volti invariati pixel per pixel** (la somiglianza resta quella approvata),
  corpo eroico (spalle ~1,4 volte la testa, busto a V, arti più robusti, guardia). Da 5 a **10 pose**, stesso layout
  per i due soci: `cast` (braccia al cielo: `node_modules`, DEPLOY 3-2-1, pioggia di fatture), `slam` (DROP TABLE,
  onda del DEPLOY), `pull` ("la logica sta nel DB"), `special` (Angelo: hotfix al portatile aperto davanti al petto;
  Roberto: un trancio di pizza portato alla bocca, il pranzo di lavoro), `offer` (sconfitto: la mano tesa).
  In **SCEGLI IL TUO AVVERSARIO** i soci sono ritratti in posa `tell` (la sfida); quello già battuto con la mano tesa.

### 7.3 La zona Legacy (sala macchine steampunk)
Bozzetto di direzione artistica: `docs/art/mockup_steampunk_vs_today.png` (script in
`tools/pixelart/mockups/steampunk.py`). Decisione: lo steampunk **solo in una zona**, non in tutto il gioco. Il
Legacy è il mondo dei sistemi vecchi da cui il cliente fugge; le radici rosse di Radicle lo attraversano e portano
all'atrio moderno. Il contrasto caldo (rame, ottone) → freddo (Radicle) racconta la migrazione.
- **Livello 1:** colonne 144-175, tra l'archivio e l'atrio Radicle (`@theme legacy 144`).
- **Ambiente:** fondale `wall_legacy` (pannelli rivettati caldi e chiari dietro gli attori, soffitto scuro con il
  fascio di tubi di rame, apertura ad arco sulla fonderia al tramonto con ciminiere e dirigibile, ingranaggi,
  manometri); tile di ferro rivettato con bordo d'ottone (variante con griglia), travi reticolari come piattaforme,
  scale di ferro; lampadine in gabbia d'ottone al posto dei neon (alcune tremolano).
- **Il database è una caldaia d'ottone** (`O`): vetro d'ispezione verde con i record che salgono, manometri.
- **Custode del Legacy** (`T`): tuba con fascia rossa, monocolo d'oro, finanziera; lancia un ventaglio di **schede
  perforate** (comportamento del Custode dell'Excel, 4 energia, 300 punti). Battuta: "ABBIAMO SEMPRE FATTO COSI'!".
- **Getti di vapore** (`~`): pericolo a tempo (pausa 2 s, sbuffi di avviso 0,6 s, getto 1 s); i getti vicini sono
  sfasati. Regola della zona: aspetta lo sbuffo, passa nella pausa.

### 7.4 Il nome Radicle negli ambienti
- **Grande, tono su tono, periodico:** ogni fondale porta la scritta RADICLE (font del gioco ×2, con le radici della
  I) nel materiale della zona; si ripete con il fondale, una volta per schermata. Ingresso: incisa nel marmo; open
  space: adesivo sulla parete; archivio: stencil spruzzato; Legacy: in rilievo sui pannelli; atrio Radicle:
  pellicola satinata sul vetro; magazzino: stencil sopra le scaffalature (`wall_name` in `backdrops.py`).
- **Targa per zona** (`Z`, `BrandMark`): una targa vestita sul tema (ottone, poster, stencil, targa di macchina
  rivettata, pannello retroilluminato), una per zona, anche nei livelli dei soci e all'inizio della COMMESSA.
- Regola: dietro gli attori, niente luccichio, non interattivo; i personaggi si leggono sempre per primi.
- **Schemi di livello diversi per zona, niente buchi** (prova sul telefono: "i buchi sono difficili"): ingresso
  scalinata al mezzanino, open space scrivanie + sala a vetri + pila di scatoloni, archivio torri di scaffali,
  Legacy due corsie, atrio pannelli sospesi. Un test vieta i buchi nei pavimenti di livelli e blocchi.

## 7bis. Brand Radicle
- **Logo:** `assets/brand/radicle_logo.png` (rosso, sfondo trasparente) e `radicle_logo_white.png` (per fondali scuri).
- **Colore:** rosso Radicle **`#AF2318`**, unico colore del brand.
- **Motivo delle radici:** nel logo la "I" diventa una radice che si ramifica. Radicle = radice, e il motivo entra nel gioco:
  - il **grande Database** della zona B affonda **radici rosse luminose** che attraversano pavimenti e pareti dell'edificio;
  - nel finale i **record raccolti scorrono lungo le radici** e confluiscono nel Database;
  - **Radicle Low-Code** fa "crescere" all'istante una piattaforma o un ponte a forma di radice;
  - i **terminali COMMIT** sono collegati alle radici e si accendono di rosso quando salvano;
  - il titolo e l'attract mode mostrano il logo con le radici che crescono e si illuminano.
- **Font:** il lettering del logo è squadrato e tecnico. Per HUD e testi si usa un font pixel coin-op con licenza OFL,
  il logo resta un'immagine.

## 8. Architettura (sintesi)
Dettagli in [../CLAUDE.md](../CLAUDE.md).

- **Autoload:** `EventBus`, `GameManager` (punti, budget, vite/backup, stato partita), `SaveManager` (JSON in `user://`),
  `AudioManager` (bus Music/SFX), `SceneLoader` (transizioni con fade).
- **Componenti riutilizzabili:** `StateMachine`/`State`, `HealthComponent`, `Hitbox`/`Hurtbox`, `DropTable`, `CameraShake`, `HitStop`.
- **Dati separati dalla logica:** Resource `.tres` per nemici, armi, oggetti del negozio, livelli; testi e brand in file dati.

## 9. Roadmap milestone

| Milestone | Contenuto | Pattern R&D coperti |
|-----------|-----------|---------------------|
| **M0 – Scaffolding** ✅ | `project.godot`, risoluzione/scaling, input map, cartelle, autoload vuoti, pipeline placeholder, test headless | Setup, CLI automation |
| **M1 – Player core** ✅ | Movimento, salto, scale, melee + biglietti, FSM del player, Hitbox/Hurtbox, invulnerabilità, camera | Core loop, FSM, collisioni |
| **M2 – Nemici & juice** ✅ | 3 manager con FSM, drop, hitstop, screen shake, particelle, flash | FSM IA, game feel |
| **M3 – Livello** ✅ | TileMapLayer, 2 zone, parallasse, spawner, armadi/badge, budget, NPC, deadline, checkpoint, luci | Level design, tilemap |
| **M4 – Architettura di gioco** ✅ | Attract mode, HUD coin-op, menu, pausa, game over/continue, high score, save, audio, negozio | Game manager, UI, save, audio |
| **M5 – Boss & rifinitura** ✅ | Angelo e Roberto multi-fase, hub con scelta dell'avversario, finale congiunto promozionale, bilanciamento, preset export | Boss FSM, export |

## 10. Domande aperte
1. **Angelo e Roberto:** personalità e mosse definite; **validare le battute** (§4.2) con entrambi.
2. **Brand:** completo (logo, colore `#AF2318`, claim SOFTWARE GESTIONALI, sito radicle.it).
3. **Icone della Silicon Valley:** ✅ confermato l'approccio "omaggio non nominato" (§4.3): nessun nome reale,
   nessun ritratto fedele, nessun logo di altre aziende, nessun endorsement.
4. **Premessa narrativa** (§1): va bene?
