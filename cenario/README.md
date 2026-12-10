# Cenário — placa da Mory (640x360)

Copie a pasta `cenario/` para `res://cenario/` e abra `cenario.tscn`.
Configure o projeto com viewport 640x360 e *Stretch Mode = viewport* para a arte ficar nítida.

- `fundo.png` — placa (xadrez verde do vestido, pistas douradas, parafusos)
- `componentes/` — cada peça separada (RAM, CPU, áudio, slot1, slot2, chip, conector, fita, dispenser)
- `destinos/` — molduras douradas que podem acender no lugar onde o item deve ir
- Marcadores: `Dispenser_Saida` (onde o item nasce), `Mory_Casa` (CPU), `Destino_*` (pontos de entrega)
- A CPU é a casa da Mory e **não tem colisão** (zona segura). As outras peças têm colisão.
