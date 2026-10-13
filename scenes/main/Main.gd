extends Node
## Connected Chapter One hub. Battle remains the project's existing tactical scene.
const BATTLE_SCENE := preload("res://scenes/battle/BattleScene.tscn")
const LEDGER_SCENE := preload("res://scenes/ui/LedgerScreen.tscn")
var current_scene: Node
var ledger_screen: Node
var canvas: CanvasLayer
var content: VBoxContainer
var viewing_menu: bool = false
var pause_panel: PanelContainer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	ledger_screen = LEDGER_SCENE.instantiate()
	add_child(ledger_screen)
	_show_campaign()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if ledger_screen != null and ledger_screen.visible:
			return
		if event.keycode == KEY_L:
			ledger_screen.call("open_ledger")
		elif event.keycode == KEY_ESCAPE:
			_toggle_pause()

func _clear() -> void:
	if is_instance_valid(current_scene):
		current_scene.queue_free()
	if is_instance_valid(canvas):
		canvas.queue_free()
	current_scene = null
	canvas = null

func _shell(title: String, subtitle: String = "") -> void:
	_clear()
	canvas = CanvasLayer.new()
	add_child(canvas)
	var background := ColorRect.new()
	background.color = Color("101820")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(background)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 32)
	canvas.add_child(margin)
	var scroll := ScrollContainer.new()
	margin.add_child(scroll)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 14)
	scroll.add_child(content)
	_label("THE LEDGER  /  CHAPTER ONE", 16, Color("d3ad72"))
	_label(title, 32)
	if not subtitle.is_empty():
		_label(subtitle, 18, Color("b4c4ca"))

func _label(text: String, font_size: int = 20, color: Color = Color("ecf0eb")) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	content.add_child(label)
	return label

func _button(text: String, action: Callable, disabled: bool = false) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, 44)
	button.add_theme_font_size_override("font_size", 18)
	button.disabled = disabled
	button.pressed.connect(action)
	content.add_child(button)
	return button

func _show_campaign() -> void:
	match ChapterCampaign.phase:
		"menu": _menu()
		"opening": _opening()
		"finale": _finale()
		_: _hub()

func _menu() -> void:
	viewing_menu = true
	_shell("Every empire keeps a second set of books.", "A tactical crime RPG about evidence, loyalty, and the price of exposure.")
	_button("New Game — Chapter One", func(): ChapterCampaign.new_game(); _opening())
	_button("Continue", func():
		if ChapterCampaign.load_game(): _show_campaign()
		else: _label(ChapterCampaign.last_message), not ChapterCampaign.has_save())
	_button("Settings", _settings)
	_button("Quit", func(): get_tree().quit())
	_label("Development build • Stylized temporary battlefield art • Autosaves at mission boundaries. Continue restarts an unfinished operation.", 16)

func _opening() -> void:
	viewing_menu = false
	_shell("THE SPARK", "South Wharf / Calloway Records Annex • 02:14 AM")
	_label("The city calls Calloway Industrial Holdings its largest employer. Knox knows what the city won't say: every clean contract has a dirty margin.")
	_label("KNOX: Reyes sent me a photograph of a shipping manifest. Three names crossed out. Three workers who never came home. The original leaves the wharf tonight.")
	_label("VIC: I checked the cameras. Their security detail changed shifts early. Somebody knows the photograph got out.")
	_label("DOM: Then we stop talking and bring the paper home. Nobody gets left behind for a ledger.")
	_label("KNOX: We aren't here to win a street war. We need something a judge can't look away from.")
	_button("Promise Dom: protect the crew", func(): ChapterCampaign.choose("crew_promise", "protect"); _opening_end())
	_button("Tell Vic: the evidence comes first", func(): ChapterCampaign.choose("crew_promise", "evidence"); _opening_end())

func _opening_end() -> void:
	ChapterCampaign.finish_opening()
	_hub()

