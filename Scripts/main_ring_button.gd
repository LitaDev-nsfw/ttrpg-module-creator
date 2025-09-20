extends Button
class_name MainRingButton

@export var min_button_size: Vector2 = Vector2(50,50):
	set(value):
		min_button_size = value
		custom_minimum_size = min_button_size

@export var category: String

@export var module_creator: ModuleCreator

@onready var file_button_scene = preload("res://Scenes/Instanced Scenes/file_button.tscn")
@onready var drop_down_menu: VBoxContainer = find_child("DropDownMenu")


func update_drop_down():
	for child in drop_down_menu.get_children():
		drop_down_menu.remove_child(child)
		child.queue_free()
	var new_button:FileButton = file_button_scene.instantiate()
	new_button.true_text = "+ New"
	new_button.pressed.connect(module_creator.make_new_file.bind(category))
	new_button.pressed.connect(update_drop_down)
	drop_down_menu.add_child(new_button)
	for file in module_creator.files:
		if file.categories.has(category):
			var file_button = file_button_scene.instantiate()
			file_button.true_text = file.name
			file_button.pressed.connect(module_creator.category_pressed.bind(file))
			file_button.pressed.connect(_on_file_button_pressed)
			drop_down_menu.add_child(file_button)
	drop_down_menu.get_parent().custom_minimum_size = Vector2(0,min(50*drop_down_menu.get_child_count(),30*6))

func _ready():
	pressed.connect(_on_pressed)
	update_drop_down()

func _on_file_button_pressed():
	$PanelContainer.visible = false


func _on_pressed():
	$PanelContainer.visible = !$PanelContainer.visible
	if $PanelContainer.visible: update_drop_down()
	for button in get_tree().get_nodes_in_group("Top Header Buttons"):
		if button != self:
			button.find_child("PanelContainer").visible = false 
