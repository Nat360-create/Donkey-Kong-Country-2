extends Area2D

@export var value := 1

func _ready():
    connect("body_entered", Callable(self, "_on_body_entered"))
    # generate placeholder sprite if none
    var spr = $Sprite2D
    if spr and (not spr.texture):
        var size = 12
        var img = Image.new()
        img.create(size, size, false, Image.FORMAT_RGBA8)
        img.lock()
        for x in range(size):
            for y in range(size):
                img.set_pixel(x, y, Color(1, 0.85, 0.1, 1))
        img.unlock()
        var tex = ImageTexture.create_from_image(img)
        spr.texture = tex
        spr.centered = true

func _on_body_entered(body):
    if not body:
        return
    if body.is_in_group("player"):
        if body.has_method("increment_score"):
            body.increment_score(value)
        # play collect sfx via Game
        var g = get_tree().get_root().find_node("Game", true, false)
        if g and g.has_method("play_sfx"):
            g.play_sfx("res://game/assets/audio/collect.wav")
        queue_free()
