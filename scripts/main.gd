class_name Main
extends Node2D

func _ready() -> void:
	_print_project_info()
	_setup_initial_state()
	SignalBus.phase_changed.emit(int(SignalBus.GamePhase.LOADING), int(SignalBus.GamePhase.MENU))
	print("[Main] Game initialized successfully")

func _print_project_info() -> void:
	print("========================================")
	print("    魔兽风云 - Godot 4.6.2")
	print("========================================")
	print("Project Structure:")
	print("  - scenes/          : 场景文件")
	print("  - scripts/         : GDScript 脚本")
	print("    - autoload/      : 全局单例")
	print("    - resources/     : 资源定义")
	print("    - skills/        : 技能系统")
	print("    - systems/       : 游戏系统")
	print("    - entities/      : 游戏实体")
	print("    - ui/            : UI 脚本")
	print("  - resources/       : 数据资源 (.tres)")
	print("  - assets/          : 美术资源")
	print("========================================")

func _setup_initial_state() -> void:
	GameState.reset()
