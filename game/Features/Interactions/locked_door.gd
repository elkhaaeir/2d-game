extends StaticBody2D

@onready var sprite = $Sprite2D
@onready var door_collision = $CollisionShape2D
@onready var interaction_area = $InteractionArea

var player_nearby = false
var door_opened = false

func _ready():
	interaction_area.body_entered.connect(_on_body_entered)
	interaction_area.body_exited.connect(_on_body_exited)

func _process(_delta):
	if player_nearby and Input.is_action_just_pressed("dialogue"):
		open_door()

func open_door():
	if door_opened:
		return

	if not GameManager.has_key:
		print("Kamu membutuhkan kunci!")
		return

	door_opened = true

	sprite.hide()
	door_collision.set_deferred("disabled", true)

	print("Pintu berhasil dibuka!")

func _on_body_entered(body):
	if body.name == "Player":
		player_nearby = true

func _on_body_exited(body):
	if body.name == "Player":
		player_nearby = false
