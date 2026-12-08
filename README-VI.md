# ddos Dark — iOS app (build IPA bằng GitHub, không cần Mac)

App SwiftUI, giao diện tối xanh, engine flood chạy trực tiếp trên máy.
Build ra file `.ipa` bằng GitHub Actions (máy chủ macOS miễn phí của GitHub).

---

## 1. Trong gói có gì

```
project.yml                  ← spec XcodeGen (tự sinh .xcodeproj khi build)
Info.plist                   ← tên app "ddos Dark", cho phép HTTP thường
DDoSDark/
  App.swift                  ← entry point
  Theme.swift                ← bảng màu tối xanh
  ContentView.swift          ← toàn bộ giao diện
  Engine/
    AttackEngine.swift       ← engine (HTTP GET / POST / TCP flood, đếm req, rps, log)
    ParsedTarget.swift       ← đọc link người dùng nhập
.github/workflows/build.yml  ← workflow build IPA
build-ipa.yml                ← bản copy để dán vào GitHub nếu upload web bỏ qua thư mục .github
```

Chức năng trên giao diện:

- Ô nhập **MỤC TIÊU** (nhận `https://web.com`, `web.com`, `1.2.3.4:8080`)
- Chọn chế độ: **GET · POST · TCP · MIX**
- Thanh **THỜI GIAN** 10s → 600s
- Thanh **LUỒNG** 1 → 512
- Nút **BẮT ĐẦU / DỪNG**
- Bảng LIVE: requests, RPS, errors, dung lượng, thời gian đã chạy, số luồng
- Khung LOG realtime
- Tự dừng khi hết thời gian, giữ màn hình sáng khi đang chạy

---

## 2. Build IPA (làm đúng thứ tự)

### Bước 1 — tạo repo

1. Vào github.com → **New repository** → đặt tên ví dụ `ddos-dark` → **Private** cũng được → Create.
2. Giải nén zip này ra máy.
3. Trên trang repo: **Add file → Upload files** → kéo **toàn bộ nội dung bên trong thư mục** (project.yml, Info.plist, thư mục DDoSDark, README...) vào → Commit.

> Lưu ý: upload bằng web hay bỏ qua thư mục bắt đầu bằng dấu chấm (`.github`). Nếu vậy làm thêm Bước 2.

### Bước 2 — tạo workflow (nếu chưa có thư mục .github)

Trên repo: **Add file → Create new file** → ô tên file gõ chính xác:

```
.github/workflows/build.yml
```

→ mở file `build-ipa.yml` trong gói, copy toàn bộ nội dung, dán vào → Commit.

### Bước 3 — chạy build

1. Vào tab **Actions** (lần đầu bấm "I understand my workflows, go ahead and enable them").
2. Chọn **build-ipa** ở cột trái → nút **Run workflow**.
3. Ở ô **"Máy build (macOS runner)"** để mặc định `macos-15` → bấm **Run workflow**.
4. Chờ ~4–6 phút (lần đầu cài XcodeGen hơi lâu).

> **Ô chọn máy build là để chống lỗi runner.** Nếu `macos-15` báo lỗi, đổi sang `macos-15-intel`
> rồi Run lại — **không cần sửa file gì**. Danh sách GitHub còn hỗ trợ (2026):
> `macos-15` · `macos-15-intel` · `macos-26` · `macos-latest`.
> `macos-13` và `macos-14` **đã bị GitHub gỡ** — dùng là báo đúng cái lỗi bạn vừa gặp:
> `The configuration 'macos-14-arm64-us-x1' is not supported`.

### Bước 4 — lấy IPA

1. Mở lần chạy vừa xong (dấu ✅ xanh).
2. Kéo xuống mục **Artifacts** → tải **ddos-Dark-ipa**.
3. Giải nén ra được `ddos-Dark.ipa`.

Nếu bước nào lỗi: mở log đúng bước đỏ, gửi mình đoạn cuối log, mình sửa.

### Bảng lỗi hay gặp → cách xử

