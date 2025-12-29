
extends Node2D

signal world_chosen(world_id)
signal level_chosen(level_id)

var worlds = []

func _ready():
    var file = File.new()
    if file.file_exists("res://game/worlds.json"):
        file.open("res://game/worlds.json", File.READ)
        var data = JSON.parse(file.get_as_text())
        if data.error == OK:
            worlds = data.result["worlds"]
        file.close()

    _build_map()

func _build_map():
    # simple layout: place world nodes horizontally with labels
    var x = 80
    var y = 120
    for w in worlds:
        var btn = ColorRect.new()
        btn.color = Color(0.2,0.5,0.8,1)
        btn.rect_size = Vector2(120,48)
        btn.position = Vector2(x,y)
        btn.name = str(w.id)
        add_child(btn)

        var lbl = Label.new()
        lbl.text = w.name
        lbl.position = Vector2(x+8,y+12)
        add_child(lbl)

        # clickable behavior
        btn.mouse_filter = Control.MOUSE_FILTER_PASS
        btn.connect("gui_input", Callable(self, "_on_world_gui_input"))

        x += 160

func _on_world_gui_input(ev):
    if ev is InputEventMouseButton and ev.pressed:
        var node = ev.get_source()
        var id = int(node.name)
        emit_signal("world_chosen", id)
        _open_world_levels(id, node.position)

func _open_world_levels(world_id: int, pos: Vector2):
    # clear existing level UI
    for c in get_children():
        if c.name.begins_with("level_ui_"):
            c.queue_free()

    var w = null
    for ww in worlds:
        if int(ww.id) == world_id:
            w = ww
            break
    if not w:
        return

    # simple panel to show 7 levels + boss + secret slots
    var panel = ColorRect.new()
    panel.name = "level_ui_%d" % world_id
    panel.color = Color(0,0,0,0.6)
    panel.rect_size = Vector2(520, 140)
    panel.position = Vector2(40, 200)
    add_child(panel)

    var lbl = Label.new()
    lbl.text = "%s - Levels" % w.name
    lbl.position = Vector2(8,8)
    panel.add_child(lbl)

    # show level buttons
    var i = 0
    for lid in w.levels:
        var b = Button.new()
        b.text = "L%d" % (i+1)
        b.position = Vector2(8 + i*72, 36)
        b.name = str(lid)
        b.pressed = false
        b.connect("pressed", Callable(self, "_on_level_button_pressed"))
        panel.add_child(b)
        i += 1

    # boss button
    var boss = Button.new()
    boss.text = "Boss"
    boss.position = Vector2(8 + i*72, 36)
    boss.name = str(w.boss)
    boss.connect("pressed", Callable(self, "_on_level_button_pressed"))
    panel.add_child(boss)

    # secret slots (display locked by default)
    var sx = 8
    var sy = 80
    var idx = 0
    for s in w.secret_levels:
        var sb = Button.new()
        sb.text = "Secret"
        sb.position = Vector2(sx + idx*72, sy)
        sb.name = str(s)
        sb.disabled = true
        sb.connect("pressed", Callable(self, "_on_level_button_pressed"))
        panel.add_child(sb)
        idx += 1

    # update secret statuses from user save if available
    _refresh_secret_status(panel, w)

func _refresh_secret_status(panel: Node, w):
    # read save file
    var f = File.new()
    var unlocked = []
    var path = "user://save.json"
    if f.file_exists(path):
        f.open(path, File.READ)
        var res = JSON.parse(f.get_as_text())
        if res.error == OK:
            var d = res.result
            if "unlocked_secrets" in d:
                unlocked = d["unlocked_secrets"]
        f.close()

    for c in panel.get_children():
        if c is Button and c.text == "Secret":
            if c.name in unlocked:
                c.disabled = false
                c.text = "Secret (unlocked)"

func _on_level_button_pressed():
    var b = get_tree().get_last_event().get_source()
    # fallback: try caller
    if not b:
        return
    var lid = b.name
    emit_signal("level_chosen", lid)
