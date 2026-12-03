extends Node2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

var score = 0

func _on_area_2d_body_entered(_dbody: Node2D) -> void:
	score += 1
	animated_sprite_2d.play("pickup")
	await animated_sprite_2d.animation_finished
	queue_free()
	
