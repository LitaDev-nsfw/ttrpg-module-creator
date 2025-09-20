extends Control


@onready var module_creator_scene = preload("res://Scenes/module_creator.tscn")

func load_save_file(save_file_name:String):
	find_child("MainMenu").queue_free()
	var module_creator_node:ModuleCreator = module_creator_scene.instantiate()
	var save_file = FileAccess.open("res://Saves/"+save_file_name,FileAccess.READ)
	var save_dict = JSON.parse_string(save_file.get_line())
	module_creator_node.custom_categories = save_dict["custom_categories"]
	module_creator_node.module_name = save_dict["module_name"]
	for file_data in save_dict["files"]:
		file_data = save_dict["files"][file_data]
		var file = File.new()
		file.name = file_data["name"]
		file.categories = file_data["categories"]
		file.text = file_data["text"]
		module_creator_node.files.append(file)
	add_child(module_creator_node)
