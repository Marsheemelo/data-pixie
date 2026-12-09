extends Node

@onready var refItems = [$Cenario/Fase/Memoria/RAM6,$Cenario/Fase/Memoria/RAM5,$Cenario/Fase/Memoria/RAM4,$Cenario/Fase/Memoria/RAM3,$Cenario/Fase/Memoria/RAM2,$Cenario/Fase/Memoria/RAM1]
var visibilidadeRAM = [false,false,false,false,false,false]
var estadoRAM = "Enchendo"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	$CanvasLayer/Label.text = "RawData: " + str(global.rawDATA) + "\nProcData: " + str(global.procDATA)
	 
	for ram in range(len(visibilidadeRAM)):
		refItems[ram].visible = visibilidadeRAM[ram]

func _areaqueentrou(area: Area2D) -> void:
	if area.name == "Extração":
		$"Cenario/Fase/Memoria/Extração/Timer".start()


func _on_timer_timeout() -> void:
	if estadoRAM == "Enchendo":
		if visibilidadeRAM.count(false) != 0:
			if global.rawDATA != 0:
				global.rawDATA -= 1
				visibilidadeRAM.reverse()
				var ramNaOrdem = visibilidadeRAM
				for item in ramNaOrdem:
					if item == false:
						var indice = ramNaOrdem.find(item)
						ramNaOrdem[indice] = true
						break
				visibilidadeRAM = ramNaOrdem
				visibilidadeRAM.reverse()
			else:
				$"Cenario/Fase/Memoria/Extração/Timer".stop()
				estadoRAM = "Esvaziando"
		else:
			$"Cenario/Fase/Memoria/Extração/Timer".stop()
			estadoRAM = "Esvaziando"
	else:
		if visibilidadeRAM.count(true) != 0:
			global.rawDATA += 1
			var ramNaOrdem = visibilidadeRAM
			for item in ramNaOrdem:
				if item == true:
					var indice = ramNaOrdem.find(item)
					ramNaOrdem[indice] = false
					break
			visibilidadeRAM = ramNaOrdem
		else:
			$"Cenario/Fase/Memoria/Extração/Timer".stop()
			estadoRAM = "Enchendo"

func _areasaiu(area: Area2D) -> void:
	if area.name == "Extração":
		$"Cenario/Fase/Memoria/Extração/Timer".stop()