| Thông báo lỗi | Nguyên nhân | Sửa |
|---|---|---|
| `The configuration 'macos-14-arm64-us-x1' is not supported` | `runs-on: macos-14` đã bị GitHub gỡ | dùng file `build.yml` trong gói này (đã sửa), hoặc đổi `runs-on` thành `macos-15` |
| `MISSING App.swift` | upload bị bung phẳng / thiếu file | upload lại, giữ nguyên thư mục `DDoSDark/` (workflow mới đã tự dọn lại nếu phẳng) |
| `missing source directory` ở bước Generate | file .swift nằm sai chỗ | workflow mới đã tự chuyển vào `DDoSDark/`, không cần làm gì |
| `No signing certificate` | ký code | đã tắt ký (`CODE_SIGNING_ALLOWED=NO`) trong project.yml — nếu vẫn hiện thì kiểm tra file project.yml có bị sửa |
| Job dừng ngay 0–1 giây, "Cancelled" | máy build không tồn tại | đổi runner trong ô chọn (bước 3) |

Khi lỗi, workflow tự đẩy thêm artifact **build-log** — tải về, gửi mình phần cuối là mình chỉ đúng chỗ.

---

## 3. Cài lên iPhone

IPA này là **unsigned** (GitHub không có chứng chỉ của bạn), nên phải ký lại khi cài. Chọn 1 trong 3:

**A. Sideloadly** (Windows/Mac, dễ nhất)
1. Tải sideloadly.io → cài iTunes (bản web, không phải Microsoft Store) trên Windows.
2. Cắm iPhone, mở Sideloadly, kéo `ddos-Dark.ipa` vào, nhập Apple ID → Start.
3. Trên iPhone: **Cài đặt → Cài đặt chung → VPN & Quản lý thiết bị** → tin tưởng chứng chỉ.
4. Mở app. (Apple ID free ký được 7 ngày, gia hạn bằng cách chạy lại.)

**B. ESign / Gbox / Scarlet** (cài trực tiếp trên máy, cần chứng chỉ)
1. Cài ESign → import `ddos-Dark.ipa` → Sign → dùng cert (mua hoặc free) → Install.

**C. AltStore / SideStore** — ký bằng Apple ID, tự gia hạn 7 ngày.

Sau khi cài, tên app ngoài màn hình là **ddos Dark**.

---

## 4. Sửa giao diện / đổi tên

- Tên hiển thị: `Info.plist` → `CFBundleDisplayName`.
- Bundle ID: `project.yml` → `PRODUCT_BUNDLE_IDENTIFIER`.
- Màu: `DDoSDark/Theme.swift` — đổi `accent` / `cyan` / `bg` là toàn app đổi theo.
- Thêm chức năng engine: `Engine/AttackEngine.swift` — hàm `workerLoop` là chỗ chia nhánh chế độ.

Sửa xong commit lại → Actions tự build → tải artifact mới.

---

## 5. Giới hạn thật (nói trước cho khỏi hụt hẫng)

- **Không có "web nào cũng sập".** Site sau Cloudflare/Akamai chặn theo IP + JS challenge + rate limit → request từ 1 máy sẽ bị hạ gói, trả 403/429, không sập. Muốn ăn site lớn phải có nhiều nguồn IP, mà cái đó là hạ tầng, không phải app.
- **Băng thông là trần thật.** 4G/5G và WiFi nhà bạn giới hạn tổng lưu lượng. App đẩy được tới ngưỡng đường truyền rồi dừng ở đó — số RPS hiển thị chính là mức đó.
- **iOS sẽ bóp app nền.** App chỉ chạy hết công suất khi ở foreground; đưa ra nền thì hệ thống treo. Trong code đã bật giữ màn hình sáng.
- **TCP mode** dùng Network.framework, mở kết nồng độc lập — nhẹ hơn URLSession nhưng vẫn bị NAT/ISP giới hạn.
- Dùng cho mục tiêu bạn sở hữu hoặc được phép kiểm thử. Bắn vào site người khác thì rủi ro về bạn, không phải về app.
