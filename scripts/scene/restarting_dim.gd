extends ColorRect
var holding_restart: bool = false

func _ready() -> void:
	visible = false
	holding_restart = false
	color = Color8(10,10,10,0)

	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if holding_restart == false:
		color = Color8(10,10,10,0)
	if holding_restart == true:
		color += Color8(-0.8,-0.8,-0.8,2)

	if Input.is_action_just_pressed("respawn") and holding_restart == false:
		holding_restart = true
		visible = true
	if Input.is_action_just_released("respawn") and holding_restart == true:
		holding_restart = false
