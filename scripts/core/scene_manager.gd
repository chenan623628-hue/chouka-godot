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

signal scene_changed(from_scene: int, to_scene: int)

func _ready() -> void:
	print("[SceneManager] Ready")
	_register_scenes()

func _register_scenes() -> void:
	scene_nodes = {
		GameScene.MENU: null,
		GameScene.BATTLE: null,
		GameScene.DRAW: null,
		GameScene.MERGE: null,
		GameScene.FORMATION: null,
		GameScene.TOWER: null,
		GameScene.GAME_OVER: null
	}
	
	print("[SceneManager] Registered ", scene_nodes.size(), " scene slots")

func change_scene(to_scene: int) -> void:
	if to_scene == current_scene:
		return
	
	var from_scene = current_scene
	current_scene = to_scene
	
	_hide_scene(from_scene)
	_show_scene(to_scene)
	
	scene_changed.emit(from_scene, to_scene)
	print("[SceneManager] Changed scene: ", _scene_to_string(from_scene), " -> ", _scene_to_string(to_scene))

func _hide_scene(scene: int) -> void:
	if scene_nodes.has(scene):
		var node = scene_nodes[scene]
		if node and is_instance_valid(node):
			node.visible = false
			node.process_mode = Node.PROCESS_MODE_DISABLED

func _show_scene(scene: int) -> void:
	if scene_nodes.has(scene):
		var node = scene_nodes[scene]
		if node and is_instance_valid(node):
			node.visible = true
			node.process_mode = Node.PROCESS_MODE_INHERIT

func register_scene_node(scene: int, node: Node) -> void:
	if scene_nodes.has(scene):
		scene_nodes[scene] = node
		print("[SceneManager] Registered scene node: ", _scene_to_string(scene))

func get_scene_node(scene: int) -> Node:
	return scene_nodes.get(scene, null)

func _scene_to_string(scene: int) -> String:
	match scene:
		GameScene.MENU: return "MENU"
		GameScene.BATTLE: return "BATTLE"
		GameScene.DRAW: return "DRAW"
		GameScene.MERGE: return "MERGE"
		GameScene.FORMATION: return "FORMATION"
		GameScene.TOWER: return "TOWER"
		GameScene.GAME_OVER: return "GAME_OVER"
		_: return "UNKNOWN"
