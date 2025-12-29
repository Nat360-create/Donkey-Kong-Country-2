extends CharacterBody2D

@export var left_offset := -100.0
@export var right_offset := 100.0
@export var speed := 60.0
var dir := 1.0
var left_bound := 0.0
var right_bound := 0.0

func _ready():
    left_bound = position.x + left_offset
    right_bound = position.x + right_offset
    $Area2D.connect("body_entered", Callable(self, "_on_body_entered"))
    # generate simple placeholder sprite if none
    var spr = $Sprite2D
    if spr and (not spr.texture):
        var w = 20
        var h = 14
        var img = Image.new()
        img.create(w, h, false, Image.FORMAT_RGBA8)
        img.lock()
        for x in range(w):
            for y in range(h):
                img.set_pixel(x, y, Color(0.7, 0.1, 0.1, 1))
        img.unlock()
        var tex = ImageTexture.create_from_image(img)
        spr.texture = tex
        spr.centered = true

func _physics_process(delta):
    velocity.x = dir * speed
    velocity = move_and_slide(velocity, Vector2.UP)
    if position.x < left_bound:
        position.x = left_bound
        dir = 1
        $Sprite2D.flip_h = false
    elif position.x > right_bound:
        position.x = right_bound
        dir = -1
        $Sprite2D.flip_h = true

func _on_body_entered(body):
    if not body:
        return
    if body.is_in_group("player"):
        # if player is above enemy -> stomp
        if body.global_position.y < global_position.y - 8:
            # play stomp sound via Game, then die
            var g = get_tree().get_root().find_node("Game", true, false)
            if g and g.has_method("play_sfx"):
                g.play_sfx("res://game/assets/audio/stomp.wav")
            queue_free()
            if body.has_method("bounce"):
                body.bounce()
        else:
            if body.has_method("die"):
                body.die()
