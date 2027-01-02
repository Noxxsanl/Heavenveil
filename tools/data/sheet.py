"""Bảng tính cân bằng: dựng từ data/csv/, hoặc tách ngược thành CSV (docs/du-lieu.md, mục 1 và 8).

    py -3.12 tools/data/sheet.py build          data/csv/*.csv → docs/bang-can-bang.xlsx
    py -3.12 tools/data/sheet.py csv <file>     mọi tab dữ liệu trong file → data/csv/<tab>.csv

Lệnh csv in từng ô sẽ đổi. File thiếu dòng hay cột mà CSV đang có, thường vì bảng tính cũ hơn CSV, thì nó
dừng và không ghi gì; đúng là muốn xóa thì thêm --cho-xoa vào cuối.

Tải bảng tính trên Google Sheets về bằng File → Download → Microsoft Excel thì tách được mọi tab một lượt,
khỏi tải từng tab. Tách xong thì chạy importer. Cần thư viện openpyxl.
"""

import csv
import datetime
import io
import re
import sys
from pathlib import Path

from openpyxl import Workbook, load_workbook
from openpyxl.cell.cell import ERROR_CODES
from openpyxl.chart import LineChart, Reference
from openpyxl.chart.shapes import GraphicalProperties
from openpyxl.drawing.line import LineProperties
from openpyxl.formatting.rule import FormulaRule
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.utils import get_column_letter as letter

ROOT = Path(__file__).resolve().parents[2]
CSV_DIR = ROOT / "data" / "csv"
OUTPUT = ROOT / "docs" / "bang-can-bang.xlsx"

# Tab nhập vào game, theo thứ tự hiện trong bảng tính. Trùng tên file trong data/csv/.
TABS = ["balance", "origins", "weapons", "armors", "talismans", "catalysts", "tools", "affinities", "skills",
        "inner_arts", "books", "statuses", "attacks", "enemies", "realms", "talents", "key_items", "consumables", "materials", "recipes", "loot",
        "vendors", "enhance_costs", "grade_up_costs", "factions", "npcs"]
# Tab mà nhiều dòng chung một ID: phải ghép thêm cột thứ hai mới phân biệt được dòng
GROUPED_TABS = ["loot", "vendors"]
HELPER_TABS = ["huong_dan", "thong_so", "duong_cong", "cong_vu_khi", "kiem_tra_kinh_te", "thoi_gian_don"]
ATTRIBUTES = ["can_cot", "than_thuc", "nai_luc", "luc_dao", "than_phap", "ngo_tinh", "tin_niem", "co_duyen"]
LETTERS = ["E", "D", "C", "B", "A", "S"]
NUMBER = re.compile(r"-?\d+(\.\d+)?")
# Tab phụ có chừng này dòng trống chờ dữ liệu mới
SPARE_ROWS = 10

FONT = "Arial"
INPUT = Font(name=FONT, size=10, color="0000FF")
PLAIN = Font(name=FONT, size=10)
LINK = Font(name=FONT, size=10, color="008000")
NOTE = Font(name=FONT, size=10, italic=True, color="7F7F7F")
BOLD = Font(name=FONT, size=10, bold=True)
TITLE = Font(name=FONT, size=14, bold=True)
HEADER_FILL = PatternFill("solid", fgColor="E8DCC0")
ASSUME_FILL = PatternFill("solid", fgColor="FFFF00")


# --- Đọc và ghi CSV ---

def read_csv(tab):
    with open(CSV_DIR / f"{tab}.csv", encoding="utf-8-sig", newline="") as file:
        return list(csv.reader(file))


def to_text(value, where):
    """Giá trị một ô của bảng tính thành chữ trong CSV, đúng kiểu importer đọc được."""
    if value is None:
        return ""
    if isinstance(value, bool):
        return "TRUE" if value else "FALSE"
    if isinstance(value, (datetime.date, datetime.time)):
        raise SystemExit(f"{where}: bảng tính đã đổi ô này thành ngày giờ. Đặt ô kiểu Plain text rồi gõ lại.")
    if isinstance(value, (int, float)):
        return f"{value:.10g}"
    if value in ERROR_CODES:
        raise SystemExit(f"{where}: công thức bị lỗi {value}. Sửa trong bảng tính rồi thử lại.")
    return str(value)


def rows_of(sheet, formulas):
    """Các dòng của một tab, bỏ cột không tên và dòng trống ở cuối."""
    width = 0
    for cell in sheet[1]:
        if cell.value is not None:
            width = cell.column
    rows = []
    for row in sheet.iter_rows(max_col=width):
        texts = []
        for cell in row:
            where = f"tab {sheet.title}, ô {cell.coordinate}"
            source = formulas[sheet.title][cell.coordinate].value
            if cell.value is None and isinstance(source, str) and source.startswith("="):
                raise SystemExit(f"{where}: công thức chưa được tính. Mở file, lưu lại rồi thử lần nữa.")
            texts.append(to_text(cell.value, where))
        rows.append(texts)
    while rows and not any(rows[-1]):
        rows.pop()
    return rows


