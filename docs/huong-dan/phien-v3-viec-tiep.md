<!-- Mục đích: bàn giao việc còn lại của phiên V3 cho phiên làm việc sau (AI agent hoặc người). Viết 04/12/2026 ~01:05, lúc autopilot đang chạy trên máy dev. Đọc file này trước tiên. -->
# Phiên V3: việc còn lại (bàn giao)

Trạng thái lúc viết (04/12 ~01:05):
- ĐG1, LĐ2, LĐ8 và lượt A2 × KB2 đã xong. Kết quả ở [nhật ký Quang tuần 09](../nhat-ky/lam-viec/quang/tuan-09.md), mục "2026-12-03/04".
- `runs/v3-evidence/autopilot.sh` đang chạy tách khỏi phiên chat (setsid). Nó sẽ chạy A1 × KB1, A2 × KB1, VH2b có watcher, VH2c (`--stuck-s 660`), vh3-kill, VH4 ở 12,5 req/s; lưu `ALERTS`, events, log vLLM; ghi sha256; rồi gọi `release-vm.sh` để huỷ instance Vast 63908456. Dự kiến xong 03:15–03:30.
- Watchdog huỷ VM lúc 04:15 nếu máy còn. Credit Vast đủ tới khoảng 04:50.
- `runs/v3-evidence/poweroff-after.sh` tắt PC dev 2 phút sau khi VM đã huỷ và autopilot xong (chậm nhất 04:27). Theo yêu cầu của Quang.

## 0. Trạng thái cuối (04/12 ~02:45)

VM đã huỷ (kiểm `vastai show instances` rỗng lúc ~02:40) sau sự cố `destroy` thiếu `-y` (xem sổ chi phí trong `docs/nhat-ky/van-hanh.md`). `alerts.json` có 96 chuỗi; sha256 của 333 file ở `runs/v3-evidence/sha256.txt` (tính trước khi sửa `release-vm.sh` và trước các file log cuối). Watchdog, bộ ghi GPU đã dừng. Phần §1 dưới đây chỉ còn: xoá API key Vast và `.env.vastapi`.

## 1. Kiểm trước tiên

```bash
grep -E "ĐÃ HUỶ|LỖI" runs/v3-evidence/release.log
grep -E "\[autopilot\]|LỖI|thoát mã" runs/v3-evidence/session.log
~/.local/bin/vastai show instances      # phải rỗng
cat .vast/cost.log
```

- Không có "ĐÃ HUỶ" và `vastai show instances` còn máy: `runs/v3-evidence/release-vm.sh manual`, hoặc Destroy trên web Vast.
- Bước nào của autopilot lỗi: ghi vào nhật ký (Incidents), **không chạy lại** (máy đã trả).
- Xoá API key Vast trên web (Account → API Keys) và xoá file `.env.vastapi`.

## 2. Đọc kết quả, đối chiếu dự đoán

Dự đoán ở [phien-v3-kich-ban-luan-diem.md](phien-v3-kich-ban-luan-diem.md) §1. Mỗi LĐ ghi: dự đoán, số đo, khẳng định hay bác bỏ.

| LĐ | Dữ liệu | Cần tính |
|---|---|---|
| LĐ3 | `runs/v3-4070s/A1-KB1-1/attempt-*/` (metrics.csv.gz, pods_timeline.json); `runs/dg1-v3-4070s/S1-CONST3-1/` | GPU util ở λ = 3 (≥ 95%?); A1 × KB1 lên 4 replica? GPU-giờ A1 so với A2 × KB1 (≥ 85% của 4 GPU?) |
| LĐ4 | `runs/v3-4070s/A2-KB2-1/attempt-*/` | Pod mới Ready ≤ 120 s (ảnh: 90–100 s); SLO attainment pha đỉnh (65–90%?); hàng đợi pod cũ ≥ 10 × pod mới; tỷ lệ request mới vào pod cũ 20–30% |
| LĐ5 | `runs/v3-4070s/A2-KB1-1/` | A2 giữ 1 replica, GPU-giờ khoảng 25% |
| LĐ6 | `runs/v3-evidence/watch-vh2b/pods.tsv`, `logs/` | Mỗi pod cũ: từ `deleting=yes` tới `GONE` (< 150 s?); dòng cuối log vLLM sau SIGTERM |
| LĐ7a | `runs/v3-evidence/vh-vh2c.txt`, `alerts.json` | `LLMPodPending` firing sau 10–11 phút? |
| LĐ7b | `runs/v3-evidence/vh-vh3-kill.txt` | `ready_before = 2`; số lỗi < 40? |
| LĐ7c | `runs/v3-evidence/vh-vh4.txt` | Fallback ≤ 30 s; SLO trong lúc chặn ≥ 95%? |
| LĐ7d | `runs/v3-evidence/alerts.json` | Bảng cảnh báo đã kêu theo từng kịch bản |

