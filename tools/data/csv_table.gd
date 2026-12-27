@tool
extends RefCounted
## Đọc một file CSV tải về từ bảng tính. Dòng đếm như trong bảng tính (dòng 1 là tên cột), để báo lỗi thì
## người dùng tìm ra ngay chỗ sửa.

## Lý do không đọc được cả file; trống là đọc được.
var error := ""
## Tên cột theo thứ tự, bỏ cột ghi chú (tên bắt đầu bằng _) và cột không tên.
var columns: PackedStringArray = []
## Mỗi phần tử gồm line (dòng trong bảng tính), cells (tên cột → chữ trong ô), problem (vì sao không dùng
## được dòng này; trống là dùng được). Dòng có ô đầu trống thì bỏ.
var rows: Array[Dictionary] = []
## Các dòng bị bỏ vì ô đầu trống mà ô khác vẫn có chữ.
var unnamed_lines: Array[int] = []


static func read(path: String) -> RefCounted:
	var table := new()
	table._read(path)
	return table


func _read(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		error = "không mở được file (%s)" % error_string(FileAccess.get_open_error())
		return
	var header := file.get_csv_line()
	header[0] = header[0].trim_prefix("\uFEFF")
	if header.size() == 1 and header[0].contains(";"):
		error = "các cột ngăn bằng dấu chấm phẩy; đặt Locale của bảng tính là United States rồi tải lại CSV"
		return
	for i: int in header.size():
		header[i] = header[i].strip_edges()
		if header[i].is_empty() or header[i].begins_with("_"):
			continue
		if columns.has(header[i]):
			error = "có hai cột cùng tên %s" % header[i]
			return
		columns.append(header[i])
	if columns.is_empty():
		error = "dòng đầu không có tên cột"
		return
	var line := 1
	while file.get_position() < file.get_length():
		line += 1
		var values := file.get_csv_line()
		var cells: Dictionary[String, String] = {}
		for i: int in mini(values.size(), header.size()):
			if columns.has(header[i]):
				cells[header[i]] = values[i].strip_edges()
		if cells.get(columns[0], "").is_empty():
			if cells.values().any(func(text: String) -> bool: return not text.is_empty()):
				unnamed_lines.append(line)
			continue
		var problem := ""
		if values.size() != header.size():
			# Thừa hay thiếu một dấu phẩy là mọi ô phía sau lệch cột, nên không đọc ô nào của dòng này
			problem = "có %d ô, dòng tên cột có %d; ô có dấu phẩy phải đặt trong ngoặc kép" % [
				values.size(), header.size(),
			]
		rows.append({"line": line, "cells": cells, "problem": problem})
