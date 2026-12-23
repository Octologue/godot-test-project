class_name PresentationManager
extends Node

@export var visuals : VisualsManager
@export var ui : UIManager
@onready var allies = $"../../AlliesSprites"
@onready var enemies = $"../../EnemiesSprites"

# manage sequences of visuals and ui changes after action

func play_action_sequence(action:BattleActionResult):
	var actor_node = get_actor_node(action)
	var target_nodes = get_targets_nodes(action)
	
	# move anim
	visuals.play_move_anim(actor_node,action)
	# if attack:hurt anim + damage indicator + effect effect
	for target in target_nodes:
		visuals.play_hurt_anim(target)
	# if status : effect effect
	
	# if heal : heal anim + heal indicator
	
	# if guard : guard animation state
	ui.refresh_timeline_ui(get_parent().find_child("TimelineManager").battle_timeline)
	
	await get_tree().create_timer(0.3).timeout

func get_actor_node(action:BattleActionResult):
	var actor_node : Node2D
	for sprite in allies.get_children()+enemies.get_children():
		if sprite.character == action.actor:
			actor_node = sprite
	return actor_node

func get_targets_nodes(action:BattleActionResult):
	var target_nodes: Array[Node2D]
	for sprite in allies.get_children()+enemies.get_children():
		for target in action.targets:
			if sprite.character == target.target:
				target_nodes.append(sprite)
	return target_nodes
