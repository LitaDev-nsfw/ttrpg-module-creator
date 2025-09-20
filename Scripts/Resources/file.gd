extends Resource
class_name File

var name : String = "New Entry":
	set(value):
		if value == "":
			name = "Unnamed Entry"
		else:
			name = value
var categories: Array
var text = "Replace with notes."
