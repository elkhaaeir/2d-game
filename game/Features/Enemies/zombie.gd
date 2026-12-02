
extends CharacterBody2D

@export var patrol_speed := 45.0
@export var patrol_distance := 70.0

var enemy_id := ""
var start_x := 0.0
var direction := 1.0
var nearby_player: Node2D
var battle_started := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var area: Area2D = $Area2D

func _ready() -> void:
	enemy_id = get_parent().scene_file_path + ":" + name

	if GameManager.defeated_enemies.has(enemy_id):
		queue_free()
		return

	start_x = global_position.x
	sprite.play("animation")

	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)

func _physics_process(delta: float) -> void:
	if battle_started:
		return

	if global_position.x <= start_x - patrol_distance:
		direction = 1.0
	elif global_position.x >= start_x + patrol_distance:
		direction = -1.0

	velocity.x = patrol_speed * direction

	if not is_on_floor():
		velocity.y += get_gravity().y * delta

	sprite.flip_h = direction < 0

	move_and_slide()

func _process(_delta: float) -> void:
	if not battle_started and is_instance_valid(nearby_player) and Input.is_action_just_pressed("dialogue"):
		battle_started = true

		GameManager.start_battle(nearby_player, enemy_id, "zombie")

		get_tree().call_deferred("change_scene_to_file", "res://Features/Battle/battle_scene.tscn")

func _on_body_entered(body: Node2D) -> void:
	
	if body.name == "Player" and not battle_started:
		nearby_player = body
		battle_started = true
		GameManager.start_battle(nearby_player, enemy_id, "zombie")
		get_tree().call_deferred("change_scene_to_file", "res://Features/Battle/battle_scene.tscn")
	
	if body.name == "Player":
		nearby_player = body
		add_collision_exception_with(body)

func _on_body_exited(body: Node2D) -> void:
	if body == nearby_player:
		nearby_player = null
		remove_collision_exception_with(body)
