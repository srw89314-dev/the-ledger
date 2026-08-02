extends Node
## Demo-scoped global game data. Registered as an autoload in project.godot.
##
## Deliberately minimal: unit roster names, current battle state, and demo
## flags only. Reputation levels, finances, and propositions are later
## systems and do not belong here yet.

## Names of units available in the demo roster.
var unit_names: Array[String] = []

## State of the battle currently in progress (or most recently played).
var battle_state: Dictionary = {}

## Toggles for demo-specific behavior (e.g. intro skip, debug unlocks).
var demo_flags: Dictionary = {}
