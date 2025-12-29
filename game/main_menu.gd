extends CanvasLayer

onready var start_btn := $Panel/StartButton
onready var continue_btn := $Panel/ContinueButton
onready var quit_btn := $Panel/QuitButton

func _ready():
    start_btn.pressed.connect(Callable(self, "_on_start_pressed"))
    continue_btn.pressed.connect(Callable(self, "_on_continue_pressed"))
    quit_btn.pressed.connect(Callable(self, "_on_quit_pressed"))

func _on_start_pressed():
    # show world map, hide level
    var main = get_parent()
    var wm = main.get_node_or_null("WorldMap")
    var lvl = main.get_node_or_null("Level")
    if wm:
        wm.visible = true
    if lvl:
        lvl.visible = false

func _on_continue_pressed():
    # Attempt to load last completed level from save_manager
    var main = get_parent()
    var game = main.get_node_or_null("Game")
    if not game:
        return
    var sm = game.get_node_or_null("SaveManager")
    var lm = main.get_node_or_null("LevelManager")
    if sm and lm:
        var completed = []
        if sm.data.has("completed"):
            completed = sm.data["completed"]
        if completed.size() > 0:
            var last = completed[completed.size()-1]
            lm.load_level(last)
            # show level and hide world map
            var wm = main.get_node_or_null("WorldMap")
            if wm:
                wm.visible = false
            var lvl = main.get_node_or_null("Level")
            if lvl:
                lvl.visible = true

func _on_quit_pressed():
    get_tree().quit()
