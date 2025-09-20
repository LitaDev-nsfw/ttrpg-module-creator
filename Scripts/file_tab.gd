extends MarginContainer
class_name FileTab

var parent_menu:CommonMenu

var file: File:
	set(value):
		file = value
		update_from_file()

var edit_mode = false:
	set(value):
		edit_mode = value
		if edit_mode:
			find_child("FileName").text = file.name
			for checkbox in find_child("CategoriesGrid").get_children():
				if not checkbox.text in module_creator.default_categories:
					checkbox.get_parent().remove_child(checkbox)
					checkbox.queue_free()
			for category in module_creator.custom_categories:
				var checkbox := CheckBox.new()
				checkbox.text = category
				find_child("CategoriesGrid").add_child(checkbox)
			for checkbox: CheckBox in find_child("CategoriesGrid").get_children():
				if not checkbox.toggled.is_connected(_on_category_checkbox_toggled):
					checkbox.toggled.connect(_on_category_checkbox_toggled.bind(checkbox.text))
				if checkbox.text in file.categories:
					checkbox.button_pressed = true
			$EditModeContainer.visible = true
			$ReadModeContainer.visible = false
			text_edit.grab_focus()
			text_edit.editable = false
			await get_tree().create_timer(.1).timeout
			text_edit.editable = true
		else:
			$EditModeContainer.visible = false
			$ReadModeContainer.visible = true

@onready var text_edit:TextEdit = find_child("TextEdit")
@onready var module_creator:ModuleCreator = get_tree().get_first_node_in_group("Module Creator")

func update_from_file():
	name = file.name
	find_child("RichTextLabel").text = file.text
	text_edit.text = file.text




func insert_tag(opening_tag: String, closing_tag = null):
	if !closing_tag:
		closing_tag = "[/"+opening_tag.right(-1)
	text_edit.insert_text_at_caret(opening_tag+closing_tag,0)
	text_edit.set_caret_column(text_edit.get_caret_column(0)-closing_tag.length(),true,0)

func _ready() -> void:
	for child in find_child("TagsGrid").get_children():
		if child is Button:
			child.pressed.connect(_on_tag_pressed.bind(child.name))

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_edit_mode"):
		print("Test")
		edit_mode = !edit_mode
		

func _on_tag_pressed(tag):
	text_edit.grab_focus()
	match tag:
		"Color": insert_tag("[color=\"red\"]","[/color]")
		"Size": insert_tag("[size=12]","[/size]")
		"Bold": insert_tag("[b]")
		"Italic": insert_tag("[i]")
		"Underline": insert_tag("[u]")
		"Left": insert_tag("[left]")
		"Center": insert_tag("[center]")
		"Right": insert_tag("[right]")



func _on_text_edit_text_changed() -> void:
	file.text = text_edit.text
	find_child("RichTextLabel").text = text_edit.text


func _on_file_name_text_changed(new_text: String) -> void:
	while true:
		var duplicate_found = false
		for file in module_creator.files:
			if file.name == new_text:
				duplicate_found = true
				if new_text.right(1) in ["0","1","2","3","4","5","6","7","8","9"]:
					new_text = new_text.left(-1)+str(int(new_text.right(1))+1)
				else:
					new_text = new_text+"2"
				break
		if not duplicate_found:
			break
	file.name = new_text
	name = file.name

func _on_category_checkbox_toggled(toggle_state,category):
	if toggle_state and !file.categories.has(category):
		file.categories.append(category)
	elif not toggle_state and file.categories.has(category):
		file.categories.erase(category)


func _on_link_button_pressed() -> void:
	var link_search_valid = false
	var link_search_text = find_child("LinkSearch").text
	for file in module_creator.files:
		if file.name == link_search_text:
			link_search_valid = true
			break
	if !link_search_valid:
		insert_tag("[url=PLACEHOLDER]","[/url]")
	else:
		insert_tag("[url="+link_search_text+"]"+link_search_text,"[/url]")


func _on_link_search_text_changed(new_text: String) -> void:
	for button in find_child("LinkSearchDropMenu").get_children():
		button.get_parent().remove_child(button)
		button.queue_free()
	if new_text.is_empty():
		find_child("LinkSearchDropMenu").visible = false
	else:
		find_child("LinkSearchDropMenu").visible = true
		for file in module_creator.search_for_files(new_text):
			var button := Button.new()
			button.text = file.name
			button.theme_type_variation = "TextButton"
			button.pressed.connect(_on_link_search_button_pressed.bind(file.name))
			find_child("LinkSearchDropMenu").add_child(button)

func _on_link_search_button_pressed(file_name):
	find_child("LinkSearchDropMenu").visible = false
	find_child("LinkSearch").text = file_name


func _on_rich_text_label_meta_hover_started(meta: Variant) -> void:
	var hovered_file: File
	for file in module_creator.files:
		if file.name == meta:
			hovered_file = file
			break
	if hovered_file:
		module_creator.render_tooltip("[b]"+hovered_file.name + "[/b]\n\n" + hovered_file.text)
	else:
		module_creator.hide_tooltip()

func _on_rich_text_label_meta_hover_ended(_meta: Variant) -> void:
	module_creator.hide_tooltip()


func _on_rich_text_label_meta_clicked(meta: Variant) -> void:
	var hovered_file: File
	for file in module_creator.files:
		if file.name == meta:
			hovered_file = file
			break
	if hovered_file:
		module_creator.open_file(hovered_file,parent_menu)