Cũng kiểm bằng số câu "GPU util 100% ngay ở λ = 3" (đang đọc từ ảnh).

## 3. Ảnh

- Xem từng ảnh trong `runs/v3-evidence/shots/` (danh sách ở `INDEX.tsv`). Đối chiếu yêu cầu "Phải thấy" ở [phien-v3-kich-ban-chup.md](phien-v3-kich-ban-chup.md) §2.
- Lưu ý: ảnh A3 (`v3-a3-slo-cost-a2kb2.png`) chụp lúc 00:47 với `to` = t_end + 5 phút, nên 5 phút cuối trống. Nếu cần, chụp lại không được nữa (máy đã trả): ghi vào INDEX.tsv.
- Chép ảnh chọn sang `docs/images/anh-chup/v3-*.png`, kiểm không lộ IP/token, đánh dấu [x] ở [hinh-can-bo-sung.md](../luan-van/hinh-can-bo-sung.md).
- Thiếu A4 (Telegram) vì không có `.env`. B1 (trang Vast) chưa chụp: thay bằng `runs/v3-evidence/vast-charges.json` + dòng `.vast/cost.log`.

## 4. Ghi chép và commit

1. Nhật ký Quang tuần 09: mục mới "Phiên V3 nửa sau (autopilot)" với kết quả §2, sự cố, chi phí cuối.
2. `docs/nhat-ky/van-hanh.md`: mục VH2b/VH2c/VH3/VH4 trên V3; cập nhật dòng V3 trong sổ chi phí (số cuối từ `vastai show invoices-v1 --charges` sau 07:00 ngày 04/12, hoặc `.vast/cost.log`) và cộng V3 vào bảng ước tính AWS/GCP.
3. Đối chiếu giá AWS `g6.12xlarge` và GCP `g2-standard-48` với trang giá chính thức.
4. Mở PR nhánh `docs/q-mh-4gpu-plan` → `main`. Nhắn Trình duyệt ADR-008.

## 5. Viết luận văn (05–06/12)

Theo [phien-v3-kich-ban-luan-diem.md](phien-v3-kich-ban-luan-diem.md) §3: mục 5.8 mới, sửa 5.2, 5.5.1–5.5.2, 5.6 (chi phí + câu mẫu ở sổ chi phí), 5.7, 6.1, 1.2, Phụ lục E.6, G. Câu cần sửa khi đã có ảnh GPU thật: [hinh-can-bo-sung.md](../luan-van/hinh-can-bo-sung.md) §3.

Tuỳ chọn (ưu tiên thấp, ở nhà, không tốn tiền): ảnh Argo CD H1, H2 ([phien-v3-kich-ban-chup.md](phien-v3-kich-ban-chup.md) §5).

## 6. Kết quả đã đọc trong đêm 04/12 (sơ bộ, kiểm lại bằng công cụ phân tích)