def keyed(tab, rows):
    """Khóa của dòng → ô của nó. Tab ghép (loot, vendors) thì khóa gồm cả món; món lặp lại thì đánh số thêm."""
    result = {}
    for row in rows[1:]:
        if not row or not row[0]:
            continue
        name = f"{row[0]} {row[1]}" if tab in GROUPED_TABS else row[0]
        key, count = name, 1
        while tab in GROUPED_TABS and key in result:
            count += 1
            key = f"{name} ({count})"
        result[key] = dict(zip(rows[0], row))
    return result


def compare(tab, old, new):
    """Hai danh sách: dòng, cột sẽ mất so với CSV đang có, và từng ô đổi giá trị hay dòng mới."""
    lost = [f"{tab}: cột {name}" for name in old[0] if name and name not in new[0]]
    before = keyed(tab, old)
    after = keyed(tab, new)
    lost += [f"{tab}: dòng {key}" for key in before if key not in after]
    changed = []
    for key, cells in after.items():
        if key not in before:
            changed.append(f"{tab}: thêm dòng {key}")
            continue
        for name, text in cells.items():
            if name in before[key] and before[key][name] != text:
                changed.append(f"{tab}: {key}, {name}: {before[key][name] or 'trống'} → {text or 'trống'}")
    return lost, changed


def split(path, allow_loss=False):
    book = load_workbook(path, data_only=True)
    formulas = load_workbook(path)
    found = [tab for tab in TABS if tab in book.sheetnames]
    if not found:
        raise SystemExit(f"{path}: không có tab nào trong số {', '.join(TABS)}")
    for tab in book.sheetnames:
        if tab not in TABS + HELPER_TABS:
            print(f"cảnh báo    tab {tab} không phải tab dữ liệu, bỏ qua")
    for tab in TABS:
        if tab not in found:
            print(f"cảnh báo    không có tab {tab}, data/csv/{tab}.csv giữ nguyên")
    # Đọc hết rồi mới ghi, để một tab sai thì không file nào bị đổi
    texts = {}
    lost = []
    changed = []
    for tab in found:
        rows = rows_of(book[tab], formulas)
        if not rows or not rows[0][0]:
            raise SystemExit(f"tab {tab}: ô A1 trống, dòng đầu phải là tên cột")
        buffer = io.StringIO()
        csv.writer(buffer, lineterminator="\n").writerows(rows)
        texts[tab] = buffer.getvalue()
        if (CSV_DIR / f"{tab}.csv").exists():
            differences = compare(tab, read_csv(tab), rows)
            lost += differences[0]
            changed += differences[1]
    for line in changed:
        print(f"đổi         {line}")
    for line in lost:
        print(f"sẽ mất      {line}")
    if lost and not allow_loss:
        raise SystemExit(
            f"Dừng, chưa ghi gì: {path.name} thiếu {len(lost)} dòng hoặc cột mà data/csv/ đang có. Bảng tính cũ "
            "hơn CSV thì dựng lại bằng lệnh build rồi sửa trên bản mới. Đúng là muốn xóa thì thêm --cho-xoa."
        )
    for tab, text in texts.items():
        target = CSV_DIR / f"{tab}.csv"
        old = target.read_text(encoding="utf-8") if target.exists() else ""
        if old == text:
            print(f"giữ nguyên  {target.relative_to(ROOT).as_posix()}")
            continue
        target.write_text(text, encoding="utf-8", newline="\n")
        print(f"đã ghi      {target.relative_to(ROOT).as_posix()}")


# --- Dựng bảng tính ---

def put(sheet, ref, value, font=PLAIN, fmt=None, fill=None):
    cell = sheet[ref]
    cell.value = value
    cell.font = font
    if fmt:
        cell.number_format = fmt
    if fill:
        cell.fill = fill
    return cell


def put_header(sheet, row, texts, first=1):
    for i, text in enumerate(texts):
        cell = put(sheet, f"{letter(first + i)}{row}", text, BOLD, fill=HEADER_FILL)
        cell.alignment = Alignment(wrap_text=True, vertical="center")


def set_widths(sheet, widths):
    for column, width in widths.items():
        sheet.column_dimensions[column].width = width


