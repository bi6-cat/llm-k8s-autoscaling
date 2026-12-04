<!-- Mục đích: nhật ký làm việc của Quang, tuần 09 (30/11–06/12/2026). -->
# Nhật ký Quang – tuần 09 (30/11–06/12/2026)

## 2026-12-03 – Kế hoạch phiên minh hoạ MH trên VM 4 GPU, danh sách hình cần bổ sung

- **Task:** Q2, Q7 (phiên cloud), chung (luận văn) · **Environment:** none
- **Done:** đọc bản luận văn nộp thử (PDF 116 trang) và bản nguồn `docs/luan-van/` ở commit `c0d0bf1`; soát hình đang chèn và hình có trong repo mà chưa chèn; viết kế hoạch [`docs/huong-dan/phien-minh-hoa-4gpu.md`](../../../huong-dan/phien-minh-hoa-4gpu.md) và danh sách [`docs/luan-van/hinh-can-bo-sung.md`](../../../luan-van/hinh-can-bo-sung.md).
- **Decision:**
  - Thuê lại VM 4 GPU khoảng 3,5 giờ (04/12, chậm nhất sáng 05/12) **chỉ để chụp ảnh và quay video**, không đo lại; số chương 5 giữ nguyên từ V2. Lý do: Kế hoạch đóng băng dữ liệu 22/11; F5 hiện chỉ có ảnh simulator ("Đạt một phần"); bảo vệ cần video scale trên GPU thật. Cần ghi ADR-008 trước khi thuê.
  - Đặt tên phiên **MH**, không dùng V3 vì tờ trình nâng cấp V3 (`docs/bao-cao/de-xuat-v3/`) đã dùng tên này.
  - Ưu tiên máy 4 × RTX 4060 Ti như V2 để giữ C = 3,5 req/s và threshold 37; chấp nhận 4 × A4000 mà không đo lại ĐG1.
  - Thứ tự lượt: A2 × KB2 trước (đủ ảnh P1 và video), rồi A1 × KB1, A2 × KB1, VH4, VH2b nếu còn giờ.
- **Results:** chưa chạy gì trên máy thuê. Phát hiện khi soát: máy dev chưa có `.env` (thiếu token Telegram, đây cũng là nghi vấn lỗi gửi tin ở V2) và chưa có `ffmpeg`; `google-chrome` có sẵn. Hình có sẵn chưa chèn: LT5–LT8, `c2-slo-cloud`, `c3-gpu-cloud`, sơ đồ 04, 12, 13, 14, 16. Sơ đồ 13 (graceful shutdown) ghi vLLM làm nốt request nhờ `--shutdown-timeout`, trái với kết quả ở 4.5, phải sửa trước khi chèn. Câu ở 06-01 dòng 8 và 4.6.1 vẫn ghi "chưa chụp dashboard trên GPU thật".
- **Links:** nhánh `docs/q-mh-4gpu-plan`.
- **Thesis:** Phụ lục G (thay ảnh simulator), 5.3.1, 5.3.3, 4.6.2, 5.5.1–5.5.3, Bảng 5.4 dòng F5; video và slide bảo vệ.

## 2026-12-03 – Kiểm VM 4 × RTX 4070 SUPER, kịch bản luận điểm phiên V3

