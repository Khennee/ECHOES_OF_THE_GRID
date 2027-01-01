class_name ComponentInspector
extends RefCounted
## Lets the player inspect a recovered component to see its characteristics.
## The first inspection identifies the component: UNIDENTIFIED -> UNVERIFIED.

signal inspected(component: ComponentData)

var _registry: ComponentRegistry


## Pass the registry that tracks component status, usually PlayerData.component_registry.
func _init(registry: ComponentRegistry) -> void:
	_registry = registry


## Returns the component's visible properties and marks it identified.
## Inspecting again still returns the properties but leaves the status as it is.
func inspect(component: ComponentData) -> Array[ComponentProperty]:
	if component == null:
		return []
	if _registry != null:
		_registry.mark_identified(component)
	inspected.emit(component)
	return component.visible_properties.duplicate()
