# Arquitectura

Cómo se conectan los sistemas en la build actual (Pass 21). El detalle de cada sistema está en su documento `docs/PASS_*.md`.

```mermaid
flowchart LR
  subgraph Jugador["Player (MistbornPlayerController)"]
    Router["Allomancy<br/>MistbornAllomancyRouter"]
    Metals["Metals<br/>MistbornMetalReserves"]
    Pewter["Pewter"]
    Vitals["Vitals"]
    Tin["Tin"]
    Flask["Flask"]
    Listening["Listening"]
    Targeting["Targeting"]
    Traversal["Traversal<br/>Acero / Hierro / Coin Jump"]
  end

  Time["MistbornWorldTimeController<br/>(leases)"]
  Bus["MistbornSoundBus"]
  Pool["MistbornCoinPool"]
  City["Luthadel<br/>(district + anclajes)"]
  Guards["MistbornGuard ×8"]
  HUD["HUD · rueda · indicadores"]
  Settings["GameSettings (autoload)"]

  Router -- "Tab: lease metal_wheel" --> Time
  Router -- "V quemar / Ctrl avivar" --> Metals
  Pewter & Tin & Flask & Vitals -- "consume() / drink_vial()" --> Metals
  Traversal -- "Foco: lease focus" --> Time
  Traversal -- "acquire / reclaim" --> Pool
  Targeting -- "lee objetivos cercanos" --> City
  Targeting -- "lee monedas" --> Pool
  Guards -- "pasos, alarma, golpe" --> Bus
  Flask -- "sonido de beber" --> Bus
  Bus -- "posición estimada" --> Guards
  Bus -- "posición estimada" --> Listening
  Guards -- "apply_damage()" --> Vitals
  Time -- "set_world_time_scale()" --> Guards
  Time -- "set_world_time_scale()" --> Pool
  Settings -. "changed" .-> HUD
  Settings -. "guards_enabled" .-> Guards
  Metals --> HUD
  Guards --> HUD
```

## Dueños únicos

Cada estado tiene un solo sistema que lo escribe. Los demás lo leen o le piden cambios.

| Estado | Dueño | Cómo se cambia |
|---|---|---|
| Velocidad del tiempo | `MistbornWorldTimeController` | `request_lease(id, mundo, jugador)` / `release_lease(id)` — ver [ADR 0001](adr/0001-una-autoridad-del-tiempo.md) |
| Cantidad de cada metal | `MistbornMetalReserves` | `set_burning`, `set_flare`, `consume`, `drink_vial` |
| Qué significan V, Ctrl y Tab | `MistbornAllomancyRouter` | `select_metal`; los demás preguntan `is_action_blocked()` |
| Vida, muerte, al límite | `MistbornPlayerVitals` | `apply_damage`, `rest` |
| Monedas en el mundo | `MistbornCoinPool` | `acquire` / `reclaim`; tope `max_world_coins` |
| Ajustes del jugador | `GameSettings` | `set_value(key, valor, persist)`; señal `changed` |

## Flujo de un sonido

1. Un emisor (pasos del guardia, moneda, frasco) llama a `SoundBus.emit_sound(pos, alcance_m, tipo, fuente)`.
2. Para cada oyente, el bus calcula el alcance efectivo: oído × oclusión por rayos × (1 − enmascarado).
3. Si se oye, el oyente recibe una **posición estimada** con error, nunca la real.
4. Si el oyente es el jugador, el bus reproduce el sonido con el mismo volumen que calculó.

## Rendimiento (HD 620)

- Percepción de guardias a 10 Hz y a 5 Hz si están a más de 90 m.
- Targeting: caché de objetivos refrescada cada 0,2 s y una burbuja espacial de ~60 m alrededor del jugador.
- La ciudad se agrupa en mallas por celdas, con rangos de visibilidad por preset (`GameSettings.PRESETS`).
