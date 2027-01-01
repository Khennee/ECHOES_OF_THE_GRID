class_name ComponentRegistry
extends RefCounted
## Remembers how far the player has classified each recovered component.
## A component only moves forward, one step at a time:
## UNIDENTIFIED -> UNVERIFIED (identified by inspection) -> APPROVED (passed testing).

signal status_changed(component: ComponentData, status: Status)

enum Status { UNIDENTIFIED, UNVERIFIED, APPROVED }

## Only components that have moved past UNIDENTIFIED are stored.
var _statuses: Dictionary[StringName, Status] = {}


func get_status(component_id: StringName) -> Status:
	return _statuses.get(component_id, Status.UNIDENTIFIED)


## Inspection has identified the component. Only works while it is UNIDENTIFIED.
func mark_identified(component: ComponentData) -> bool:
	return _advance(component, Status.UNIDENTIFIED, Status.UNVERIFIED)


## The component passed testing. Only works while it is UNVERIFIED.
func mark_approved(component: ComponentData) -> bool:
	return _advance(component, Status.UNVERIFIED, Status.APPROVED)


func _advance(component: ComponentData, from_status: Status, to_status: Status) -> bool:
	if component == null:
		return false
	if get_status(component.id) != from_status:
		return false
	_statuses[component.id] = to_status
	status_changed.emit(component, to_status)
	return true
