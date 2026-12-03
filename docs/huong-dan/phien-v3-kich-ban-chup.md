<!-- Mục đích: danh sách ảnh và bản ghi cần lấy trong phiên V3 (VM 4 × RTX 4070 SUPER, 03–04/12/2026): chụp lúc nào, bằng lệnh gì, ảnh phải thấy gì, chú thích mẫu, chèn vào đâu và chứng minh điều gì. Mục tiêu là luận văn cho giám khảo thấy quy trình làm đúng, không chỉ có ảnh đẹp. Không quay video (quyết định 03/12). Người viết: Quang (AI agent soạn 03/12/2026). -->
# Phiên V3: kịch bản chụp ảnh và ghi bằng chứng

Đi kèm [kịch bản luận điểm V3](phien-v3-kich-ban-luan-diem.md): bước # trong bảng dưới khớp với lịch ở §2 của file đó. Không quay video: ảnh chụp trọn lượt đã cho thấy replica đi 1 → 4 → 1, còn video không vào được luận văn.

Có hai loại bằng chứng, và mỗi loại để đúng chỗ:

- **Ảnh** (P): khi giám khảo cần *nhìn* hình dạng (đường replica, hàng đợi dồn, tin Telegram). Ảnh thô lưu ở `runs/v3-evidence/shots/`, ảnh chọn đưa vào luận văn chép sang `docs/images/anh-chup/v3-*.png`.
- **Bản ghi văn bản** (T): khi giám khảo cần *đọc* số (UUID GPU, digest image, mốc thời gian, sha256). Lưu bằng `tee` vào `runs/v3-evidence/`, rồi trích vài dòng làm listing hoặc bảng. Bản ghi văn bản tốt hơn ảnh chụp terminal: tìm kiếm được, so được, và không lỡ lộ IP trên thanh tiêu đề.

Quy tắc chung cho mọi ảnh:
- Không để lộ IP công khai, token, API key. Trang Vast thì cắt bỏ phần địa chỉ trước khi lưu vào `docs/`.
- Ảnh Grafana luôn chụp theo khoảng `from`/`to` tuyệt đối (đọc từ `metadata.json` của lượt), không dùng "now-30m", để chụp lại được và khớp với số trong Phụ lục E.
- Mỗi ảnh ghi một dòng vào `runs/v3-evidence/shots/INDEX.tsv`: tên file, giờ chụp, lượt (run id), khoảng from–to, lệnh đã dùng.

## 1. Bằng chứng quy trình (cho thấy "làm chuẩn")

Nhóm này trả lời các câu giám khảo hay hỏi: "Máy gì? Có đúng cấu hình như V2 không? Dự đoán có trước hay sau khi đo? Dữ liệu có bị sửa không?"

| Mã | # | Loại | Lấy gì, bằng lệnh nào | Phải thấy | Chứng minh | Chèn vào |
|---|---|---|---|---|---|---|
| B1 | 1 | P | Trang instance trên Vast (trình duyệt) | Loại GPU, số GPU, giá/giờ, vùng; **cắt IP** | Máy thật, giá thật, để tính chi phí | Phụ lục E.6 (nhỏ) |
| B2 | 1 | T | `ssh … nvidia-smi -L` và `nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv` → `gpu.txt` | 4 dòng RTX 4070 SUPER có UUID, 12 GB, driver | Đúng phần cứng đã khai; UUID nối ảnh với máy | Phụ lục E.6, bảng cấu hình |
| B3 | 1 | T | `kubectl get pod -l app=vllm -o jsonpath='{..imageID}'` → `image-digest.txt` | Digest `sha256:…` | **Cùng image với V2** (so với digest trong nhật ký V2) | 5.8, một câu + Phụ lục E.6 |
| B4 | 1 | T | `kubectl logs deploy/vllm -c vllm \| grep -E "KV cache\|max_num_seqs\|max_model_len\|gpu_memory"` → `vllm-config.txt` | Tham số giống V2; dòng `KV cache size` | Cấu hình serving không đổi dù card 12 GB; KV cache đủ cho 64 seq | 5.8, một câu |
| B5 | 4 | T | `git log -1 --format='%H %cI' 67b38f8` và `started_at` của lượt ĐG1 đầu trong `metadata.json` → `preregistration.txt` | Mốc commit dự đoán **sớm hơn** mốc lượt đo đầu | Dự đoán có trước số đo, không chỉnh sau | 5.8, câu đầu mục |
| B6 | 4 | T + hình vẽ | `capacity.py … --out capacity.json`; vẽ lại hình "tỉ lệ đạt SLO theo λ" như hình ĐG1 của V2 | Đường gãy ở C, có cả các mức bước 0,25 | C đo được ở độ phân giải thiết kế (V2 chỉ 0,5) | 5.8, bảng LĐ1 |
| B7 | 4 | T | `git rev-parse HEAD` lúc chạy ma trận V3 (runner ghi vào `metadata.json`) | Commit chứa `matrix-v3.yaml` với C và threshold mới | Threshold suy ra **trước** khi chạy A2, không chỉnh theo kết quả | Phụ lục E.6 |
| B8 | 12 | T | `sha256sum v3-runs.tar.gz` trên VM và trên máy dev → `sha256.txt` | Hai dòng giống nhau | Dữ liệu kéo về nguyên vẹn | Phụ lục E.6, một dòng |
| B9 | 12 | T | Hoá đơn Vast sau khi trả máy (số tiền, giờ thuê) | Tổng USD, số giờ | Chi phí thật cho 5.6 và 6.1 | 5.6 hoặc 5.8 |

