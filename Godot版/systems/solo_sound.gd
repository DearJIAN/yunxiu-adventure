extends "res://systems/combo_sound.gd"
## Use the same 20-move whitelist as the film, never infer from element or cost.
const FILM=preload("res://systems/solo_film.gd")

func identify(skill:Dictionary) -> int:
 return FILM.identify(skill)

func folder(id:int) -> String:
 return "res://assets/solo_sound/%d/"%id

func accent(_ordinal:int) -> float:
 return 1.0
