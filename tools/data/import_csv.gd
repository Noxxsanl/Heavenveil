@tool
extends EditorScript
## Nhập mọi file trong data/csv/ thành .tres. Mở file này trong Script Editor rồi chọn File → Run
## (Ctrl+Shift+X); kết quả hiện ở khung Output. Quy trình: docs/du-lieu.md, mục 1.

const CsvImporter := preload("res://tools/data/csv_importer.gd")


func _run() -> void:
	var importer := CsvImporter.new()
	importer.run()
	print(importer.summary())
	for text: String in importer.errors:
		push_error(text)
	EditorInterface.get_resource_filesystem().scan()
