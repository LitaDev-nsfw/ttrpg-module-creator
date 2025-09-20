extends Control

var selected_file: String

func update_file_buttons():
	var save_directory := DirAccess.open("res://Saves")
	
	for button in find_child("SavedModules").get_children():
		button.get_parent().remove_child(button)
		button.queue_free()
	if save_directory:
		for file in save_directory.get_files():
			if file.right(5) == ".save":
				var button = Button.new()
				button.text = file
				button.theme_type_variation = "TextButton"
				button.pressed.connect(_on_file_button_pressed.bind(file))
				find_child("SavedModules").add_child(button)

func _ready():
	update_file_buttons()


func _on_file_button_pressed(file):
	selected_file = file
	find_child("ConfirmDelete").visible = false


func _on_new_pressed() -> void:
	find_child("ConfirmDelete").visible = false



func _on_load_pressed() -> void:
	find_child("ConfirmDelete").visible = false
	if selected_file:
		get_parent().load_save_file(selected_file)


func _on_delete_pressed() -> void:
	if selected_file:
		find_child("ConfirmDelete").visible = true
	else:
		find_child("ConfirmDelete").visible = false

func _on_confirm_delete_pressed() -> void:
	if selected_file:
		DirAccess.remove_absolute("res://Saves/"+selected_file)
	find_child("ConfirmDelete").visible = false
	update_file_buttons()
