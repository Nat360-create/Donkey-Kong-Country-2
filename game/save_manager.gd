extends Node

var save_path := "user://save.json"
var data := {"completed": [], "unlocked_secrets": [], "unlocked_levels": []}

func _ready():
    load()

func load():
    var f = File.new()
    if f.file_exists(save_path):
        var err = f.open(save_path, File.READ)
        if err == OK:
            var txt = f.get_as_text()
            var res = JSON.parse(txt)
            if res.error == OK:
                data = res.result
        f.close()

func save():
    var f = File.new()
    var err = f.open(save_path, File.WRITE)
    if err == OK:
        f.store_string(to_json(data))
        f.close()

func is_level_unlocked(level_id: String) -> bool:
    # by default normal levels unlocked; secret levels require explicit unlock
    if level_id.begins_with("secret_"):
        return level_id in data["unlocked_secrets"]
    return true

func mark_completed(level_id: String):
    if not (level_id in data["completed"]):
        data["completed"].append(level_id)
        save()

func unlock_secret(secret_id: String):
    if not (secret_id in data["unlocked_secrets"]):
        data["unlocked_secrets"].append(secret_id)
        save()

func is_secret_unlocked(secret_id: String) -> bool:
    return secret_id in data["unlocked_secrets"]
