extends PanelContainer
class_name CommonMenu

var rect_size = get_rect().size
var file_tab_scene = preload("res://Scenes/Instanced Scenes/file_tab.tscn")

@onready var tab_container: TabContainer = find_child("TabContainer")

func create_tab(file: File):
	var tab_node: FileTab = file_tab_scene.instantiate()
	tab_container.add_child(tab_node)
	tab_node.file = file
	tab_container.current_tab = tab_container.get_tab_count()-1
	tab_node.parent_menu = self


func _on_exit_pressed() -> void:
	queue_free()

##TO DO: Implement this feature
func _on_line_edit_text_changed(new_text: String) -> void:
	pass
