extends Control
class_name ModuleCreator

@export var autosaveDelay = 180

var files = []
var default_categories = ["Events","Locales","People","Items","Spells"]
var custom_categories = []
var module_name = "Cult of Mi-Go"

@onready var common_menu_scene = preload("res://Scenes/Instanced Scenes/common_menu.tscn")

var _time_since_save = 0

func open_file(file: File, menu: CommonMenu = null):
	if !menu:
		menu = common_menu_scene.instantiate()
		find_child("MainArea").add_child(menu)
		
	menu.create_tab(file)


func category_pressed(file):
	if get_tree().get_first_node_in_group("Common Menus"):
		open_file(file,get_tree().get_first_node_in_group("Common Menus"))
	else:
		open_file(file)

func render_tooltip(text):
	print("Rendering Tooltip")
	find_child("TooltipContainer").visible = true
	find_child("TooltipContainer").global_position = get_global_mouse_position()
	find_child("TooltipLabel").text = text

func hide_tooltip():
	find_child("TooltipContainer").visible = false

func make_new_file(category):
	var file = File.new()
	file.categories.append(category)
	files.append(file)

func search_for_files(search_string: String) -> Array:
	var found_files = []
	for file in files:
		if search_string.to_lower() in file.name.to_lower():
			found_files.append(file)
	return found_files

func save():
	_time_since_save = 0
	var save_dict = {
		"module_name": module_name,
		"files": {},
		"custom_categories": custom_categories,
	}
	for file in files:
		save_dict["files"][file.name] = {
			"name": file.name,
			"text": file.text,
			"categories": file.categories,
		}
	var json_string = JSON.stringify(save_dict)
	if FileAccess.file_exists("res://Saves/"+module_name+".backup"):
		DirAccess.rename_absolute("res://Saves/"+module_name,"res://Saves/"+module_name+".backup2")
	if FileAccess.file_exists("res://Saves/"+module_name):
		DirAccess.rename_absolute("res://Saves/"+module_name+".save","res://Saves/"+module_name+".backup")
	var save_file := FileAccess.open("res://Saves/"+module_name+".save",FileAccess.WRITE)
	save_file.store_line(json_string)
	save_file.flush()
	save_file.close()

func _ready() -> void:
	add_to_group("Module Creator")


func _process(delta):
	_time_since_save += delta
	if _time_since_save >= autosaveDelay:
		save()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("save"):
		save()

func _on_save_pressed() -> void:
	save()

func _on_file_search_text_changed(new_text: String) -> void:
	var found_files := search_for_files(new_text)
	print(found_files)
	if !found_files.is_empty():
		find_child("FileSearchDropMenu").visible = true
	
	for button:Button in find_child("FileSearchDropMenu").get_children():
		button.get_parent().remove_child(button)
		button.queue_free()
	
	for file in found_files:
		var button := Button.new()
		button.text = file.name.left(20)
		if file.name.length() > 20:
			button.text += "..."
		button.theme_type_variation = "TextButton"
		button.pressed.connect(_on_file_search_button_pressed.bind(file))
		find_child("FileSearchDropMenu").add_child(button)

func _on_file_search_button_pressed(file: File):
	if get_tree().get_first_node_in_group("Common Menus"):
		open_file(file,get_tree().get_first_node_in_group("Common Menus"))
	else:
		open_file(file)
	find_child("FileSearchDropMenu").visible = false


func _on_file_search_focus_exited() -> void:
	find_child("FileSearchDropMenu").visible = false
