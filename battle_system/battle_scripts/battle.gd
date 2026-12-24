class_name Battle
extends Node

enum BattleState {
	START,
	NEXT_TURN,
	PLAYER_TURN,
	ENEMY_TURN,
	ACTION,
	RESOLVE
}

@export var timeline : TimelineManager
@export var action_manager : ActionManager
@export var enemy_ai : EnemyAI
@export var ui : UIManager
@export var visuals : VisualsManager
@export var presentation : PresentationManager
@export var performance : PerformancesManager
@export var battle_log : BattleLogManager
@export var effect_manager : EffectManager

@onready var main = self.find_parent("Main")

var player_data : PlayerBattleData = load("res://battle_system/resources/player_battle_data.tres")
var battle_data : BattleData

var battle_state : BattleState

var ally_list : Array[Character]
var enemy_list : Array[Character]

var actor : Character
var current_move : Move
var targets : Array[Character]

var won := false

func _ready() -> void:
	BattleEvent.move_button_pressed.connect(on_move_button_pressed)
	BattleEvent.target_selected.connect(on_target_selected)

func change_battle_state(new_state):
	battle_state = new_state
	match battle_state:
		BattleState.START : start()
		BattleState.NEXT_TURN : next_turn()
		BattleState.PLAYER_TURN : player_turn()
		BattleState.ENEMY_TURN : enemy_turn()
		BattleState.ACTION : action()
		BattleState.RESOLVE : resolve()

func initialize_battle_encounter(battle_data_OW:BattleData):
	battle_data = battle_data_OW
	change_battle_state(BattleState.START)

func start():
	init_allies()
	init_enemies()
	ui.update_all_status()
	
	ui.duplicate_title_fix(enemy_list)
	timeline.initialize(ally_list, enemy_list)
	ui.refresh_timeline_ui(timeline.battle_timeline)
	
	change_battle_state(BattleState.NEXT_TURN)

func init_allies():
	for player in player_data.player_list:
		player.initialize()
		if player.alive:
			ally_list.append(player)
			visuals.player_sprite_init(player,player_data.player_positions[player])
			ui.ally_status_init(player)

func init_enemies():
	for enemy_data in battle_data.enemy_list:
		var enemy = enemy_data.enemy.duplicate(true)
		enemy.LVL = enemy_data.lvl
		enemy.wild = true
		enemy.initialize()
		enemy_list.append(enemy)
		visuals.enemy_sprite_init(enemy,enemy_data.position)
		ui.enemy_status_init(enemy)
		
func next_turn():
	actor = timeline.get_actor()
	current_move = null
	targets.clear()
	
	if actor in ally_list:
		change_battle_state(BattleState.PLAYER_TURN)
	else:
		change_battle_state(BattleState.ENEMY_TURN)

func player_turn():
	ui.show_move_selection(actor)

func on_move_button_pressed(move):
	current_move = move
	match current_move.move_range:
		current_move.MoveRange.SELF:
			targets = [actor]
			change_battle_state(BattleState.ACTION)
		current_move.MoveRange.ENEMY:
			ui.enable_enemy_selection(enemy_list)
		current_move.MoveRange.ALLY:
			ui.enable_target_selection(true)
		current_move.MoveRange.ENEMIES:
			targets = enemy_list.duplicate()
			change_battle_state(BattleState.ACTION)
		current_move.MoveRange.ALLIES:
			targets = ally_list.duplicate()
			change_battle_state(BattleState.ACTION)
		current_move.MoveRange.ALL:
			targets = ally_list + enemy_list
			change_battle_state(BattleState.ACTION)

func on_target_selected(target:Character):
	targets = [target]
	change_battle_state(BattleState.ACTION)

func enemy_turn():
	var enemy_act = enemy_ai.find_move_and_targets(actor,enemy_list,ally_list)
	if enemy_act == null:
		print(actor, " CAN'T ACT")
		timeline.pop_actor()
		ui.refresh_timeline_ui(timeline.battle_timeline)
		change_battle_state(BattleState.NEXT_TURN)
	else:
		current_move = enemy_act["move"]
		targets = enemy_act["targets"]
		change_battle_state(BattleState.ACTION)

func action():
	var action_result : BattleActionResult = action_manager.create_action_result(actor,current_move,targets)
	print_action_result(action_result)
	action_manager.resolve_action(action_result)
	timeline.on_move_used(actor,current_move)
	
	await action_result_presentation(action_result)
	
	for character in ally_list+enemy_list:
		effect_manager.tick_effects(character)
	ui.update_all_status()
	
	for character in ally_list+enemy_list:
		if character.hp <= 0:
			on_character_death(character)
	
	if check_end_battle():
		return
	
	change_battle_state(BattleState.NEXT_TURN)
	
func action_result_presentation(action : BattleActionResult):
	await presentation.play_action_sequence(action)

func print_action_result(ar:BattleActionResult):
	return
	print("actor :",ar.actor.title)
	print("move :",ar.move.title)
	print("stab? :",ar.stab)
	print("enough sp? :",ar.enough_sp)
	print("targets : -----------------")
	for t in ar.targets:
		print("target :",t.target.title)
		print("missed? :",t.missed)
		print("damage :",t.damage)
		print("kill? :",t.kill)
		print("weakness :",t.weakness)
		print("crit? :",t.crit)
		for ef in t.effects:
			print("effect :",ef.title)
		print("------------------------------")
	print("\n")

func on_character_death(character):
	print(character.title," died lmao")
	character.alive = false
	timeline.filter_out_character(character)
	await presentation.play_death_sequence(character)
	ally_list.erase(character)
	enemy_list.erase(character)
	ui.refresh_timeline_ui(timeline.battle_timeline)
	

func check_end_battle():
	#pour plusieurs win condition, faire un match avec un enum
	#qui a des win conditions différentes (ex : NORMAL, FORCELOOSE etc)
	#ce serait NORMAL ici
	if ally_list.is_empty() :
		change_battle_state(BattleState.RESOLVE)
		return true
	elif enemy_list.is_empty():
		won = true
		change_battle_state(BattleState.RESOLVE)
		return true
	else:
		return false

func resolve():
	if won:
		print("fight won")
	else:
		print("you lost lmao")
	await get_tree().create_timer(1).timeout
	main.stop_battle_encounter()
	
