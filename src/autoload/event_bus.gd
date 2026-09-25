extends Node
## Global signal hub for communication between distant systems.
## Usage: EventBus.score_changed.emit(100) / EventBus.score_changed.connect(_on_score_changed)
## Nearby nodes should use direct signals instead.

# --- Game flow ---
signal credits_changed(credits: int)
signal game_started
signal game_over
signal game_continued
signal level_started(level_id: StringName)
signal level_completed(level_id: StringName)
signal checkpoint_committed(checkpoint_id: StringName)

# --- Run resources ---
signal score_changed(score: int)
signal budget_changed(budget: int)
signal lives_changed(lives: int)
signal records_changed(collected: int, total: int)

# --- Player ---
signal player_damaged(amount: int)
signal player_died

# --- Bosses ---
signal boss_defeated(boss_id: StringName)
signal all_bosses_defeated
