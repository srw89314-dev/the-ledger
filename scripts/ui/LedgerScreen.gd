class_name LedgerScreen
extends CanvasLayer

signal ledger_closed

const DOSSIER_PATH := "res://data/dossiers/dossiers.json"
const CATEGORIES := ["allies", "enemies", "contacts", "organizations"]

@onready var root: Control = $Root
@onready var cash_label: Label = $Root/Margin/VBox/Header/Cash
@onready var close_button: Button = $Root/Margin/VBox/Header/Close
@onready var allies_button: Button = $Root/Margin/VBox/Tabs/Allies
@onready var enemies_button: Button = $Root/Margin/VBox/Tabs/Enemies
@onready var contacts_button: Button = $Root/Margin/VBox/Tabs/Contacts
@onready var organizations_button: Button = $Root/Margin/VBox/Tabs/Organizations
@onready var list_box: VBoxContainer = $Root/Margin/VBox/Body/ListPanel/ListMargin/Scroll/List
@onready var portrait: TextureRect = $Root/Margin/VBox/Body/ProfilePanel/ProfileMargin/Profile/Top/Portrait
@onready var portrait_fallback: Label = $Root/Margin/VBox/Body/ProfilePanel/ProfileMargin/Profile/Top/PortraitFallback
@onready var name_label: Label = $Root/Margin/VBox/Body/ProfilePanel/ProfileMargin/Profile/Top/Details/Name
@onready var subtitle_label: Label = $Root/Margin/VBox/Body/ProfilePanel/ProfileMargin/Profile/Top/Details/Subtitle
@onready var affiliation_label: Label = $Root/Margin/VBox/Body/ProfilePanel/ProfileMargin/Profile/Top/Details/Affiliation
@onready var status_label: Label = $Root/Margin/VBox/Body/ProfilePanel/ProfileMargin/Profile/Top/Details/Status
@onready var summary_label: Label = $Root/Margin/VBox/Body/ProfilePanel/ProfileMargin/Profile/Summary
@onready var notes_label: RichTextLabel = $Root/Margin/VBox/Body/ProfilePanel/ProfileMargin/Profile/Notes

var entries: Array[Dictionary] = []
var active_category: String = "allies"
var selected_id: String = ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	close_button.pressed.connect(close_ledger)
	allies_button.pressed.connect(func(): set_category("allies"))
	enemies_button.pressed.connect(func(): set_category("enemies"))
	contacts_button.pressed.connect(func(): set_category("contacts"))
	organizations_button.pressed.connect(func(): set_category("organizations"))
	_load_entries()
	visible = false

func open_ledger() -> void:
	_refresh_campaign_header()
	visible = true
	get_tree().paused = true
	set_category(active_category)

func close_ledger() -> void:
	if not visible:
		return
	visible = false
	get_tree().paused = false
	ledger_closed.emit()

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE or event.keycode == KEY_L:
			close_ledger()
			get_viewport().set_input_as_handled()

