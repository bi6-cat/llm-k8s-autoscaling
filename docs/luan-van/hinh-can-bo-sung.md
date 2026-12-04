<!-- Mục đích: danh sách chỗ trong luận văn nên có thêm hình (ảnh chụp từ phiên minh hoạ MH, hoặc hình đã có sẵn trong repo nhưng chưa chèn), và câu chữ phải sửa khi đã có ảnh. Dùng để sửa luận văn sau phiên MH. Người viết: Quang (AI agent soạn 03/12/2026, đọc theo bản nguồn tại commit c0d0bf1). File không ghép vào .docx (tên không bắt đầu bằng số). -->
# Hình cần bổ sung cho luận văn

Kế hoạch phiên thuê máy để lấy ảnh và video: [phien-minh-hoa-4gpu.md](../huong-dan/phien-minh-hoa-4gpu.md). Mã A1–A8, V1–V2 dưới đây là mã sản phẩm ở §2 của kế hoạch đó.

Đánh dấu `[x]` khi đã chèn, ghi số hình thật sau khi ghép. Số dòng là số dòng ở commit `c0d0bf1`, sẽ lệch khi file đổi: tìm theo câu trích.

**Lưu ý trang:** bản nộp hiện có thân bài khoảng 73 trang (trang 14–86), trần 85 ([Kế hoạch §11.1](../chi-tiet/06-ke-hoach-quan-ly.md#111-dàn-ý-luận-văn)). Mỗi ảnh dashboard chiếm gần một trang. Vì vậy ảnh dashboard để ở **Phụ lục G**, thân bài chỉ thêm tối đa 2–3 hình nhỏ, chọn theo cột "Ưu tiên".

## 1. Ảnh lấy từ phiên MH (cần thuê GPU)

| | Ưu tiên | Chèn vào | Nhắc trước hình ở đâu | Ảnh | Chú thích mẫu |
|---|---|---|---|---|---|
| [x] | 1 | Phụ lục G, thay G.2 ([g-anh-dashboard.md](phu-luc/g-anh-dashboard.md) dòng 27) | Đoạn G.2 dòng 24 | A1 | "Dashboard Autoscaling trong một lượt A2 × KB2 trên VM 4 × RTX 4070 SUPER (phiên V3, 04/12/2026): số replica đi từ 1 lên 4 rồi về 1." |
| [x] | 1 | Phụ lục G, thay G.1 (dòng 17) | Đoạn G.1 dòng 14 | A2 | "Dashboard Serving và GPU lúc đỉnh tải của lượt A2 × KB2 (phiên V3): hàng đợi dồn ở pod có sẵn, bốn GPU đều bận." |
| [x] | 1 | Phụ lục G, thay G.3 (dòng 37) | Đoạn G.3 dòng 34 | A3 | "Dashboard SLO và chi phí sau lượt A2 × KB2 (phiên V3): burn rate vượt 4 và cảnh báo `LLMSLOBurnFast` kêu." |
| [x] | 1 | 5.3.3, ngay sau đoạn giải thích Hình 5.2 ([05-03-autoscaling-so-voi-tinh.md](05-03-autoscaling-so-voi-tinh.md) mục 5.3.3, đoạn "Hình 5.2 cho thấy nguyên nhân là hàng đợi dồn vào pod có sẵn") | Thêm một câu dẫn: "Phụ lục G có ảnh dashboard của một lượt tương tự trên GPU thật." | A2 (đặt ở phụ lục, chỉ dẫn chéo) | Không thêm hình vào thân bài; Hình 5.2 đã vẽ từ số V2 |
| – | – | ~~4.6.2: ảnh Telegram A4~~ bỏ: phiên V3 không có `.env` nên Alertmanager không gửi được tin | – | A4 | – |
| [x] | 2 | 5.3.1, sau đoạn "Trong ma trận so sánh, hành vi này làm A1 chạy gần như cấu hình tĩnh" | Câu dẫn tới hình | A5 + A6 ghép đôi | "Số replica của A1 (trái) và A2 (phải) với cùng tải 0,5 C (phiên V3): A1 lên 4 replica, A2 giữ 1." Nếu thiếu chỗ: đưa vào Phụ lục G và dẫn chéo |
| – | – | ~~5.5.2: ảnh VH4 (A7)~~ bỏ: VH4 trên V3 không kiểm được bước lên 4 replica | – | A7 | – |
| – | – | 5.5.1, đoạn VH2 ca (b) | Câu dẫn | A8 | Đặt ở Phụ lục G, thân bài chỉ dẫn chéo | Bỏ 04/12: Phụ lục G đủ dài; số VH2b đã ở 5.8 và 5.5.1.
| – | – | Video bảo vệ: bỏ, không quay (quyết định 03/12) | – | V1, V2 | – |

### Ảnh đã có từ phiên V3 (04/12/2026)

Ảnh chép sẵn ở `docs/images/anh-chup/`; ảnh thô và khoảng thời gian từng ảnh ở `runs/v3-evidence/shots/INDEX.tsv`. Cột đầu bảng trên vẫn là "đã chèn vào luận văn chưa".

| Mã | File | Ghi chú |
|---|---|---|
| A1 | `v3-a1-autoscaling-a2kb2.png` | 1 → 4 → 1; cold start 3 pod mới 1,50–1,67 phút |
| A2 | `v3-a2-serving-gpu-a2kb2.png` | phút 3–16; hàng đợi chỉ ở pod cũ (đỉnh ~1100), 4 GPU 100% |
| A3 | `v3-a3-slo-cost-a2kb2.png` | `LLMSLOBurnFast` firing, ngân sách lỗi TTFT −389% |
| A5 | `v3-a5-autoscaling-a1kb1.png` | A1 lên 4 replica ở 0,5 C |
| A6 | `v3-a6-autoscaling-a2kb1.png` | A2 giữ 1 replica cùng tải |
| A8 | `v3-a8-autoscaling-vh2b.png` | rolling update 4 pod, không Pending |
| mới | `v3-dg1-serving-gpu.png` | 8 mức ĐG1 trên một trục; GPU util 100% từ 3 req/s; preemption 0. Cho 5.8 |
| mới | `v3-vh2c-slo-cost-alerts.png` | `LLMPodPending` pending → firing đúng 10 phút, SLO vẫn 100%. Cho 5.5.1 |

## 2. Hình đã có trong repo nhưng chưa chèn (không cần thuê máy)

Các hình dưới đây vẽ từ dữ liệu đã có (V2, máy nhà, simulator) hoặc là sơ đồ nhóm tự vẽ. Chèn được ngay, nhưng **phải soát nội dung khớp cái đã làm** trước khi chèn, vì nhiều sơ đồ vẽ từ trước V2.

| | Ưu tiên | Hình | Chèn vào | Cần soát hoặc sửa gì trước |
|---|---|---|---|---|
| [ ] | 1 | `analysis/figures/lt6-gpu-util.svg` (LT6: GPU utilization theo L, đường 1 − e^−L và số đo) | 5.3.1, đoạn "Ở cluster nhà, mô hình khớp số đo trong một sai số chuẩn" | Chữ trong hình bằng tiếng Việt, trục có đơn vị; chú thích ghi môi trường đo (cluster nhà, không phải V2) |
| [ ] | 2 | `analysis/figures/v2-dg2/c3-gpu-cloud.svg` (GPU-giờ theo cấu hình, V2) | 5.3.2 | Có trùng thông tin với Bảng 5.2 và Hình E.1 không; trùng thì bỏ |
| [ ] | 2 | `analysis/figures/v2-dg2/c2-slo-cloud.svg` (SLO attainment theo cấu hình, V2) | 5.3 hoặc Phụ lục E | Như trên |
| [ ] | 2 | `analysis/figures/lt8-burn.svg` (LT8 trên simulator) | 5.5.3, đoạn thời gian tới page | Chú thích ghi rõ là simulator |
| [ ] | 3 | `analysis/figures/lt5-little.svg`, `lt7-hpa.svg` | 5.2 (Little), 5.3.3 (trễ HPA) | Có cần không, khi Bảng 5.1 đã có cột Little và Bảng E.2 đã có thời gian phản ứng |
| [ ] | 1 | `docs/images/16-rolling-update-gpu.svg` (maxSurge 1 kẹt khi hết GPU, maxSurge 0 không kẹt) | 3.4.2, đoạn "Nhóm chọn xoá trước, tạo sau" | Khớp 4 GPU, `maxSurge: 0, maxUnavailable: 1` của bản cuối |
| [ ] | 2 | `docs/images/04-vong-lap-autoscaling.svg` (vòng phát hiện và thực thi; cold start chiếm phần lớn độ trễ) | 2.4, đoạn "Trễ phản ứng", hoặc 3.3.2 | Chu kỳ ghi trong hình phải là 5 s scrape, 5 s HPA (Bảng 3.5) |
| [ ] | 2 | `docs/images/13-graceful-shutdown.svg` (preStop và gỡ Endpoints chạy song song) | 3.4.2 | **Phải sửa trước khi chèn:** tiêu đề hình viết "vLLM chỉ làm nốt request khi có --shutdown-timeout lớn hơn 0", trái với kết quả ở 4.5 (vLLM không dừng khi nhận SIGTERM; grace period 180 s mới giữ request) |
| [ ] | 3 | `docs/images/12-cold-start-chi-tiet.svg` (tám pha cold start) | 3.4.1 | Trùng một phần Bảng 3.6 và Hình 5.3; chỉ chèn nếu còn chỗ |
| [ ] | 3 | `docs/images/14-flapping.svg` | 3.3.2, đoạn cửa sổ ổn định | Có ích cho câu hỏi của hội đồng hơn là thân bài; cân nhắc đưa vào slide |
| – | – | `08-kich-ban-tai.svg`, `17-quy-trinh-danh-gia.svg` | Không chèn | Đã quyết định bỏ (trùng Bảng 3.8; quy trình lượt đã ở 4.7), theo [nguon-tu-lieu.md](nguon-tu-lieu.md) |

## 3. Câu chữ phải sửa khi đã có ảnh trên GPU thật

Chỉ sửa khi đã có ít nhất A1–A3. Nếu phiên MH không làm được, giữ nguyên mọi câu dưới đây.

| | File, vị trí | Hiện viết | Sửa thành (gợi ý) |
|---|---|---|---|
| [x] | [01-02-muc-tieu-pham-vi.md](01-02-muc-tieu-pham-vi.md) dòng 41 | "Dữ liệu của phiên đo chính được đóng băng trước khi viết chương đánh giá, và phép thử bổ sung sau đó chạy trên simulator." | Thêm: "…; riêng ảnh dashboard và video minh hoạ được chụp trong một lần thuê máy ngắn sau ngày đóng băng, không dùng làm số đo." |
| [x] | [04-06-giam-sat-canh-bao.md](04-06-giam-sat-canh-bao.md) dòng 31 (mục 4.6.1, đoạn sau Bảng 4.6) | "Ở máy nhà, Argo CD đã áp đủ ba bộ quy tắc và ba ConfigMap dashboard, nhưng nhóm chưa chụp được dashboard khi chạy trên GPU thật. Yêu cầu về ba dashboard vì vậy mới đạt một phần. Phụ lục G có ảnh ba dashboard chụp trên simulator…" | "Phụ lục G có ảnh ba dashboard chụp trên VM 4 GPU trong một lượt scale từ 1 lên 4 replica." Giữ câu về simulator nếu vẫn giữ ảnh simulator |
| [x] | [05-06-bang-nghiem-thu.md](05-06-bang-nghiem-thu.md) dòng 21 (Bảng 5.4, dòng F5) | "Đủ 3 dashboard, ảnh trên simulator ở Phụ lục G; chưa chụp trên GPU thật" · "Đạt một phần" | "Đủ 3 dashboard, ảnh trên GPU thật ở Phụ lục G" · "Đạt" |
| [x] | [05-06-bang-nghiem-thu.md](05-06-bang-nghiem-thu.md) dòng 52 | "Nhóm cũng chưa chụp dashboard trên GPU thật…" | Bỏ vế này |
| – | [05-06-bang-nghiem-thu.md](05-06-bang-nghiem-thu.md) dòng 22 (F6) | "Tin page và tin báo hết tới bot thật trên simulator; trong V2 chưa gửi được" | Nếu có A4: thêm "và từ VM thuê (phiên minh hoạ)" | Bỏ: không có A4.
| [x] | [06-01-ket-luan.md](06-01-ket-luan.md) dòng 8 | "Phần còn thiếu nằm ở khâu kiểm chứng, ví dụ chưa chụp dashboard trên GPU thật và chưa có tổng chi phí thuê." | "…ví dụ T7 chưa chạy và chưa có tổng chi phí thuê." Sửa cả comment nguồn ở dòng 10 |
| [x] | [00-00-mo-dau.md](00-00-mo-dau.md) dòng 44 | "…cùng ảnh chụp dashboard trên simulator." | "…cùng ảnh chụp dashboard." |
| [x] | [phu-luc/g-anh-dashboard.md](phu-luc/g-anh-dashboard.md) toàn file | Tiêu đề "Phụ lục G. Ảnh chụp dashboard trên simulator"; đoạn mở đầu giải thích vì sao dùng simulator | Đổi tên file và tiêu đề thành "Phụ lục G. Ảnh chụp dashboard"; viết lại đoạn mở đầu (phiên MH là gì, vì sao sau ngày đóng băng, số trong ảnh không dùng làm số đo); thêm G.4, G.5 nếu có A7, A8. Ảnh simulator: bỏ, hoặc giữ một ảnh để so khi không có GPU (hàng GPU "No data") |
| [x] | [05-07-han-che-phep-do.md](05-07-han-che-phep-do.md) | Không nhắc phiên MH | Thêm một câu: ảnh ở Phụ lục G từ một lượt khác V2, nên số trên ảnh có thể khác Bảng 5.2 |
| [x] | Danh mục mã định danh ([phan-dau/02-*.md](phan-dau/)) | Có V0, V1, V2 | Thêm dòng "MH: lần thuê VM 4 GPU sau ngày đóng băng, chỉ để chụp ảnh và quay video; Phụ lục G" |
