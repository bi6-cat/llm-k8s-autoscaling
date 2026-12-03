<!-- Mục đích: kịch bản luận điểm của phiên V3 (lặp lại thí nghiệm và minh hoạ trên VM 4 × RTX 4070 SUPER, 03–04/12/2026): mỗi luận điểm có dự đoán ghi TRƯỚC khi đo, phép đo, tiêu chí khẳng định hay bác bỏ, chỗ viết vào luận văn và câu mẫu cho cả hai kết quả. Commit file này trước khi chạy ĐG1 để Git ghi lại dự đoán có trước số đo. Người viết: Quang (AI agent soạn 03/12/2026). -->
# Phiên V3: kịch bản luận điểm

Phiên V3 mở rộng phiên minh hoạ MH ở [phien-minh-hoa-4gpu.md](phien-minh-hoa-4gpu.md): vẫn lấy ảnh và video, nhưng thêm phép đo để **kiểm lại các kết luận của V2 trên một GPU thứ hai**. Tên V3 ở đây khác với "V3" của [tờ trình nâng cấp](../bao-cao/de-xuat-v3/to-trinh.html), là phiên chưa làm và không có trong luận văn.

**Nguyên tắc** (ghi vào ADR-008 trước khi đo):

1. V2 vẫn là phiên đo chính. Số ở mục 5.1–5.6 giữ nguyên, không thay bằng số V3.
2. Kết quả V3 viết thành một mục riêng, **5.8. Kiểm tra lặp lại trên GPU thứ hai**, khoảng 1,5–2 trang. Mục này chỉ so **chiều** với V2 (cùng chiều hay ngược chiều, có vượt ngưỡng thực tiễn ở mục 3.6 không), vì mỗi ô chỉ có 1 lượt.
3. Mọi dự đoán dưới đây được commit trước khi đo. **Kết quả bác bỏ dự đoán vẫn được báo cáo**, kèm nguyên nhân nếu tìm được.
4. Quy trình đo giống hệt V2: cùng image (theo digest), cùng model, cùng tham số vLLM, cùng máy tạo tải, cùng kịch bản tính theo C. Chỉ khác GPU và C, threshold suy lại theo đúng quy tắc 0,8 B\*.

**Máy:** VM Vast 4 × RTX 4070 SUPER 12 GB, 84 vCPU, 197 GB RAM, ổ 126 GB, Quebec. Kiểm máy (03/12): mạng tới Hugging Face 410 MB/s, ghi ổ 646 MB/s, driver 580.95.05. Băng thông bộ nhớ theo thông số NVIDIA: khoảng 504 GB/s (cần trích nguồn khi viết), so với 288 GB/s của 4060 Ti và 448 GB/s của A4000.

## 1. Luận điểm và dự đoán

Ký hiệu: V2 = 4 × RTX 4060 Ti (18–19/11); V3 = 4 × RTX 4070 SUPER. Số V2 lấy từ chương 5.

### LĐ1. Quy trình đo năng lực cho ra C và B\* trên GPU mới; threshold suy lại theo cùng quy tắc

- **Gỡ câu:** 6.1 "khi đổi model hoặc GPU chỉ cần đo lại năng lực"; 5.7 "C chỉ biết nằm trong khoảng 3,5–4 req/s" (bước quét 0,5 thay vì 0,25).
- **Đo:** ĐG1 với 1 replica, mỗi mức 300 s, bỏ 60 s đầu. Quét thô 3; 4,5; 6 req/s, rồi quét bước **0,25** quanh điểm gãy.
- **Dự đoán:** C nằm trong 4,5–6 req/s. Lý do: tỷ lệ băng thông cho 5,1 (tính từ A4000) đến 6,1 (tính từ 4060 Ti), và V2 đã cho thấy C không tỷ lệ thuận với băng thông. B\* nằm trong 40–60, và dưới 64, vì điểm gãy xảy ra khi số request đang chạy chạm `--max-num-seqs` 64.
- **Khẳng định nếu:** có một mức đạt ≥ 95% SLO và mức kế tiếp (bước 0,25) dưới 95%, tức C được xác định với độ phân giải 0,25. Threshold V3 = làm tròn của 0,8 × B\*.
- **Câu mẫu:** "Trên RTX 4070 SUPER, cùng quy trình cho C = x req/s và B\* = y; threshold suy ra là z. Quy tắc 0,8 B\* áp được cho GPU mới mà chỉ cần một lần đo năng lực khoảng 1 giờ." Nếu không tìm được điểm gãy rõ (SLO giảm dần qua nhiều mức): ghi lại, và nói quy tắc cần định nghĩa C chặt hơn.