- **Task:** Q2, Q6, Q7 · **Environment:** V3 (VM thuê, chưa dựng cluster)
- **Done:** gắn VM thuê qua web (`vast.sh attach`), chạy `probe.sh`; viết [`docs/huong-dan/phien-v3-kich-ban-luan-diem.md`](../../../huong-dan/phien-v3-kich-ban-luan-diem.md): 9 luận điểm, mỗi cái có dự đoán ghi trước khi đo.
- **Results:** 4 × RTX 4070 SUPER 12 GB (PCIe Gen3 x16, driver 580.95.05, CUDA 13.0), 84 vCPU Xeon E5-2699 v4, 197 GB RAM, ổ 126 GB (trống 120 GB), Ubuntu 22.04, Quebec; Hugging Face 409,7 MB/s, ghi ổ 646 MB/s; Docker Hub kết nối được; không có unattended-upgrades.
- **Decision:** mở rộng phiên minh hoạ MH thành **V3**: lặp lại ĐG1 (bước 0,25), A2 × KB2, A1 × KB1 và các VH còn lỗ (mốc từng pod khi rolling update, `LLMPodPending`, kill khi có 2 pod, VH4 ở tải cao) trên GPU thứ hai. V2 vẫn là phiên đo chính; V3 viết riêng ở mục 5.8, chỉ so chiều. Ước tính bắt buộc khoảng 4 giờ 20, đầy đủ khoảng 5 giờ 30. Cần ADR-008 vì đo sau ngày đóng băng 22/11.
- **Thesis:** 5.8 (mới), 5.2, 5.5, 5.7, 6.1, Phụ lục E, G.

## 2026-12-03/04 – Phiên V3 trên 4 × RTX 4070 SUPER: dựng cluster, ĐG1, LĐ2, LĐ8, A2 × KB2

- **Task:** Q2, Q5, Q6, Q7 · **Environment:** V3
- **Done:**
  1. `make bootstrap` (11 phút 33 giây, không lỗi), `make cloud-platform`, tunnel; vLLM Ready lúc 23:08.
  2. Bằng chứng quy trình theo [kịch bản chụp](../../../huong-dan/phien-v3-kich-ban-chup.md): `gpu.txt` (B2, UUID 4 GPU), `image-digest.txt` (B3), `vllm-config.txt` (B4), `preregistration.txt` (B5), trong `runs/v3-evidence/`.
  3. T1: TPOT 1 request đơn lẻ, đo trong pod vLLM (`localhost:8000`, prompt 433 token, output 256).
  4. ĐG1 `dg1-v3-4070s`: 3 mức thô, thêm 7 và 8 (không thấy gãy trong 6), rồi 6,25; 6,5; 6,75. Mỗi lần thêm mức đều commit ma trận trước khi chạy, trừ mức 7 và 8 (xem Incidents).
  5. `matrix-v3.yaml` (C = 6,25, threshold 44) commit `d97f8b0` **trước** lượt A2 đầu.
  6. LĐ8: `vllm bench serve` trong Job riêng (cùng image, không xin GPU), λ = 6,25, 1875 request.
  7. A2 × KB2 (pha chính 00:22–00:46).
  8. Người dùng đi ngủ lúc ~00:45, cho phép tự huỷ VM khi xong. Khởi động `runs/v3-evidence/autopilot.sh` (setsid, tách khỏi phiên chat): A1 × KB1, A2 × KB1, VH2b + `pod-watch.sh`, VH2c (`--stuck-s 660`), vh3-kill, VH4 ở 12,5 req/s, lưu `ALERTS`, sha256, rồi `release-vm.sh` (huỷ đúng instance có IP trùng `.vast/target`). Thêm watchdog huỷ VM lúc 04:30 nếu còn.
