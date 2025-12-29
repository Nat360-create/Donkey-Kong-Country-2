extends Area2D

func _ready():
    connect("body_entered", Callable(self, "_on_body_entered"))
    # generate a small placeholder flag sprite if none
    var spr = $Sprite2D
    if spr and (not spr.texture):
        var w = 12
        var h = 18
        var img = Image.new()
        img.create(w, h, false, Image.FORMAT_RGBA8)
        img.lock()
        for x in range(w):
            for y in range(h):
                # make a cyan flag with transparent background
                if x > 2 and x < w-2 and y > 2 and y < h-2:
                    img.set_pixel(x, y, Color(0.1, 0.7, 0.9, 1))
                else:
                    img.set_pixel(x, y, Color(0,0,0,0))
        img.unlock()
        var tex = ImageTexture.create_from_image(img)
        spr.texture = tex
        spr.centered = true

func _on_body_entered(body):
    if not body:
        return
    if body.is_in_group("player"):
        # find Game controller and notify
        var g = get_tree().get_root().find_node("Game", true, false)
        if g and g.has_method("set_checkpoint"):
            g.set_checkpoint(global_position)