func _hub() -> void:
	viewing_menu = false
	_shell("SAFEHOUSE / " + ChapterCampaign.MISSION_NAMES[ChapterCampaign.mission_index], "$%d  •  Heat %d  •  %d operations complete" % [GameData.cash, GameData.heat, GameData.completed_missions.size()])
	if not ChapterCampaign.last_message.is_empty(): _label(ChapterCampaign.last_message, 18, Color("d3ad72"))
	match ChapterCampaign.mission_index:
		0:
			_label("FIRST CONTACT: Enter the wharf records annex, recover the original manifest, and extract the crew. Cover reduces incoming fire. Use Vic's range and Dom's protection while Knox secures the evidence.")
		1:
			_label("THE CREW — Knox spreads the manifest across a scarred kitchen table. The missing workers were moved through a Calloway routing office, then erased from payroll.")
			_label("VIC: This is a routing number, not a signature. We still need their internal records.\nDOM: And a name we can look in the eye.\nKNOX: Reyes can protect a case. First we have to give her one.")
			_label("THE EVIDENCE TRAIL: Recover the routing office archive and reach extraction. Optional intelligence may improve your payout. Killing every guard is unnecessary.")
		2:
			_label("CONSEQUENCES — The archive names a transfer yard, an imminent disposal order, and security lieutenant Silas Vane. Vane keeps his gloves spotless and lets subordinates do the dirty work.")
			_label("VANE, intercepted call: Willis thinks paper makes him dangerous. Burn the records. Move the witness. Leave him a story nobody will believe.")
			_label("DOM: That witness is a person, Knox.\nVIC: Publishing makes the evidence harder to bury. Keeping it quiet gives Reyes room to move.")
			_button("Plan: publish the archive after extraction", func(): ChapterCampaign.choose("final_choice", "publish"); _hub())
			_button("Plan: deliver privately to Reyes", func(): ChapterCampaign.choose("final_choice", "reyes"); _hub())
			_label("Selected approach: " + str(ChapterCampaign.flags.get("final_choice", "publish")))
			_label("THE BREAKING POINT: Recover the final evidence and extract. Rescue the witness to preserve their testimony. Vane's detail will contest the yard.")
	if ChapterCampaign.flags.get("crew_promise", "") == "protect":
		_label("DOM: You said we come home together. I'm holding you to it.", 18)
	if int(ChapterCampaign.flags.get("crew_trust", 0)) < 0:
		_label("DOM: We got the files, but the crew paid for them. Next time, watch our backs before the paperwork.", 18)
	elif ChapterCampaign.results.size() > 0:
		_label("VIC: Everyone came home standing. That matters more than the payout.", 18)
	if bool(ChapterCampaign.flags.get("routing_intel", false)):
		_label("Recovered routing intelligence identifies the yard extraction lane. Vic marks it on the crew briefing.", 18)
	_button("Deploy crew", _show_battle)
	_button("Crew / Equipment", _crew)
	_button("Private Supplier", _shop)
	_button("Character & Faction Ledger [L]", func(): ledger_screen.call("open_ledger"))
	_button("Save", func():
		ChapterCampaign.last_message = "Game saved." if ChapterCampaign.save_game() else ChapterCampaign.last_message
		_hub())
	_button("Settings", _settings)
	_button("Main Menu", _menu)

func _show_battle() -> void:
	if ChapterCampaign.phase == "interlude": ChapterCampaign.finish_interlude()
	ChapterCampaign.begin_mission()
	if ChapterCampaign.phase != "battle": return
	_clear()
	current_scene = BATTLE_SCENE.instantiate()
	current_scene.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(current_scene)
	var hud := current_scene.get_node_or_null("BattleHUD")
	if hud != null and hud.has_method("bind"):
		hud.call("bind", current_scene)

func _shop() -> void:
	_shell("PRIVATE SUPPLIER", "Cash: $%d • Purchases persist immediately." % GameData.cash)
	_label(ChapterCampaign.last_message, 16)
	for item in ChapterCampaign.catalogue():
		var item_id: String = str(item.item_id)
		_label("%s — $%d\n%s" % [item.name, item.price, item.description], 18)
		_button("Buy " + str(item.name), func(): ChapterCampaign.purchase(item_id); _shop(), not GameData.can_afford(int(item.price)))
	_button("Back", _show_campaign)

