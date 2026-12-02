
extends CharacterBody2D

@export var chase_speed := 50.0

var enemy_id := ""
var battle_started := false
var encounter_delay := 0.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var encounter: Area2D = $EncounterArea

func _ready() -> void:
	enemy_id = get_parent().scene_file_path + ":" + name

	if GameManager.defeated_enemies.has(enemy_id):
		queue_free()
		return

	if GameManager.returning_from_battle and GameManager.current_enemy_id == enemy_id:
		encounter_delay = 2.0

	sprite.play("default")

func _physics_process(delta: float) -> void:
	if battle_started:
		return

	encounter_delay = maxf(0.0, encounter_delay - delta)

	if not is_on_floor():
		velocity.y += get_gravity().y * delta

	velocity.x = 0
	move_and_slide()

	if encounter_delay <= 0.0:
		for body in encounter.get_overlapping_bodies():
			if body.name == "Player":
				battle_started = true
				GameManager.start_battle(body, enemy_id, "naga")
				get_tree().call_deferred("change_scene_to_file", "res://Features/Battle/battle_scene.tscn")
				break
