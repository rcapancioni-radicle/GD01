class_name CommessaRun
extends RefCounted
## One commessa (COMMESSA mode): the seed decides the client's sector, the kind of
## project, the partner waiting at the go-live and every chunk and module offer, so
## the daily challenge (and a colleague's challenge link) is the same for everyone.

const PHASES := 3
const SALT_SETUP := 1
const SALT_PROJECT := 2
const SALT_CHUNKS := 10
const SALT_OFFERS := 100

var seed_value: int = 0
var daily: bool = false
var sector: CommessaSector
var project: CommessaProject
var boss_id: StringName = &""
## Chosen in the briefing ("pick two").
var triangle: CommessaTriangle
## 0 = ANALISI, 1 = SVILUPPO, 2 = GO-LIVE.
var phase: int = 0
var modules: Array[StringName] = []
## Measured for the project's goal: seconds left at the end of each phase, phases
## finished without losing a life.
var time_left_total: int = 0
var clean_phases: int = 0
## Score to beat when the commessa comes from a colleague's link (0 = none).
var challenge_score: int = 0


static func create(config: CommessaConfig, seed_value_: int, is_daily: bool) -> CommessaRun:
	var run := CommessaRun.new()
	run.seed_value = seed_value_
	run.daily = is_daily
	var setup := run.rng(SALT_SETUP)
	run.sector = config.sectors[setup.randi_range(0, config.sectors.size() - 1)]
	var bosses: Array = config.arena_chunks.keys()
	bosses.sort()
	run.boss_id = bosses[setup.randi_range(0, bosses.size() - 1)]
	if not config.projects.is_empty():
		run.project = config.projects[run.rng(SALT_PROJECT).randi_range(0, config.projects.size() - 1)]
	return run


## The seed of the daily challenge: the date as YYYYMMDD.
static func daily_seed(date: Dictionary = Time.get_date_dict_from_system()) -> int:
	return int(date["year"]) * 10000 + int(date["month"]) * 100 + int(date["day"])


## A generator for one purpose of this commessa (same seed + salt = same numbers).
func rng(salt: int) -> RandomNumberGenerator:
	var generator := RandomNumberGenerator.new()
	generator.seed = hash([seed_value, salt])
	return generator


func is_last_phase() -> bool:
	return phase >= PHASES - 1


func phase_theme() -> StringName:
	if phase == 0 and project and project.first_phase_theme != &"":
		return project.first_phase_theme
	return sector.phase_themes[mini(phase, sector.phase_themes.size() - 1)]


func module_count(id: StringName) -> int:
	return modules.count(id)


## The modules offered after the current phase: distinct, not exhausted, seeded.
func module_offers(config: CommessaConfig) -> Array[CommessaModule]:
	var pool: Array[CommessaModule] = []
	for m in config.modules:
		if m.max_picks == 0 or module_count(m.id) < m.max_picks:
			pool.append(m)
	shuffle(pool, rng(SALT_OFFERS + phase))
	return pool.slice(0, mini(config.offers, pool.size()))


## Takes a module: it becomes a run upgrade (the Player reads GameManager.upgrades).
func pick_module(m: CommessaModule) -> void:
	modules.append(m.id)
	GameManager.grant_upgrade(m.id)


## The project's goal bonus (added before the triangle multiplies the score).
func project_bonus() -> int:
	return project.bonus(self) if project else 0


## Bookkeeping at the end of a phase, for the project's goal.
func finish_phase(seconds_left: int, lives_lost: int) -> void:
	time_left_total += maxi(seconds_left, 0)
	if lives_lost == 0:
		clean_phases += 1


func score_multiplier() -> float:
	return triangle.score_multiplier if triangle else 1.0


## Fisher-Yates with a given generator (Array.shuffle() uses the global seed).
static func shuffle(items: Array, generator: RandomNumberGenerator) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j := generator.randi_range(0, i)
		var tmp: Variant = items[i]
		items[i] = items[j]
		items[j] = tmp
