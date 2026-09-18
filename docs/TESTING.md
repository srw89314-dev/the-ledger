# Testing The Ledger

Runtime validation requires Godot 4.7.1. The current Codex workspace does not include a Godot executable, so committed tests are not considered passed until they run on Sean's Windows development machine.

## PowerShell setup

```powershell
$godot = "C:\Godot\Godot_v4.7.1-stable_win64_console.exe"
$project = "C:\Users\srw89\OneDrive\Desktop\The Ledger"
```

## Run the foundation tests

```powershell
& $godot --headless --path $project --script "res://tests/test_battle_grid.gd"
& $godot --headless --path $project --script "res://tests/test_ability_system.gd"
& $godot --headless --path $project --script "res://tests/test_turn_manager.gd"
```

Each command should print a “tests passed” message and exit with code 0.

## Run the current game

```powershell
& $godot --path $project
```

The current main scene plays the minimal dialogue prototype. The gray-box battle is the next visual milestone.

## Validation policy

- “Test written” means code exists in `tests/`.
- “Test passed” means the matching command completed successfully in Godot 4.7.1.
- Parser warnings and runtime errors must be recorded and fixed before a milestone is marked complete.
