<!-- Mục đích: kế hoạch phiên thuê 4 GPU để chụp ảnh dashboard và quay video scale trên GPU thật (phiên minh hoạ MH), làm trước khi nộp 07–08/12/2026. Người viết: Quang (AI agent soạn 03/12/2026). Danh sách chỗ trong luận văn sẽ chèn ảnh: docs/luan-van/hinh-can-bo-sung.md. -->
# Phiên minh hoạ MH trên VM 4 GPU

> **03/12:** phạm vi đã mở rộng thành phiên **V3** (lặp lại thí nghiệm trên GPU thứ hai, cộng ảnh và video), xem [phien-v3-kich-ban-luan-diem.md](phien-v3-kich-ban-luan-diem.md). Phần dưới vẫn dùng cho ảnh và video.

Tóm tắt: thuê lại một VM 4 GPU khoảng **3,5 giờ** để chụp ba dashboard và tin Telegram trên GPU thật, và quay video A2 scale 1 → 4 → 1. Phiên này **không phải phiên đo**: không số nào từ phiên này vào chương 5. Ước tính chi phí khoảng 5–6 USD với máy 4 × RTX 4060 Ti (1,5 USD/giờ như V2), hoặc khoảng 2–2,5 USD nếu có máy 4 × RTX A4000 (0,6 USD/giờ như V1). Đây là ước tính, chưa phải số thực.

Tên phiên là **MH** (minh hoạ), thư mục dữ liệu `runs/mh-4gpu/`. Không dùng tên V3, vì [tờ trình nâng cấp V3](../bao-cao/de-xuat-v3/to-trinh.html) đã dùng tên này cho một phiên khác, chưa làm.

## 1. Ràng buộc phải giữ