def add_data_tab(book, tab):
    """Chép nguyên một file CSV. Số ghi thành số, còn lại ghi thành chữ để bảng tính không tự đổi kiểu."""
    sheet = book.create_sheet(tab)
    rows = read_csv(tab)
    put_header(sheet, 1, rows[0])
    for r, row in enumerate(rows[1:], start=2):
        for c, text in enumerate(row, start=1):
            if text == "":
                continue
            is_note = rows[0][c - 1].startswith("_")
            ref = f"{letter(c)}{r}"
            if NUMBER.fullmatch(text):
                put(sheet, ref, float(text) if "." in text else int(text), INPUT)
            else:
                put(sheet, ref, text, NOTE if is_note else PLAIN, "@")
    for c, name in enumerate(rows[0], start=1):
        longest = max([len(name)] + [len(row[c - 1]) for row in rows[1:]])
        sheet.column_dimensions[letter(c)].width = min(max(longest + 2, 9), 60)
    sheet.freeze_panes = "B2" if tab == "balance" else "C2"
    return sheet


def field(tab, row, name):
    """Ô ở dòng này, cột có tên này của một tab dữ liệu; tìm theo tên nên thêm cột không làm lệch."""
    return f"INDEX({tab}!$A$1:$AZ$500,{row},MATCH(\"{name}\",{tab}!$1:$1,0))"


def lookup(tab, id_ref, name):
    return field(tab, f"MATCH({id_ref},{tab}!$A$1:$A$500,0)", name)


def price_column(tab):
    """Vùng cột linh_thach của một bảng giá rèn."""
    rows = read_csv(tab)
    column = letter(rows[0].index("linh_thach") + 1)
    return f"{tab}!${column}$2:${column}${len(rows)}"


def item(text, n):
    """Phần tử thứ n của ô dạng 1;2;3. Đổi dấu chấm theo máy, để máy dùng dấu phẩy thập phân vẫn đọc đúng."""
    piece = f"TRIM(MID(SUBSTITUTE({text},\";\",REPT(\" \",99)),{(n - 1) * 99 + 1},99))"
    return f"VALUE(SUBSTITUTE({piece},\".\",MID(1/2,2,1)))"


def entry(text, key):
    """Chữ sau khóa trong ô dạng khóa:giá trị;khóa:giá trị."""
    whole = f"(\";\"&{text}&\";\")"
    start = f"FIND(\";\"&{key}&\":\",{whole})"
    return f"MID({whole},{start}+LEN({key})+2,FIND(\";\",{whole},{start}+1)-{start}-LEN({key})-2)"


class Constants:
    """Tab thong_so: tách các ô dạng danh sách của balance ra từng số, cho các tab phụ khác dùng.

    k["key"] là địa chỉ ô (key một số) hoặc danh sách địa chỉ; k["key_row"], k["key_names"] là vùng cả hàng.
    """

    LISTS = {
        "can_cot_soft_caps": 2, "attr_soft_caps": 2, "health_growth": 4, "mana_growth": 4, "stamina_growth": 4,
        "equip_load_growth": 4, "scaling_curve": 3, "level_cost": 3, "grade_mult": 6, "max_enhance": 6,
        "linh_thach_by_act": 6,
    }
    SINGLES = ["attribute_max", "level_base", "base_defense", "enhance_bonus", "unmet_power_mult"]
    TABLES = {"scaling_letters": LETTERS, "role_mult": ["thuong", "tinh_anh", "thu_vuong", "boss"]}

    def __init__(self, book):
        self.cells = {}
        sheet = book.create_sheet("thong_so")
        put(sheet, "A1", "Số đọc từ tab balance", TITLE)
        put(sheet, "A2", "Các tab phụ lấy số ở đây. Không sửa: sửa ở tab balance.", NOTE)
        put_header(sheet, 4, ["key", "1", "2", "3", "4", "5", "6"])
        row = 5
        for key in self.SINGLES:
            self._row(sheet, row, key, [f"={lookup('balance', f'$A{row}', 'value')}"])
            row += 1
        for key, size in self.LISTS.items():
            text = lookup("balance", f"$A{row}", "value")
            self._row(sheet, row, key, [f"={item(text, n + 1)}" for n in range(size)])
            row += 1
        for key, names in self.TABLES.items():
            row += 1
            put_header(sheet, row, [""] + names)
            text = lookup("balance", f"$A{row + 1}", "value")
            cells = [f"{letter(2 + i)}${row}" for i in range(len(names))]
            self._row(sheet, row + 1, key, [f"={item(entry(text, cell), 1)}" for cell in cells])
            self.cells[key + "_names"] = f"thong_so!$B${row}:${letter(1 + len(names))}${row}"
            row += 2
        set_widths(sheet, {"A": 24})
        sheet.freeze_panes = "B5"

    def _row(self, sheet, row, key, formulas):
        put(sheet, f"A{row}", key, BOLD)
        for i, formula in enumerate(formulas):
            put(sheet, f"{letter(2 + i)}{row}", formula, LINK, "General")
        self.cells[key] = [f"thong_so!${letter(2 + i)}${row}" for i in range(len(formulas))]
        self.cells[key + "_row"] = f"thong_so!$B${row}:${letter(1 + len(formulas))}${row}"

    def __getitem__(self, key):
        found = self.cells[key]
        return found[0] if key in self.SINGLES else found


