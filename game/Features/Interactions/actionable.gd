extends Area2D

@export var dialogue_resource: DialogueResource
@export var dialogue_start: String = "start" 

func action() -> void:
	if dialogue_resource != null and dialogue_resource.resource_path.ends_with("dialogue1.dialogue"):
		if not DialogueManager.dialogue_ended.is_connected(_on_dialogue_ended):
			DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	DialogueManager.show_example_dialogue_balloon(dialogue_resource, dialogue_start)

func _on_dialogue_ended(resource: DialogueResource) -> void:
	if resource == dialogue_resource:
		GameManager.complete_villager_dialogue()
		
