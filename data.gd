extends Node

var guns: Dictionary = {
	#Handguns
	"glock": GunData.new(16, 1, 0.15, 0.4),
	"special": GunData.new(6, 2, 0.4, 0.55),
	
	"submachine_gun": GunData.new(38, 1, 0.05,0.9),
}
