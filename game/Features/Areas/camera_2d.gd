extends Camera2D

@onready var player = get_parent().get_node("Player")

func _ready():
	make_current()

func _process(_delta):
	global_position = player.global_position
