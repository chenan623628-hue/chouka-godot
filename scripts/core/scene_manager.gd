class_name SceneManager
extends Node

enum GameScene {
	MENU = 0,
	BATTLE = 1,
	DRAW = 2,
	MERGE = 3,
	FORMATION = 4,
	TOWER = 5,
	GAME_OVER = 6
}

var current_scene: int = GameScene.MENU
var scene_nodes: Dictionary = {}
var _scene_name_to_enum: Dictionary = {}

signal scene_changed(from_scene: int, to_scene: int)
signal scene_change_failed(scene: int, reason: String)

func _ready() -> void:
	print("[SceneManager] Ready, initializing scene registration...")
	_init_scene_mappings()
	_auto_register_scenes()
	_validate_initial_state()

func _init_scene_mappings() -> void:
	scene_nodes = {
		GameScene.MENU: null,
		GameScene.BATTLE: null,
		GameScene.DRAW: null,
		GameScene.MERGE: null,
		GameScene.FORMATION: null,
		GameScene.TOWER: null,
		GameScene.GAME_OVER: null
	}
	
	_scene_name_to_enum = {
		"MenuWorld": GameScene.MENU,
		"BattleWorld": GameScene.BATTLE,
		"DrawWorld": GameScene.DRAW,
		"MergeWorld": GameScene.MERGE,
		"FormationWorld": GameScene.FORMATION,
		"TowerWorld": GameScene.TOWER,
		"GameOverWorld": GameScene.GAME_OVER
	}
	
	print("[SceneManager] Initialized ", scene_nodes.size(), " scene slots")

func _auto_register_scenes() -> void:
	var parent = get_parent()
	if not parent:
		push_warning("[SceneManager] No parent node found, cannot auto-register scenes")
		return
	
	var registered_count = 0
	for child in parent.get_children():
		var child_name = child.name
		if _scene_name_to_enum.has(child_name):
			var scene_enum = _scene_name_to_enum[child_name]
			register_scene_node(scene_enum, child)
			registered_count += 1
	
	if registered_count == 0:
		push_warning("[SceneManager] No scene nodes were auto-registered. Check node names in main.tscn.")
	else:
		print("[SceneManager] Auto-registered ", registered_count, " scene nodes")

func _validate_initial_state() -> void:
	var ready_scenes = get_ready_scenes()
	if ready_scenes.is_empty():
		push_error("[SceneManager] WARNING: No scenes are ready! Scene switching will not work.")
	else:
		print("[SceneManager] Ready scenes: ", _scene_list_to_names(ready_scenes))
		
		var initial_scene_node = scene_nodes.get(current_scene, null)
		if initial_scene_node and is_instance_valid(initial_scene_node):
			_show_scene_node(initial_scene_node)
		else:
			push_warning("[SceneManager] Initial scene (", _scene_to_string(current_scene), ") is not ready")

func change_scene(to_scene: int) -> bool:
	if to_scene == current_scene:
		print("[SceneManager] Already in scene: ", _scene_to_string(to_scene))
		return true
	
	if not _is_valid_scene_enum(to_scene):
		var reason = "Invalid scene enum: " + str(to_scene)
		push_error("[SceneManager] " + reason)
		scene_change_failed.emit(to_scene, reason)
		return false
	
	var target_node = scene_nodes.get(to_scene, null)
	if not target_node or not is_instance_valid(target_node):
		var reason = "Scene node not registered or invalid: " + _scene_to_string(to_scene)
		push_error("[SceneManager] " + reason)
		scene_change_failed.emit(to_scene, reason)
		return false
	
	var from_scene = current_scene
	var from_node = scene_nodes.get(from_scene, null)
	
	if from_node and is_instance_valid(from_node):
		_hide_scene_node(from_node)
	
	_show_scene_node(target_node)
	
	current_scene = to_scene
	scene_changed.emit(from_scene, to_scene)
	print("[SceneManager] Changed scene: ", _scene_to_string(from_scene), " -> ", _scene_to_string(to_scene))
	return true

func _hide_scene_node(node: Node) -> void:
	if is_instance_valid(node):
		node.visible = false
		if node is CanvasItem:
			node.process_mode = Node.PROCESS_MODE_DISABLED
		print("[SceneManager] Hidden scene node: ", node.name)

func _show_scene_node(node: Node) -> void:
	if is_instance_valid(node):
		node.visible = true
		if node is CanvasItem:
			node.process_mode = Node.PROCESS_MODE_INHERIT
		print("[SceneManager] Shown scene node: ", node.name)

func register_scene_node(scene: int, node: Node) -> bool:
	if not _is_valid_scene_enum(scene):
		push_error("[SceneManager] Invalid scene enum for registration: ", scene)
		return false
	
	if not node or not is_instance_valid(node):
		push_error("[SceneManager] Invalid node for scene registration")
		return false
	
	scene_nodes[scene] = node
	
	node.visible = false
	if node is CanvasItem:
		node.process_mode = Node.PROCESS_MODE_DISABLED
	
	print("[SceneManager] Registered scene node: ", _scene_to_string(scene), " -> ", node.name)
	return true

func unregister_scene_node(scene: int) -> void:
	if scene_nodes.has(scene):
		var node = scene_nodes[scene]
		if node and is_instance_valid(node):
			print("[SceneManager] Unregistered scene node: ", _scene_to_string(scene))
		scene_nodes[scene] = null

func get_scene_node(scene: int) -> Node:
	return scene_nodes.get(scene, null)

func is_scene_ready(scene: int) -> bool:
	if not _is_valid_scene_enum(scene):
		return false
	var node = scene_nodes.get(scene, null)
	return node != null and is_instance_valid(node)

func get_ready_scenes() -> Array[int]:
	var ready: Array[int] = []
	for scene_enum in scene_nodes:
		if is_scene_ready(scene_enum):
			ready.append(scene_enum)
	return ready

func _is_valid_scene_enum(scene: int) -> bool:
	return scene_nodes.has(scene)

func _scene_to_string(scene: int) -> String:
	match scene:
		GameScene.MENU: return "MENU"
		GameScene.BATTLE: return "BATTLE"
		GameScene.DRAW: return "DRAW"
		GameScene.MERGE: return "MERGE"
		GameScene.FORMATION: return "FORMATION"
		GameScene.TOWER: return "TOWER"
		GameScene.GAME_OVER: return "GAME_OVER"
		_: return "UNKNOWN(" + str(scene) + ")"

func _scene_list_to_names(scenes: Array[int]) -> String:
	var names: Array[String] = []
	for s in scenes:
		names.append(_scene_to_string(s))
	return "[" + ", ".join(names) + "]"
