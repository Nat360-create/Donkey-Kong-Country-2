extends Node

var LevelScene = preload("res://game/level.tscn")

func load_level(level_id: String):
    # replace the `Level` node under Main with a new instance
    var main = get_tree().get_root().find_node("Main", true, false)
    if not main:
        main = get_parent()
    var old = main.get_node_or_null("Level")
    if old:
        old.queue_free()
    var inst = LevelScene.instantiate()
    inst.name = "Level"
    # pass level_id to the level script if it supports it
    if inst.has_method("set_level_id"):
        inst.set_level_id(level_id)
    elif inst.has_variable("level_id"):
        inst.level_id = level_id
    main.add_child(inst)

    # move the existing Camera2D under the new level if needed
    var cam = main.get_node_or_null("Camera2D")
    if cam:
        cam.get_parent().remove_child(cam)
        inst.add_child(cam)
        cam.current = true

    print("Loaded level:", level_id)
