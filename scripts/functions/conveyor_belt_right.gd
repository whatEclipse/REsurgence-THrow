extends Node2D
var SPEED = 75
var body_on

func _on_area_2d_body_entered(body: Node2D) -> void:
	body_on = body
	print(body)


func _physics_process(delta: float) -> void:
	if body_on:
		body_on.position.x += SPEED * delta


func _on_area_2d_body_exited(body: Node2D) -> void:
	body_on = null
	print(body)
