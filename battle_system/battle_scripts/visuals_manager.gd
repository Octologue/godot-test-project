class_name VisualsManager
extends Node

@onready var allies = $"../../AlliesSprites"
@onready var enemies = $"../../EnemiesSprites"
@onready var character_scene = preload("res://battle_system/visuals/character_sprite.tscn")
var bc_ally_list : Array[Character]
var bc_enemy_list : Array[Character]

func player_sprite_init(player,position):
	bc_ally_list.append(player)
	var new_scene = character_scene.instantiate()
	new_scene.setup(player)
	new_scene.position = position
	allies.add_child(new_scene)
	
func enemy_sprite_init(enemy,position):
	bc_enemy_list.append(enemy)
	var new_scene = character_scene.instantiate()
	new_scene.setup(enemy)
	new_scene.position = position
	enemies.add_child(new_scene)

func play_move_anim(actor_node:Node2D, action):
	if actor_node.character in bc_ally_list:
		movement_tween(actor_node,5,0.2)
	else:
		movement_tween(actor_node,-5,0.2)

func play_hurt_anim(target : Node2D):
	hurt_tween(target)

func movement_tween(node:Node2D, lenght:int, duration : float):
	var tween = get_tree().create_tween()
	var movement = Vector2(lenght,0)
	var old_position = node.position
	tween.tween_property(node,"position",node.position + movement,duration)
	tween.tween_property(node,"position",old_position,duration)

func hurt_tween(node:Node2D):
	var tween = get_tree().create_tween()
	var old_modulate = node.modulate
	tween.tween_property(node,"modulate",Color.RED,0.1)
	tween.tween_property(node,"modulate",old_modulate,0.1)

func play_death_animation(node:Node2D):
	var tween = get_tree().create_tween()
	var old_modulate = node.modulate
	tween.tween_property(node,"modulate",Color.RED,0.1)
	tween.tween_property(node,"modulate",Color.TRANSPARENT,0.5)
	