def grow(points, growth, caps):
    return (f"{growth[0]}+MIN({points},{caps[0]})*{growth[1]}"
            f"+MAX(0,MIN({points},{caps[1]})-{caps[0]})*{growth[2]}+MAX(0,{points}-{caps[1]})*{growth[3]}")


def curve(points, k):
    first, second = k["attr_soft_caps"]
    low, middle, high = k["scaling_curve"]
    top = k["attribute_max"]
    return (f"IF({points}<={first},{low}*MAX({points},0)/{first},"
            f"IF({points}<={second},{low}+({points}-{first})/({second}-{first})*({middle}-{low}),"
            f"{middle}+(MIN({points},{top})-{second})/({top}-{second})*({high}-{middle})))")


def add_curves(book, k):
    sheet = book.create_sheet("duong_cong")
    put(sheet, "A1", "Chỉ số dẫn xuất và đường cong ăn theo", TITLE)
    put(sheet, "A2", "Công thức: docs/du-lieu.md, mục 5.3 và 5.4. Đổi số ở tab balance thì bảng và biểu đồ đổi theo.", NOTE)
    put_header(sheet, 4, ["Điểm thuộc tính", "Khí Huyết (Căn Cốt)", "Linh Lực (Thần Thức)", "Thể Lực (Nại Lực)",
                          "Tải trọng (Nại Lực)", "Đường cong ăn theo"])
    for points in range(100):
        row = points + 5
        at = f"$A{row}"
        put(sheet, f"A{row}", points)
        put(sheet, f"B{row}", "=" + grow(at, k["health_growth"], k["can_cot_soft_caps"]), fmt="#,##0")
        put(sheet, f"C{row}", "=" + grow(at, k["mana_growth"], k["attr_soft_caps"]), fmt="#,##0.0")
        put(sheet, f"D{row}", "=" + grow(at, k["stamina_growth"], k["attr_soft_caps"]), fmt="#,##0.0")
        put(sheet, f"E{row}", "=" + grow(at, k["equip_load_growth"], k["attr_soft_caps"]), fmt="#,##0.0")
        put(sheet, f"F{row}", "=" + curve(at, k), fmt="0.000")
    for i, (name, first, last) in enumerate([
            ("Khí Huyết theo Căn Cốt", 2, 2), ("Linh Lực, Thể Lực, Tải trọng", 3, 5), ("Đường cong ăn theo", 6, 6)]):
        chart = LineChart()
        chart.title = name
        chart.title.overlay = False
        chart.height, chart.width = 8, 16
        chart.roundedCorners = False
        chart.add_data(Reference(sheet, min_col=first, max_col=last, min_row=4, max_row=104), titles_from_data=True)
        chart.set_categories(Reference(sheet, min_col=1, min_row=5, max_row=104))
        chart.x_axis.title = "Điểm thuộc tính"
        chart.x_axis.title.overlay = False
        chart.x_axis.tickLblSkip = chart.x_axis.tickMarkSkip = 10
        chart.x_axis.delete = chart.y_axis.delete = False
        chart.y_axis.majorGridlines.spPr = GraphicalProperties(ln=LineProperties(solidFill="D9D9D9"))
        chart.y_axis.number_format = "General"
        for line, color in zip(chart.series, ["2A6F97", "B5542D", "4F7F3A"]):
            line.smooth = False
            line.graphicalProperties.line.solidFill = color
            line.graphicalProperties.line.width = 22000
        if first == last:
            chart.legend = None
        else:
            chart.legend.position = "b"
            chart.legend.overlay = False
        sheet.add_chart(chart, f"H{4 + i * 17}")
    set_widths(sheet, {letter(c): 14 for c in range(1, 7)})
    sheet.row_dimensions[4].height = 30
    sheet.freeze_panes = "B5"


