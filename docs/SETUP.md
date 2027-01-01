# Cài đặt môi trường phát triển — Thiên Mạc

> **Dành cho:** người làm dự án trên Windows 10/11, khi dựng máy lần đầu hoặc clone repo về máy mới.
> **Phạm vi:** công cụ cần cho Giai đoạn 0–2 và phần dựng dự án của sprint S1 (việc S1-01 → S1-04).
> **Cập nhật:** 01/01/2027.

## Mục lục

1. [Tóm tắt nhanh](#1-tóm-tắt-nhanh)
2. [Yêu cầu máy](#2-yêu-cầu-máy)
3. [Git và Git LFS](#3-git-và-git-lfs)
4. [GitHub](#4-github)
5. [Godot 4](#5-godot-4)
6. [Máy 2 GPU: cho Godot dùng card rời](#6-máy-2-gpu-cho-godot-dùng-card-rời)
7. [VS Code + godot-tools (tùy chọn)](#7-vs-code--godot-tools-tùy-chọn)
8. [Công cụ vẽ pixel](#8-công-cụ-vẽ-pixel)
9. [Tay cầm](#9-tay-cầm)
10. [Tạo dự án Godot và repo (làm 1 lần)](#10-tạo-dự-án-godot-và-repo-làm-1-lần)
11. [Clone về máy mới](#11-clone-về-máy-mới)
12. [Công cụ dùng sau](#12-công-cụ-dùng-sau)
13. [Kiểm tra cuối](#13-kiểm-tra-cuối)
14. [Lỗi hay gặp](#14-lỗi-hay-gặp)
15. [Phiên bản đã chốt](#15-phiên-bản-đã-chốt)

---

## 1. Tóm tắt nhanh

| # | Việc | Bắt buộc | Thời gian |
|---|---|---|---|
| 1 | Git + Git LFS bản mới | Có | 10 phút |
| 2 | Đăng nhập GitHub CLI (`gh`) | Có | 5 phút |
| 3 | Godot 4 bản Standard + export templates | Có | 15 phút |
| 4 | Cho Godot chạy bằng card rời, cập nhật driver | Có, nếu máy có 2 GPU | 15 phút |
| 5 | VS Code + godot-tools | Tùy chọn | 10 phút |
| 6 | Aseprite hoặc Pixelorama | Có | 10 phút |
| 7 | Tay cầm | Có | — |
| 8 | Tạo dự án Godot và repo | Có, chỉ 1 lần | 1–2 giờ |

Mục 1–7 làm trên mọi máy. Mục 8 chỉ làm một lần trên máy đầu tiên; máy sau chỉ cần clone (mục 11).

---

## 2. Yêu cầu máy

- Windows 10/11 64-bit.
- GPU hỗ trợ Vulkan hoặc Direct3D 12 — bắt buộc cho renderer Forward+ (sương thể tích, glow).
- Tối thiểu 8 GB RAM; còn trống ít nhất 20 GB cho dự án, asset và bản build.

**Máy phát triển hiện tại** (đề xuất dùng làm máy đo 60 FPS):

| Thành phần | Thông số |
|---|---|
| CPU | AMD Ryzen 5 5500U |
| RAM | 24 GB |
| GPU | NVIDIA GeForce GTX 1650 (card rời) + AMD Radeon (tích hợp) |

Dùng GTX 1650 để đo preset chất lượng chuẩn, GPU tích hợp để thử preset thấp (việc S2-04).

---

## 3. Git và Git LFS

Git for Windows có kèm sẵn Git LFS.

```powershell
winget upgrade --id Git.Git -e     # máy chưa có Git thì dùng: winget install --id Git.Git -e
```

Đóng rồi mở lại terminal, sau đó chạy:

```powershell
git --version
git lfs install                               # bật LFS cho tài khoản Windows này, chỉ chạy 1 lần
git config --global user.name  "Tên của bạn"
git config --global user.email "email-dùng-cho-github"
git config --global core.autocrlf false       # để .gitattributes quyết định ký tự xuống dòng
git config --global core.longpaths true       # tránh lỗi đường dẫn dài trên Windows
git config --global init.defaultBranch main
```

---

## 4. GitHub

```powershell
gh auth login      # chọn: GitHub.com → HTTPS → Login with a web browser
gh auth status     # kiểm tra đã đăng nhập
```

- Repo để **private** cho tới khi muốn công khai.
- GitHub có hạn mức dung lượng LFS cho tài khoản miễn phí (xem Settings → Billing). File `.aseprite` và PNG pixel rất nhỏ nên giai đoạn đầu dư dùng; không commit file âm thanh gốc dung lượng lớn hay video trailer vào repo.

---

## 5. Godot 4

### Cài đặt

1. Vào https://godotengine.org/download/windows/ và tải **Godot Engine – Standard**, bản stable mới nhất. **Không** lấy bản .NET, vì dự án dùng GDScript.
2. Giải nén vào `E:\Tools\Godot\<phiên bản>\` (ví dụ `E:\Tools\Godot\4.x-stable\`). Godot không cần cài; trong thư mục có 2 file:
   - `Godot_v..._win64.exe` — dùng hằng ngày.
   - `Godot_v..._win64_console.exe` — mở kèm cửa sổ log, dùng khi cần xem lỗi lúc khởi động.
3. Mở Godot → **Editor → Manage Export Templates → Download and Install**. Cần export templates để xuất build, và một việc chỉ tính là "xong" khi chạy được trong bản build. Muốn tự xuất bản Linux trên máy thì cần `linux_release.x86_64` trong `%APPDATA%\Godot\export_templates\4.8.stable\` (có sẵn khi tải cả gói; máy hiện tại đã thêm riêng file này, 01/01/2027). Bản phát hành thì GitHub Actions xuất, không cần template ở máy.
4. Ghi phiên bản vào bảng ở [mục 15](#15-phiên-bản-đã-chốt).

Cách khác: `winget install --id GodotEngine.GodotEngine -e`.

### Quy tắc phiên bản

- Cả dự án dùng **một** phiên bản Godot; mọi máy và GitHub Actions (S12) dùng đúng phiên bản đó.
- Không mở dự án bằng bản Godot khác khi chưa định nâng cấp: Godot sẽ chuyển đổi file và khó quay lại.
- Chỉ nâng cấp giữa hai giai đoạn: tạo nhánh riêng, kiểm tra addon có hỗ trợ bản mới, chơi thử, rồi mới gộp vào `main`.

### Editor Settings nên chỉnh

Editor → Editor Settings:

| Mục | Giá trị |
|---|---|
| Text Editor → Behavior → Indent → Type | Tabs (mặc định, theo style guide GDScript) |
| Text Editor → Behavior → Files → Trim Trailing Whitespace On Save | Bật |
| Interface → Editor → Editor Language | Tùy chọn; để tiếng Anh thì dễ tra tài liệu hơn |

---

## 6. Máy 2 GPU: cho Godot dùng card rời

Windows hay để ứng dụng chạy bằng GPU tích hợp, làm FPS đo được thấp hơn thật.

1. **Settings → System → Display → Graphics** → Browse → chọn file `Godot_v..._win64.exe` (làm lại với bản `_console`) → **Options** → **High performance** → Save.
2. Cập nhật driver:
   - NVIDIA: qua NVIDIA App hoặc nvidia.com.
   - AMD (GPU tích hợp của Ryzen): qua AMD Software: Adrenalin Edition.
3. Kiểm tra: mở một dự án, xem tab **Output** ở dưới editor. Dòng đầu phải có dạng:
   ```text
   Vulkan 1.x.x - Forward+ - Using Device #0: NVIDIA - NVIDIA GeForce GTX 1650
   ```
   Nếu thấy `AMD Radeon` thì Godot vẫn đang dùng GPU tích hợp.
4. Khi cần thử preset thấp: đổi lựa chọn ở bước 1 sang **Power saving**, rồi mở lại Godot. Với bản build thì nhanh hơn: chạy `Heavenveil.exe --gpu-index 1` rồi bấm F11.

---

## 7. VS Code + godot-tools (tùy chọn)

Godot có sẵn trình sửa GDScript, đủ dùng. Chỉ làm mục này nếu muốn viết code trong VS Code.

1. VS Code → Extensions → cài **godot-tools** (Godot Tools).
2. Trong Godot: **Editor Settings → Text Editor → External**:
   - Use External Editor: bật.
   - Exec Path: `C:\Users\<tên>\AppData\Local\Programs\Microsoft VS Code\Code.exe` (hoặc `C:\Program Files\Microsoft VS Code\Code.exe`).
   - Exec Flags: `{project} --goto {file}:{line}:{col}`
3. Thêm vào `settings.json` của VS Code:
   ```json
   "godotTools.editorPath.godot4": "E:\\Tools\\Godot\\<phiên bản>\\Godot_v..._win64.exe",
   "[gdscript]": { "editor.insertSpaces": false, "editor.tabSize": 4 }
   ```
4. Gợi ý code và báo lỗi chỉ chạy khi **Godot editor đang mở dự án**. Cổng mặc định là 6005 (Editor Settings → Network → Language Server).

---

## 8. Công cụ vẽ pixel

| | Aseprite | Pixelorama |
|---|---|---|
| Giá | Trả phí một lần (Steam, itch.io), hoặc tự build từ mã nguồn | Miễn phí |
| Đưa ảnh vào Godot | Xuất PNG, hoặc addon **Aseprite Wizard** | Xuất PNG |
| Nên dùng khi | Ngân sách cho phép | Muốn bắt đầu ngay, không tốn tiền |

Aseprite Wizard chỉ chạy với Aseprite, không chạy với Pixelorama. Từ QĐ-019 nhân vật là mô hình 3D, nên công cụ vẽ pixel chỉ còn dùng cho ảnh khối, icon, UI.

**Quy ước file art**

- File gốc (`.aseprite`) lưu trong `art/`, đi qua Git LFS.
- Ảnh khối: mỗi khối một PNG 48×96, nửa trên là mặt trên, nửa dưới là mặt bên; 48 px = 1 m ([phong-cach-art.md](phong-cach-art.md), mục 5).

---

## 9. Tay cầm

- Nên dùng **tay cầm Xbox** (có dây hoặc Bluetooth): Windows nhận sẵn, Godot đọc đúng tên nút. Tay cầm PlayStation thường cũng dùng được, nhưng nên thử trước.
- Kiểm tra: `Win + R` → gõ `joy.cpl` → thấy tay cầm trong danh sách, bấm Properties thấy nút sáng khi bấm.
- Cần có từ S1, vì checklist S1 yêu cầu đi lại được bằng tay cầm.

---

## 10. Tạo dự án Godot và repo (làm 1 lần)

### 10.1 Tạo dự án

1. Mở Godot → Project Manager → **Create**:
   - Project Path: `E:\WorkSpace\Heavenveil` (thư mục repo; đường dẫn không dấu, không khoảng trắng).
   - Renderer: **Forward+**.
   - Version Control Metadata: **Git**.
   - Godot sẽ cảnh báo thư mục không trống (đã có tài liệu) — vẫn tạo được.
2. Tài liệu đã nằm trong `docs/`, có sẵn file `docs/.gdignore` nên Godot bỏ qua thư mục này. Không cần làm gì thêm.

### 10.2 Cấu trúc thư mục

Cây thư mục và ý nghĩa từng thư mục: [kien-truc.md](kien-truc.md), mục 2 (bản chính; sửa ở đó nếu đổi). Các thư mục con theo từng loại dữ liệu trong `data/` để importer tạo ở S7.

Tạo nhanh bằng PowerShell (Git không lưu thư mục rỗng nên mỗi thư mục có một file `.gitkeep`):

```powershell
$dirs = 'addons','autoload','data/classes','data/csv','dialogue',
        'actors/player/states','actors/enemies','actors/npcs',
        'components','combat','objects','levels/test','ui/theme',
        'vfx','shaders','audio/music','audio/sfx','audio/ambient',
        'art','tools','tests'
foreach ($d in $dirs) {
    New-Item -ItemType Directory -Force $d | Out-Null
    if (-not (Test-Path "$d/.gitkeep")) { New-Item -ItemType File "$d/.gitkeep" | Out-Null }
}
# data/csv chứa bảng số dạng CSV: .gdignore để Godot không nhập thành bản dịch
if (-not (Test-Path 'data/csv/.gdignore')) { New-Item -ItemType File 'data/csv/.gdignore' | Out-Null }
```

### 10.3 `.gitignore` và `.gitattributes`

Thay nội dung 2 file Godot vừa tạo bằng nội dung dưới đây.

**`.gitignore`**

```gitignore
# Godot 4: dữ liệu cache, tự tạo lại khi mở dự án
.godot/
/android/

# Bản build xuất ra
/export/
/build/

# Hệ điều hành
Thumbs.db
desktop.ini
.DS_Store
*.tmp

# Thiết lập cá nhân của công cụ
.claude/settings.local.json
.vscode

# KHÔNG bỏ qua: *.import, *.uid, export_presets.cfg, addons/
```

- **Phải commit** các file `*.import` — Godot 4 cần chúng để nhập asset đúng thiết lập.
- **Phải commit** các file `*.uid` — từ Godot 4.4, mỗi script và shader có một file `.uid` đi kèm để giữ tham chiếu khi đổi tên hoặc chuyển file.
- **Phải commit** `export_presets.cfg` — GitHub Actions cần file này ở S12. Bản build Windows/Linux không cần mật khẩu ký số; nếu sau này có, kiểm tra file trước khi commit.

**`.gitattributes`**

```gitattributes
# Văn bản: chuẩn hóa xuống dòng LF
* text=auto eol=lf
*.bat text eol=crlf
*.cmd text eol=crlf
*.ps1 text eol=crlf

# File nhị phân: lưu bằng Git LFS
*.png      filter=lfs diff=lfs merge=lfs -text
*.jpg      filter=lfs diff=lfs merge=lfs -text
*.jpeg     filter=lfs diff=lfs merge=lfs -text
*.webp     filter=lfs diff=lfs merge=lfs -text
*.aseprite filter=lfs diff=lfs merge=lfs -text
*.ase      filter=lfs diff=lfs merge=lfs -text
*.psd      filter=lfs diff=lfs merge=lfs -text
*.kra      filter=lfs diff=lfs merge=lfs -text
*.wav      filter=lfs diff=lfs merge=lfs -text
*.ogg      filter=lfs diff=lfs merge=lfs -text
*.mp3      filter=lfs diff=lfs merge=lfs -text
*.flac     filter=lfs diff=lfs merge=lfs -text
*.glb      filter=lfs diff=lfs merge=lfs -text
*.blend    filter=lfs diff=lfs merge=lfs -text
*.ttf      filter=lfs diff=lfs merge=lfs -text
*.otf      filter=lfs diff=lfs merge=lfs -text
*.exr      filter=lfs diff=lfs merge=lfs -text
*.hdr      filter=lfs diff=lfs merge=lfs -text
```

### 10.4 Commit đầu tiên và đẩy lên GitHub

```powershell
cd E:\WorkSpace\Heavenveil
git init -b main
git add .
git commit -m "S1-01 Khởi tạo dự án Godot"
gh repo create Heavenveil --private --source . --remote origin --push
```

Sau khi có file `.png` hoặc `.aseprite` đầu tiên, chạy `git lfs ls-files` — file đó phải có trong danh sách.

### 10.5 Project Settings (S1-02)

Project → Project Settings → bật **Advanced Settings** (góc trên bên phải) để thấy đủ mục.

| Mục | Giá trị | Ghi chú |
|---|---|---|
| Application → Config → Name | Thiên Mạc | Tên chính thức ([quyet-dinh.md](quyet-dinh.md), QĐ-015) |
| Application → Config → Version | 0.0.1 | Cách đánh số: [kiem-thu.md](kiem-thu.md), mục 9 |
| Application → Config → Use Custom User Dir | Bật | Save, cài đặt, log nằm trong `%APPDATA%\Heavenveil\` |
| Application → Config → Custom User Dir Name | Heavenveil | Không dấu, không khoảng trắng; đã cố định, không đổi nữa ([quyet-dinh.md](quyet-dinh.md), QĐ-010) |
| Display → Window → Size → Viewport Width / Height | 1920 / 1080 | |
| Physics → Common → Physics Interpolation | Bật | Thêm ở S1-05: màn hình trên 60 Hz không giật; quy tắc đi kèm: [quy-uoc.md](quy-uoc.md), mục 2 ([quyet-dinh.md](quyet-dinh.md), QĐ-016) |
| Rendering → Renderer → Rendering Method | forward_plus | Đã chọn khi tạo dự án |
| Rendering → Textures → Canvas Textures → Default Texture Filter | Nearest | Áp cho UI và 2D |
| Debug → GDScript → Untyped Declaration | Warn | Nhắc khai báo kiểu tĩnh |

**Texture pixel trong 3D** — sai chỗ này thì ảnh pixel bị nhòe hoặc lem màu:

- Project Settings → tab **Import Defaults** → chọn `Texture2D` → chỉnh rồi bấm **Save**:
  - Compress → Mode: **Lossless**
  - Mipmaps → Generate: **tắt** (xem lại ở S2 nếu khối ở xa bị nhiễu răng cưa)
  - Detect 3D → Compress To: **Disabled**
- Vật liệu của khối GridMap là `ShaderMaterial` dùng `shaders/toon.gdshader`; shader đã khai báo texture lọc nearest, không phải chỉnh thêm.
- Nhân vật là mô hình 3D (QĐ-019), không dùng Sprite3D. Nếu cần Sprite3D cho thứ khác: Billboard **Y-Billboard**, Alpha Cut **Discard**, Texture Filter **Nearest**, Pixel Size **0.0208333** (= 1/48, tức 48 px = 1 m).

### 10.6 Tên physics layer (S1-04)

Project Settings → **Layer Names → 3D Physics**: đặt tên 8 layer theo bảng ở [kien-truc.md](kien-truc.md), mục 12 (bản chính, có cả cột mask):

1 `world` · 2 `player` · 3 `enemy` · 4 `player_hitbox` · 5 `enemy_hitbox` · 6 `player_hurtbox` · 7 `enemy_hurtbox` · 8 `interactable`

README ở thư mục gốc đã có danh sách này và dẫn tới ma trận va chạm, đúng như việc S1-04 yêu cầu. Đổi layer thì sửa kien-truc.md trước, rồi sửa README.

### 10.7 Input Map (S1-03)

Project Settings → **Input Map** → thêm từng hành động, bấm `+` để gán phím và nút tay cầm. Danh sách hành động, phím mặc định và mã nút trong Godot: [kien-truc.md](kien-truc.md), mục 13 (bản chính, gồm cả `heavy_attack` và 4 hành động `aim_*` của cần phải).

- S1-03 chỉ cần 13 hành động đầu bảng (`move_*` tới `pause`); `heavy_attack` và `aim_*` thêm luôn cũng được, để trống phím của `heavy_attack`.
- Đặt **Deadzone** của 4 hành động `move_*` khoảng 0,2 để đi bằng cần analog mượt hơn; `aim_*` khoảng 0,5.

---

## 11. Clone về máy mới

Làm xong mục 3–9 trên máy mới, rồi:

```powershell
git lfs install
gh repo clone <tài-khoản-github>/Heavenveil E:\WorkSpace\Heavenveil
cd E:\WorkSpace\Heavenveil
git lfs pull
```

Mở Godot **đúng phiên bản đã chốt** → Project Manager → **Import** → chọn `project.godot`. Lần đầu mở mất vài phút để Godot nhập lại asset vào `.godot/`. Riêng lần này Output có báo `Error loading custom project theme`, vì Theme được nạp trước khi font kịp nhập; đóng dự án rồi mở lại là hết.

---

## 12. Công cụ dùng sau

| Công cụ | Dùng cho | Cần từ |
|---|---|---|
| Excel hoặc Google Sheets | Mở bảng tính cân bằng `docs/bang-can-bang.xlsx` ([du-lieu.md](du-lieu.md), mục 1); không bắt buộc, sửa thẳng CSV cũng được | S7 |
| Python 3 và thư viện `openpyxl` | Chạy `tools/data/sheet.py`: tách bảng tính ra CSV, dựng lại bảng tính. Cài thư viện: `py -m pip install openpyxl` | S7, khi dùng bảng tính |
| Addon Aseprite Wizard | Xuất ảnh từ Aseprite vào dự án; không bắt buộc | Khi có ảnh vẽ tay đầu tiên (icon, UI), nếu dùng Aseprite |
| Addon Dialogue Manager | Hội thoại | S11 |
| LimboAI (tùy chọn) | Behavior tree cho boss phức tạp | Giai đoạn 3 trở đi |
| Tài khoản Steamworks | Trang Steam | Giai đoạn 3, trước Demo |

**Cài addon:** tab **AssetLib** trong Godot → tìm → Download → Install vào `res://addons/` → Project Settings → **Plugins** → Enable. Commit cả thư mục `addons/`. Trước khi cài, xem addon có ghi hỗ trợ phiên bản Godot đang dùng không.

---

## 13. Kiểm tra cuối

- [ ] `git --version`, `git lfs version`, `gh auth status` đều chạy được, và đã đăng nhập GitHub.
- [ ] Clone repo sang một thư mục khác, mở bằng Godot và chạy được; ảnh hiển thị đúng (không phải file LFS pointer chỉ vài trăm byte).
- [ ] Tab Output của Godot ghi đang dùng NVIDIA GeForce GTX 1650.
- [ ] Tay cầm hiện trong `joy.cpl`.
- [ ] Ảnh pixel trên khối 3D và nhân vật sắc nét, không nhòe; bấm F12 thấy rõ khác biệt giữa có và không dựng hình pixel.

---

## 14. Lỗi hay gặp

| Hiện tượng | Nguyên nhân | Cách sửa |
|---|---|---|
| Ảnh pixel nhòe hoặc lem màu khi đặt lên khối 3D | Godot tự nén VRAM khi thấy ảnh dùng trong 3D | Import: Lossless, Detect 3D = Disabled, bấm Reimport; filter Nearest ([mục 10.5](#105-project-settings-s1-02)) |
| Dán code mẫu từ tài liệu thì báo "Mixed use of tabs and spaces" | Code mẫu thụt lề bằng dấu cách, Godot dùng tab | Trong script editor: Edit → Convert Indent to Tabs |
| Clone về, ảnh hỏng hoặc Godot báo lỗi nhập ảnh | Chưa bật LFS trước khi clone | `git lfs install`, rồi `git lfs pull` |
| `Error loading custom project theme` khi vừa clone về | Theme nạp trước khi Godot nhập xong font | Đóng dự án, mở lại |
| FPS thấp bất thường | Godot đang chạy bằng GPU tích hợp | [Mục 6](#6-máy-2-gpu-cho-godot-dùng-card-rời) |
| VS Code không gợi ý code | Godot editor chưa mở dự án, hoặc sai cổng | Mở dự án trong Godot; kiểm tra cổng 6005 |
| File CSV bảng cân bằng bị nhập thành bản dịch | Godot mặc định nhập `.csv` thành Translation | CSV phải nằm trong `data/csv/`, thư mục có file `.gdignore` ([mục 10.2](#102-cấu-trúc-thư-mục)); importer đọc thẳng file bằng `FileAccess` ([du-lieu.md](du-lieu.md), mục 1 và 4.14) |
| Gõ tiếng Việt trong Godot editor bị lỗi | Bộ gõ không tương thích | Viết thoại và ghi chú trong VS Code; thử bộ gõ khác |
| Godot hỏi chuyển đổi dự án khi mở | Mở bằng phiên bản Godot khác bản đã chốt | Đóng, không chuyển đổi; mở bằng đúng phiên bản |

---

## 15. Phiên bản đã chốt

Điền khi cài xong; mọi máy và CI dùng đúng các phiên bản này.

| Công cụ | Phiên bản | Ngày chốt |
|---|---|---|
| Godot (Standard) | 4.8-stable | 20/12/2026 |
| Git | | |
| Git LFS | | |
| Aseprite / Pixelorama | | |
| godot-tools (VS Code) | | |
| Aseprite Wizard (addon) | | |
| Python, openpyxl | 3.12, 3.1.5 | 26/12/2026 |
| Dialogue Manager (addon, từ S11) | 4.3.0 | 28/12/2026 |

Addon mới: ghi cả vào [CREDITS.md](../CREDITS.md), mục 2.
