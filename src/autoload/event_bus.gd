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
## Seconds left before the deadline (emitted when the displayed value changes).
signal deadline_changed(seconds_left: int)
signal deadline_extended(seconds: float)

# --- Run resources ---
signal score_changed(score: int)
signal budget_changed(budget: int)
signal lives_changed(lives: int)
signal records_changed(collected: int, total: int)
signal badges_changed(badges: int)
signal combo_changed(hits: int, multiplier: int)
signal upgrade_bought(id: StringName)

# --- Player ---
signal player_damaged(amount: int)
signal player_died

# --- Presentation (HUD) ---
## Big centered word: COMMIT, ROLLBACK, DEADLINE...
signal banner_requested(text: String)
## Dialogue box at the bottom of the screen.
signal dialogue_requested(speaker: String, text: String)

# --- Bosses ---
signal boss_started(title: String, max_health: int)
signal boss_health_changed(current: int, maximum: int)
signal boss_defeated(boss_id: StringName)
signal all_bosses_defeated
