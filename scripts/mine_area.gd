class_name MineArea
extends Node2D
## Kořen mapy těžební oblasti: odolnost a výnos ložiska, šance na krysu (docs: Těžba, tři těžební oblasti).

@export var resist_min := 3
@export var resist_max := 8
@export var ore_yield := 2
@export var rat_base := 0.05
@export var area := 1  ## číslo oblasti (1 až 3), podle něj se losují skupiny nepřátel