## 2. Ảnh dashboard và cảnh báo

Lệnh chung (máy dev, tunnel đang mở):

```bash
export KUBECONFIG=~/.kube/llm-cloud.yaml
envs/cloud/provision/capture.sh on                                  # một lần, đầu phiên
envs/cloud/provision/capture.sh shot <uid> runs/v3-evidence/shots/<tên>.png <from_ms> <to_ms>
envs/cloud/provision/capture.sh off                                 # cuối phiên, bắt buộc
```

`<from_ms>`/`<to_ms>`: mốc bắt đầu và kết thúc của lượt (epoch mili giây), lấy từ `metadata.json` của lượt; cộng thêm 2 phút mỗi đầu để thấy cả lúc trước và sau.

| Mã | # | Dashboard / nguồn | Khi chụp | Phải thấy (nếu thiếu thì chụp lại) | Chứng minh (luận điểm) | Chú thích mẫu |
|---|---|---|---|---|---|---|
| A1 | 6 | `llm-autoscaling`, trọn lượt A2 × KB2 | Sau khi lượt xong (hết cooldown) | Replica mong muốn và Ready đi 1 → 4 → 1; tín hiệu A2 vượt đường threshold × replica; bảng cold start có số | LĐ4: autoscaler phản ứng đúng; replica mới Ready ≤ 120 s | "Dashboard Autoscaling trong lượt A2 × KB2 trên VM 4 × RTX 4070 SUPER (phiên V3, 04/12/2026): số replica đi từ 1 lên 4 rồi về 1." |
| A2 | 6 | `llm-serving-gpu`, khoảng 15 phút quanh đỉnh | Phút 8–12 của kịch bản KB2, hoặc sau lượt với from/to quanh đỉnh | 4 pod; hàng đợi (waiting) của pod cũ cao hơn hẳn pod mới; 4 hàng GPU **có số** | LĐ4: hàng đợi dồn ở pod cũ trên GPU thứ hai; LĐ3: GPU util | "Dashboard Serving và GPU lúc đỉnh tải của lượt A2 × KB2 (phiên V3): hàng đợi dồn ở pod có sẵn, bốn GPU đều bận." |
| A3 | 6 | `llm-slo-cost`, trọn lượt | Sau lượt | Burn rate vượt 4; `LLMSLOBurnFast` firing rồi hết; GPU-giờ | Chuỗi cảnh báo chạy trên GPU thật | "Dashboard SLO và chi phí sau lượt A2 × KB2 (phiên V3): burn rate vượt 4 và cảnh báo `LLMSLOBurnFast` kêu." |
| A4 | 6 | Telegram trên điện thoại | Lúc tin firing tới, và lúc tin resolved tới | Nhãn `[cloud]`, tên cảnh báo, giờ; **không** lộ số điện thoại hay tên tài khoản | Đường cảnh báo tới tận người trực | "Tin cảnh báo `LLMSLOBurnFast` (đang kêu và đã hết) gửi tới Telegram từ VM thuê (phiên V3)." |
| A5 | 7 | `llm-autoscaling`, trọn lượt A1 × KB1 | Sau lượt | A1 lên 4 replica dù tải chỉ 0,5 C; GPU utilization gần 100% từ đầu | LĐ3: GPU util bão hoà ở tải thấp, A1 tốn GPU-giờ | "Số replica của A1 với tải 0,5 C (phiên V3): A1 lên 4 replica vì GPU utilization bão hoà." |
| A6 | 13 | `llm-autoscaling`, trọn lượt A2 × KB1 (tuỳ chọn) | Sau lượt | A2 giữ 1 replica cùng tải | LĐ5; ghép đôi với A5 | "… A2 giữ 1 replica cùng tải." |
| A7 | 11 | `llm-autoscaling` lúc VH4 + Telegram `KedaScalerErrors` | Trong lúc Prometheus bị chặn | ScaledObject fallback, Deployment lên 4 | LĐ7c: fallback ≤ 30 s | "VH4 trên VM (phiên V3): mất nguồn metric, KEDA chuyển sang fallback 4 replica." |
| A8 | 8 | `llm-autoscaling` lúc VH2b | Sau kịch bản, from/to trọn lần rolling update | Pod thay lần lượt, không pod nào Pending | LĐ6 (hình), đi kèm bảng T2 | "VH2b trên VM (phiên V3): rolling update thay lần lượt bốn pod." |

