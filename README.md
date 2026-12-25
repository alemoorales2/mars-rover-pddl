# Mars Rover Planning

Automated planning for Mars rovers in **PDDL**. The rovers have to collect soil and rock samples, take pictures and send everything to the lander, while managing a limited battery.

The main contribution is an extended domain where **terrain matters**: each rover has a type of traction, some paths are out of reach for some rovers, and one rover can **tow** another across them.

```mermaid
flowchart LR
    W3((waypoint 3<br/>both rovers start)) ---|flat| W1((waypoint 1<br/>objective in sight))
    W1 ---|sandy| W0((waypoint 0<br/>lander and samples))
    W1 ---|rocky| W2((waypoint 2))
    W2 ---|flat| W3
```

In mission 4, `rover1` carries the instruments but has wheels, which cannot cross sand. `rover0` has tracks. The planner discovers on its own that the way to complete the mission is to tow `rover1` to the lander and back:

```lisp
(tow-navigate-bat rover0 rover1 waypoint1 waypoint0 tracks sandy bat0 b4 b3 b2)
(sample_soil rover1 rover1store waypoint0)
(drop rover1 rover1store)
(sample_rock rover1 rover1store waypoint0)
(tow-navigate-bat rover0 rover1 waypoint0 waypoint1 tracks sandy bat0 b4 b2 b1)
```

## Missions

| Mission | What it adds | Domain | Plan |
|---|---|---|---|
| [1. Base mission](problems/01-base-mission.pddl) | One rover, three goals | [`rover-battery`](domains/rover-battery.pddl) | [10 steps](plans/01-base-mission.plan), optimal |
| [2. Extra waypoint](problems/02-extra-waypoint.pddl) | New location with samples and a final position | `rover-battery` | [18 steps](plans/02-extra-waypoint.plan), optimal |
| [3. Two rovers](problems/03-two-rovers.pddl) | Second rover, every sample and every picture | `rover-battery` | [27 steps](plans/03-two-rovers.plan) |
| [4. Terrain and towing](problems/04-terrain-and-towing.pddl) | Traction, terrain classes and towing | [`rover-terrain`](domains/rover-terrain.pddl) | [11 steps](plans/04-terrain-and-towing.plan), optimal |

## How the extension is modelled

- `(path ?from ?to ?terrain)` describes a map with flat, rocky, sandy and steep paths.
- `(has_traction ?rover ?traction)` and `(traction_ok ?traction ?terrain)` decide which rover can take which path.
- `navigate-bat` now checks that compatibility before moving.
- `tow-navigate-bat` moves two rovers together. Only the towing rover needs the right traction, and only it spends battery.

Battery is discrete (`b0` to `b5`), so the domain works with any planner that supports STRIPS and typing. The rules are stated over types, so they hold for any number of rovers and paths.

## Run it

With [Pyperplan](https://github.com/aibasel/pyperplan):

```bash
pip install pyperplan
pyperplan -H lmcut -s astar domains/rover-terrain.pddl problems/04-terrain-and-towing.pddl
```

Mission 3 is solved faster with a greedy search: `pyperplan -H hff -s gbf`. The files also run in the PDDL extension for VS Code.

The [report](docs/report.pdf) (Spanish) analyses the plans obtained with BFWS and LAMA, and forward and backward chaining on the base mission.

## Authors

Alejandro Morales Miranda, Miguel Fernández Llamas and Paula Polo Cabas. Reasoning and Planning, Master's in Artificial Intelligence (UNIR, 2025-2026).

The base domain is course material adapted from the classic *Rovers* benchmark. The extended domain and missions 2 to 4 are our own work.