def add_weapon_power(book, k):
    """Công của mọi vũ khí với sáu xuất thân, cùng công thức với StatScaling.weapon_power()."""
    sheet = book.create_sheet("cong_vu_khi")
    origins = len(read_csv("origins")) - 1
    weapons = len(read_csv("weapons")) - 1 + SPARE_ROWS
    keys = ATTRIBUTES + ["cao_nhat"]
    first_origin, title_row = 9, 9 + origins + 1
    first_weapon = title_row + 2
    # Phần tính trung gian nằm bên phải: K–O của vũ khí, rồi hai khối chín cột
    left, right = 16, 16 + len(keys) + 1
    span_left = (letter(left), letter(left + len(keys) - 1))
    span_right = (letter(right), letter(right + len(keys) - 1))

    put(sheet, "A1", "Công vũ khí theo xuất thân", TITLE)
    put(sheet, "A2", "Công thức: docs/du-lieu.md, mục 5.4. Đổi hai ô vàng để xem lúc đã nâng cấp. Ô đỏ: thiếu yêu cầu thuộc tính.", NOTE)
    put(sheet, "A4", "Cường hóa", BOLD)
    put(sheet, "B4", 0, INPUT, fill=ASSUME_FILL)
    put(sheet, "A5", "Thăng thêm mấy phẩm", BOLD)
    put(sheet, "B5", 0, INPUT, fill=ASSUME_FILL)

    put(sheet, "A7", "Xuất thân lúc bắt đầu", BOLD)
    put_header(sheet, 8, ["ID", "Tên", "Cấp", "Khí Huyết", "Linh Lực", "Thể Lực", "Tải trọng", "Phòng ngự, chưa giáp"])
    put(sheet, f"{span_left[0]}7", "Điểm thuộc tính", BOLD)
    put(sheet, f"{span_right[0]}7", "Đường cong ăn theo", BOLD)
    put_header(sheet, 8, keys, left)
    put_header(sheet, 8, keys, right)
    for i in range(origins):
        row = first_origin + i
        points = {key: f"${letter(left + n)}{row}" for n, key in enumerate(keys)}
        for n, key in enumerate(keys):
            source = field("origins", i + 2, key) if key != "cao_nhat" else f"MAX({letter(left)}{row}:{letter(left + 7)}{row})"
            put(sheet, f"{letter(left + n)}{row}", f"={source}", LINK)
            put(sheet, f"{letter(right + n)}{row}", "=" + curve(points[key], k), fmt="0.000")
        put(sheet, f"A{row}", f"={field('origins', i + 2, 'id')}", LINK)
        put(sheet, f"B{row}", f"={field('origins', i + 2, 'name')}", LINK)
        put(sheet, f"C{row}", f"=SUM({letter(left)}{row}:{letter(left + 7)}{row})-{k['level_base']}")
        put(sheet, f"D{row}", "=" + grow(points["can_cot"], k["health_growth"], k["can_cot_soft_caps"]), fmt="#,##0")
        put(sheet, f"E{row}", "=" + grow(points["than_thuc"], k["mana_growth"], k["attr_soft_caps"]), fmt="#,##0.0")
        put(sheet, f"F{row}", "=" + grow(points["nai_luc"], k["stamina_growth"], k["attr_soft_caps"]), fmt="#,##0.0")
        put(sheet, f"G{row}", "=" + grow(points["nai_luc"], k["equip_load_growth"], k["attr_soft_caps"]), fmt="#,##0.0")
        put(sheet, f"H{row}", f"={k['base_defense']}+C{row}", fmt="#,##0")

    put(sheet, f"A{title_row}", "Công", BOLD)
    put_header(sheet, title_row + 1, ["ID", "Tên"])
    for i in range(origins):
        cell = put(sheet, f"{letter(3 + i)}{title_row + 1}", f"=$B${first_origin + i}", BOLD, fill=HEADER_FILL)
        cell.alignment = Alignment(wrap_text=True, vertical="center")
    put_header(sheet, title_row + 1, ["Công gốc", "Phẩm nhặt được", "Phẩm đang xem", "Cường hóa tính được", "Công trước ăn theo"], 11)
    put(sheet, f"{span_left[0]}{title_row}", "Hệ số ăn theo", BOLD)
    put(sheet, f"{span_right[0]}{title_row}", "Yêu cầu", BOLD)
    put_header(sheet, title_row + 1, keys, left)
    put_header(sheet, title_row + 1, keys, right)
    for i in range(weapons):
        row = first_weapon + i
        source = lambda name: field("weapons", i + 2, name)
        blank = f"$A{row}=\"\""
        put(sheet, f"A{row}", f"=IF({source('id')}=\"\",\"\",{source('id')})", LINK)
        put(sheet, f"B{row}", f"=IF({blank},\"\",{source('name')})", LINK)
        put(sheet, f"K{row}", f"=IF({blank},0,{source('base_attack')})", LINK)
        put(sheet, f"L{row}", f"=IF({blank},0,{source('grade')})", LINK)
        put(sheet, f"M{row}", f"=MIN(5,L{row}+$B$5)")
        put(sheet, f"N{row}", f"=MIN($B$4,INDEX({k['max_enhance_row']},1,M{row}+1))")
        put(sheet, f"O{row}", f"=K{row}*INDEX({k['grade_mult_row']},1,M{row}+1)*(1+{k['enhance_bonus']}*N{row})", fmt="#,##0.0")
        for n in range(len(keys)):
            head = f"{letter(left + n)}${title_row + 1}"
            step = f"MATCH({entry(source('scaling'), head)},{k['scaling_letters_names']},0)+M{row}-L{row}"
            coefficient = f"INDEX({k['scaling_letters_row']},1,MIN(6,{step}))"
            put(sheet, f"{letter(left + n)}{row}", f"=IFERROR({coefficient},0)", fmt="0.00;-0.00;-")
            head = f"{letter(right + n)}${title_row + 1}"
            put(sheet, f"{letter(right + n)}{row}", f"=IFERROR(VALUE({entry(source('requirements'), head)}),0)", fmt="0;-0;-")
        for n in range(origins):
            at = first_origin + n
            points = f"${span_left[0]}${at}:${span_left[1]}${at}"
            shares = f"${span_right[0]}${at}:${span_right[1]}${at}"
            factors = f"${span_left[0]}{row}:${span_left[1]}{row}"
            needs = f"${span_right[0]}{row}:${span_right[1]}{row}"
            missing = f"SUMPRODUCT(--({points}<{needs}))>0"
            ref = f"{letter(3 + n)}{row}"
            put(sheet, ref, f"=IF({blank},\"\",$O{row}*(1+SUMPRODUCT({factors},{shares},--({points}>={needs})))"
                            f"*IF({missing},{k['unmet_power_mult']},1))", fmt="#,##0.0")
            if i == 0:
                sheet.conditional_formatting.add(
                    f"{ref}:{letter(3 + n)}{first_weapon + weapons - 1}",
                    FormulaRule(formula=[missing], fill=PatternFill("solid", bgColor="F4CCCC")))
    set_widths(sheet, {"A": 25, "B": 18, **{letter(c): 13 for c in range(3, right + len(keys))}})
    sheet.row_dimensions[8].height = sheet.row_dimensions[title_row + 1].height = 30
    sheet.freeze_panes = "C4"