| LĐ | Đo được | So với dự đoán |
|---|---|---|
| LĐ3 | A1 × KB1: lên 4 replica (đủ 4 Ready ở giây 323); GPU-giờ 0,624 = 76% mức tối đa. GPU util 100% khi chỉ 1 pod ở 0,5 C (`gpu-timeline.csv`, lượt A2 × KB1) | lên 4: đạt; ≥ 85%: **không đạt** (phần lên dần 5,4 phút trong lượt 12 phút) |
| LĐ4 | A2 × KB2: 3 pod mới Ready 1,50–1,67 phút; SLI TTFT cửa sổ 5 phút tụt còn ~57% (ảnh A3); `LLMSLOBurnFast` firing ~00:28–00:36; đỉnh 1298 request đồng thời; GPU-giờ 1,103 = 68% | Ready ≤ 120 s: đạt; SLO pha đỉnh 65–90%: có vẻ **thấp hơn** (đọc từ ảnh, tính lại); hàng đợi pod cũ: chưa tính |
| LĐ5 | A2 × KB1: giữ 1 replica, GPU-giờ 0,203 = 25%; A1 tốn gấp 3,1 lần | đạt đúng |
| LĐ6 | VH2b: pod cũ từ lúc xoá tới lúc biến mất 25–30 s (20 s preStop + vLLM tắt êm); log có `[shutdown] … Application shutdown complete`; 3753 request, 0 lỗi; rollout 513 s | < 150 s: đạt rõ |
| LĐ7a | VH2c: `LLMPodPending` pending 01:53:45, **firing 02:03:45** (đúng `for: 10m`), hết 02:05:15; SLO 100% suốt; 4708 request, 0 lỗi. Ảnh `v3-vh2c-slo-cost-alerts.png` | đạt; lần đầu cảnh báo này kêu trên GPU thật |
| LĐ7b | vh3-kill với 2 pod: **17 lỗi**/1842 (8 StreamError, 8 ConnectError, 1 HTTPStatus); container Ready lại sau 93 s | < 40: đạt (V2: 129 với 1 pod) |
| LĐ7c | VH4 ở 12,5 req/s: A2 đã ở 4 replica **trước** khi chặn nên script chấm FAIL; KEDA vào fallback sau 23 s; 8822 request, 0 lỗi | fallback ≤ 30 s: đạt; "lên 4 replica": **không kiểm được** do chọn tải 2 C (lỗi thiết kế của kịch bản, ghi thẳng ở 5.8; V2 đã kiểm ở 0,5 C) |

Bằng chứng thêm lấy trong đêm: `runs/v3-evidence/gpu-timeline.csv` + `gpu-procs.txt` (nvidia-smi 15 s từ 01:26), `config/` (ScaledObject threshold 44, HPA, Deployment, PrometheusRule, node allocatable `nvidia.com/gpu: 4`, image ID mọi pod; đã kiểm không chứa giá trị bí mật), ảnh thêm: `v3-a3-slo-cost-a2kb2-full.png` (thay A3 cũ), `v3-a2kb2-serving-gpu-full.png`, `v3-a1kb1-slo-cost.png`, `dg1-full-slo-cost.png`, `session-overview-autoscaling.png`, `v3-vh2c-slo-cost-alerts.png`.

## 7. Đã xong sáng 04/12 (số chính thức, thay số sơ bộ ở §6)

- §1–§4 xong, trừ mở PR (lệnh `gh pr create` bị chặn trong phiên agent; Quang tự mở) và đối chiếu giá AWS/GCP với trang chính thức (Quang).
- Số chính thức (`analysis.build_tables`, `analysis.dg2_a2` trên `runs/v3-4070s`; bảng ở `runs/v3-4070s/tables/`): A2 × KB2 SLO pha spike **66,8%** (đạt 65–90%; ảnh đọc 57% là cửa sổ 5 phút), pod mới Ready 107 s, hàng đợi pod cũ 1124 / pod mới ≤ 13, pod cũ nhận 25,8% request mới; GPU util λ = 3: 99,9%. A1 × KB1 GPU-giờ 0,70, A2 × KB1 0,20 (gấp 3,5). Chi tiết: nhật ký Quang tuần 09, mục 04/12.
- Quyết định của Quang: phần không đạt của phiên (VH4, ảnh A4, A7) **không đưa vào luận văn**; vẫn giữ trong nhật ký theo AGENTS.md. Dự đoán bị bác bỏ (LĐ1 C vượt khoảng, LĐ3 GPU-giờ 76% < 85%, LĐ8 TTFT p95) vẫn báo cáo ở 5.8 theo ADR-008 E4.
- Việc tiếp theo: §5 (viết luận văn).

## 8. Đính chính (04/12, lúc viết 5.8)

LĐ3: số 76% ở §6 và §7 là số đọc sơ bộ. Theo `build_tables`, A1 × KB1 dùng 0,70 / 0,80 GPU-giờ = 88% mức 4 replica suốt lượt, nên dự đoán ≥ 85% **đạt**. Chi tiết ở nhật ký Quang tuần 09, mục "Viết mục 5.8". §5 (viết luận văn) đã xong trên nhánh `docs/q-luan-van-v3`.
