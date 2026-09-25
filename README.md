# GD01: Radicle, il gioco

Action-platform 2D in stile coin-op anni '80, gioco promozionale di **Radicle**.
Design: [docs/GDD.md](docs/GDD.md). Istruzioni per gli agenti IA: [CLAUDE.md](CLAUDE.md).

## Requisiti
- Godot 4.7 (`brew install --cask godot`)
- ImageMagick 7 (`brew install imagemagick`), solo per rigenerare gli asset placeholder

## Comandi
```sh
godot --path .            # gioca
godot -e --path .         # apri l'editor
tools/run_tests.sh        # test automatici (headless)
tools/gen_placeholders.sh # rigenera gli sprite placeholder
```

## Controlli
Frecce/WASD per muoversi · Z salta · X attacca · C `SELECT` · Invio start · 5 inserisci moneta · Esc pausa.
Il gamepad è supportato (A salta, X attacca, Y speciale, Start).

## Licenze di terze parti
- GUT (MIT): `addons/gut/LICENSE.md`
- Press Start 2P (SIL OFL 1.1): `assets/fonts/PressStart2P-OFL.txt`