- **Results:**
  - B5: commit dự đoán `67b38f8` lúc 22:52:07; lượt đo đầu (S1-CONST3-1) lúc 23:10:21.
  - B3: digest `sha256:c1c9f6fd…a8e67c3`, trùng V2. B4: tham số vLLM như V2; KV cache 106.960 token (V2 khoảng 208.000); trường hợp xấu nhất 64 × 1280 = 81.920 token nên không preemption (dashboard: preemption 0 cả ĐG1).
  - T1 (LĐ2b): TPOT đơn lẻ 14,02 ms (5 lần, lệch < 0,01 ms), TTFT 85 ms. ≥ cận dưới 12,2 ms: đạt; gấp 1,15 lần cận, dự đoán 1,2–1,3: lệch nhẹ.
  - ĐG1 (λ: SLO, TTFT p95, B): 3: 100%, 0,21 s, 14,6 · 4,5: 100%, 0,29 s, 27,8 · 6: 100%, 0,99 s, 48,2 · 6,25: 99,4%, 1,70 s, 54,5 · 6,5: 91,1%, 2,94 s, 64,0 · 6,75: 17,1%, 8,4 s, 90,0 · 7: 0,1%, 18,8 s, 129,8 · 8: 0%, 58,9 s, 284,6. **C = 6,25, B\* = 54,5, threshold 44.** LĐ1: C vượt nhẹ khoảng dự đoán 4,5–6; B\* trong 40–60.
  - LĐ2a: TPOT p50 lúc bão hoà (λ 6,75–7) 37,5 ms → μ ≈ 6,66, C/μ ≈ 0,94 (λ = 6,5: 0,91). Trong 0,79–0,96: khẳng định.
  - LĐ3 (phần đầu, đọc từ ảnh, chưa kiểm số): GPU utilization chạm 100% ngay ở λ = 3.
  - LĐ8: TPOT p50 35,7 ms (bench) so với 33,9 ms (loadgen), lệch 5,5%: đạt. TTFT p95 3,54 s so với 1,59 s: không đạt (dự đoán ≤ 25%). Giả thuyết, chưa kiểm: bench không làm ấm và tính cả lượt; λ = C nằm ở mép gãy nên TTFT p95 rất nhạy.
- **Incidents:**
  - Mức 7 và 8 chạy khi `matrix-dg1-v3.yaml` vừa sửa chưa commit → `metadata.json` của hai lượt này có `dirty: true`. Commit ngay sau (`7cfd325`); các lượt sau sạch. Chỉ là thêm mức, không đổi tham số.
  - Không có `.env` → Alertmanager không gửi Telegram, thiếu ảnh A4; runner không báo tiến độ.
  - Máy gắn bằng `attach` nên máy dev không có `vastai` và API key; không tự huỷ được VM. Người dùng được nhắn cài `vastai` và đặt key; nếu không, `release-vm.sh` chỉ ghi lỗi và VM chạy tới khi bấm Destroy trên web.
- **Deviations:** không quay video (quyết định 03/12). T1 đo 5 lần thay vì 10. Thêm mức 7 và 8 theo điểm dừng đã ghi trong kịch bản.
- **Links:** commit `4a13466`, `7cfd325`, `6d8d6bb`, `d97f8b0`; `runs/v3-evidence/session.log`.
- **Thesis:** 5.8 (LĐ1, LĐ2, LĐ8), Phụ lục E.6; ảnh `runs/v3-evidence/shots/dg1-full-serving-gpu.png` (8 mức ĐG1 trên một trục) cho 5.8 hoặc Phụ lục G.

## 2026-12-04 – Phiên V3 nửa sau (autopilot), trả máy, chốt số và ảnh

- **Task:** Q2, Q5, Q6, Q7 · **Environment:** V3
- **Done:**
  1. `autopilot.sh` (00:44–02:39) chạy A1 × KB1, A2 × KB1, VH2b + `pod-watch.sh`, VH2c, vh3-kill, VH4; lưu `ALERTS` (96 chuỗi), events, log vLLM; sha256 333 file.
  2. Trong lúc chạy: thêm `gpu-logger.sh` (nvidia-smi 15 s), lưu cấu hình cluster vào `runs/v3-evidence/config/` (không có giá trị bí mật), chụp thêm 6 ảnh theo khoảng tuyệt đối.
  3. Trả máy: lần gọi `vastai destroy` đầu thiếu `-y` nên không huỷ (xem Incidents); huỷ lại ~02:40, `vastai show instances` rỗng. Tắt PC theo yêu cầu.
  4. Sáng 04/12: `analysis.build_tables` và `analysis.dg2_a2` trên `runs/v3-4070s`; bảng cảnh báo `runs/v3-evidence/alerts-summary.tsv`; hoá đơn Vast cuối; chép 8 ảnh sang `docs/images/anh-chup/v3-*.png`. ADR-008 chấp nhận (Trình đồng ý qua tin nhắn riêng 04/12).
