class_name Share
extends RefCounted
## Word of mouth from the web build. The specialists play, then pass the game on:
## a challenge link to a colleague (same commessa, the score to beat) and a short
## note for their manager about what Radicle does. Phones open the native share
## sheet (LinkedIn, Teams, WhatsApp, mail); elsewhere the challenge is copied to the
## clipboard and the note opens in the mail client. Texts live in strings.csv.

enum Sent { NONE, SHEET, CLIPBOARD, MAIL }

const SEED_PARAM := "sfida"
const SCORE_PARAM := "punti"
const VERSION_PARAM := "v"
## Quick migration challenge: ?migrazione=1&punti=N (no seed: one map for everyone).
const MIGRATION_PARAM := "migrazione"
const UTM := "utm_source=gioco&utm_medium=sfida&utm_campaign=gd01"


static func enabled() -> bool:
	return OS.has_feature("web") or GameManager.config.share_on_desktop


## The page the game runs in (without its query), or GameConfig.game_url.
static func page_url() -> String:
	if OS.has_feature("web"):
		var href: Variant = JavaScriptBridge.eval("window.location.origin + window.location.pathname", true)
		if href is String and String(href).begins_with("http"):
			return href
	return GameManager.config.game_url


static func challenge_url(seed_value: int, score: int, base: String = page_url(),
		version: int = CommessaConfig.default().challenge_version) -> String:
	return "%s?%s=%d&%s=%d&%s=%d&%s" % [base, SEED_PARAM, seed_value, SCORE_PARAM, score, VERSION_PARAM, version, UTM]


## {"seed": int, "score": int, "version": int} from a query string like
## "?sfida=123&punti=4500&v=1" (no v = 0); empty when there is no valid challenge.
static func parse_challenge(query: String) -> Dictionary:
	var values := {}
	for pair in query.trim_prefix("?").split("&", false):
		var kv := pair.split("=", true, 1)
		if kv.size() == 2:
			values[kv[0]] = kv[1].uri_decode()
	if values.has(MIGRATION_PARAM):
		var to_beat := String(values.get(SCORE_PARAM, "0"))
		return {"mode": &"migration", "score": maxi(to_beat.to_int(), 0) if to_beat.is_valid_int() else 0}
	var seed_text := String(values.get(SEED_PARAM, ""))
	if not seed_text.is_valid_int():
		return {}
	var score_text := String(values.get(SCORE_PARAM, "0"))
	var version_text := String(values.get(VERSION_PARAM, "0"))
	return {"seed": seed_text.to_int(), "score": maxi(score_text.to_int(), 0) if score_text.is_valid_int() else 0,
			"version": version_text.to_int() if version_text.is_valid_int() else 0}


## True when the link was made with today's commessa content (same seed, same commessa).
static func is_current(challenge: Dictionary) -> bool:
	return int(challenge.get("version", 0)) == CommessaConfig.default().challenge_version


## The challenge in the address of the web page, if any (read once at start).
static func challenge_from_page() -> Dictionary:
	if not OS.has_feature("web"):
		return {}
	var search: Variant = JavaScriptBridge.eval("window.location.search", true)
	return parse_challenge(search) if search is String else {}


static func challenge_text(run: CommessaRun, score: int) -> String:
	var project: String = TranslationServer.translate(run.project.name_key) if run.project else ""
	return TranslationServer.translate("SHARE_CHALLENGE") % [project, TranslationServer.translate(run.sector.name_key), score]


static func manager_text() -> String:
	return TranslationServer.translate("SHARE_MANAGER_BODY") % GameManager.config.manager_contact_url


static func manager_mailto() -> String:
	return "mailto:?subject=%s&body=%s" % [TranslationServer.translate("SHARE_MANAGER_SUBJECT").uri_encode(),
			manager_text().uri_encode()]


## Challenge a colleague: the share sheet, else the clipboard.
static func send_challenge(run: CommessaRun, score: int) -> Sent:
	return send_text(challenge_text(run, score), challenge_url(run.seed_value, score))


static func migration_url(score: int, base: String = page_url()) -> String:
	return "%s?%s=1&%s=%d&%s" % [base, MIGRATION_PARAM, SCORE_PARAM, score, UTM]


static func send_migration(data_percent: int, seconds: int, score: int) -> Sent:
	var text := TranslationServer.translate("SHARE_MIGRATION") % [data_percent, seconds, score]
	return send_text(text, migration_url(score))


## A text and a link: the share sheet on phones, else the clipboard.
static func send_text(text: String, url: String) -> Sent:
	Metrics.event(&"share_challenge")
	if _share_sheet(text, url):
		return Sent.SHEET
	DisplayServer.clipboard_set("%s %s" % [text, url])
	return Sent.CLIPBOARD


## Tell your manager: the share sheet, else a ready email.
static func send_to_manager() -> Sent:
	Metrics.event(&"share_manager")
	if _share_sheet(manager_text(), ""):
		return Sent.SHEET
	OS.shell_open(manager_mailto())
	return Sent.MAIL


## navigator.share (phones, some desktop browsers); false where it does not exist.
static func _share_sheet(text: String, url: String) -> bool:
	if not OS.has_feature("web"):
		return false
	var data := {"text": text}
	if not url.is_empty():
		data["url"] = url
	var js := "(function(d){if(!navigator.share||!/Mobi|Android|iPhone|iPad/.test(navigator.userAgent))return false;" \
			+ "navigator.share(d).catch(function(){});return true;})(%s)" % JSON.stringify(data)
	return JavaScriptBridge.eval(js, true) == true
