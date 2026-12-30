extends CharacterBody2D

@export var gravity: float =500.0
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
func _ready() -> void:
	anim.play("待机")

func _physics_process(delta: float)->void:
		velocity.y += gravity * delta
		move_and_slide()


	
