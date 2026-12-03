extends Control

@onready var grid: GridContainer = %GridContainer
@onready var back_button: Button = %BackButton
@onready var button: Button = $Button


func _ready() -> void:
	for level in range(1, GameData.LEVEL_COUNT + 1):
		var buttonew = button.duplicate()
		buttonew.focus_mode = Control.FOCUS_ALL
		buttonew.add_theme_font_size_override("font_size", 32)
		buttonew.add_theme_font_override("font", load("res://assets/fonts/PixeloidSans-Bold.ttf"))
		buttonew.text = str(level)
		buttonew.custom_minimum_size = Vector2(80, 80)
		buttonew.pressed.connect(func(): _on_button_pressed(level))
		grid.add_child(buttonew)


	back_button.pressed.connect(_on_back_pressed)

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(GameData.MAIN_MENU_PATH)
	
func _on_button_pressed(level_index: int) -> void:
	GameData.play_level(level_index)
	
func _process(_delta: float) -> void: # jump is space or joypad bottom
	if back_button.has_focus() and Input.is_action_just_pressed("jump"):
		_on_back_pressed()
	for level in range(1, GameData.LEVEL_COUNT + 1):
		if button.has_focus() and Input.is_action_just_pressed("jump"):
			_on_button_pressed(level)
