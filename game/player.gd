extends CharacterBody2D

signal died
signal score_changed

@export var character_name := "Player"
@export var is_dixie := false
@export var speed := 300.0
@export var jump_velocity := 650.0
var gravity := 1600.0
var controlled := false
var score := 0

func _ready():
    add_to_group("player")
    var spr = $Sprite2D
    if spr and (not spr.texture):
        var w = 24
        var h = 32
        var img = Image.new()
        img.create(w, h, false, Image.FORMAT_RGBA8)
        img.lock()
        for x in range(w):
            for y in range(h):
                # simple colour: Dixie tinted slightly different when named
                if is_dixie:
                    img.set_pixel(x, y, Color(0.8, 0.6, 0.9, 1))
                else:
                    img.set_pixel(x, y, Color(0.85, 0.45, 0.2, 1))
        img.unlock()
        var tex = ImageTexture.create_from_image(img)
        spr.texture = tex
        spr.centered = true

    var col = $CollisionShape2D
    if col and col.shape and spr and spr.texture:
        col.shape.extents = Vector2(spr.texture.get_width()/2, spr.texture.get_height()/2)
        col.position = Vector2.ZERO

func set_controlled(on):
    controlled = on

func increment_score(amount=1):
    score += amount
    emit_signal("score_changed", score)
    print("Score:", score)

func die():
    emit_signal("died", self)

func bounce():
    velocity.y = -450

func assist_jump_to(target_pos: Vector2):
    # Launch this character towards a point above the target
    var apex_offset = Vector2(0, -40)
    var destination = target_pos + apex_offset
    var dir = destination - global_position
    # simple velocity towards destination
    velocity.x = dir.x * 2.0
    velocity.y = -300

func _physics_process(delta):
    if controlled:
        if Input.is_action_pressed("ui_right"):
            velocity.x = speed
        elif Input.is_action_pressed("ui_left"):
            velocity.x = -speed
        else:
            velocity.x = 0

        if is_on_floor() and Input.is_action_just_pressed("ui_accept"):
            velocity.y = -jump_velocity
            # play jump sound via game controller
            var g = get_tree().get_root().find_node("Game", true, false)
            if g and g.has_method("play_sfx"):
                g.play_sfx("res://game/assets/audio/jump.wav")
        # Dixie glide: while in air, holding jump reduces gravity
        if is_dixie and not is_on_floor() and Input.is_action_pressed("ui_accept"):
            velocity.y += gravity * delta * 0.2
        else:
            if not is_on_floor():
                velocity.y += gravity * delta
    else:
        # minimal AI when not controlled: slow gravity application
        if not is_on_floor():
            velocity.y += gravity * delta

    velocity = move_and_slide(velocity, Vector2.UP)