### LĐ2. C bám tốc độ sinh token khi batch đầy, không bám băng thông bộ nhớ

- **Gỡ câu:** 5.2 giả thuyết "C có thể bám theo TPOT ở batch lớn" và 5.7 "chưa kiểm được trên máy này".
- **Đo:** (a) TPOT p50 khi batch bão hoà (mức λ ngay trên C, số request đang chạy chạm 64), lấy từ ĐG1; (b) TPOT của 1 request đơn lẻ (10 request tuần tự, output 256 token).
- **Dự đoán:**
  - (a) Throughput bão hoà μ ≈ 64 / (256 × TPOT p50 lúc bão hoà). Tỷ lệ C / μ trên V3 nằm trong 0,79–0,96, tức trong ±10% của tỷ lệ 0,875 ở V2 (C = 3,5, μ ≈ 4,0).
  - (b) TPOT đơn lẻ ≥ cận dưới = 6,17 GB / 504 GB/s ≈ 12,2 ms, và gấp khoảng 1,2–1,3 lần cận dưới (V2: 8,68 so với 6,9 ms ở nhà; 17,2 so với 13,8 ms trên A4000).
- **Khẳng định nếu:** (a) đúng. **Bác bỏ nếu:** C/μ lệch quá 10% so với 0,875, khi đó viết rằng C không suy được từ μ bằng một hệ số cố định.
- **Câu mẫu:** "Ba GPU cho tỷ lệ C/μ lần lượt 0,875 (4060 Ti), … (A4000, chỉ tham khảo) và … (4070 SUPER). C vì vậy ước lượng được từ TPOT lúc batch đầy, còn tỷ lệ băng thông thì không."

### LĐ3. GPU utilization bão hoà ngay từ tải thấp trên GPU mới

- **Gỡ câu:** 6.1 "giả thuyết… ba cơ chế cũng xuất hiện với model và GPU khác (chưa kiểm chứng)", cơ chế thứ nhất.
- **Đo:** GPU utilization trung bình ở mọi mức ĐG1 (tính lại bằng `analysis/lt6_gpu_util.py`); lượt A1 × KB1.
- **Dự đoán:** GPU utilization ≥ 95% ở mức ĐG1 thấp nhất (tải dưới C, không có request chờ). A1 × KB1 lên 4 replica trong 5 phút đầu và dùng ≥ 85% GPU-giờ của mức "4 replica suốt lượt".
- **Khẳng định nếu:** cả hai đúng. **Bác bỏ nếu:** ở mức thấp nhất utilization < 90%, hoặc A1 dừng ở ≤ 2 replica.
- **Câu mẫu:** "Trên GPU thứ hai, GPU utilization đạt …% ngay ở … C và A1 lên 4 replica ở tải 0,5 C, giống V2."

### LĐ4. Tải tăng đột ngột: SLO vẫn tụt và hàng đợi vẫn dồn ở pod cũ dù replica mới Ready kịp

- **Gỡ câu:** 6.1 cơ chế thứ ba; 5.3.3 dựa trên 3 lượt của một máy.
- **Đo:** A2 × KB2, 1 lượt, với C và threshold mới. Đây cũng là lượt quay video và chụp ảnh A1–A4.
- **Dự đoán:**
  - (a) Pod mới đầu tiên Ready ≤ 120 s sau khi tải tăng (N2a). V2: 79,7–81,5 s.
  - (b) SLO attainment của pha tăng đột ngột < 95%, trong khoảng 65–90%. V2: 74,8–76,2%.
  - (c) Request chờ lớn nhất ở pod có sẵn gấp ≥ 10 lần ở bất kỳ pod mới nào. V2: 416–428 so với ≤ 9.
  - (d) Sau khi đủ 4 pod Ready, pod cũ vẫn nhận khoảng 20–30% request mới. V2: 24,3–25,7%.
- **Khẳng định nếu:** cả (a)–(d) đúng. Nếu (b) sai (SLO ≥ 95%) thì kiểm (c): hàng đợi nhỏ nghĩa là cold start trên máy này đủ ngắn so với đợt tăng, và kết luận ở 5.3.3 phải nói rõ là phụ thuộc thời gian cold start.
- **Câu mẫu:** "Lặp lại trên GPU thứ hai với threshold suy lại, A2 cho SLO attainment …% ở pha tăng đột ngột, hàng đợi lớn nhất … request ở pod có sẵn so với … ở pod mới; nguyên nhân ở mục 5.3.3 lặp lại."

### LĐ5. Ở tải thấp, A2 giữ 1 replica và dùng 25% GPU-giờ (tuỳ chọn)