func _load_entries() -> void:
	var file := FileAccess.open(DOSSIER_PATH, FileAccess.READ)
	if file == null:
		push_error("LedgerScreen: could not open dossier data.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	entries.clear()
	if parsed is Array:
		for item in parsed:
			if item is Dictionary:
				entries.append(item)
	else:
		push_error("LedgerScreen: dossier data is not an array.")

func _refresh_campaign_header() -> void:
	cash_label.text = "CASH  $%s    HEAT  %d" % [_format_cash(GameData.cash), GameData.heat]

func _format_cash(value: int) -> String:
	var raw := str(max(0, value))
	var output := ""
	var count := 0
	for i in range(raw.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			output = "," + output
		output = raw.substr(i, 1) + output
		count += 1
	return output

func set_category(category: String) -> void:
	if not CATEGORIES.has(category):
		return
	active_category = category
	_update_tab_states()
	_rebuild_list()

func _update_tab_states() -> void:
	allies_button.disabled = active_category == "allies"
	enemies_button.disabled = active_category == "enemies"
	contacts_button.disabled = active_category == "contacts"
	organizations_button.disabled = active_category == "organizations"

func _rebuild_list() -> void:
	for child in list_box.get_children():
		child.queue_free()

	var first_entry: Dictionary = {}
	for entry: Dictionary in entries:
		if str(entry.get("category", "")) != active_category:
			continue
		if first_entry.is_empty():
			first_entry = entry
		var button := Button.new()
		button.custom_minimum_size = Vector2(260, 52)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var unlocked: bool = _entry_is_unlocked(entry)
		var display_name: String = str(entry.get("name", "Unknown")) if unlocked else "LOCKED INTEL"
		var subtitle: String = str(entry.get("subtitle", ""))
		button.text = "%s\n%s" % [display_name, subtitle]
		var entry_copy: Dictionary = entry.duplicate(true)
		button.pressed.connect(func(): _show_entry(entry_copy))
		list_box.add_child(button)

	if not first_entry.is_empty():
		_show_entry(first_entry)
	else:
		_clear_profile()

func _show_entry(entry: Dictionary) -> void:
	selected_id = str(entry.get("id", ""))
	var unlocked: bool = _entry_is_unlocked(entry)

	if not unlocked:
		name_label.text = "LOCKED INTEL"
		subtitle_label.text = str(entry.get("subtitle", "Unknown"))
		affiliation_label.text = "AFFILIATION  •  UNKNOWN"
		status_label.text = "STATUS  •  CLASSIFIED"
		summary_label.text = "Additional intelligence has not yet been acquired."
		notes_label.text = "[i]Continue investigating to reveal this profile.[/i]"
		_set_portrait(str(entry.get("portrait", "")), true)
		return

	name_label.text = str(entry.get("name", "Unknown"))
	subtitle_label.text = str(entry.get("subtitle", ""))
	affiliation_label.text = "AFFILIATION  •  %s" % str(entry.get("affiliation", "Unknown"))
	status_label.text = "STATUS  •  %s" % str(entry.get("status", "Unknown"))
	summary_label.text = str(entry.get("summary", ""))
	var notes: Array = []
	var raw_notes: Variant = entry.get("notes", [])
	if raw_notes is Array:
		notes = raw_notes.duplicate()
	var campaign := get_node_or_null("/root/ChapterCampaign")
	if campaign != null:
		var id: String = str(entry.get("id", ""))
		if id in ["knox", "vic", "dom"]:
			notes.append("Chapter expertise: %d XP. Crew trust: %d." % [int(campaign.experience.get(id, 0)), int(campaign.flags.get("crew_trust", 0))])
		if id in ["calloway", "vane", "reyes"]:
			for result in campaign.results:
				notes.append("%s: recovered %s; %d crew downed, %d rounds." % [str(result.get("mission_id", "operation")), str(result.get("evidence", [])), int(result.get("crew_downed", 0)), int(result.get("rounds", 0))])
			if campaign.flags.get("chapter_one_complete", false):
				notes.append("Ending route: %s. Witness rescued: %s." % [str(campaign.flags.get("final_choice", "publish")), str(campaign.flags.get("witness_rescued", false))])
	var note_text := "[b]KNOWN INTELLIGENCE[/b]\n"
	if notes.is_empty():
		note_text += "No additional intelligence recorded."
	else:
		for note in notes:
			note_text += "• %s\n" % str(note)
	notes_label.text = note_text
	_set_portrait(str(entry.get("portrait", "")), false)

func _set_portrait(path: String, locked: bool) -> void:
	if not path.is_empty() and ResourceLoader.exists(path):
		var loaded: Resource = load(path)
		if loaded is Texture2D:
			portrait.texture = loaded as Texture2D
			portrait.visible = true
			portrait_fallback.visible = false
			return
	portrait.texture = null
	portrait.visible = false
	portrait_fallback.visible = true
	portrait_fallback.text = "CLASSIFIED" if locked else "ORGANIZATION"

func _clear_profile() -> void:
	portrait.texture = null
	portrait.visible = false
	portrait_fallback.visible = true
	portrait_fallback.text = "NO ENTRY"
	name_label.text = "No entries"
	subtitle_label.text = ""
	affiliation_label.text = ""
	status_label.text = ""
	summary_label.text = ""
	notes_label.text = ""


func _entry_is_unlocked(entry: Dictionary) -> bool:
	var entry_id: String = str(entry.get("id", ""))
	return bool(entry.get("unlocked", false)) or GameData.dossier_is_unlocked(entry_id)
