extends GutTest
## The document log remembers which documents were read and the requirements they taught.

var _service_log: DocumentData = load("res://tests/fixtures/documents/vangrid_service_log.tres")
var _log: DocumentLog


func before_each() -> void:
	_log = DocumentLog.new()


func after_each() -> void:
	PlayerData.reset()


func _make_document(id: StringName, requirements: PackedStringArray = []) -> DocumentData:
	var document := DocumentData.new()
	document.id = id
	document.display_name = String(id)
	document.revealed_requirements = requirements
	return document


# --- defaults ---


func test_new_log_knows_no_requirements() -> void:
	assert_true(_log.get_known_requirements().is_empty(), "Nothing is learned before reading")


func test_new_log_has_nothing_read() -> void:
	assert_false(_log.is_read(&"vangrid_service_log"), "No document is read at the start")


# --- mark_read ---


func test_mark_read_records_the_document() -> void:
	assert_true(_log.mark_read(_service_log), "Reading a new document should succeed")
	assert_true(_log.is_read(&"vangrid_service_log"), "The document should count as read")


func test_mark_read_only_marks_that_document() -> void:
	_log.mark_read(_service_log)

	assert_false(_log.is_read(&"storage_intake_memo"), "Other documents stay unread")


func test_mark_read_null_fails() -> void:
	assert_false(_log.mark_read(null), "Reading null should fail")
	assert_true(_log.get_known_requirements().is_empty(), "Nothing is learned from null")


func test_mark_read_twice_fails() -> void:
	_log.mark_read(_service_log)

	assert_false(_log.mark_read(_service_log), "Reading the same document again should fail")


func test_document_without_requirements_still_counts_as_read() -> void:
	var note := _make_document(&"blank_note")

	assert_true(_log.mark_read(note), "A document with no requirements can still be read")
	assert_true(_log.is_read(&"blank_note"))
	assert_true(_log.get_known_requirements().is_empty(), "It teaches nothing")


# --- document_read signal ---


func test_mark_read_emits_document_read() -> void:
	watch_signals(_log)

	_log.mark_read(_service_log)

	assert_signal_emitted_with_parameters(_log, "document_read", [_service_log])


func test_reading_twice_emits_only_once() -> void:
	watch_signals(_log)

	_log.mark_read(_service_log)
	_log.mark_read(_service_log)

	assert_signal_emit_count(_log, "document_read", 1, "A repeat read is not news")


func test_mark_read_null_does_not_emit() -> void:
	watch_signals(_log)

	_log.mark_read(null)

	assert_signal_not_emitted(_log, "document_read")


# --- known requirements ---


func test_reading_reveals_the_document_requirements() -> void:
	_log.mark_read(_service_log)

	assert_eq(
		_log.get_known_requirements(),
		_service_log.revealed_requirements,
		"The service log's requirements should be learned"
	)


func test_requirements_keep_the_order_they_were_read() -> void:
	var memo := _make_document(&"memo", ["Tag every core"])
	var manual := _make_document(&"manual", ["Log each repair"])

	_log.mark_read(manual)
	_log.mark_read(memo)

	assert_eq(
		_log.get_known_requirements(),
		PackedStringArray(["Log each repair", "Tag every core"]),
		"Requirements should be listed in the order the documents were read"
	)


func test_shared_requirement_is_listed_once() -> void:
	var first := _make_document(&"first", ["Each unit has a serial number", "Record the model"])
	var second := _make_document(&"second", ["Each unit has a serial number"])

	_log.mark_read(first)
	_log.mark_read(second)

	assert_eq(
		_log.get_known_requirements(),
		PackedStringArray(["Each unit has a serial number", "Record the model"]),
		"A rule found in two documents should appear once"
	)


func test_changing_the_returned_list_does_not_change_the_log() -> void:
	_log.mark_read(_service_log)

	var requirements := _log.get_known_requirements()
	requirements.append("Fake requirement")

	assert_eq(_log.get_known_requirements().size(), 2, "The log keeps its own list")


func test_reading_does_not_change_the_document_resource() -> void:
	_log.mark_read(_service_log)

	assert_eq(_service_log.revealed_requirements.size(), 2, "The shared .tres stays untouched")


# --- PlayerData ---


func test_player_data_has_a_document_log() -> void:
	assert_not_null(PlayerData.document_log, "PlayerData should own a document log")


func test_player_data_reset_forgets_read_documents() -> void:
	PlayerData.document_log.mark_read(_service_log)

	PlayerData.reset()

	assert_false(PlayerData.document_log.is_read(&"vangrid_service_log"), "Reset starts over")
	assert_true(PlayerData.document_log.get_known_requirements().is_empty())
