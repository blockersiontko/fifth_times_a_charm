extends Node2D

const ENEMY = preload("res://scenes/enemy.tscn")

@onready var gun = $Player/Gun
@onready var upgrade_screen = $UpgradeScreen
@onready var player = $Player

var wave := 1
@export var base_enemy_count := 3
@export var enemies_per_wave_increase := 1
@export var spawn_radius := 900.0

func _ready() -> void:
	Score.all_enemies_defeated.connect(_on_all_enemies_defeated)
	upgrade_screen.upgrade_chosen.connect(_on_upgrade_chosen)
	$AudioStreamPlayer.stream = preload("res://audio/fightsong.wav")
	$AudioStreamPlayer.finished.connect(_on_music_finished)
	$AudioStreamPlayer.play()
	$Player.died.connect(_on_player_died)
	
	spawn_wave()

func _process(delta: float) -> void:
	pass

func _on_music_finished():
	$AudioStreamPlayer.play()

func _on_player_died():
	$AudioStreamPlayer.stop()

func check_all_enemies_dead() -> void:
	await get_tree().process_frame
	
	if get_tree().get_nodes_in_group("enemies").is_empty():
		upgrade_screen.show_upgrade_options()

func _on_upgrade_chosen(type: String):
	player.upgrade(type)
	gun.reset_ammo()
	wave += 1
	spawn_wave()
	
func _on_all_enemies_defeated():
	upgrade_screen.show_upgrade_options()

func spawn_wave() -> void:
	var enemy_count = base_enemy_count + (wave - 1) * enemies_per_wave_increase
	
	for i in enemy_count:
		var enemy = ENEMY.instantiate()
		
		var angle = randf_range(0, TAU)
		var offset = Vector2(cos(angle), sin(angle)) * spawn_radius
		
		enemy.global_position = player.global_position + offset
		
		add_child(enemy)
		enemy.set_wave_health(wave)
