class_name Inventory
extends RefCounted

signal item_added(item: ItemData)
signal item_removed(item: ItemData)

var _items: Array[ItemData] = []


func add_item(item: ItemData) -> bool:
	if item == null:
		return false
	if has_item(item.id):
		return false
	_items.append(item)
	item_added.emit(item)
	return true


func has_item(item_id: StringName) -> bool:
	for item in _items:
		if item.id == item_id:
			return true
	return false


func remove_item(item_id: StringName) -> bool:
	var found: ItemData = null
	for item in _items:
		if item.id == item_id:
			found = item
			break
	if found == null:
		return false
	_items.erase(found)
	item_removed.emit(found)
	return true


func get_items_by_category(category: ItemData.Category) -> Array[ItemData]:
	var result: Array[ItemData] = []
	for item in _items:
		if item.category == category:
			result.append(item)
	return result


func is_empty() -> bool:
	return _items.is_empty()
