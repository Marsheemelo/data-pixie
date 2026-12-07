# Mory — personagem barramento de CPU (Godot 4.x)

Copie a pasta `scripts/mory/` para dentro do seu projeto (fica em `res://scripts/mory/`).

```
scripts/mory/
├── mory.gd               # controlador (CharacterBody2D) + estados + animações
├── mory.tscn             # cena pronta (Sprite, Collision, AttackArea)
├── mory_frames.tres      # SpriteFrames com as 14 animações
├── demo/mory_demo.tscn   # cena de teste (chão + câmera) — rode com F6
└── sprites/
    ├── mory_atlas.png    # atlas único (1 animação por linha, frames 96x80)
    └── strips/           # uma tira PNG por animação (opcional, p/ editar)
```

## Animações (nome → frames @ fps)
| nome | frames | fps | loop |
|---|---|---|---|
| idle | 6 | 6 | sim |
| walk | 6 | 10 | sim |
| run | 6 | 14 | sim |
| jump_start | 3 | 14 | não |
| jump_rise | 2 | 10 | sim |
| jump_fall | 2 | 10 | sim |
| land | 3 | 14 | não |
| crouch | 2 | 8 | sim |
| dash | 4 | 16 | sim |
| attack | 6 | 14 | não |
| cast (pulso do barramento) | 8 | 12 | não |
| hurt | 4 | 12 | não |
| death | 8 | 8 | não |
| victory | 6 | 10 | sim |

A arte olha para a **direita**; para a esquerda o script usa `flip_h`.

## Controles padrão (registrados automaticamente)
A/D ou setas = mover · Shift = correr · Espaço/W = pular · S = agachar · J = ataque · K = pulso do barramento · L = dash

## API rápida
- `take_damage(amount := 1, from_pos := Vector2.INF)`
- `die()` / `revive()` / `heal(n)`
- `victory()` / `stop_victory()`
- sinais: `state_changed`, `damaged`, `died`, `attack_hit`, `bus_pulse`
- Inimigos com método `take_damage(amount)` levam dano do ataque; o pulso (K) atinge nós do grupo `enemies` dentro de `pulse_radius`.

## Notas
- O pivô do sprite fica nos pés (`offset = (0, -36)`); a cápsula de colisão tem 14x30.
- `texture_filter = Nearest` já está na cena; no projeto, use também *Rendering > Textures > Default Texture Filter = Nearest*.
- Frame 96x80: a margem extra existe para efeitos (linhas douradas, anel de pulso).
