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
	print("  - resources/       : 数据资源 (.json)")
	print("  - scripts/         : GDScript 脚本")
	print("    - autoload/      : 全局单例 (SignalBus, GameState)")
	print("    - resources/     : Resource 类定义")
	print("    - skills/        : 技能系统 (Registry, Effect, Context)")
	print("    - core/          : 核心模块 (DataImporter)")
	print("========================================")

func _setup_initial_state() -> void:
	GameState.reset()
