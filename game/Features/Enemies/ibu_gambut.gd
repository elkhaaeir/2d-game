extends CharacterBody2D

@export var chase_speed := 50.0
var enemy_id := ""
var player: Node2D
var battle_started := false
var encounter_delay := 0.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var detection: Area2D = $DetectionArea
@onready var encounter: Area2D = $EncounterArea

func _ready() -> void:
	enemy_id = get_parent().scene_file_path + ":" + name
	if GameManager.defeated_enemies.has(enemy_id):
		queue_free()
		return
	if GameManager.returning_from_battle and GameManager.current_enemy_id == enemy_id:
		encounter_delay = 2.0
	sprite.play("default")
	detection.body_entered.connect(_on_detection_entered)
	detection.body_exited.connect(_on_detection_exited)

func _physics_process(delta: float) -> void:
	if battle_started:
		return
	encounter_delay = maxf(0.0, encounter_delay - delta)
	if is_instance_valid(player):
		var direction := signf(player.global_position.x - global_position.x)
		velocity.x = direction * chase_speed if absf(player.global_position.x - global_position.x) > 18.0 else 0.0
		sprite.flip_h = direction > 0
	else:
		velocity.x = 0
	if not is_on_floor():
		velocity.y += get_gravity().y * delta
	move_and_slide()
	if encounter_delay <= 0.0:
		for body in encounter.get_overlapping_bodies():
			if body.name == "Player":
				battle_started = true
				GameManager.start_battle(body, enemy_id, "ibu_gambut")
				get_tree().call_deferred("change_scene_to_file", "res://Features/Battle/battle_scene.tscn")
				break

func _on_detection_entered(body: Node2D) -> void:
	if body.name == "Player":
		player = body
		add_collision_exception_with(body)

func _on_detection_exited(body: Node2D) -> void:
	if body == player:
		player = null
		remove_collision_exception_with(body)