- **Đo:** A2 × KB1, 1 lượt.
- **Dự đoán:** 1 replica suốt lượt, SLO 100%, GPU-giờ bằng 25% mức 4 replica.
- **Ghi chú:** dễ đoán nhất, nên chỉ chạy nếu còn giờ. Kết quả dùng để đặt ảnh A2 cạnh ảnh A1 ở 5.3.1.

### LĐ6. Trên VM, pod cũ có giữ GPU tới 180 s sau SIGTERM không

- **Gỡ câu:** 5.5.1 "thời gian pod cũ giữ GPU trên VM chưa đo", "nhiều khả năng pod cũ đã thoát sớm"; 6.2 "hành vi này trên VM thuê chưa được kiểm".
- **Đo:** VH2b (rolling update 4 pod), kèm một watcher ghi mốc từng pod (`kubectl get pods -w` và event, gắn thời gian) và log của mỗi pod cũ tới lúc tắt.
- **Dự đoán:** khác với máy nhà, trên VM pod cũ biến mất trước 180 s sau lệnh xoá. V2 thay mỗi pod trong khoảng 93 s, gần bằng cold start, nên nếu pod cũ giữ GPU 180 s thì mỗi bước phải mất ≥ 180 s.
- **Khẳng định nếu:** mọi pod cũ hết trước 150 s. **Bác bỏ nếu:** pod cũ ở lại tới khoảng 180 s, và khi đó con số 93 s của V2 phải có giải thích khác.
- **Câu mẫu, khẳng định:** "Trên VM, tiến trình vLLM thoát sau … s kể từ SIGTERM, nên mỗi lần tắt pod giữ GPU … s, không phải 180 s như ở máy nhà." **Bác bỏ:** "Pod cũ trên VM cũng giữ GPU tới 180 s; thời gian rolling update ở V2 …".

### LĐ7. Các lỗ của kịch bản vận hành ở 5.5

| Mã | Đo | Dự đoán | Gỡ câu |
|---|---|---|---|
| LĐ7a | VH2c, chờ kẹt **11 phút** thay vì 5 | `LLMPodPending` chuyển firing sau 10–11 phút Pending | 5.5.1 "chưa có bằng chứng cảnh báo này kêu" |
| LĐ7b | VH3 kill khi đã có **2 pod** (nâng `minReplicaCount` như vh3-delete) | Lỗi chỉ gồm request đang chạy trên pod bị kill và request tới trong lúc readiness chưa phát hiện; dưới 40, so với 129 ở V2 | 5.5.2 "nhiều khả năng vì lúc đó chỉ có 1 pod", chưa kiểm |
| LĐ7c | VH4 ở tải **khoảng 2 C mới** | Fallback lên 4 replica trong ≤ 30 s (N6); SLO attainment trong lúc chặn ≥ 95%, vì fallback giữ số replica tối đa | 5.7 "chưa thử mất tín hiệu lúc tải cao" |
| LĐ7d | Lưu chuỗi `ALERTS` của Prometheus cho mọi lượt VH trước khi trả máy | Có bản ghi cảnh báo của từng kịch bản | 5.5 "phiên đo không lưu cảnh báo của VH2–VH4" |

### LĐ8. Công cụ đo của nhóm khớp công cụ đo của vLLM

- **Gỡ câu:** 5.7 "kết quả ĐG1 chưa được đối chiếu với `vllm bench serve`".
- **Đo:** `vllm bench serve` (kiểm ở bước 1 xem image có lệnh này không) chạy trong cluster, 1 replica, Poisson ở λ = C, input ngẫu nhiên khoảng 640 token, output 256, 300 s. So với mức λ = C của ĐG1.
- **Dự đoán:** TPOT p50 lệch ≤ 10%, TTFT p95 lệch ≤ 25%. TTFT dao động mạnh ở sát C và hai công cụ sinh prompt khác nhau.
- **Câu mẫu:** "Ở λ = C, `vllm bench serve` cho TPOT p50 … ms và TTFT p95 … s, lệch … và …% so với máy tạo tải của nhóm."

### LĐ9. Nạp weights theo tốc độ đọc ổ (tuỳ chọn)

- **Gỡ câu:** 5.4 "tốc độ đọc ổ của máy chưa được đo", nên chưa so được với dự đoán LT4.
- **Đo:** đọc tuần tự file weights sau khi xoá page cache (`dd` với `iflag=direct`); 1 lượt `dg3.sh` ở mức L2.
- **Dự đoán:** thời gian nạp weights trong log vLLM nằm trong ±30% của 6,17 GB chia tốc độ đọc đo được.

## 2. Lịch chạy và số giờ