| Ràng buộc | Hệ quả cho phiên MH |
|---|---|
| Đóng băng dữ liệu 22/11: sau ngày này không đo thêm ([Kế hoạch §2, W7](../chi-tiet/06-ke-hoach-quan-ly.md)) | Ghi một ADR ngắn (ADR-008) trước khi thuê: phiên MH chỉ lấy ảnh và video, số trong ảnh không thay số V2 ở chương 5. Nếu thấy hành vi khác V2 nhiều (ví dụ A2 không lên 4 replica), ghi vào nhật ký vận hành, **không sửa chương 5** |
| Quy tắc viết §6: ảnh chụp chỉ cho dashboard, tin cảnh báo thật, giao diện; không chụp terminal | Ảnh trong luận văn chỉ gồm Grafana và Telegram. Terminal (`kubectl get pods -w`, `nvidia-smi`) chỉ xuất hiện trong **video** bảo vệ |
| Chú thích ảnh ghi môi trường và thời điểm chụp | Mọi chú thích ghi "phiên minh hoạ MH, ngày dd/12/2026, VM 4 × <GPU>". Cần chụp trang Vast (loại GPU, giá) và lưu `nvidia-smi -L` |
| Thân bài 1.2 viết "phép thử bổ sung sau đó chạy trên simulator" | Câu này phải sửa sau phiên (xem [hinh-can-bo-sung.md §3](../luan-van/hinh-can-bo-sung.md#3-câu-chữ-phải-sửa-khi-đã-có-ảnh-trên-gpu-thật)) |
| Hạn nộp 07–08/12 | Thuê **04/12 hoặc chậm nhất sáng 05/12**. Ngày 06/12 dành cho chèn ảnh, dựng video, ghép `.docx`. Không có máy tới trưa 05/12 thì bỏ phiên, giữ ảnh simulator (F5 vẫn "Đạt một phần") |

Máy: ưu tiên **4 × RTX 4060 Ti**, cùng loại với V2, để giữ nguyên C = 3,5 req/s và threshold 37. Nếu chỉ có 4 × RTX A4000 thì vẫn giữ C = 3,5 và threshold 37, không đo lại ĐG1: A4000 mạnh hơn (C thử 4,5 req/s), nên tải nhẹ hơn danh nghĩa. Trong lúc chờ replica mới, pod duy nhất vẫn quá tải nên tín hiệu vượt 111 (= 3 × 37) và HPA vẫn đặt 4 replica; khi đã đủ pod, request mỗi giây sinh xong nhanh hơn nên tổng tải đồng thời có thể chỉ cần 3 replica (dự đoán, chưa kiểm). Ghi loại máy vào chú thích. Máy khác hai loại trên thì cân nhắc kỹ, vì số replica ở đỉnh có thể không lên đủ 4.

## 2. Sản phẩm cần có

Thứ tự ưu tiên: **P1** là lý do thuê máy, thiếu thì phiên coi như thất bại. **P2** làm nếu còn thời gian theo mốc ở §4.

| ID | Sản phẩm | Lấy từ | Dùng ở đâu | Ưu tiên |
|---|---|---|---|---|
| A1 | Ảnh dashboard **Autoscaling**, khoảng xem trọn lượt A2 × KB2: replica mong muốn và Ready đi 1 → 4 → 1, tín hiệu so với threshold × replica, bảng cold start | Lượt 1 | Phụ lục G (thay ảnh simulator), có thể thêm một hình ở 5.3.3 | P1 |
| A2 | Ảnh dashboard **Serving và GPU** lúc đỉnh KB2 (phút 8–12): 4 pod, hàng đợi dồn ở pod cũ, hàng GPU **có số** | Lượt 1 | Phụ lục G; minh hoạ 5.3.3 | P1 |
| A3 | Ảnh dashboard **SLO và chi phí** sau lượt A2 × KB2: burn rate vượt 4, `LLMSLOBurnFast` kêu, GPU-giờ | Lượt 1 | Phụ lục G; 5.5.3 | P1 |
| A4 | Ảnh tin **Telegram thật** từ cloud: `LLMSLOBurnFast` firing và resolved, có nhãn `[cloud]` | Lượt 1 | 4.6.2 hoặc 5.5.3 | P1 |
| V1 | **Video** A2 × KB2: Grafana Autoscaling cạnh terminal `kubectl get pods -w`, tua nhanh còn 2–3 phút | Lượt 1 | Video bảo vệ, slide | P1 |
| A5 | Ảnh Autoscaling của **A1 × KB1**: A1 lên 4 replica dù tải chỉ 0,5 C, GPU utilization gần 100% | Lượt 2 | 5.3.1 (đặt cạnh A6) | P2 |
| A6 | Ảnh Autoscaling của **A2 × KB1**: giữ 1 replica cùng tải | Lượt 3 | 5.3.1 | P2 |
| A7 | Ảnh Autoscaling lúc **VH4**: ScaledObject vào fallback, Deployment lên 4; kèm tin Telegram `KedaScalerErrors` | Lượt 4 | 5.5.2 | P2 |
| A8 | Ảnh Autoscaling lúc **VH2b**: rolling update thay lần lượt 4 pod, không pod nào Pending | Lượt 5 | 5.5.1 | P2 |
| V2 | Video ngắn A1 × KB1 so với A2 × KB1 (ghép đôi màn hình) | Lượt 2, 3 | Video bảo vệ | P2 |

## 3. Chuẩn bị ở nhà, trước khi thuê (không tốn tiền GPU)

Làm hết mục này trên nhánh `feat/q-mh-capture`, diễn tập trên kind, rồi mới thuê.

1. **ADR-008** (`docs/adr/008-phien-minh-hoa-sau-dong-bang.md`): lý do (F5 chỉ có ảnh simulator; cần video cho bảo vệ), phạm vi (chỉ ảnh, video; không số vào chương 5), ngân sách trần 10 USD, điểm dừng ở §1. Trình đồng ý qua tin nhắn là đủ, ghi lại trong ADR.
2. **`.env` trên máy này**: chưa có. Cần ít nhất token bot và chat id Telegram (Alertmanager), API key Vast nếu thuê bằng lệnh. Ở V2, Alertmanager báo `AlertmanagerFailedToSendAlerts` suốt 17 lượt, khả năng cao vì thiếu Secret này; lần này phải chạy `make alertmanager-secret CTX=llm-cloud` và gửi thử một tin (§4 bước 4).
3. **Ma trận riêng** `envs/cloud/experiments/matrix-mh.yaml`: chép từ `matrix-v2.yaml`, đổi `session: mh-4gpu`, giữ C = 3,5, threshold 37, N = 4; `runs` chỉ còn A2 × KB2, A1 × KB1, A2 × KB1, mỗi ô 1 lượt. Thứ tự cố định (A2 × KB2 chạy trước), để nếu phải dừng sớm thì vẫn có sản phẩm P1. Chạy `--dry-run` để kiểm.
4. **Script chụp** (đề xuất `envs/cloud/provision/capture.sh`, theo CONTRIBUTING §6): port-forward `svc/kps-grafana` về máy dev; tạm bật anonymous Viewer cho Grafana như ngày 27/11 (`kubectl set env deploy/kps-grafana GF_AUTH_ANONYMOUS_ENABLED=true GF_AUTH_ANONYMOUS_ORG_ROLE=Viewer`) và gỡ khi xong; Chrome headless chụp `/d/<uid>?kiosk&from=<ms>&to=<ms>` (uid: `llm-autoscaling`, `llm-serving-gpu`, `llm-slo-cost`; 1600 × 2200; `--virtual-time-budget=25000`). Hai chế độ:
   - `frames`: chụp dashboard Autoscaling mỗi 5 s trong suốt lượt vào `runs/mh-4gpu/frames/<run_id>/NNNN.png`, làm nguồn dự phòng cho video và để chọn khung đẹp nhất;
   - `shot`: chụp một lần với khoảng `from`/`to` đúng trọn lượt, đọc mốc từ `metadata.json` của lượt (để ảnh A1, A3 có cả pha nền lẫn pha giảm).
5. **Công cụ trên máy dev**: cài `ffmpeg` (chưa có); OBS Studio để quay màn hình (máy chạy Wayland, OBS quay qua PipeWire). `google-chrome` đã có.
6. **Diễn tập trên kind**: `make sim-up`, chạy `capture.sh frames` trong lúc `make sim-test-load C=25 DUR=240s`, rồi `capture.sh shot` và ghép thử video bằng ffmpeg. Quay thử OBS với bố cục ở bước 7. Mục tiêu: lên máy thuê chỉ còn chạy lệnh, không sửa script.
7. **Bố cục quay V1** (1920 × 1080): trái 2/3 là Grafana Autoscaling (khoảng xem 30 phút gần nhất, refresh 5 s, kiosk); phải 1/3 là hai terminal: `kubectl -n llm-serving get pods -w` và `watch -n2 kubectl -n llm-serving get hpa`. Tuỳ chọn thêm `watch -n2 nvidia-smi --query-gpu=index,utilization.gpu,memory.used --format=csv` qua SSH để thấy GPU nhận pod.
8. **Điện thoại** đăng nhập sẵn Telegram, vào nhóm nhận cảnh báo, để chụp A4 và A7.

## 4. Trong phiên (mốc tính từ lúc tiền bắt đầu tính)

| Mốc | Việc | Ra gì |
|---|---|---|
| 0:00 | `make find MODE=v2` rồi `make rent`, hoặc thuê trên web rồi `make attach`; `make probe`. Chụp trang Vast (GPU, giá, vùng) vào `runs/mh-evidence/` | Máy đạt tiêu chí, ảnh trang Vast |
| 0:10 | `make bootstrap` rồi `make cloud-platform` (V2: 8 phút 22 giây từ máy trắng tới vLLM Ready) | vLLM 1 replica Ready |
| 0:25 | `vast.sh tunnel` (terminal riêng); `make alertmanager-secret CTX=llm-cloud`; port-forward Grafana; mở ba dashboard, kiểm hàng GPU có số và tín hiệu A2 có mẫu | Dashboard đọc được metric thật |
| 0:30 | Gửi thử một tin qua Alertmanager (`amtool alert add` trong pod Alertmanager, nhãn `severity=page`) và xác nhận tới điện thoại. Lưu `nvidia-smi -L` (UUID GPU) | Đường Telegram chạy |
| 0:35 | **Lượt 1, A2 × KB2** (~35 phút gồm reset, làm ấm, cooldown). Bật OBS và `capture.sh frames` trước khi runner bắt đầu pha chính. Phút 8–12 của kịch bản: chụp A2 bằng `capture.sh shot` khoảng 15 phút gần nhất. Khi `LLMSLOBurnFast` firing (dự kiến khoảng 1,5–2 phút sau khi vi phạm): chụp điện thoại. Sau lượt: chụp A1, A3 trọn lượt, chờ tin resolved | A1, A2, A3, A4, V1 (**P1 xong**) |
| 1:10 | **Lượt 2, A1 × KB1** (~25 phút); chụp A5 sau lượt; OBS nếu làm V2 | A5 |
| 1:35 | **Lượt 3, A2 × KB1** (~25 phút); chụp A6 | A6 |
| 2:00 | **VH4**: `make ops-tests S=vh4 MATRIX=envs/cloud/experiments/matrix-mh.yaml RATE=1.75 CTX=llm-cloud`; chụp A7 lúc fallback và tin `KedaScalerErrors` | A7 |
| 2:20 | **VH2b**: `make ops-tests S=vh2b … RATE=1.75`; chụp A8 trong lúc thay pod | A8 |
| 2:45 | Gỡ anonymous Grafana; nén `runs/mh-4gpu/` và `runs/mh-evidence/`, ghi sha256, kéo về máy dev và kiểm lại sha256; rồi mới trả máy (`make release`, hoặc huỷ trên web rồi `vast.sh detach`). Chụp trang Billing của Vast khi có | Dữ liệu đủ, máy đã trả |
| ~3:00–3:30 | Kết thúc | |

Điểm dừng:
- 0:45 mà vLLM chưa Ready: trả máy, thuê máy khác một lần; lần hai vẫn hỏng thì bỏ phiên.
- Lượt 1 xong mà đã quá 1:30: bỏ hết P2, trả máy.
- Nếu Telegram không tới được ở bước 0:30: vẫn chạy lượt 1 (A1–A3, V1 vẫn có), ghi lỗi vào nhật ký, không gỡ lỗi quá 15 phút trên máy tính tiền.

Diễn biến dự kiến của lượt 1 (để canh lúc chụp và lời thuyết minh video), theo V2: phút 0–4 tải 0,5 C, 1 replica; phút 4 tải lên 3,0 C; khoảng 15 s sau pod mới được tạo, HPA đặt đủ 4 replica sau khoảng 30–36 s; pod mới Ready sau khoảng 80 s; hàng đợi ở pod cũ lên khoảng 420 request và rút hết sau khoảng 7 phút; phút 14 tải giảm; số replica về 1 khoảng 6–7 phút sau đó.

## 5. Sau phiên

1. **Video V1**: tua bản OBS 8–10 lần bằng ffmpeg (`-filter:v "setpts=PTS/8"`), cắt phần chờ reset và cooldown, thêm chữ chú thích từng pha (nền, tăng đột ngột, chờ cold start, hàng đợi rút, giảm). Nếu OBS hỏng thì ghép từ ảnh `frames` (`ffmpeg -framerate 10 -i %04d.png -c:v libx264 -pix_fmt yuv420p`). Video không commit vào Git; để trên Drive, ghi đường dẫn và sha256 vào nhật ký.
2. **Ảnh**: cắt viền, nén, đặt ở `docs/images/anh-chup/` với tên `<dashboard>-gpu-mh.png` và `telegram-<canh-bao>-mh.png`. Giữ ảnh simulator cũ (không xoá) cho tới khi phụ lục đã sửa xong.
3. **Luận văn**: sửa theo [hinh-can-bo-sung.md](../luan-van/hinh-can-bo-sung.md), mỗi chương một commit nhỏ.
4. **Nhật ký**: mục mới ở `docs/nhat-ky/van-hanh.md` (máy, giờ thuê, chi phí thực, sự cố) và nhật ký Quang tuần 09 hoặc 10.

## 6. Rủi ro

| Rủi ro | Cách xử lý |
|---|---|
| Không có máy 4 × 4060 Ti hay 4 × A4000 | Thử lại mỗi vài giờ tới trưa 05/12; sau đó bỏ phiên, luận văn giữ nguyên ảnh simulator |
| Hội đồng hỏi vì sao có ảnh GPU sau ngày đóng băng | ADR-008 và chú thích ghi rõ: ảnh minh hoạ, số đo chương 5 vẫn từ V2 |
| Chrome headless chụp ra panel trống | Tăng `--virtual-time-budget`; đã diễn tập trên kind ở §3 bước 6. Dự phòng: chụp tay từ trình duyệt |
| Số trong ảnh khác V2 (ví dụ SLO attainment khác 80%) | Bình thường với một lượt khác; chú thích không nêu số, thân bài vẫn dẫn số V2 |
| Quên trả máy | Đặt hẹn giờ 3,5 giờ trên điện thoại ngay lúc thuê |
| Lộ bí mật trong ảnh (token, IP công khai, API key) | Trước khi commit, soát từng ảnh: Grafana kiosk không hiện URL; ảnh trang Vast che IP |
