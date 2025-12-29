extends CanvasLayer

onready var score_label := $ScoreLabel
onready var selected_label := $SelectedLabel

func set_score(value: int):
    score_label.text = "Score: %d" % value

func set_selected(name: String):
    selected_label.text = "Selected: %s" % name