Nếu trong lúc chụp thấy panel trống ("No data"): đợi 30 s rồi chụp lại; nếu vẫn trống thì ghi vào INDEX.tsv lý do, không sửa dashboard giữa phiên.

## 3. Bản ghi cho các kịch bản vận hành

| Mã | # | Lấy gì | Phải thấy | Chứng minh | Chèn vào |
|---|---|---|---|---|---|
| T1 | 2 | TPOT 1 request đơn lẻ, 5 lần, → `tpot-single.txt` | Trung vị TPOT (ms) | LĐ2b: cận dưới TPOT | 5.8, bảng |
| T2 | 8 | `pod-watch.sh runs/v3-evidence/watch-vh2b` → `pods.tsv`, `logs/<pod>.log` | Với từng pod cũ: mốc `deleting=yes` và mốc `GONE`; dòng cuối log vLLM sau SIGTERM | LĐ6: thời gian pod cũ giữ GPU sau lệnh xoá | 5.5.1: bảng 4 dòng (pod, giây từ xoá tới biến mất) |
| T3 | 9 | Output `vh.py vh2c --stuck-s 660` + `ALERTS{alertname="LLMPodPending"}` | Pod Pending ~11 phút; mốc cảnh báo firing | LĐ7a: `LLMPodPending` lần đầu kêu thật | 5.5.1 |
| T4 | 10 | Output `vh.py vh3-kill` (facts JSON) | `ready_before: 2`, số lỗi | LĐ7b | 5.5.2 |
| T5 | 11 | Output `vh.py vh4` | Giây tới fallback, tỉ lệ đạt SLO | LĐ7c | 5.5.2 |
| T6 | 12 | Truy vấn `ALERTS` cả phiên (Prometheus API) → `alerts.json` | Mọi cảnh báo đã kêu, kèm thời điểm | LĐ7d: cảnh báo nào kêu, cảnh báo nào không | Phụ lục E.6 |
| T7 | 5 | Output `vllm bench serve` ở λ = C → `bench-serve.txt` | TPOT, TTFT p95 | LĐ8: công cụ đo của nhóm khớp vLLM | 5.8, một dòng trong bảng |

Mọi lệnh ở bảng này chạy dạng `… 2>&1 | tee runs/v3-evidence/<tên>.txt`.

## 4. Sau phiên

1. Chọn ảnh: mỗi mã A giữ 1 ảnh, chép sang `docs/images/anh-chup/v3-a1-autoscaling.png` v.v.; ảnh thô để lại trong `runs/`.
2. Kiểm mắt từng ảnh trước khi commit: không IP, không token, chữ trên panel đọc được ở khổ A4.
3. Cập nhật [hinh-can-bo-sung.md](../luan-van/hinh-can-bo-sung.md): đánh dấu [x] các dòng đã có ảnh.
4. Ghi vào nhật ký làm việc tuần 09 và `docs/nhat-ky/van-hanh.md`: danh sách mã đã lấy, mã bỏ (kèm lý do).

## 5. Máy nhà có cần chạy không

Không cần chạy lại phép đo nào ở nhà: máy nhà chỉ có 1 GPU, không scale lên 4 được, và số đo ở nhà không so được với V2 hay V3.

Chỉ có một thứ VM không cho được: **vòng GitOps của Argo CD**, vì Argo CD chỉ cài ở cluster nhà. Nếu còn thời gian sau phiên V3 (khoảng 30 phút, không tốn tiền thuê), chụp thêm ở nhà:

| Mã | Lấy gì | Chứng minh | Chèn vào |
|---|---|---|---|
| H1 | Giao diện Argo CD: application `Synced` / `Healthy`, cây tài nguyên có ScaledObject | Cấu hình cluster lấy từ Git | 4.x (mục GitOps) |
| H2 | Một commit đổi threshold trên nhánh thử → Argo CD tự sync → `kubectl get scaledobject -o yaml` thấy giá trị mới (T: `git log -1`, mốc sync, YAML trước/sau) | Thay đổi đi qua Git, không `kubectl edit` tay | 4.x, listing ngắn |

H1, H2 là ưu tiên 3: làm sau khi đã xong phiên V3 và kéo dữ liệu về.
