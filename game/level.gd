extends Node2D

var EnemyScene = preload("res://game/enemy.tscn")
var BananaScene = preload("res://game/banana.tscn")
var CheckpointScene = preload("res://game/checkpoint.tscn")

@export var level_id := ""
@export var platforms := [
    Rect2(0, 300, 800, 32),
    Rect2(100, 220, 120, 16),
    Rect2(260, 170, 100, 16),
    Rect2(420, 240, 160, 16),
    Rect2(620, 200, 120, 16),
]

var enemy_positions := [Vector2(150, 268), Vector2(480, 228)]
var banana_positions := [Vector2(120, 196), Vector2(430, 186), Vector2(700, 172)]

func _ready():
    for rect in platforms:
        var plat = StaticBody2D.new()

        var col = CollisionShape2D.new()
        var shape = RectangleShape2D.new()
        shape.extents = Vector2(rect.size.x / 2, rect.size.y / 2)
        col.shape = shape
        col.position = rect.size / 2

        plat.position = rect.position
        plat.add_child(col)
        add_child(plat)

        var img = Image.new()
        img.create(rect.size.x, rect.size.y, false, Image.FORMAT_RGBA8)
        img.lock()
        for x in range(rect.size.x):
            for y in range(rect.size.y):
                img.set_pixel(x, y, Color(0.2, 0.6, 0.2, 1))
        img.unlock()
        var tex = ImageTexture.create_from_image(img)

        var spr = Sprite2D.new()
        spr.texture = tex
        spr.position = rect.size / 2
        plat.add_child(spr)

    # spawn enemies
    for pos in enemy_positions:
        var e = EnemyScene.instantiate()
        e.position = pos
        add_child(e)

    # spawn bananas
    for pos in banana_positions:
        var b = BananaScene.instantiate()
        b.position = pos
        add_child(b)
    # spawn a halfway checkpoint
    var cp = CheckpointScene.instantiate()
    cp.position = Vector2(400, 180)
    add_child(cp)