- **Results** (so với dự đoán commit `67b38f8`):
  - LĐ3: GPU util ở λ = 3 (0,48 C) trung bình 99,9%, thấp nhất 97% (đạt). A1 × KB1 lên 4 replica (đạt); GPU-giờ 0,70 (build_tables, cả lượt) / 0,624 (pha chính) = 76% mức tối đa, dự đoán ≥ 85% (không đạt: lượt 12 phút, 5,4 phút đầu đang lên dần).
  - LĐ4 (A2 × KB2): pod mới đầu tiên Ready 107 s sau khi tải tăng, HPA lên 4 trong 27 s (đạt ≤ 120 s); SLO pha spike 66,8% (dự đoán 65–90%, đạt sát cận dưới; V2 74,8–76,2%); 713 Timeout/11 058 request pha spike = 6,4% (V2 0,6–1,5%); hàng đợi pod cũ đỉnh 1124, pod mới 13/0/0 (đạt ≥ 10 ×); pod cũ nhận 25,8% request mới (đạt 20–30%); 55% request trượt SLO gửi sau khi pod mới đầu tiên Ready. Cả lượt: SLO 72,9%, GPU-giờ 1,20.
  - LĐ5 (A2 × KB1): 1 replica, SLO 100%, GPU-giờ 0,200 = 25% (đạt đúng); A1 cùng tải 0,70 GPU-giờ, gấp khoảng 3,5 lần.
  - LĐ6 (VH2b): pod cũ từ deletionTimestamp tới biến mất 25,2–29,6 s (8 pod, hai lần rollout), log có `[shutdown] … Application shutdown complete`; 3753 request, 0 lỗi; rollout 513 s (đạt < 150 s).
  - LĐ7a (VH2c): `LLMPodPending` pending 01:53:45 → firing 02:03:45 → hết 02:05:15; 4708 request, 0 lỗi (đạt).
  - LĐ7b (vh3-kill, 2 pod Ready trước khi kill): 17 lỗi/1842 (8 StreamError, 8 ConnectError, 1 HTTPStatus), container Ready lại sau 93 s (đạt < 40; V2 129).
  - LĐ7d: firing cả phiên: `LLMSLOBurnFast` 5 lần (ĐG1 6,75–8 req/s; A2 × KB2 00:28–00:35; VH4), `KedaScalerErrors` (VH4), `LLMPodPending` (VH2c); không page nào ở A1 × KB1, A2 × KB1, VH2b, vh3-kill. `AlertmanagerFailedToSendAlerts` suốt phiên vì không có `.env`.
  - Chi phí V3 theo hoá đơn: 3,201 USD (4,13 giờ GPU × 0,747 + ổ + máy thử). Tổng đồ án 24,67 USD.
- **Incidents:**
  - VH4 ở 12,5 req/s: A2 đã ở 4 replica trước khi chặn Prometheus nên không thấy bước lên 4; script chấm FAIL (fallback sau 23 s, 8822 request, 0 lỗi). Lỗi chọn tải khi soạn kịch bản. Quang quyết định không đưa vào luận văn.
  - `vastai destroy instance <id>` không `-y`: CLI hỏi `[y/N]`, "Aborted." nhưng trả mã 0 → script ghi nhầm "ĐÃ HUỶ", bộ tắt PC bắt đầu đếm. Phát hiện sau ~1 phút khi kiểm `vastai show instances`; chặn tắt PC, huỷ lại với `-y`. Sửa `release-vm.sh`.
  - A1-KB1-1 có `git_dirty: true` (lúc chạy có thay đổi chưa commit ở `docs/`, không phải file cấu hình đo).
  - `uv run --with pillow` để ghép ảnh bị chặn; xem ảnh từng cái.
