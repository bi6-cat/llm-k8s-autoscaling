# ADR-008: Phiên V3, lặp lại thí nghiệm trên GPU thứ hai sau ngày đóng băng

- **Trạng thái:** Chấp nhận. Đề xuất ngày 03/12/2026 (Quang); Trình đồng ý ngày 04/12/2026 qua tin nhắn riêng với Quang.
- **Người quyết định:** Quang (phần Q2, Q4–Q7), cần Trình đồng ý vì đổi nội dung chương 5 (phần TR7).
- **Thay thế một phần:** [Kế hoạch §2](../chi-tiet/06-ke-hoach-quan-ly.md) dòng W7: "Sau 22/11 không đo thêm, bất kể kết quả".
- **Liên quan:** [kịch bản luận điểm V3](../huong-dan/phien-v3-kich-ban-luan-diem.md) (dự đoán ghi trước khi đo, commit `67b38f8`); [kế hoạch phiên minh hoạ](../huong-dan/phien-minh-hoa-4gpu.md); [ADR-007](007-doi-vh1-vh2-f6-n8-khoi-cluster-nha.md) (tiền lệ phép thử chức năng sau ngày đóng băng).

## 1. Bối cảnh

Bản luận văn ngày 03/12 có các câu "chưa kiểm chứng" mà giám khảo dễ hỏi:

- 6.1: giả thuyết ba cơ chế (GPU utilization bão hoà sớm, threshold suy từ năng lực một replica, hàng đợi dồn ở pod cũ) cũng xuất hiện với GPU khác;
- 5.2, 5.7: C bám tốc độ sinh token khi batch đầy; C chỉ biết với độ phân giải 0,5 req/s;
- 5.5, 6.2: thời gian pod cũ giữ GPU sau SIGTERM trên VM; `LLMPodPending` chưa từng kêu; lỗi của vh3-kill chưa tách được;
- F5 chỉ có ảnh dashboard trên simulator.

Ngày 03/12 có một VM 4 × RTX 4070 SUPER 12 GB đạt mọi tiêu chí kiểm máy, cùng vùng và cùng loại CPU với máy V2.

## 2. Quyết định

| # | Quyết định |
|---|---|
| E1 | Chạy phiên **V3** trên máy trên: ĐG1 bước 0,25; A2 × KB2 và A1 × KB1 với threshold suy lại; VH2b có ghi mốc từng pod; VH2c chờ 11 phút; VH3 kill khi có 2 pod; VH4 ở tải cao; đối chiếu `vllm bench serve`. Đồng thời chụp ảnh dashboard và quay video |
| E2 | V2 vẫn là phiên đo chính. Số ở mục 5.1–5.6 **không** thay bằng số V3 |
| E3 | Kết quả V3 viết ở mục mới 5.8, chỉ so chiều với V2 theo quy tắc ở mục 3.6; số từng lượt ở Phụ lục E |
| E4 | Dự đoán của từng luận điểm commit trước khi đo; kết quả bác bỏ dự đoán vẫn báo cáo |
| E5 | Cấu hình giữ nguyên như V2 (image theo digest, model, tham số vLLM, máy tạo tải, kịch bản tính theo C). Nếu VRAM 12 GB buộc phải đổi tham số vLLM thì dừng phần đo, chỉ lấy ảnh |
| E6 | Sửa `experiments/ops/vh.py`: `--stuck-s` cho vh2c; vh3-kill nâng min lên 2 khi chỉ có 1 pod, như vh3-delete |

## 3. Lý do

- Lặp lại trên phần cứng thứ hai là cách rẻ nhất để biến các câu "chưa kiểm chứng" thành bằng chứng, mà không phải viết lại chương 5.
- Ghi dự đoán trước khi đo giữ cho phiên V3 là phép kiểm, không phải tìm số đẹp sau khi đã thấy kết quả.
- Không thay số V2, vì V2 có 17 lượt đủ ma trận, còn V3 mỗi ô chỉ 1 lượt.

**Phương án không chọn**
- Chỉ chụp ảnh (phiên MH): rẻ hơn khoảng 1,5 giờ máy, nhưng bỏ phí cơ hội gỡ các câu ở §1 trên cùng lần thuê.
- Chạy lại cả ma trận 17 lượt: khoảng 7 giờ, không còn thời gian viết trước hạn nộp.

## 4. Hệ quả

- Luận văn thêm mục 5.8 (khoảng 1,5–2 trang) và mã định danh V3; câu ở 1.2 "phép thử bổ sung sau đó chạy trên simulator" phải sửa.
- Hạn chế mới ở 5.7: V3 chạy sau ngày đóng băng, mỗi ô 1 lượt, GPU 12 GB khác V2.
- Chi phí thuê thực tế ghi vào nhật ký vận hành khi trả máy.
