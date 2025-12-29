extends Node

var PlayerScene = preload("res://game/player.tscn")
onready var level = $../Level
var players := []
var selected_idx := 0
var checkpoint_pos := []
var HUDScene = preload("res://game/hud.tscn")
var hud = null
var SaveManagerScene = preload("res://game/save_manager.gd")
var save_manager = null
var LevelManagerScene = preload("res://game/level_manager.gd")
var level_manager = null

func _ready():
    add_to_group("game")
    # instantiate two characters
    var p1 = PlayerScene.instantiate()
    p1.character_name = "Dixie"
    p1.is_dixie = true
    p1.position = Vector2(200, 200)
    level.add_child(p1)

    var p2 = PlayerScene.instantiate()
    p2.character_name = "Diddy"
    p2.is_dixie = false
    p2.position = Vector2(240, 200)
    level.add_child(p2)

    players = [p1, p2]
    checkpoint_pos = [p1.position, p2.position]

    for p in players:
        p.connect("died", Callable(self, "_on_player_died"))
        p.connect("score_changed", Callable(self, "_on_score_changed"))

    # add HUD to the Main node (parent of this Game node)
    var parent = get_parent()
    hud = HUDScene.instantiate()
    parent.add_child(hud)
    # initialize HUD
    hud.set_selected(p1.character_name)
    hud.set_score(0)

    # Save manager (persistence)
    save_manager = SaveManagerScene.instantiate()
    add_child(save_manager)

    # Level manager
    level_manager = LevelManagerScene.instantiate()
    get_parent().add_child(level_manager)

    # connect world map signals
    var wm = get_parent().get_node_or_null("WorldMap")
    if wm:
        wm.connect("level_chosen", Callable(self, "_on_level_chosen"))
        wm.connect("world_chosen", Callable(self, "_on_world_chosen"))

    # start background music if available
    var main = get_parent()
    var music = main.get_node_or_null("Music")
    if music:
        var mpath = "res://game/assets/audio/music_loop.wav"
        var ms = load(mpath)
        if ms:
            music.stream = ms
            music.loop = true
            music.play()

func play_sfx(path: String):
    var main = get_parent()
    if not main:
        return
    var sfx = main.get_node_or_null("GlobalSfx")
    if not sfx:
        return
    var st = load(path)
    if st:
        sfx.stream = st
        sfx.play()

    selected_idx = 0
    _update_control()

func _input(event):
    if event.is_action_pressed("switch_char"):
        selected_idx = 1 - selected_idx
        _update_control()
    if event.is_action_pressed("assist_jump"):
        var other = players[1 - selected_idx]
        var selected = players[selected_idx]
        other.assist_jump_to(selected.global_position)

func _update_control():
    for i in range(players.size()):
        players[i].set_controlled(i == selected_idx)
    # move camera to selected (Camera2D under Level)
    var cam = level.get_node_or_null("Camera2D")
    if cam:
        cam.current = true
        cam.global_position = players[selected_idx].global_position

func _physics_process(delta):
    var cam = level.get_node_or_null("Camera2D")
    if cam:
        cam.global_position = players[selected_idx].global_position

func _on_player_died(player):
    # respawn both at checkpoint
    for i in range(players.size()):
        players[i].position = checkpoint_pos[i]
        players[i].velocity = Vector2.ZERO

func _on_score_changed(new_score):
    if hud:
        hud.set_score(new_score)

func _on_level_chosen(level_id):
    if level_manager:
        level_manager.load_level(level_id)

func _on_world_chosen(world_id):
    # could be used to open world UI; world_map handles UI itself for now
    print("World chosen:", world_id)

func set_checkpoint(pos: Vector2):
    # set both players' checkpoint relative offsets to maintain spacing
    var center = pos
    checkpoint_pos[0] = center + Vector2(-20, 0)
    checkpoint_pos[1] = center + Vector2(20, 0)