- **Deviations:** VH4 không vào luận văn. Ảnh A4 (Telegram) và A7 bỏ.
- **Links:** `284b7a8`, `57d2b0f`; `runs/v3-4070s/tables/`; `runs/v3-evidence/`.
- **Thesis:** 5.8 (LĐ1–LĐ6, LĐ8), 5.5.1 (LĐ6, LĐ7a), 5.5.2 (LĐ7b), 5.5.3 (LĐ7d), 5.6 (chi phí), Phụ lục E.6, G.

## 2026-12-04 – Viết mục 5.8, rà văn phong và số liệu chương 1–6

- **Task:** chung (luận văn) · **Environment:** none
- **Done:**
  1. Đổi "máy nhà", "cluster nhà" thành "máy chủ cục bộ", "cluster cục bộ" trong văn bản hiển thị (92 chỗ, 22 file; comment giữ nguyên); cập nhật danh mục thuật ngữ và `quy-tac-viet.md`.
  2. Rút bớt số phụ và nói nhẹ các câu khẳng định tuyệt đối ở 1.3, 5.2–5.6, 6.1; số chính xác chuyển vào comment nguồn.
  3. Rà công thức: chương 2 đã đủ giải thích; thêm cách suy ra $300\theta/x$ (3.5), 4,0 req/s từ TPOT (5.2), 111 = 3 × threshold (5.3), μ (5.8).
  4. Viết mục 5.8 (Bảng 5.5, Hình 5.4) và chuyển kết chương 5 từ 05-07 sang cuối 05-08 (công cụ ghép xếp file theo tên). Cập nhật 5.5 (LĐ6, LĐ7a, LĐ7b), 5.6 (F5, N8 → Đạt; chi phí), 4.6, 1.2, Bảng 3.2, danh mục mã định danh (V3). Phụ lục G đổi tên thành `g-anh-dashboard.md`, ảnh V3 lên đầu (G.1–G.6), ảnh simulator xuống G.4. Thêm Phụ lục E.6 (Bảng E.6, E.7).
- **Results:** `kiem_van`: 0 điểm cần xem ở các file đã sửa, trừ cảnh báo ngày tháng ở dòng 6 Phụ lục E (có từ trước). `pytest analysis/tests/test_luan_van.py test_kiem_van.py`: 69 passed, 1 skipped. Chưa build docx vì máy dev không có pandoc.
- **Incidents:** đính chính số LĐ3 ở mục 04/12 bên trên: "GPU-giờ A1 × KB1 = 76% mức tối đa, không đạt" là số đọc sơ bộ trong đêm, không ra từ `build_tables`. Theo `runs/v3-4070s/tables/runs.csv`, A1 0,7006 GPU-giờ; A2 cùng lượt 1 replica 0,2000, nên 4 replica suốt lượt = 0,80 và A1 = 87,6% (pha ổn định: 2297,9 / 2400 GPU-giây = 95,7%). Cách tính này giống V2 (89,7–90,6% so với S4). Dự đoán ≥ 85% của LĐ3 vì vậy **đạt**. Luận văn dùng 88%. Các dự đoán không đạt còn lại: LĐ1 (C vượt nhẹ 4,5–6), LĐ8 (TTFT p95).
- **Deviations:** Phụ lục G không có ảnh A8 (VH2b), số đã có ở 5.5.1 và 5.8. Không có ảnh A4, A7 và VH4 theo quyết định ngày 04/12.
- **Links:** nhánh `docs/q-luan-van-v3`, commit `392c2c5`…`ba6e7e6`; `docs/luan-van/05-08-lap-lai-gpu-thu-hai.md`, `phu-luc/g-anh-dashboard.md`, `phu-luc/e-so-lieu-tung-luot.md`.
- **Thesis:** 5.8, 5.2–5.6, Phụ lục E.6, G.