Máy đã thuê, nên tiền đã tính từ lúc thuê. Các việc trong ngoặc "(máy dev)" làm song song trong lúc VM đang dựng, không tốn thêm giờ máy.

| # | Việc | Phút |
|---|---|---|
| 0 | (máy dev) Commit file này và ADR-008; tạo `.env` (token Telegram); sửa `vh.py`: thêm `--stuck-s` cho vh2c, vh3-kill nâng min lên 2 như vh3-delete; viết watcher ghi mốc pod; ma trận `matrix-dg1-v3.yaml`, `matrix-v3.yaml` | (song song) |
| 1 | `make bootstrap`, `make cloud-platform`, tunnel, `make alertmanager-secret`, gửi thử 1 tin Telegram, xem dòng `KV cache size` trong log vLLM (12 GB VRAM) | 30 |
| 2 | TPOT 1 request đơn lẻ (LĐ2b), đọc ổ và `dg3.sh` L2 (LĐ9, tuỳ chọn) | 15 |
| 3 | ĐG1: 3 mức thô, rồi khoảng 4 mức bước 0,25 (mỗi mức khoảng 7 phút gồm reset và làm ấm) | 50 |
| 4 | Chốt C, B\*, threshold; điền ma trận V3; commit và push (runner lấy đúng commit) | 10 |
| 5 | `vllm bench serve` ở λ = C (LĐ8) | 10 |
| 6 | A2 × KB2, chụp A1–A4 (LĐ4; không quay video, xem [kịch bản chụp](phien-v3-kich-ban-chup.md)) | 35 |
| 7 | A1 × KB1, chụp A5 (LĐ3) | 25 |
| 8 | VH2b có watcher (LĐ6), `--duration 1200` | 20 |
| 9 | VH2c chờ 11 phút (LĐ7a), `--duration 1500` | 25 |
| 10 | VH3 kill với 2 pod (LĐ7b) | 12 |
| 11 | VH4 ở khoảng 2 C (LĐ7c) | 12 |
| 12 | Lưu `ALERTS` (LĐ7d), nén `runs/`, sha256, kéo về máy dev, kiểm lại sha256, trả máy | 15 |
| | **Bắt buộc (1, 3–12, bỏ phần tuỳ chọn của 2)** | **khoảng 4 giờ 20** |
| 13 | Tuỳ chọn: A2 × KB1 (LĐ5) | 25 |
| 14 | Tuỳ chọn: phần LĐ9 ở bước 2 | 10 |
| | **Tất cả, cộng 30 phút dự phòng** | **khoảng 5 giờ 30** |

Nếu phải cắt giờ, cắt theo thứ tự ngược: 13, 14, rồi 11, 10, 5. Không cắt 3, 6, 8: ba việc này gỡ ba câu "chưa kiểm chứng" quan trọng nhất (LĐ1, LĐ4, LĐ6).

Điểm dừng:
- Sau bước 1 mà vLLM không lên được vì thiếu VRAM: hạ `--gpu-memory-utilization` hoặc `--max-model-len` thì **lệch tham số V2**, nên ghi lại và cân nhắc dừng phiên.
- ĐG1 không tìm được điểm gãy trong 6 req/s: thêm 7 và 8, cộng khoảng 15 phút.

## 3. Viết vào luận văn (ngày 05–06/12)

| Chỗ | Việc |
|---|---|
| **5.8** (mới) | Một bảng: luận điểm · V2 · V3 · cùng chiều hay không. Thêm 2–3 đoạn cho LĐ2, LĐ4, LĐ6 |
| 5.2 | Một câu dẫn tới 5.8 về C/μ (LĐ2) |
| 5.5.1, 5.5.2 | Thay "chưa đo", "nhiều khả năng" bằng số V3 (LĐ6, LĐ7a–c), ghi rõ là phiên V3 |
| 5.7 | Bỏ các hạn chế đã gỡ; thêm hạn chế mới: V3 mỗi ô 1 lượt, chạy sau ngày đóng băng |
| 6.1 | Câu "giả thuyết… (chưa kiểm chứng)" đổi thành "đã lặp lại trên một GPU thứ hai" (nếu LĐ3, LĐ4 khẳng định) |
| 1.2, Bảng 3.2, danh mục mã định danh | Thêm V3; sửa câu "phép thử bổ sung sau đó chạy trên simulator" |
| Phụ lục E | Thêm E.6, số từng lượt của V3 |
| Phụ lục G | Ảnh dashboard trên GPU thật (xem [hinh-can-bo-sung.md](../luan-van/hinh-can-bo-sung.md); ở đó gọi phiên này là MH) |
