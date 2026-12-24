extends Control

var character : Character
@export var HPbar : Control
@export var SPbar : Control
@export var title : Control
@export var effects : Control

func init_status(chara):
	character = chara
	title.text = chara.title
	HPbar.is_hp = true
	HPbar.init_bar(chara)
	SPbar.is_hp=false
	SPbar.init_bar(chara)

func update_status():
	HPbar.update_bar()
	SPbar.update_bar()
	for e in effects.get_children():
		e.queue_free()
	for e in character.effects:
		var e_label = Label.new()
		e_label.add_theme_font_size_override("font_size",8)
		e_label.text = e.title + " "+ str(e.count)
		effects.add_child(e_label)

func clean_on_death():
	for e in effects.get_children():
		e.queue_free()
	#put an icon or something later
	
