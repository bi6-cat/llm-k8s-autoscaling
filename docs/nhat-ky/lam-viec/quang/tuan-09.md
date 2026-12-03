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