def add_economy(book, k):
    sheet = book.create_sheet("kiem_tra_kinh_te")
    put(sheet, "A1", "Thu và chi Linh Thạch theo Hồi", TITLE)
    put(sheet, "A2", "Nguồn: docs/du-lieu.md, mục 5.2, 5.7 đến 5.9. Ô vàng là giả định, sửa thử được. Hồi 1 có sẵn trong tài liệu; "
                     "Hồi 2 đến 5 tạm lấy số quái như Hồi 1, mỗi Hồi nâng một vũ khí lên một phẩm (đề xuất, S7).", NOTE)
    put_header(sheet, 4, ["", "Hồi 1", "Hồi 2", "Hồi 3", "Hồi 4", "Hồi 5"])
    assumed = [
        ("Quái thường đã hạ", [250] * 5, None), ("Tinh anh đã hạ", [8] * 5, None),
        ("Thú vương đã hạ", [2] * 5, None), ("Boss chính đã hạ", [2] * 5, None),
        ("Rương và nhiệm vụ, so với tiền rơi", [0.25] * 5, "0%"),
        ("Cấp đầu Hồi", [8, 20, 32, 44, 54], None), ("Cấp cuối Hồi", [20, 32, 44, 54, 62], None),
        ("Cường hóa từ", [0, 5, 7, 9, 12], None), ("Cường hóa tới", [5, 7, 9, 12, 15], None),
    ]
    put(sheet, "A5", "Giả định", BOLD)
    at = {}
    row = 6
    for name, values, fmt in assumed:
        at[name] = row
        put(sheet, f"A{row}", name)
        for i, value in enumerate(values):
            put(sheet, f"{letter(2 + i)}{row}", value, INPUT, fmt or "#,##0", ASSUME_FILL)
        row += 1

    def line(name, formula, font=PLAIN, fmt="#,##0;-#,##0;-"):
        nonlocal row
        at[name] = row
        put(sheet, f"A{row}", name, BOLD if font is BOLD else PLAIN)
        for i in range(5):
            put(sheet, f"{letter(2 + i)}{row}", "=" + formula(letter(2 + i), i), font, fmt)
        row += 1

    cell = lambda c, name: f"{c}{at[name]}"
    square, linear, constant = k["level_cost"]
    row += 1
    put(sheet, f"A{row}", "Thu", BOLD)
    row += 1
    line("Linh Thạch mỗi con thường", lambda c, i: k["linh_thach_by_act"][i + 1], LINK)
    for n, (name, count) in enumerate([
            ("Từ quái thường", "Quái thường đã hạ"), ("Từ tinh anh", "Tinh anh đã hạ"),
            ("Từ thú vương", "Thú vương đã hạ"), ("Từ boss chính", "Boss chính đã hạ")]):
        line(name, lambda c, i, n=n, count=count:
             f"{cell(c, count)}*{cell(c, 'Linh Thạch mỗi con thường')}*{k['role_mult'][n]}")
    drops = lambda c: f"SUM({cell(c, 'Từ quái thường')}:{cell(c, 'Từ boss chính')})"
    line("Rương, nhiệm vụ", lambda c, i: f"{drops(c)}*{cell(c, 'Rương và nhiệm vụ, so với tiền rơi')}")
    line("Tổng thu", lambda c, i: f"{drops(c)}+{cell(c, 'Rương, nhiệm vụ')}", BOLD)
    row += 1
    put(sheet, f"A{row}", "Chi", BOLD)
    row += 1
    # Tổng C(L) từ cấp đầu tới trước cấp cuối, viết gọn bằng công thức tổng bình phương
    upto = lambda n: f"({square}*({n}-1)*{n}*(2*{n}-1)/6+{linear}*({n}-1)*{n}/2+{constant}*({n}-1))"
    line("Lên cấp", lambda c, i: f"{upto(cell(c, 'Cấp cuối Hồi'))}-{upto(cell(c, 'Cấp đầu Hồi'))}")
    levels = "enhance_costs!$A$2:$A$16"
    line("Cường hóa một vũ khí", lambda c, i:
         f"SUMIFS({price_column('enhance_costs')},{levels},\">\"&{cell(c, 'Cường hóa từ')},"
         f"{levels},\"<=\"&{cell(c, 'Cường hóa tới')})", LINK)
    # Hồi thứ n nâng lên phẩm n; Hồi 5 lên Tiên theo truyện, không tốn Linh Thạch
    line("Thăng phẩm", lambda c, i: f"SUMIFS({price_column('grade_up_costs')},grade_up_costs!$A$2:$A$5,{i + 1})", LINK)
    line("Còn lại: mua đồ, luyện đan", lambda c, i:
         f"{cell(c, 'Tổng thu')}-SUM({cell(c, 'Lên cấp')}:{cell(c, 'Thăng phẩm')})", BOLD)
    row += 1
    line("Lên cấp chiếm", lambda c, i: f"IF({cell(c, 'Tổng thu')}=0,0,{cell(c, 'Lên cấp')}/{cell(c, 'Tổng thu')})", BOLD, "0%")
    put(sheet, f"A{row}", "Thiết kế muốn lên cấp chiếm khoảng 60%, còn khoảng 40% cho mua sắm và chế tạo.", NOTE)
    set_widths(sheet, {"A": 52, **{letter(c): 13 for c in range(2, 7)}})
    sheet.freeze_panes = "B5"


