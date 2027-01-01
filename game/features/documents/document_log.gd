class_name DocumentLog
extends RefCounted
## Remembers which documents the player has read and the requirements they revealed.

signal document_read(document: DocumentData)

var _read_ids: Array[StringName] = []
var _known_requirements: PackedStringArray = []


func is_read(document_id: StringName) -> bool:
	return document_id in _read_ids


func mark_read(document: DocumentData) -> bool:
	if document == null:
		return false
	if is_read(document.id):
		return false
	_read_ids.append(document.id)
	for requirement in document.revealed_requirements:
		if not _known_requirements.has(requirement):
			_known_requirements.append(requirement)
	document_read.emit(document)
	return true


func get_known_requirements() -> PackedStringArray:
	return _known_requirements.duplicate()
