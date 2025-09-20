extends Control

func _ready():
	var offset = TAU/get_child_count()
	var i = 0
	for button: Button in get_children():
		var vector = Vector2(0,-150)
		button.pressed.connect(_on_category_pressed.bind(button.category))
		print(vector.rotated(offset*i))
		button.global_position = global_position + vector.rotated(offset*i) - button.get_rect().size/2
		i += 1

func _on_category_pressed(category:String):
	match category:
		"Locales":
			pass
		"People":
			pass
		"Items":
			pass
		_: push_error("Category Not Found: "+ category)