def add_attack_times(book, k):
    sheet = book.create_sheet("thoi_gian_don")
    count = len(read_csv("attacks")) - 1 + SPARE_ROWS
    put(sheet, "A1", "Thời lượng và sát thương của các đòn", TITLE)
    put(sheet, "A2", "60 khung là một giây. Sát thương tính một nhát, chưa có khắc hệ, tụ lực, độ khó (docs/du-lieu.md, mục 5.5). "
                     "Phép để trống tới khi có pháp khí (S9).", NOTE)
    for row, name, value in [(4, "Quái bị đánh", "enm_thuy_tac"), (5, "Xuất thân của người chơi", "org_kiem_khach"),
                             (6, "Vũ khí", "wpn_thanh_phong_kiem"), (7, "Áo", "arm_tu_tu_than")]:
        put(sheet, f"A{row}", name, BOLD)
        put(sheet, f"B{row}", value, INPUT, "@", ASSUME_FILL)
    origin = "MATCH($B$5,cong_vu_khi!$A$1:$A$14,0)"
    for row, name, formula in [
            (4, "Khí Huyết của quái", lookup("enemies", "$B$4", "health")),
            (5, "Phòng ngự của quái", lookup("enemies", "$B$4", "defense")),
            (6, "Công của người chơi",
             f"INDEX(cong_vu_khi!$C$1:$H$500,MATCH($B$6,cong_vu_khi!$A$1:$A$500,0),{origin}-8)"),
            (7, "Phòng ngự của người chơi",
             f"INDEX(cong_vu_khi!$H$1:$H$14,{origin})+{lookup('armors', '$B$7', 'defense')}"),
            (8, "Khí Huyết của người chơi", f"INDEX(cong_vu_khi!$D$1:$D$14,{origin})")]:
        put(sheet, f"D{row}", name, BOLD)
        put(sheet, f"H{row}", "=" + formula, LINK, "#,##0.0")
    put_header(sheet, 10, ["ID", "Của", "Ghi chú", "Khởi động (khung)", "Hiệu lực (khung)", "Hồi (khung)", "Cả đòn (khung)",
                           "Báo đòn (giây)", "Hiệu lực (giây)", "Hồi (giây)", "Cả đòn (giây)", "Hệ số đòn", "Công người đánh",
                           "Phòng ngự bên kia", "Sát thương", "Mấy nhát thì hạ"])
    for i in range(count):
        row = 11 + i
        source = lambda name: field("attacks", i + 2, name)
        blank = f"$A{row}=\"\""
        shown = lambda formula: f"=IF({blank},\"\",{formula})"
        put(sheet, f"A{row}", f"=IF({source('id')}=\"\",\"\",{source('id')})", LINK)
        put(sheet, f"B{row}", shown(source("owner")), LINK)
        put(sheet, f"C{row}", shown(f"{source('_ghi_chu')}&\"\""), LINK)
        for column, name in zip("DEF", ["startup_f", "active_f", "recovery_f"]):
            put(sheet, f"{column}{row}", shown(f"N({source(name)})"), LINK)
        put(sheet, f"G{row}", shown(f"SUM(D{row}:F{row})"))
        for column, frames in zip("HIJK", "DEFG"):
            put(sheet, f"{column}{row}", shown(f"{frames}{row}/60"), fmt="0.00")
        put(sheet, f"L{row}", shown(source("motion_value")), LINK, "0.00")
        by_player = f"$B{row}=\"kiem\""
        put(sheet, f"M{row}", shown(f"IF({by_player},$H$6,IFERROR({lookup('enemies', f'$B{row}', 'attack_power')},\"\"))"), fmt="#,##0.0")
        put(sheet, f"N{row}", f"=IF(M{row}=\"\",\"\",IF({by_player},$H$5,$H$7))", fmt="#,##0.0")
        put(sheet, f"O{row}", f"=IF(M{row}=\"\",\"\",(M{row}*L{row})^2/(M{row}*L{row}+N{row}))", fmt="#,##0.0")
        put(sheet, f"P{row}", f"=IF(M{row}=\"\",\"\",ROUNDUP(IF({by_player},$H$4,$H$8)/O{row},0))")
    set_widths(sheet, {"A": 25, "B": 22, "C": 34, **{letter(c): 11 for c in range(4, 17)}})
    sheet.row_dimensions[10].height = 30
    sheet.freeze_panes = "B11"