func _crew() -> void:
	_shell("THE CREW", "Shared inventory: " + str(GameData.inventory))
	var roles := {"knox": "Leader — versatile close-range fighter; builds crew momentum.", "vic": "Sharpshooter — long-range precision; stay behind cover.", "dom": "Breacher — toughest crew member; short-range armor pressure."}
	for unit_id in ["knox", "vic", "dom"]:
		var id: String = unit_id
		_label(id.to_upper() + " • " + str(roles[id]) + "\nExperience: %d • bonuses: %s" % [ChapterCampaign.experience.get(id, 0), str(ChapterCampaign.equipment_bonus(id))], 18)
		for equipped in ChapterCampaign.equipment.get(id, []):
			var item: String = str(equipped)
			_button("Return " + item + " to inventory", func(): ChapterCampaign.unequip(id, item); _crew())
		for owned in GameData.inventory:
			var item: String = str(owned)
			if item != "trauma_kit":
				_button("Equip " + item + " on " + id, func(): ChapterCampaign.equip(id, item); _crew(), ChapterCampaign.equipment[id].has(item))
	_label("Trauma kits remain in shared inventory for battlefield treatment. Vests: +3 defense. Optics: +12 aim. Breaching rounds: +3 power. Radios: +10 GRIT.", 16)
	_button("Back", _show_campaign)

func _finale() -> void:
	viewing_menu = false
	_shell("CHAPTER ONE COMPLETE", "The books are open. The city is listening.")
	var rescued: bool = bool(ChapterCampaign.flags.get("witness_rescued", false))
	var route: String = str(ChapterCampaign.flags.get("final_choice", "publish"))
	_label("Silas Vane's operation is broken, but the name on the disposal order belongs to someone above him. Knox's crew has recovered the trail Calloway wanted erased.")
	_label("The witness sits at the safehouse table, ready to testify. Dom finally lets himself breathe." if rescued else "The archive survives. The witness does not reach your extraction. Dom leaves an empty chair at the table; evidence cannot fill it.")
	if route == "reyes":
		_label("REYES: I can file under seal. Calloway won't know which page condemns them until the warrants arrive.\nVIC: They will know who found it.\nKNOX: Then we stay ready.")
	else:
		_label("The archive reaches three independent newsrooms before dawn. Calloway cannot seize every copy. The phones begin ringing.\nVIC: The whole city knows now.\nKNOX: Good. Let them try to disappear a city.")
	_label("CHAPTER TWO — THE PRICE OF EXPOSURE\nA sealed envelope arrives without a return address. Inside: a photograph of Knox's safehouse and an invitation from a rival family. Calloway wasn't the only empire reading the books.")
	_label("Final cash: $%d • Heat: %d • Crew XP: %s\nYour Chapter One ending is saved. Replaying requires New Game." % [GameData.cash, GameData.heat, str(ChapterCampaign.experience)], 18)
	_button("Review crew and equipment", _crew)
	_button("Save ending", func(): ChapterCampaign.save_game())
	_button("Return to main menu", _menu)

func _settings() -> void:
	_shell("SETTINGS", "Changes are saved with your campaign.")
	_label("Master volume", 18)
	var volume := HSlider.new()
	volume.min_value = 0.0
	volume.max_value = 1.0
	volume.step = 0.05
	volume.value = float(ChapterCampaign.settings.get("master_volume", 0.7))
	volume.value_changed.connect(func(value: float):
		ChapterCampaign.settings.master_volume = value
		AudioServer.set_bus_volume_db(0, linear_to_db(maxf(value, 0.001))))
	content.add_child(volume)
	_button("Toggle fullscreen", func():
		var fullscreen: bool = DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
		ChapterCampaign.settings.fullscreen = fullscreen)
	_button("Back", func():
		if ChapterCampaign.phase != "menu": ChapterCampaign.save_game()
		if viewing_menu: _menu()
		else: _show_campaign())

func _toggle_pause() -> void:
	if not is_instance_valid(current_scene):
		_show_campaign()
		return
	if is_instance_valid(pause_panel):
		pause_panel.get_parent().queue_free()
		pause_panel = null
		get_tree().paused = false
		return
	get_tree().paused = true
	var layer := CanvasLayer.new()
	layer.layer = 50
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	pause_panel = PanelContainer.new()
	pause_panel.position = Vector2(32, 32)
	layer.add_child(pause_panel)
	var box := VBoxContainer.new()
	pause_panel.add_child(box)
	for title in ["Resume", "Save mission-start checkpoint", "Return to safehouse"]:
		var button := Button.new()
		button.text = title
		button.custom_minimum_size = Vector2(300, 48)
		box.add_child(button)
		button.pressed.connect(func():
			if title == "Save mission-start checkpoint":
				ChapterCampaign.save_game()
				return
			get_tree().paused = false
			layer.queue_free()
			pause_panel = null
			if title == "Return to safehouse":
				ChapterCampaign.phase = "briefing"
				_show_campaign())