GUIDE = [
    ("Bảng tính cân bằng của Thiên Mạc", TITLE),
    ("Quy tắc đầy đủ: docs/du-lieu.md, mục 1, 2 và 8.", NOTE),
    ("", PLAIN),
    ("Tab nhập vào game", BOLD),
    (", ".join(TABS) + ". Dòng 1 là tên cột, không đổi. Cột có tên bắt đầu bằng _ là ghi chú, game không đọc.", PLAIN),
    ("Số màu xanh dương là số nhập tay, sửa ở đó.", PLAIN),
    ("Ô nhiều giá trị ngăn bằng dấu chấm phẩy: 20;40. Ô có khóa: than_phap:D;luc_dao:E. Modifier: max_health:+5%.", PLAIN),
    ("Dòng mẫu: dòng 2 của tab weapons, Thanh Phong Kiếm.", PLAIN),
    ("", PLAIN),
    ("Tab phụ, chỉ để xem", BOLD),
    ("thong_so, duong_cong, cong_vu_khi, kiem_tra_kinh_te, thoi_gian_don: tự tính lại khi đổi số. Ô vàng là giả định, sửa thử được.", PLAIN),
    ("", PLAIN),
    ("Đưa số vào game", BOLD),
    ("1. Google Sheets: File → Settings → Locale chọn United States, làm một lần.", PLAIN),
    ("2. Sửa số, rồi File → Download → Microsoft Excel (.xlsx).", PLAIN),
    ("3. Ở thư mục dự án: py -3.12 tools/data/sheet.py csv <đường dẫn file vừa tải>", PLAIN),
    ("4. Trong Godot: mở tools/data/import_csv.gd, File → Run.", PLAIN),
    ("Không dùng Python thì ở bước 2 tải từng tab đã sửa dạng CSV, lưu đè data/csv/<tên tab>.csv.", PLAIN),
    ("", PLAIN),
    ("Bản đúng là data/csv/ trong git. Sửa thẳng CSV thì dựng lại bảng này: py -3.12 tools/data/sheet.py build", BOLD),
]


def build():
    book = Workbook()
    guide = book.active
    guide.title = "huong_dan"
    for row, (text, font) in enumerate(GUIDE, start=1):
        put(guide, f"A{row}", text, font)
    guide.column_dimensions["A"].width = 120
    for tab in TABS:
        add_data_tab(book, tab)
    k = Constants(book)
    add_curves(book, k)
    add_weapon_power(book, k)
    add_economy(book, k)
    add_attack_times(book, k)
    for sheet in book:
        sheet.sheet_view.showGridLines = sheet.title in TABS
    # openpyxl không tính công thức, nên bảo Excel tính hết lúc mở file
    book.calculation.fullCalcOnLoad = True
    book.save(OUTPUT)
    print(f"Đã dựng {OUTPUT.relative_to(ROOT).as_posix()}: {len(book.sheetnames)} tab")


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    if sys.argv[1:] == ["build"]:
        build()
    elif len(sys.argv) >= 3 and sys.argv[1] == "csv" and sys.argv[3:] in ([], ["--cho-xoa"]):
        split(Path(sys.argv[2]), "--cho-xoa" in sys.argv)
    else:
        raise SystemExit(__doc__)


if __name__ == "__main__":
    main()
