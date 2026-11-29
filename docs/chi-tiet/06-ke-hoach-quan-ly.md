# 6. Kế hoạch, rủi ro, sản phẩm bàn giao và hướng mở rộng

> Thuộc [bộ tài liệu đồ án](../mo-ta-chi-tiet-do-an.md#bộ-tài-liệu) · Quyết định: [ADR-004](../adr/004-dieu-kien-thuc-te-va-pham-vi-rut-gon.md) · Phiên thuê GPU và chi phí: [Môi trường §6](05-moi-truong-danh-gia.md#6-các-phiên-thuê-gpu)

**Tóm tắt nhanh**
- Kế hoạch **9 tuần** từ 08/10 đến hạn nộp khoảng **08/12/2026**. Mỗi tuần có việc chính, sản phẩm kiểm chứng được và **điểm dừng** khi chậm.
- W1–W4 dành cho xây dựng và vận hành thử ở nhà và trên simulator, xen hai phiên thuê nhỏ (V0, V1). **Toàn bộ đánh giá trên GPU thuê dồn vào một lần thuê liền 14–15/11** (V2, dời từ 07–08/11 ngày 04/11, xem [§1.1](#11-điều-chỉnh-ngày-04112026); thực tế chạy 18–19/11 trên 4 × RTX 4060 Ti). **Đóng băng dữ liệu muộn nhất 22/11**; sau đó chỉ viết.
- Khối lượng phạm vi rút gọn khoảng **169–251 người-giờ**, vừa quỹ giờ khi mỗi người làm khoảng 12–15 giờ/tuần. Phân công theo tính năng dọc: Quang "chạy được trên GPU", Trình "tự scale và đo được" ([§5.1](#51-phân-công)).
- Sổ rủi ro gồm **28 rủi ro**; rủi ro lớn nhất là **thiếu thời gian viết**, **không có máy VM 4 GPU đạt tiêu chí vào đúng cuối tuần 14–15/11** (đã xảy ra: V2 chạy 18–19/11 trên máy khác loại), và **đồ án bị xem là thiên về cài đặt** (R21).
- 7 sản phẩm bàn giao kèm tiêu chí nghiệm thu; luận văn khoảng 60–75 trang thân bài theo khuôn T (định hướng, trần 85), chương 4 "Triển khai và vận hành" dài nhất; 13 hướng mở rộng.

---

## 1. Lịch và mốc

![Hình 9 – Kế hoạch đến hạn nộp](../images/09-ke-hoach.svg)

*Hình 9. Kế hoạch 9 tuần đến hạn nộp. Thanh màu là nhóm việc; ô đậm là phiên thuê GPU; ◆ là mốc.*

| Tuần | Ngày | Tuần | Ngày |
|---|---|---|---|
| W1 | 08/10 – 11/10 | W6 | 09/11 – 15/11 (V0+V1 gộp; **V2 14–15/11**, thực tế 18–19/11 ở W7) |
| W2 (M1) | 12/10 – 18/10 (~~V0~~) | W7 | 16/11 – 22/11 (**đóng băng dữ liệu 22/11**) |
| W3 | 19/10 – 25/10 | W8 (M4) | 23/11 – 29/11 |
| W4 (M2) | 26/10 – 01/11 (~~V1~~) | W9 | 30/11 – 06/12 |
| W5 | 02/11 – 08/11 (~~V2~~, dời sang W6) | M5 | 07/12 – 08/12 (nộp) |

| Mốc | Ngày | Tiêu chí hoàn thành (chi tiết ở §3) |
|---|---|---|
| **M1** | 18/10 | Nền tảng tối thiểu chạy ở nhà qua Argo CD; V0 đạt; đã chốt cloud |
| **M2** | 01/11 | Vận hành thử đạt ở nhà và trên simulator; runner chạy 2 lượt không cần can thiệp trên V1 |
| **M3** | ~~15/11~~ **22/11** (không lùi thêm) | Dữ liệu đánh giá đầy đủ, đã sao lưu và đóng băng; có ADR-003 |
| **M4** | 29/11 | Bản thảo đủ 6 chương gửi GVHD |
| **M5** | 07–08/12 | Nộp luận văn; tag `v1.0`. Ngày bảo vệ: chưa có |

### 1.1. Điều chỉnh ngày 04/11/2026

Cả nhóm đã đồng ý dời V2. Lý do: tới 04/11, M1 mới đạt 2/7 mục và M2 đạt 0/8 (xem [§3](#3-checklist-các-mốc)). Prometheus, KEDA và runner chưa chạy trên cluster, V0 và V1 chưa diễn ra, nên nếu giữ 07–08/11 thì V2 không thu được số liệu. Cách xử lý theo dòng "Trễ 1 tuần ở M2" của [§8](#8-dự-phòng-và-cắt-giảm-phạm-vi).

| Việc | Lịch cũ | Lịch mới |
|---|---|---|
| Xây dựng và vận hành thử | xong 01/11 | **làm local trước** (kind + simulator, rồi cluster nhà), xong trước 13/11 |
| V0, V1 | 17–18/10, 31/10–01/11 (không diễn ra) | gộp thành một phiên ngắn trước V2, dự kiến 11–12/11 |
| V2 | 07–08/11 | **14–15/11** (thực tế 18–19/11) |
| V3 dự phòng | 14–15/11 | **mất**: V2 hỏng thì áp dụng các dòng còn lại của §8 |
| Đóng băng dữ liệu (M3) | 15/11, muộn nhất 22/11 | **22/11**, không lùi thêm |
| Chọn cloud (ADR-004 K6) | 18/10 | chưa chốt, để sau phần local, nhưng phải xong trước phiên V0+V1 |

Hệ quả: không còn phiên dự phòng, nên V0+V1 bắt buộc phải kiểm được runner trên VM trước V2. Điểm dừng mới: 07/11 vòng autoscaling chạy trên kind; 10/11 runner chạy 2 lượt liền không cần can thiệp.

---

## 2. Kế hoạch từng tuần

| Tuần | Việc chính | Sản phẩm kiểm chứng được | Thuê GPU | Điểm dừng / cắt |
|---|---|---|---|---|
| **W1** (08–11/10) | Gửi GVHD email 1 trang (phạm vi rút gọn, kế hoạch, cloud, demo); Ubuntu + driver trên PC, **chạy thử vLLM trên RTX 5060**; kind + `llm-d-inference-sim` trên máy không GPU; Tailscale; tìm offer Vast thứ Bảy 10/10 và Chủ nhật 11/10; (tuỳ chọn) xin quota GPU của GCP | vLLM 1,5B trả lời có streaming trên 5060 (hoặc biên bản không chạy); bảng offer Vast; email đã gửi | Không | 5060 không chạy sau 4 giờ thử → dùng laptop 4050 hoặc thuê 1 GPU |
| **W2** (12–18/10) | k3s trên PC (+ agent laptop 4050); Argo CD core, App-of-Apps; kube-prometheus-stack + PodMonitor; khung repo và CI; ghim phiên bản; manifest vLLM cho nhà (probe, preStop, `--shutdown-timeout`); device plugin + exporter; T1–T5 trên simulator; script `vastai` + Ansible cho VM; tìm offer Vast 17–18/10 | vLLM triển khai **bằng Argo CD**; metric vào Prometheus; A2 scale pod simulator 1 → 3 | **V0** (17–18/10) | 16/10: GVHD trả lời. **18/10: chốt Vast hay GCP** |
| **W3** (19–25/10) | A1 + A2 trên GPU thật ở nhà; **test graceful shutdown** (30 stream + xoá pod, có ca đối chứng); bộ đọc log 8 pha; overlay `cloud`; máy tạo tải v1; recording rule + 6 cảnh báo + `promtool`; bot Telegram; 3 dashboard | KB2-mini ở nhà: 1 → 2 replica, cảnh báo tới Telegram, scale-down 0 lỗi; ĐG1-mini → target tạm | Không | Graceful shutdown còn lỗi → mở issue, N4 tạm ghi "báo cáo" |
| **W4** (26/10–01/11) | Rolling update theo ADR-005 + VH2 ở nhà (gồm ca 1 replica); L2 (pre-pull, compile cache); 6 runbook; runner (áp cấu hình, reset, thu thập, đẩy R2, checkpoint, tự dừng); Sealed Secrets; file ma trận | Runner chạy 2 lượt không cần can thiệp trên V1; ĐG1 thử | **V1** (31/10–01/11) | Runner chưa chạy trọn → V2 bỏ A1 × KB3 và bỏ L0 |
| **W5** (02–08/11) | *Sửa 04/11:* làm local trước. kind + simulator + KEDA + A2; máy tạo tải vào simulator và vLLM nhà; Prometheus, cảnh báo trên cluster nhà; bắt đầu runner; bắt đầu viết chương 2–3 | A2 scale simulator 1 → 3 dưới tải (07/11) | ~~V2~~ (dời) | 07/11 vòng trên kind chưa chạy → cả hai dồn vào việc này, dời Argo CD |
| **W6** (09–15/11) | *Sửa 04/11:* runner 2 lượt liền trên kind và 1 lượt ở nhà; ĐG1-mini, graceful shutdown, Argo CD ở nhà; chọn cloud, script VM; **nạp tiền trước 13/11** | Runner chạy 2 lượt không cần can thiệp (10/11); dữ liệu V2 đã đẩy lên R2 | V0+V1 gộp (~11–12/11); **V2** (14–15/11) | 10/11 runner chưa chạy trọn → V2 giảm số lượt lặp, bỏ KB3 của S1 (§8). Sau 3 giờ chạy ma trận mà < 70% lượt hợp lệ → dừng, sửa, chạy lại phần hỏng trong 15/11 |
| **W7** (16–22/11) | Phân tích V2 (C1–C6); chương 4–5; bảng nghiệm thu; ADR-003; dựng video (nếu chốt demo bằng video) | **Đóng băng dữ liệu 22/11** | Không | Sau 22/11 không đo thêm, bất kể kết quả; thiếu ô nào thì ô đó chỉ có 1 lượt |
| **W8** (23–29/11) | Chương 1, 6; rà chương 2–5; slide | **Bản thảo đủ 6 chương gửi GVHD (29/11)** | Không | – |
| **W9** (30/11–06/12) | Sửa theo GVHD; chèn hình; định dạng; tag `v1.0` | Bản cuối, slide | Không | – |
| 07–08/12 | Nộp | – | – | – |

Việc gắn với máy: các bước cài đặt trên PC (driver, k3s server) cần người ở cạnh PC; người không có GPU làm việc trên simulator và truy cập cluster nhà qua Tailscale.

---

## 3. Checklist các mốc

> Tình trạng cập nhật ngày **08/11/2026** (lần trước 04/11); các quyết định sau V0+V1 gom ở [ADR-006](../adr/006-chot-may-model-va-kich-ban-truoc-v2.md), kèm bảng tình trạng phạm vi tới 10/11 (ADR-006 §3). Chỉ tích khi mục đạt trọn vẹn; mục mới làm một phần có ghi chú *(ngày: …)*.

### M1 (18/10): nền tảng tối thiểu
- [x] vLLM chạy trên GPU nhà (5060 hoặc 4050); đã ghim digest và revision model. *(04/11: RTX 5060, `v0.31.0@sha256:…`, Qwen2.5-1.5B ghim revision; xem [phiên bản](../phien-ban.md).)*
- [x] vLLM được triển khai **bằng Argo CD** từ overlay `home`; gọi được API có streaming; có `--shutdown-timeout`. *(06/11: sau khi merge PR #7–#11, Argo CD core trên PC sync App-of-Apps nhà: 7 Application `Synced`/`Healthy`, gồm `serving`. API có streaming, không key → 401. Model nhà đổi sang Qwen2.5-0.5B.)*
- [x] Prometheus có metric vLLM, GPU, Traefik (5 s). *(06/11: kube-prometheus-stack trên PC; target `llm-serving/vllm`, `gpu/nvidia-gpu-exporter`, `monitoring/traefik` đều `up`, chu kỳ 5 s; request qua Ingress được Traefik đếm đúng.)*
- [x] Simulator chạy trên kind; A2 scale 1 → 3 trên simulator. *(06/11: ScaledObject A2 lên `main` qua PR #11 (bản nháp, Trình review và thay bằng bản chính ở `feat/tr2-sim`). Trên kind: quyết định 3 replica ở 17 s, 3 pod Ready ở 27 s, scale-down đúng window 300 s rồi 1 pod/60 s.)*
- [x] Repo có CI chạy xanh. *(04/11: PR #5; 6 job xanh trên `main` ngày 02/11.)*
- [x] V0 đạt: k3s có GPU trong VM Vast, vLLM 7B trả lời, đã đo `fio` và TPOT. *(08/11: VM 4 × A4000, model 3B (chốt thay 7B cùng ngày); ghi tuần tự 599 MB/s, TPOT 17,2 ms ở 1 request. Xem [van-hanh.md](../nhat-ky/van-hanh.md) 08/11.)*
- [x] Đã chốt cloud (ADR-004 K6). *(08/11: Vast VM; ADR-004 §7 ghi GCP bị từ chối quota (PR #15). 10/11: loại máy V2 4 × A4000 chốt ở ADR-006 C2. 18/11: V2 chạy trên 4 × RTX 4060 Ti vì không có máy A4000, xem [Thông số §10.2](00-thong-so.md#102-gpu-thuê).)*

### M2 (01/11): vận hành thử đạt
- [ ] A1, A2 qua bài kiểm thử T1–T7 (trên simulator và GPU nhà). *(08/11: T1–T5 tự động trên kind; A1, A2 scale 1 → 4 trên GPU thật ở V1; A1 không tự về 1 replica sau tải (Kiến trúc §13); chưa có T6, T7.)*
- [ ] Graceful shutdown: 0 lỗi trong 3 lần thử, ca đối chứng có lỗi. *(06/11: 0 lỗi trong 3 lần (144/144 stream); đối chứng không preStop, timeout 0 nhưng grace 180 s cũng 0 lỗi, chỉ đối chứng grace 5 s mới cắt 48/48. vLLM 0.31.0 không dừng khi nhận SIGTERM, nên request an toàn là nhờ grace period, drain chưa hoạt động như thiết kế; pod giữ GPU đủ 180 s. Xem [van-hanh.md](../nhat-ky/van-hanh.md) 06/11.)*
- [ ] Đủ 3 dashboard; 6 cảnh báo có unit test, tới được Telegram; **mỗi cảnh báo có runbook**. *(08/11: 3 dashboard và `make dashboards-check` (PR #23), kiểm trên kind. 04/11: 7 quy tắc cho 6 cảnh báo, 8 unit test `promtool`, 7 runbook (PR #3). Chưa có Telegram, chưa áp cảnh báo lên cluster. 29/11: cảnh báo đã áp trên kind và V2; `KedaScalerErrors` gửi tin firing và resolved tới bot Telegram thật trên kind, 2 tin, 0 lỗi gửi ([van-hanh.md](../nhat-ky/van-hanh.md) 29/11).)*
- [ ] Bảo mật tối thiểu đạt checklist ([Vận hành §8](04-van-hanh.md#8-bảo-mật-tối-thiểu)).
- [ ] VH1, VH2 (gồm ca 1 replica), VH6 đạt ở nhà. *(24/11: VH1 lấy từ pha `drop` của KB2 trên V2; vòng Git của VH2 chạy trên kind + simulator có Argo CD, ca 1 replica đã đo trên V2; tin Telegram thật kiểm trên kind ([ADR-007](../adr/007-doi-vh1-vh2-f6-n8-khoi-cluster-nha.md)).)*
- [x] ĐG1-mini xong; có `capacity-home.json`. *(06/11: đo lại với 0,5B bằng runner, 10 mức λ đều hợp lệ: C = 12,5 req/s, B\* = 28,4, threshold A2 tạm 23; chưa đối chiếu với `vllm bench serve` (bước 7). Bản 1,5B giữ ở `capacity-home-1.5b.json`.)* *(05/11: có bản tạm `envs/home/experiments/capacity.json`: C = 6 req/s, B\* ≈ 27, threshold A2 tạm 21. Còn thiếu: quét bước 0,25 quanh λ = 6; lượt λ = 6 bị máy tạo tải đánh dấu không hợp lệ vì 1 chu kỳ CPU throttle.)*
- [ ] LT1–LT8 có kết quả (dự đoán, số đo, giải thích) trong `docs/nhat-ky/van-hanh.md` ([Môi trường §19](05-moi-truong-danh-gia.md#19-kiểm-chứng-lý-thuyết-lt1lt8)). *(05/11: LT1 (5060), LT2, LT3 có kết quả trong `van-hanh.md`; dữ liệu ĐG1-mini đã có cho LT5, LT6 của Trình; LT1 trên 4050, LT4, LT7, LT8 chưa làm.)* *(16/11: LT7 có kết quả, đo trên simulator. LT5 có kết quả từ dữ liệu nhà (ĐG1-mini 1,5B và 0,5B) và simulator; V2 chưa có.)* *(16/11: LT6 có kết quả từ dữ liệu nhà (ĐG1-mini); phần V2 từ lượt A1 chưa có.)* *(21/11: LT5, LT6 thêm V2. LT5: 27/27 cửa sổ chưa xếp hàng lệch −5,8…+4,9 %, kể cả lúc 4 replica. LT6: util = 1,000 từ 0,57 C, không tách được; dự đoán "A1 × KB1 gần bằng S4" đúng (97–98 % GPU-giây của S4 trong pha `steady`). Còn thiếu: so tổng util theo node với số pod đang có request, trên dữ liệu thô.)* *(16/11: LT8 có kết quả, đo trên simulator: 9/9 lần bơm, x = 0,1 không kêu, x = 0,3 và 0,6 kêu đúng như dự đoán (lệch −11 đến +31 s).)*
- [x] Máy tạo tải đạt tiêu chí tự kiểm tra; runner chạy 2 lượt **không cần can thiệp** trên V1; `make bootstrap` dựng xong VM dưới 30 phút. *(08/11: runner chạy A1 × KB3, A2 × KB2 liền nhau không can thiệp; tự kiểm đánh dấu cả 2 invalid vì máy tạo tải 2 lõi vượt ngưỡng CPU, Quang chấp nhận sau xem xét (nhật ký tuần 05). Ansible dựng VM 164 s, tới vLLM phục vụ 12,5 phút; cài nền vẫn bằng script tay.)*

### M3 (22/11): xong đánh giá
- [x] `capacity.json` đã chốt (C, B\*, SLO, threshold), có ADR-003 đi kèm. *(18/11: C = 3,5 req/s, B\* = 46,3, target A2 37 chốt trước ma trận; ADR-003 viết ngày 27/11.)*
- [ ] Cold start: L0 và L2 đủ số lần hợp lệ.
- [ ] Ma trận: mọi ô đủ số lượt hợp lệ.
- [ ] VH1–VH6 có kết quả trên môi trường tương ứng.
- [ ] Bảng nghiệm thu đã điền đủ.
- [ ] Toàn bộ dữ liệu đã sao lưu, có checksum; instance đã huỷ; chi phí thực tế đã ghi.

### M4 (29/11): bản thảo
- [ ] Đủ 6 chương ở lượt 1 (§11.1): mọi mục của dàn ý có bản base; mọi hình và bảng có chú thích và được dẫn trong bài.
- [ ] Bảng nghiệm thu kèm số liệu cho mọi yêu cầu F1–F7, N1–N8; chỗ chưa có số ghi "chưa đo".
- [ ] Có mục Hạn chế (5.7, 6.2).
- [ ] Bản base đã gửi Quang review. Từ 22/11, Trình viết bản base và Quang review sau khi base xong, nên việc review toàn bộ chuyển sang M5.

### M5 (07–08/12): nộp
- [ ] Bản cuối đúng quy định trình bày của trường.
- [ ] Quang đã review toàn bộ bản base; góp ý đã xử lý.
- [ ] Slide (15–20 trang) sẵn sàng; hình thức demo đã chốt.
- [ ] Repo gắn tag `v1.0`; README hướng dẫn tái lập.

---

## 4. Đường găng và phụ thuộc

```text
Thử vLLM trên 5060 (W1) ─► k3s + Argo CD + giám sát ở nhà (W2) ─► A1/A2, graceful shutdown, cảnh báo (W3)
      ─► rolling update, runbook, runner (W4) ─► V2: toàn bộ đánh giá (14–15/11, dời từ 07–08/11; thực tế 18–19/11) ─► phân tích (W6) ─► chương 5 (W7)
Simulator: A2, dashboard, cảnh báo, runner (W1–W4, song song) ──────────────────────┘
Tìm offer Vast (W1–W2) ─► V0 (17–18/10) ─► chốt cloud (18/10) ─► V1 (31/10–01/11) ─┘
Viết chương 2–4 (W5–W7) ─► bản thảo (29/11) ─► bản cuối (06/12)
```

- **Đường găng:** cài GPU nhà → nền tảng ở nhà → vận hành thử → V1 → **V2** → phân tích → chương 5 → bản thảo. Gần như không có độ dư; mỗi tuần có điểm dừng ở §2.
- **Có thời gian đệm:** dashboard, cảnh báo, runner và autoscaling làm trên simulator song song với phần GPU thật.
- **Phụ thuộc bên ngoài:** có máy 4 × A4000 chế độ VM (≥ 20 vCPU) hoặc dự phòng 4 × 4090 vào cuối tuần 14–15/11 ([ADR-006](../adr/006-chot-may-model-va-kich-ban-truoc-v2.md) C2). *(Thực tế 18/11: không có máy A4000, máy 4090 không lên SSH; V2 chạy trên 4 × RTX 4060 Ti.)*

---

## 5. Gói công việc và ước lượng người-giờ

**Phân công:** chốt ngày 15/10/2026, chi tiết ở [§5.1](#51-phân-công). Minh chứng đóng góp: lịch sử commit và PR (ai viết, ai review), issue được gán, **nhật ký làm việc cá nhân** (`docs/nhat-ky/lam-viec/<người>/`), nhật ký tuần và biên bản họp GVHD.

Ước lượng dưới đây giả định nhóm chưa từng dùng vLLM, GPU trên Kubernetes và Argo CD; thời gian học được tính vào từng gói.

| Gói | Nội dung | Phạm vi cũ (người-giờ) | Rút gọn (người-giờ) | Giả định chính |
|---|---|---|---|---|
| WP1 Hạ tầng | Máy nhà, k3s bằng Ansible, script `vastai`, lưu trữ, ngân sách | 30–45 | 14–20 | Một Ansible cho nhà và VM; bỏ TensorDock, burn-in đầy đủ |
| WP2 IaC, GitOps, CI | Repo, Kustomize, Argo CD, Sealed Secrets, CI, Makefile | 25–40 | 12–18 | Học Argo CD 6–8 giờ; CI ít job |
| WP3 GPU, vLLM, cold start | Device plugin, Deployment, lưu trữ model, L2, đo 8 pha | 40–65 | 25–38 | Học vLLM và GPU trên K8s 10–12 giờ; rủi ro sm_120 thêm 5–10 giờ |
| WP4 Autoscaling | ScaledObject, `behavior`, target, T1–T7 | 15–25 | 8–12 | Dùng simulator |
| WP5 Giám sát, SLO, cảnh báo | Prometheus, 3 dashboard, recording rule, 6 cảnh báo, Alertmanager | 30–45 | 15–22 | Dashboard mẫu của vLLM; `promtool` |
| WP6 Vận hành | 6 runbook; rolling update; sự cố; dựng lại; bảo mật tối thiểu; chi phí | 25–40 | 10–16 | Runbook nửa trang |
| WP7 Đánh giá | Máy tạo tải, runner, ĐG1–ĐG3, VH1–VH6, xử lý số liệu | 55–85 | 30–45 | Gồm khoảng 15–20 giờ trực các phiên thuê |
| WP8 Luận văn, slide, video | Viết, hình, slide, video | 110–170 | 55–80 | 1,2–1,5 giờ/trang khi đã có bản nháp từ bộ tài liệu này; video 8–12 giờ |
| **Tổng** | | **330–515** | **169–251** | Quỹ giờ 135–270 → chỉ vừa khi mỗi người làm ≥ 12 giờ/tuần |

### 5.1. Phân công

**Nguyên tắc**
- Hai người **cùng vai trò** (DevOps/SRE), chia theo **tính năng dọc**. Ai sở hữu tính năng nào thì làm trọn tính năng đó: thiết kế chi tiết, code và manifest, kiểm thử, phần giám sát liên quan, runbook, rồi viết mục luận văn tương ứng (từ 22/11/2026: Trình viết bản base toàn bộ luận văn, người sở hữu tính năng soát mục tương ứng, xem §11.1). Người còn lại review PR (bắt buộc từ W3).
- Mọi việc trên cluster đều làm được từ xa qua Tailscale (Trình có quyền kubectl và SSH đầy đủ). *(24/11: Trình chưa có kubeconfig; các việc cần quyền này chuyển sang kind + simulator, [ADR-007](../adr/007-doi-vh1-vh2-f6-n8-khoi-cluster-nha.md).)* Chỉ các việc **phải có mặt cạnh máy** do Quang làm: cài OS và driver, khởi động lại khi máy treo, cắm dây. Phần này tốn khoảng 3–5 giờ cho cả dự án, đã tính khi cân giờ.
- Cluster nhà chạy **một node là PC**. Từ 06/11, RTX 5060 được chia thành 2 GPU replica (time-slicing) và chạy model 0,5B, nên các bài cần nhiều replica (KB2-mini 1 → 2, VH1, VH2) làm được trên PC; drain node (VH3) làm trên kind nhiều node. Laptop 4050 không còn bắt buộc ([ADR-004 §7](../adr/004-dieu-kien-thuc-te-va-pham-vi-rut-gon.md#7-cập-nhật-sau-ngày-08102026)).
- **Học chéo:** mỗi người chạy ít nhất một kịch bản VH thuộc phần của người kia. VH5 ở nhà do **Trình** dựng lại cluster theo README, đúng yêu cầu N8 "người thứ hai dựng lại". *(24/11: Trình dựng lại cluster kind + simulator thay cho cluster nhà, [ADR-007](../adr/007-doi-vh1-vh2-f6-n8-khoi-cluster-nha.md).)*

**Quang: "chạy được trên GPU"** (hạ tầng → serving → vòng đời pod → đo năng lực)

| Mã | Tính năng | Gói | Người-giờ |
|---|---|---|---|
| Q1 | Hạ tầng nhà: Ansible k3s (PC + laptop), NVIDIA, device plugin, GPU exporter | WP1, WP3 | 9–12 |
| Q2 | Cloud: `vast.sh`, Ansible cho VM, overlay `cloud`, `make bootstrap`; phiên V0 | WP1 | 5–8 |
| Q3 | Serving vLLM: Deployment, probe, preStop, lưu trữ model, overlay `home`, ghim digest | WP3 | 12–18 |
| Q4 | Cold start: L2 (pre-pull, compile cache), đo 8 pha, L0/L2 trên V2 | WP3 | 8–12 |
| Q5 | Vòng đời pod an toàn: test graceful shutdown, rolling update (ADR-005), VH1, VH2, VH3 | WP6, WP7 | 8–12 |
| Q6 | Runner (áp cấu hình, reset, thu thập, đẩy R2, checkpoint) và ĐG1 → `capacity.json`, ADR-003 | WP7 | 12–16 |
| Q7 | VH5 trên VM (bootstrap từ máy trắng), sổ chi phí | WP6 | 3–5 |
| Q8 | Kiểm chứng lý thuyết LT1–LT4: giới hạn decode, KV-cache, batching, cold start ([Môi trường §19](05-moi-truong-danh-gia.md#19-kiểm-chứng-lý-thuyết-lt1lt8)) | WP7 | 4–6 |
| | **Cộng** (chưa tính luận văn, chưa tính trực V2) | | **61–89** |

**Trình: "tự scale và đo được"** (GitOps → autoscaling → giám sát, cảnh báo → tải và phân tích)

| Mã | Tính năng | Gói | Người-giờ |
|---|---|---|---|
| TR1 | GitOps và CI: Argo CD core, App-of-Apps (thêm app `autoscaling`, `observability` trước V2), CI; ~~Sealed Secrets~~ (lược 12/11, [ADR-006 §3.1](../adr/006-chot-may-model-va-kich-ban-truoc-v2.md#31-quyết-định-ngày-12112026)) | WP2 | 12–18 |
| TR2 | Simulator và autoscaling: kind + simulator, ScaledObject A1–A4, `behavior`, T1–T7 (simulator và GPU nhà) | WP4 | 8–12 |
| TR3 | Giám sát và SLO: kube-prometheus-stack, PodMonitor, recording rule, 3 dashboard | WP5 | 9–13 |
| TR4 | Cảnh báo: 6 cảnh báo + `promtool`, Alertmanager → Telegram, 6 runbook | WP5, WP6 | 10–14 |
| TR5 | Máy tạo tải v1, bộ đọc log 8 pha (`parse_vllm_log`) | WP7, WP3 | 8–11 |
| TR6 | VH4 (mất nguồn metric), VH6 (cảnh báo đúng), bảo mật tối thiểu (API key, rate limit, NetworkPolicy) | WP6, WP7 | 5–8 |
| TR7 | Phân tích: `build_tables.py`, biểu đồ C1–C6, số liệu cho bảng nghiệm thu | WP7 | 8–12 |
| TR8 | Kiểm chứng lý thuyết LT5–LT8: định luật Little, GPU util bão hoà, trễ HPA, burn rate ([Môi trường §19](05-moi-truong-danh-gia.md#19-kiểm-chứng-lý-thuyết-lt1lt8)) | WP7 | 6–7 |
| | **Cộng** (chưa tính luận văn, chưa tính trực V2) | | **66–95** |

Phần Trình nhỉnh hơn khoảng 5–6 giờ, bù cho các việc phải có mặt cạnh máy của Quang. **Việc chung:** trực V2 (cả hai, chia ca, mỗi người khoảng 10 giờ); V1 do Quang chính, Trình online; họp tuần; review PR của nhau.

**Theo tuần (W2–W5)**

| Tuần | Quang | Trình |
|---|---|---|
| W2 (còn lại, 15–18/10) | Q1: k3s trên PC (+ laptop); vLLM `home` (Q3); `vast.sh` + V0 (Q2) | Simulator trên kind + T1–T5 (TR2); sau khi k3s lên: Argo CD + các app, kube-prometheus-stack (TR1, TR3); CI |
| W3 | Test graceful shutdown (Q5); overlay `cloud` (Q2); ĐG1-mini → `capacity-home.json` (Q6); **LT1, LT2** (Q8) | A1, A2 trên GPU nhà (TR2); recording rule, 6 cảnh báo, Telegram (TR4); 3 dashboard (TR3); máy tạo tải v1 (TR5); **LT7** (TR8) |
| W4 | Rolling update + VH2 (Q5); L2 (Q4); runner (Q6); **LT3, LT4** (Q8); **V1** | 6 runbook (TR4); Sealed Secrets (TR1); file ma trận; bộ đọc log 8 pha (TR5); VH4 ở nhà (TR6); **LT5, LT6, LT8** (TR8) |
| W5 | VH1, VH3 ở nhà (Q5); script VH5 (Q7); chuẩn bị V2; viết phần mình ở chương 2–3 | `build_tables.py` (TR7); VH6 ở nhà; bảo mật tối thiểu (TR6); viết phần mình ở chương 2–3 |
| W5–W6 | **V2** (cả hai) | **V2** (cả hai) |

Nếu một người chậm, người kia nhận việc theo thứ tự ưu tiên của [§8](#8-dự-phòng-và-cắt-giảm-phạm-vi), không chờ.

**Luận văn:** từ 22/11/2026, Trình viết bản base toàn bộ luận văn, **lấy từ nhật ký làm việc cá nhân** của cả hai người (do AI agent của từng người ghi theo quy tắc trong `AGENTS.md`), thiết kế và dữ liệu đo; Quang review toàn bộ, sửa và cập nhật số. Bảng dưới ghi người sở hữu tính năng của từng mục (số mục theo [§11.1](#111-dàn-ý-luận-văn)); người này soát kỹ sự kiện và số trong mục đó.

| Chương | Quang | Trình |
|---|---|---|
| Mở đầu | Cùng soát (tóm lược mọi chương) | Cùng soát |
| 1. Giới thiệu | Toàn chương | – |
| 2. Cơ sở lý thuyết | 2.1, 2.3 | 2.2, 2.4–2.6 |
| 3. Yêu cầu và thiết kế | 3.2, 3.4, 3.6 (ĐG1, ĐG3, VH1–VH3, VH5) | 3.1, 3.3, 3.5, 3.6 (ĐG2, VH4, VH6, tính hợp lệ) |
| 4. Triển khai và vận hành | 4.1 (hạ tầng, dựng lại), 4.2, 4.4, 4.5, 4.7 (runner) | 4.1 (GitOps, CI, bí mật, bảo mật), 4.3, 4.6, 4.7 (máy tạo tải, phân tích) |
| 5. Đánh giá | 5.1, 5.2, 5.4, 5.5 (VH1–VH3, VH5, graceful shutdown), 5.7 | 5.3, 5.5 (VH4, VH6), 5.6, 5.7 |
| 6. Kết luận | – | Toàn chương |
| Ghép và định dạng | Slide, video demo | Luận văn (khuôn T ở [quy tắc viết §1](../luan-van/quy-tac-viet.md#1-khuôn-trình-bày), hình, tài liệu tham khảo) |

---

## 6. Hợp đồng giao diện giữa các phần

Các phần của hệ thống được làm song song (một phần trên GPU thật, một phần trên simulator), nên giao diện giữa chúng được cố định trước và chỉ thay đổi qua PR có người kia duyệt:

| Giao diện | Bên cung cấp → bên dùng | Nội dung cố định |
|---|---|---|
| **Hạ tầng** | Hạ tầng → serving | Kubeconfig, danh sách node và nhãn, đường dẫn NVMe, tham số k3s; cách thuê và huỷ máy |
| **Metric** | Serving → giám sát, đánh giá | Tên metric vLLM và GPU (theo phiên bản đã ghim), label `namespace`, `pod`; **danh sách bucket** của histogram TTFT |
| **Cấu hình** | Autoscaling → runner | Mỗi cấu hình autoscaling là một file ScaledObject đơn `common/autoscaling/eval/<ID>.yaml` với ID ∈ {A1, A3, A4}; A2 dùng thẳng file base chính thức `common/autoscaling/a2/scaledobject-a2.yaml`; S1, S4 không có file (runner đặt `replicas`); tên ScaledObject `vllm-<id>`; cách tạm dừng và bỏ tạm dừng |
| **Tham số model** | Serving → đánh giá | `served-model-name`, `max-model-len`, tokenizer để sinh prompt |
| **Cảnh báo và runbook** | Giám sát → vận hành | Tên cảnh báo, nhãn `severity`, đường dẫn runbook; mẫu runbook |
| **Runner** | Đánh giá → mọi phần | `make run MATRIX=…`; runner đọc `capacity.json`; hook phân tích log vLLM là một hàm `parse_vllm_log(text) → dict` |
| **Dữ liệu** | Đánh giá → phân tích | Cấu trúc thư mục lượt chạy ([Môi trường §14.2](05-moi-truong-danh-gia.md#142-dữ-liệu-của-một-lượt)) |

Nhờ hợp đồng này, dashboard, cảnh báo, autoscaling và runner được viết với **simulator** trong khi vLLM thật đang được dựng, rồi ghép lại ở W3.

---

## 7. Quy trình làm việc và nhịp với GVHD

| Hoạt động | Nhịp | Công cụ | Kết quả |
|---|---|---|---|
| Quản lý việc | Liên tục | GitHub Projects: Todo / Doing / Review / Done; mỗi đầu việc là một issue (≤ 2 ngày) | Tiến độ nhìn thấy được |
| Nhánh và PR | Mỗi thay đổi | Nhánh `feat/…`, `fix/…`; PR nhỏ; **review trong 48 giờ** | Lịch sử rõ ràng; cả hai hiểu toàn hệ thống |
| CI | Mỗi PR | §10.4 | Không merge khi CI đỏ |
| Họp nhóm | Hằng tuần, 30 phút | Tuần trước làm gì, tuần này làm gì, đang vướng gì; rà rủi ro (5 phút) | Ghi chú trong `docs/nhat-ky/tuan-XX.md` |
| Nhật ký quyết định | Khi có quyết định lớn | `docs/adr/NNN-<ten>.md` | Giải thích được mọi lựa chọn khi bảo vệ |
| Nhật ký vận hành | Sau mỗi kịch bản VH, mỗi sự cố, mỗi phiên thuê | `docs/nhat-ky/van-hanh.md` | Bằng chứng cho chương 4 và 5 |
| Nhật ký làm việc cá nhân | Sau mỗi phiên làm việc (AI agent tự ghi theo `AGENTS.md`) | `docs/nhat-ky/lam-viec/<người>/tuan-XX.md` | Nguyên liệu viết luận văn; minh chứng đóng góp từng người |

**Học chéo:** trước W8, mỗi người tự demo được toàn hệ thống: từ `make home-up`, qua một lần cảnh báo và xử lý theo runbook, tới biểu đồ C1.

**Nhịp với GVHD** (khoảng 2 tuần một lần):

| Buổi | Thời điểm | Nội dung |
|---|---|---|
| 1 | W1–W2 (email trước 12/10, trả lời trước 16/10) | Duyệt phạm vi rút gọn, kế hoạch 9 tuần, cloud, hình thức demo, bản mô tả 3.0, ADR-004 |
| 2 | Cuối W2 | Kết quả M1, V0; cloud đã chốt |
| 3 | Cuối W4 | Demo M2 (một lần cảnh báo và xử lý theo runbook); duyệt kế hoạch V2 và ngân sách |
| 4 | W6 | Kết quả V2: năng lực, cold start, ma trận sơ bộ, kịch bản vận hành |
| 5 | W8 | Nộp bản thảo (29/11) |
| 6 | W9 | Góp ý bản thảo, duyệt slide |

**Mẫu nội dung mỗi buổi (khoảng 30 phút):** (1) đã làm gì so với kế hoạch; (2) demo hoặc kết quả; (3) rủi ro và vấn đề đang vướng; (4) những điểm cần GVHD quyết định hoặc góp ý; (5) việc cần làm đến buổi sau.

---

## 8. Dự phòng và cắt giảm phạm vi

| Tình huống | Hành động |
|---|---|
| **vLLM không chạy trên RTX 5060** | Laptop 4050 làm node GPU; hoặc thuê 1 GPU cho các bài cần GPU thật; phần còn lại làm trên simulator |
| **GVHD không đồng ý phạm vi rút gọn** | Đòi ma trận đủ 28 lượt: thêm khoảng 6 giờ máy 4 GPU (~10–15 USD), vẫn trong ngân sách. Đòi demo trực tiếp với GPU: mang PC đi hoặc dùng Tailscale. Đòi lịch 16 tuần: không khả thi với hạn 08/12, cần GVHD và trường xác nhận lại hạn |
| **Tới 18/10 không có offer Vast đạt tiêu chí** | ~~Chuyển sang GCP~~ (GCP bị từ chối quota 05/11). Đã xử lý 08/11: đổi sang 4 × A4000 và model 3B (ADR-006). Nếu 14/11 cũng không có: 4 × 4090 VM đắt hơn, hoặc máy 2 GPU với N = 2 và viết lại N3 theo N ở ADR-003. Đã xảy ra 18/11: không có máy A4000, máy 4090 không lên SSH; dùng 4 × RTX 4060 Ti 16 GB |
| **Trễ 1 tuần ở M2** | Bỏ các mục Could; nếu V2 vẫn chưa sẵn sàng thì dời V2 sang 14–15/11 (mất phiên dự phòng) |
| **Runner chưa chạy trọn ở V1** | V2 giảm số lượt lặp của mọi ô (tối thiểu 1 lượt/ô) và bỏ KB3 của S1. **Không bỏ A1 và L0**: đây là đối chứng cho đóng góp 2 và 3 |
| **V2: sau 3 giờ chạy ma trận mà < 70% lượt hợp lệ** | Dừng runner, sửa, chạy lại phần hỏng trong 15/11 (không còn V3, [ADR-006](../adr/006-chot-may-model-va-kich-ban-truoc-v2.md) C9). Hết giờ thì ô đó chỉ có 1 lượt |
| **Máy hỏng giữa V2** | Giữ các kịch bản đã chạy trọn bộ cấu hình; thuê ngay một máy Vast khác trong 14–15/11, chạy lại ĐG1 và trọn kịch bản bị hỏng trên máy mới; ghi `session_id` mới. Không kịp thì kịch bản đó chỉ có số liệu từ máy cũ |
| **Hoàn toàn không thuê được GPU** (kế hoạch Z) | Ở nhà với model 0,5B, N = 2 GPU replica time-slicing, hoặc trên simulator; số liệu hiệu năng chỉ minh hoạ ([Môi trường §5](05-moi-truong-danh-gia.md#5-dự-phòng-và-kế-hoạch-z)) |
| **Một người phải nghỉ 1–2 tuần** | Người còn lại làm tiếp các việc thuộc đường găng; tạm dừng việc viết; báo GVHD |

Thứ tự cắt: Could → Should, theo [Thông số §5](00-thong-so.md#5-mức-độ-thành-công). **Không cắt các ca đối chứng** (A1, S1/S4, L0, ca đối chứng của graceful shutdown và VH2c) và **không cắt LT1–LT8**, vì đây là phần biến đồ án từ "đã cài" thành "đã chứng minh" (R21). Khi cần cắt, giảm số lượt lặp hoặc bỏ mục Could trước. **Không lùi ngày đóng băng dữ liệu quá 22/11**; bản thảo có thể thu hẹp chương 5 thay vì trễ hạn nộp.

---

## 9. Rủi ro

### 9.1. Phương pháp

- **Khả năng (K):** 1 thấp · 2 trung bình · 3 cao.
- **Ảnh hưởng (A):** 1 chậm vài ngày · 2 chậm một mốc hoặc giảm chất lượng một phần kết quả · 3 đe doạ việc hoàn thành đồ án.
- **Điểm = K × A.** Từ 6 trở lên là **ưu tiên cao**, phải có kế hoạch B chi tiết.
- Rà soát hằng tuần (5 phút cuối buổi họp nhóm), cập nhật trạng thái trên board.

### 9.2. Sổ đăng ký rủi ro

| ID | Nhóm | Rủi ro | Dấu hiệu sớm | K | A | Điểm | Phòng ngừa | Kế hoạch B |
|---|---|---|---|---|---|---|---|---|
| R1 | Chi phí | Tiền thuê GPU vượt dự toán | V2 kéo dài quá 24 giờ; nhiều lượt phải chạy lại | 1 | 2 | 2 | Phát triển ở nhà và trên simulator; V0, V1 trước; tín dụng trả trước làm giới hạn cứng; runner tự dừng | Bỏ lượt Could; V3 chỉ chạy phần tối thiểu |
| R2 | Hạ tầng | Không có máy VM 4 GPU đạt tiêu chí vào đúng cuối tuần V2 (**đã xảy ra** với 4 × 4090: 06/11 không có máy verified vừa giá → đổi sang 4 × A4000, ADR-006; lại xảy ra 18/11 với A4000 → dùng 4 × RTX 4060 Ti) | `make find MODE=v2` sáng 14/11 không có offer A4000 (09/11: không có) | 2 | 3 | **6** | Lọc bằng `vast.sh`; đo máy bằng `make probe`; code tham số hoá theo N | 4 × 4090 VM (~2,5 USD/giờ, trong trần); máy 2 GPU với N = 2; kế hoạch Z |
| R3 | Hạ tầng | Thuê nhầm máy container (không chạy được K8s) | Không có systemd | 1 | 2 | 2 | Chỉ lọc máy `vms_enabled=true`; thử ở V0 | Huỷ, thuê máy khác |
| R4 | Hạ tầng | Máy lỗi hoặc bị thu hồi giữa V2 | Mất kết nối, node NotReady, GPU biến mất | 2 | 2 | 4 | Chỉ thuê on-demand; sao lưu sau mỗi lượt; `progress.json` | Thuê máy Vast khác ngay trong 14–15/11, chạy lại trọn kịch bản hỏng (không còn V3) |
| R5 | Kỹ thuật | Device plugin hoặc exporter GPU khó chạy trên k3s ở nhà | Tới cuối W2 vẫn chưa thấy `nvidia.com/gpu` | 2 | 2 | 4 | Theo hướng dẫn k3s; chỉ cài device plugin | Simulator cho phần lớn việc; thử GPU trên V0 |
| R6 | Kỹ thuật | Cold start quá dài làm autoscaling "vô dụng" ở KB2 | L2 vẫn ≥ 3 phút ở V1 | 2 | 1 | 2 | Tối ưu L2; đĩa VM đọc ≥ 1 GB/s | Ghi N2a "không đạt", dùng số đo 8 pha chỉ ra pha chậm; cân nhắc warm pool |
| R7 | Kỹ thuật | Scale-down hoặc rolling update làm lỗi request | Có lỗi ở test graceful shutdown hoặc VH2 | 2 | 2 | 4 | `--shutdown-timeout`, preStop, grace period; bước nâng min = 2 khi cập nhật; kiểm thử từ W3 | Tăng preStop; chủ động gỡ pod khỏi Endpoints trước; ghi vào runbook và đo lại |
| R8 | Kỹ thuật | Tên, ý nghĩa metric hoặc cờ vLLM thay đổi | Truy vấn trả rỗng; cờ không có trong `--help` | 2 | 1 | 2 | Ghim digest ở W2; kiểm tra `/metrics`, `--help`, danh sách bucket | Cập nhật truy vấn, ghi vào phụ lục |
| R9 | Đo lường | Máy tạo tải là nút thắt hoặc đo sai | Độ lệch lịch gửi p99 > 50 ms; event loop nghẽn; TTFT lệch với `vllm bench` | 2 | 2 | 4 | Lịch sinh trước; tự kiểm tra phía gửi và phía nhận mọi lượt; đối chiếu công cụ chuẩn | Nhiều tiến trình; loại lượt hỏng |
| R10 | Đo lường | Kết quả dao động lớn giữa các lượt, khó nghiệm thu | Kiểm tra năng lực giữa phiên lệch > 10%; hai lượt cùng ô chênh nhiều | 2 | 2 | 4 | Cùng một máy; xáo trộn thứ tự; kiểm tra giữa phiên | Thêm lượt cho ô đó trong phần chạy lại; báo cáo đủ mọi lượt |
| R11 | Đánh giá | Một yêu cầu N không đạt | Lượt đầu tiên của ô đã cho thấy | 2 | 1 | 2 | Ngưỡng hợp lý, chốt sau ĐG1 | Ghi "không đạt", phân tích nguyên nhân; sửa và đo lại nếu còn thời gian |
| R12 | Đánh giá | SLO hoặc C chọn sai khiến mọi cấu hình đều "đạt" hoặc đều "trượt" | Vài lượt đầu: mọi cấu hình đều > 99% hoặc < 50% | 1 | 3 | 3 | ĐG1 ở đầu V2, cả nhóm theo dõi trực tiếp; ĐG1 thử ở V1 | Chỉnh SLO hoặc tải **một lần** (ghi ADR-003), chạy lại các lượt đã xong |
| R13 | Dữ liệu | Mất dữ liệu khi huỷ VM | Backup báo lỗi hoặc thiếu lượt | 1 | 3 | 3 | Backup sau mỗi lượt; `make release` kiểm tra backup trước | Chạy lại (tốn tiền); vì vậy không được bỏ qua bước kiểm tra |
| R14 | Tiến độ | Bận việc công ty, chậm tiến độ | Hai tuần liên tiếp không đạt sản phẩm của tuần | 3 | 2 | **6** | Issue nhỏ; điểm dừng mỗi tuần; họp tuần | Cắt phạm vi theo §8 |
| R15 | Tiến độ | Thành viên không có máy GPU bị kẹt vì phụ thuộc PC ở nhà người kia | Chờ quá 3 ngày | 2 | 2 | 4 | Tailscale; simulator; hợp đồng giao diện; lịch giờ dùng GPU | Hoán đổi việc trong cùng gói |
| R16 | Bảo vệ | Demo hỏng trong buổi bảo vệ | Hình thức demo chưa chốt; mạng không ổn định khi tập | 2 | 2 | 4 | Định hướng demo bằng video; phần live (nếu có) chạy simulator không cần GPU, không cần Internet | Video quay sẵn |
| R17 | Chi phí | Tín dụng Vast về 0 khiến instance bị dừng hoặc **xoá** | Số dư thấp | 1 | 3 | 3 | Nạp trước 06/11 đủ mức tối thiểu; runner kiểm tra số dư mỗi giờ và báo động | Nạp thêm ngay; nếu instance đã mất thì chạy lại các lượt chưa sao lưu |
| R18 | Kỹ thuật | DCGM không chạy trên GPU GeForce | `dcgm-exporter` lỗi hoặc thiếu metric | 3 | 1 | 3 | Dùng `nvidia_gpu_exporter` ngay từ đầu | Đổi truy vấn A1 |
| R19 | Đo lường | GPU thuê giảm xung vì nhiệt giữa phiên | Xung nhịp giảm, nhiệt > 83 °C, TTFT tăng dần | 2 | 2 | 4 | Burn-in kiểm tra nhiệt độ; panel GPU; kiểm tra năng lực giữa phiên | Dừng, báo cáo; có thể khoá xung nhịp (`nvidia-smi -lgc`) |
| R20 | Phạm vi | Phần vận hành phình to | Có issue mới không gắn với yêu cầu F/N nào | 2 | 2 | 4 | Tiêu chí vào/ra phạm vi ([Bài toán §12.4](01-bai-toan-yeu-cau.md#124-tiêu-chí-vào-và-ra-phạm-vi-trong-lúc-làm)); Must/Should/Could | Đưa vào hướng mở rộng |
| R21 | Bảo vệ | Hội đồng đánh giá đồ án thiên về cài đặt, thiếu chiều sâu | GVHD nhận xét như vậy | 2 | 2 | 4 | Mỗi phần cài đặt gắn với một vấn đề riêng của GPU/LLM và có số đo; kiểm chứng lý thuyết LT1–LT8; giữ mọi ca đối chứng; bảng nghiệm thu | Nhấn mạnh phần phân tích trong chương 5 |
| R22 | Kỹ thuật | Cảnh báo báo giả nhiều, hoặc không bao giờ kêu | Kênh chat bị "spam"; VH6 không thấy cảnh báo | 2 | 1 | 2 | `promtool test rules`; ngưỡng trùng biên bucket | Chỉnh ngưỡng hoặc cửa sổ; ghi lý do vào ADR |
| R23 | Kỹ thuật | vLLM không chạy trên RTX 5060 (sm_120) | Arch list không có `sm_120`; lỗi CUDA khi khởi động | 2 | 2 | 4 | Thử ngay W1; thử image NGC hoặc tự build trong ≤ 4 giờ | Laptop 4050; thuê 1 GPU |
| R24 | Tiến độ | Không đủ thời gian viết luận văn trước 08/12 | Tới 15/11 chưa có bản nháp chương 2–4 | 3 | 3 | **9** | Bắt đầu viết từ W5; dùng bộ tài liệu này làm bản nháp; đóng băng dữ liệu 15/11 | Thu hẹp chương 5; không đo thêm sau 22/11 |
| R25 | Phạm vi | GVHD không đồng ý phạm vi rút gọn hoặc demo bằng video | GVHD yêu cầu thêm ở một buổi báo cáo | 1 | 3 | 3 | **Đã giảm 15/10:** GVHD không yêu cầu duyệt chi tiết (ADR-004 §7); vẫn báo cáo theo §7; chuẩn bị phương án live bằng simulator | §8 |
| R26 | Đánh giá | N2b và N7 trượt vì backlog kẹt ở pod cũ | KB2-mini ở nhà cho thấy hồi phục lâu | 2 | 2 | 4 | Đo KB2-mini ở W3; tách N2a/N2b; định nghĩa "page giả" | Báo cáo kèm phân tích; hướng mở rộng E1 |
| R27 | Hạ tầng | Node chủ ở nhà thiếu RAM (16 GB) | OOM, pod bị evict | 2 | 1 | 2 | Ubuntu server; request vLLM nhỏ; Argo CD core; retention ngắn | Tách giám sát sang laptop; giảm stack |
| R28 | Hạ tầng | ~~(Chỉ khi dùng GCP) quota bị từ chối~~ **Đã xảy ra 05/11:** GCP từ chối quota, phương án GCP bị loại (ADR-006 C1) | – | – | – | – | – |

### 9.3. Phân tích sâu các rủi ro đáng chú ý

**R24. Không đủ thời gian viết luận văn**
- **Vì sao đáng chú ý:** hạn nộp chỉ còn khoảng 8,7 tuần, trong khi đánh giá rơi vào tuần thứ 5.
- **Phòng ngừa:** bộ tài liệu thiết kế này là bản nháp cho chương 1–3; viết chương 2–3 từ W5, chương 4 từ W6; đóng băng dữ liệu 22/11 (dời từ 15/11 ngày 04/11).
- **Kế hoạch B:** thu hẹp chương 5 (bỏ phần phân tích phụ), không đo thêm sau 22/11.

**R2. Không có máy VM 4 GPU đạt tiêu chí vào cuối tuần V2**
- **Vì sao đáng chú ý:** cả phần đánh giá dồn vào một lần thuê và không còn cuối tuần dự phòng. Đã xảy ra một lần: 06/11 không có máy 4 × 4090 VM verified vừa giá, GCP bị từ chối quota 05/11; nhóm đổi sang 4 × A4000 và model 3B, chạy trọn V0+V1 ngày 08/11 ([ADR-006](../adr/006-chot-may-model-va-kich-ban-truoc-v2.md)). Ngày 09/11 lại không thấy offer 4 × A4000 VM. Ngày V2 (18/11) cũng không có, nhóm dùng 4 × RTX 4060 Ti 16 GB.
- **Phòng ngừa:** `make find MODE=v2` nhiều lần trước 14/11; nạp tiền sẵn; code và ma trận tham số hoá theo N.
- **Kế hoạch B:** 4 × 4090 VM (~2,5 USD/giờ, ≈ 55–60 USD cho V2, trong trần); máy 2 GPU với N = 2 (N3 viết lại theo N). **Kế hoạch Z:** chạy ở nhà, chỉ rút kết luận định tính.

**R25. GVHD không đồng ý phạm vi rút gọn**
- **Phòng ngừa:** đã gửi email 1 trang trong W1. Ngày 15/10: GVHD không yêu cầu duyệt chi tiết, chỉ cần làm được việc; xác suất hạ xuống 1. Vẫn báo cáo tiến độ đều ở các buổi trong §7.
- **Kế hoạch B:** các phương án ở §8; ma trận đủ 28 lượt vẫn nằm trong ngân sách.

**R21. Hội đồng cho rằng đồ án thiên về cài đặt**
- **Vì sao đáng chú ý:** đồ án chủ ý dành khoảng 70% cho xây dựng và vận hành. Nếu trình bày như một danh sách "đã cài X, đã cài Y", hội đồng dễ đánh giá thấp.
- **Phòng ngừa:**
  - Kiểm chứng lý thuyết **LT1–LT8** ([Môi trường §19](05-moi-truong-danh-gia.md#19-kiểm-chứng-lý-thuyết-lt1lt8)): dùng công thức có sẵn dự đoán hành vi trên đúng phần cứng của nhóm, đo ở nhà hoặc trên simulator, giải thích chỗ lệch. Có kết quả từ W3–W4, trước V2.
  - **Giữ mọi ca đối chứng** khi cắt phạm vi (§8).
  - Phần cài đặt chi tiết đưa ra phụ lục và README; thân luận văn chỉ giữ vấn đề, cách xử lý và số đo.
  - Trình bày theo cặp **vấn đề → cách xử lý → số đo**. Ví dụ: "vLLM mặc định huỷ request khi bị tắt" → "`--shutdown-timeout` + preStop" → "VH1: 0 lỗi, ca đối chứng có lỗi". Bảng nghiệm thu là xương sống của chương 5.
- **Kế hoạch B:** tăng phần phân tích trong chương 5 bằng dữ liệu đã có (hành vi của A1, phân rã cold start).

### 9.4. Ngưỡng cảnh báo ngân sách

| Mức | Chi phí luỹ kế | Hành động |
|---|---|---|
| Xanh | Bám theo dự toán từng phiên ([Môi trường §6.1](05-moi-truong-danh-gia.md#61-bảng-phiên)) | Tiếp tục kế hoạch đầy đủ |
| Vàng | V2 kéo dài quá 24 giờ, hoặc tổng chi đã quá 75 USD | Rà soát; bỏ các lượt Could |
| Đỏ | Tổng chi quá 100 USD trong V2 | Chỉ chạy tiếp phần tối thiểu để đủ Must |
| Dừng | Chạm trần ở [Thông số §11](00-thong-so.md#11-ngân-sách) | Dừng thuê; phân tích với dữ liệu hiện có; báo GVHD |

### 9.5. Runbook xử lý sự cố trong phiên đánh giá

Runbook cho các cảnh báo của nền tảng nằm ở `docs/runbooks/` ([Vận hành §4](04-van-hanh.md#4-runbook)). Bảng dưới đây dành cho sự cố của **chính phiên đánh giá** (runner, dữ liệu, máy thuê).

| Sự cố | Nhận biết | Xử lý ngay | Sau đó |
|---|---|---|---|
| Pod vLLM CrashLoopBackOff | Runner thấy pod không Ready sau 15 phút | Xem log (OOM? thiếu `/dev/shm`? sai đường dẫn model?); đánh dấu lượt invalid | Sửa manifest, ghi ADR nếu đổi tham số |
| Node NotReady / GPU biến mất | `kubectl get nodes`; `nvidia-smi` lỗi | Dừng runner; khởi động lại node; kiểm tra lại năng lực | Chạy lại các lượt bị ảnh hưởng ở cuối phiên (hoặc trên máy mới thuê trong cùng cuối tuần) |
| Prometheus đầy ổ hoặc ngừng scrape | Khoảng trống scrape > 15 s; lỗi ghi | Tăng dung lượng hoặc giảm retention; khởi động lại Prometheus | Lượt bị ảnh hưởng là invalid |
| Máy tạo tải treo | Không có dòng CSV mới quá 60 s | Runner kill và đánh dấu invalid | Điều tra (hết file descriptor? hết RAM?) |
| KEDA hoặc HPA không scale | `kubectl get hpa`: `<unknown>` metrics | Kiểm tra PromQL, `serverAddress`, label, NetworkPolicy còn sót từ VH4 | Sửa và chạy lại |
| Mất SSH tới VM | Không truy cập được | Runner chạy như dịch vụ `systemd` trên chính VM nên vẫn tiếp tục; dữ liệu vẫn được đẩy lên R2 | Kiểm tra lại khi có kết nối |
| Hết ngân sách giữa phiên | Mức Đỏ ở §9.4 | Hoàn tất lượt đang chạy, backup, rồi `make release` | Theo §9.4 |

---

## 10. Sản phẩm bàn giao

### 10.1. Danh sách

| # | Sản phẩm | Tiêu chí nghiệm thu |
|---|---|---|
| P1 | **Git repository** (IaC, manifest, Helm values, cấu hình autoscaling) | Người thứ hai làm theo README dựng lại được cluster nhà (hoặc kind + simulator) trong dưới 1 giờ; CI xanh; tag `v1.0` |
| P2 | **Bộ vận hành**: 3 dashboard Grafana (JSON), recording rule, 6 quy tắc cảnh báo có unit test, cấu hình Alertmanager, runbook cho mọi cảnh báo | Import được; mỗi cảnh báo có runbook; `promtool test rules` xanh |
| P3 | **Công cụ đánh giá**: máy tạo tải open-loop, runner | Chạy lại được một lượt bằng một lệnh `make` |
| P4 | **Dữ liệu đánh giá** và **nhật ký vận hành** | Đủ các lượt hợp lệ; kết quả VH1–VH6; có README và checksum |
| P5 | **Hướng dẫn tái lập và vận hành** | Từ `make home-up` tới biểu đồ C1; quy trình cập nhật, rollback, dựng lại |
| P6 | **Luận văn** | Đủ 6 chương; có bảng nghiệm thu cho F1–F7, N1–N8; đúng quy định trình bày của trường |
| P7 | **Slide và demo** | 15–20 slide; demo theo hình thức đã chốt (định hướng: video) |

### 10.2. Cấu trúc repository

Cấu trúc thư mục (cả phần đã có lẫn phần sẽ thêm) và quy tắc đặt file mới nằm ở [CONTRIBUTING §1](../../CONTRIBUTING.md#1-thư-mục). Chỉ giữ một nguồn để cây thư mục không lệch với repo thật. Hợp đồng giao diện giữa các phần nằm ở §6 của tài liệu này. Các lệnh `make` nằm ở [Môi trường §3.7](05-moi-truong-danh-gia.md#37-tự-động-hoá-bằng-makefile).

### 10.3. Quy ước

Quy ước chi tiết (thư mục thực tế, YAML, Python, cảnh báo, Git và PR) ở [CONTRIBUTING.md](../../CONTRIBUTING.md). Tóm tắt:

- **Nhánh:** `main` luôn chạy được; phát triển trên `feat/*`, `fix/*`; merge qua PR có review.
- **Commit:** tiếng Anh hoặc tiếng Việt, thống nhất một kiểu, dạng `<phạm vi>: <mô tả>`, ví dụ `alerts: add LLMPodPending`.
- **Ghim phiên bản:** image theo digest; chart theo phiên bản; Python bằng lockfile; model theo revision.
- **Bí mật:** không có bí mật dạng rõ trong Git. Thiết kế dùng Sealed Secrets, nhưng đã lược ngày 12/11 ([ADR-006 §3.1](../adr/006-chot-may-model-va-kich-ban-truoc-v2.md#31-quyết-định-ngày-12112026)): Secret tạo tay từ `.env` (đã gitignore). Nếu sau này làm thì khoá riêng của controller được sao lưu ngoài Git ([Vận hành §7](04-van-hanh.md#7-dựng-lại-từ-đầu-khôi-phục-sau-thảm-hoạ)).

### 10.4. CI (GitHub Actions)

Thực tế trong `.github/workflows/ci.yaml` (5 job, mọi công cụ ghim phiên bản và sha256; lệnh tương đương trên máy ghi ở comment đầu mỗi job):

| Job | Kiểm tra |
|---|---|
| `yaml` | yamllint (strict) cho mọi file YAML; actionlint + shellcheck cho chính workflow |
| `manifests` | `kubectl kustomize` mọi thư mục có `kustomization.yaml`, rồi kubeconform (schema Kubernetes 1.36 + CRD của KEDA, Prometheus Operator, Traefik từ CRDs-catalog) |
| `alerts` | `make alerts-test` (mỗi cảnh báo có severity, runbook, unit test; `promtool check rules` và `promtool test rules`) và `make dashboards-check` (uid, datasource, PromQL của 3 dashboard) |
| `python` | pytest, ruff check, ruff format cho `loadgen/`, `experiments/` và `analysis/` trên Python 3.11 và 3.15 |
| `docs` | lychee: link tương đối và anchor trong `docs/` và `*.md` |
| `secrets` (Could) | `gitleaks`: chưa có |

Chưa có job `helm template` cho values Helm (`common/platform/`, `envs/<env>/platform/`); values được kiểm khi Argo CD sync ở nhà.

### 10.5. Phiên bản và phát hành

- `v0.x` cho các mốc M1, M2; `v1.0` khi nộp luận văn, gắn với commit dùng để tạo mọi hình trong luận văn.

### 10.6. Dữ liệu đánh giá và nhật ký vận hành

```text
dataset/
├── README.md             # mô tả, cấu trúc, cách dùng, giấy phép
├── capacity/             # các mức tải khi đo năng lực
├── coldstart/            # L0, L2
├── matrix/runs/<run-id>/ # metadata.json, requests.csv, metrics.csv.gz, events.jsonl, alerts.jsonl, checks.json
├── ops/                  # số đo của VH1–VH6
├── tables/               # runs.csv (mỗi lượt một dòng), phases.csv, cells.csv, alerts.csv (analysis/build_tables.py)
└── SHA256SUMS
```

- Cấu trúc một lượt: [Môi trường §14.2](05-moi-truong-danh-gia.md#142-dữ-liệu-của-một-lượt).
- **Thực tế (28/11):** `dataset/` giữ nguyên bố cục của `runs/` thay cho cây trên, để `make analysis DATA=dataset` đọc thẳng mà không phải đổi đường dẫn; `analysis/dataset.py` chép 9 phiên chương 5 dùng, quét bí mật trước khi chép, rồi ghi `INDEX.csv` (mỗi lần thử của runner một dòng) và `SHA256SUMS`. Bộ dữ liệu khoảng 38 MB, 853 file; trong Git chỉ có [dataset/README.md](../../dataset/README.md), phần dữ liệu chưa đăng.
- **Kích thước ước tính:** khoảng 25 lượt × vài chục MB, tổng dưới 2 GB.
- **Giấy phép đề xuất:** CC BY 4.0 cho dữ liệu, Apache-2.0 hoặc MIT cho mã nguồn.
- **Không chứa dữ liệu cá nhân:** prompt hoàn toàn là dữ liệu tổng hợp.
- **Nhật ký vận hành** (`docs/nhat-ky/van-hanh.md`): mỗi kịch bản VH, mỗi sự cố thật và mỗi phiên thuê có một mục: ngày, môi trường, các bước, số đo, runbook đã dùng, chi phí, bài học.

### 10.7. Hướng dẫn tái lập và vận hành (dàn ý README)

1. **Yêu cầu:** phần cứng (máy có GPU NVIDIA, hoặc tài khoản Vast.ai), công cụ (vastai CLI, ansible, kubectl, helm, kubeseal, python, uv, tailscale).
2. **Chạy nhanh ở nhà:** `make home-up`, rồi `make run MATRIX=envs/home/experiments/matrix.yaml`, rồi `make analysis` (có từ 28/11, [README](../../README.md#tái-lập) ý 5). Không có GPU: `make sim-up` rồi `make run MATRIX=envs/sim/experiments/matrix.yaml`.
3. **Chạy đầy đủ trên máy thuê:** cấu hình `.env` (template Vast, khoá R2, bot Telegram), rồi lần lượt `make find rent probe bootstrap cloud-platform`, ĐG1 bằng `make run MATRIX=envs/cloud/experiments/matrix-dg1.yaml`, sau đó `make run MATRIX=envs/cloud/experiments/matrix-v2.yaml`, `make ops-tests`, `make backup`, `make release`.
4. **Vận hành:** cập nhật phiên bản và rollback ([Vận hành §5.3](04-van-hanh.md#53-quy-trình-cập-nhật-qua-gitops)); xử lý cảnh báo (`docs/runbooks/`); dựng lại từ đầu ([Vận hành §7](04-van-hanh.md#7-dựng-lại-từ-đầu-khôi-phục-sau-thảm-hoạ)).
5. **Chỉ tái tạo hình và bảng từ dữ liệu đã công bố:** tải `dataset/`, rồi `make analysis DATA=dataset/`.
6. **Phiên bản đã dùng:** bảng phiên bản kèm digest.
7. **Các lỗi thường gặp:** Argo CD và `replicas`, label `release` của PodMonitor, `/dev/shm`, label của metric GPU, biên bucket của histogram TTFT, `--shutdown-timeout`.

---

## 11. Luận văn, slide và demo

### 11.1. Dàn ý luận văn

Bố cục chốt ngày 23/11/2026, thay dàn ý trước đó; đề mục và độ dài sửa ngày 24/11/2026 (lý do ở cuối mục). Khung vẫn theo [ADR-002](../adr/002-chuyen-trong-tam-sang-van-hanh.md) Q1: yêu cầu F/N và bảng nghiệm thu, không dùng câu hỏi nghiên cứu hay giả thuyết. Độ dài theo đoạn **Độ dài** dưới bảng. Quy tắc viết và nguồn cho từng mục nằm ở [`docs/luan-van/`](../luan-van/).

**Xương sống.** Bài toán có ba yêu cầu kéo nhau: chất lượng phục vụ, hiệu quả GPU và vận hành được hằng ngày ([Bài toán §6](01-bai-toan-yeu-cau.md#6-phát-biểu-bài-toán)). Đồ án giải bằng năm hướng: **HG1** tín hiệu scale đúng, **HG2** rút ngắn cold start, **HG3** thay đổi an toàn, **HG4** quan sát và phản ứng, **HG5** tái lập. Mỗi hướng đi qua thiết kế (chương 3), triển khai (chương 4), đánh giá (chương 5) và kết luận (chương 6).

**Ba thông điệp chính.** Mục nào không phục vụ một thông điệp, một yêu cầu F/N hoặc một mục tiêu của đề cương thì đưa xuống phụ lục hoặc bỏ. Số lấy từ phiên V2 (`analysis/figures/v2-dg2/`, [nguồn tư liệu §3](../luan-van/nguon-tu-lieu.md#3-số-liệu-đã-chốt)).
- **TĐ1.** Tín hiệu đúng là tải đồng thời của vLLM (request đang xử lý cộng đang chờ). GPU utilization bão hoà sớm nên scale sai: ở KB1, A1 lên 4 replica và dùng khoảng 90% GPU-giờ của S4, còn A2 giữ 1 replica và dùng 25%. Cơ sở lý thuyết: định luật Little, LT5–LT6.
- **TĐ2.** Autoscaling tiết kiệm nhiều khi tải thấp và ổn định: A2 × KB1 dùng 25% GPU-giờ của S4, SLO attainment 100%. Dưới tải tăng đột ngột (KB2), SLO attainment chỉ đạt 79,4–80,7% (3 lượt), vì thời gian phản ứng là 79,7–81,5 s, và Service chia request đều trong khi hàng đợi dồn ở pod cũ. Đây là giới hạn có nguyên nhân đo được và có hướng sửa cụ thể.
- **TĐ3.** Nền tảng vận hành được:
  - scale-down không làm rớt request (0 lỗi ở pha giảm tải của 3 lượt A2 × KB2);
  - rolling update không làm rớt request (VH2: 0 lỗi);
  - mất Prometheus thì fallback lên max replica sau 16,8 s;
  - `LLMSLOBurnFast` kêu ở cả 7 lượt có cửa sổ 1 phút vi phạm SLO (2 trong số đó là A2 × KB3, SLO attainment của cả lượt vẫn 100%), không có page giả (đường gửi Telegram trong V2 chưa có bằng chứng);
  - dựng lại từ máy trắng trong 8 phút 22 giây (1 lần, thao tác tay);
  - ở cluster nhà, mọi thành phần do Argo CD quản lý từ Git.

| Chương | Mục | Trang |
|---|---|---|
| Mở đầu (không đánh số) | Dẫn dắt vào vấn đề và việc đề tài làm, ở mức người không chuyên; mô tả ngắn từng chương, thay cho mục "Cấu trúc luận văn" của chương 1 ([quy tắc viết §1](../luan-van/quy-tac-viet.md#1-khuôn-trình-bày)) | 1,5–2 |
| 1. Giới thiệu | 1.1 Bối cảnh và bài toán (vì sao vận hành LLM trên GPU khó, các điểm chính ở [Bài toán §5](01-bai-toan-yeu-cau.md#5-vì-sao-vận-hành-llm-trên-gpu-khó); ba yêu cầu kéo nhau, Hình 1) · 1.2 Mục tiêu, phạm vi và phương pháp (bảng bảy mục tiêu đề cương → F/N → mục, theo [Bài toán §9](01-bai-toan-yeu-cau.md#9-đối-chiếu-với-bảy-mục-tiêu-của-đề-cương); giả định G1 "chi phí ≈ GPU-giờ"; phương pháp và tổ chức thực hiện) · 1.3 Đóng góp chính (TĐ1–TĐ3, 2–3 số chính, dẫn chéo tới chương 5) | 3–4 |
| 2. Cơ sở lý thuyết và giải pháp liên quan | 2.1 Phục vụ LLM và vLLM: 2.1.1 Sinh token và bộ nhớ GPU (prefill, decode, KV cache, giới hạn băng thông bộ nhớ) · 2.1.2 vLLM: continuous batching và các chỉ số TTFT, TPOT, metric của vLLM · 2.2 Hàng đợi và năng lực phục vụ (định luật Little, vì sao không chạy GPU sát 100%) · 2.3 GPU trên Kubernetes (device plugin, time-slicing, vì sao GPU utilization bão hoà) · 2.4 Autoscaling trên Kubernetes: 2.4.1 HPA · 2.4.2 KEDA và fallback · 2.5 Vận hành theo SLO và GitOps: 2.5.1 SLO, error budget và burn rate · 2.5.2 Prometheus và Alertmanager · 2.5.3 GitOps với Argo CD, rolling update · 2.6 Giải pháp liên quan và vị trí của đồ án | 10–13 |
| 3. Yêu cầu và thiết kế | 3.1 Yêu cầu và chỉ tiêu nghiệm thu (F1–F7, N1–N8; giá trị SLO: TTFT ≤ 2,5 s cho 95% request; truy vết bài toán → yêu cầu; bảng mã định danh) · 3.2 Kiến trúc tổng thể: 3.2.1 Thành phần và ba luồng (luồng request, luồng autoscaling, luồng thay đổi qua Git; bảo vệ tối thiểu) · 3.2.2 Hai môi trường dùng chung manifest · 3.3 Thiết kế autoscaling (HG1): 3.3.1 Chọn tín hiệu scale · 3.3.2 Threshold từ năng lực một replica (tham số KEDA và HPA; các cấu hình S1, S4, A1, A2) · 3.3.3 Fallback khi mất tín hiệu · 3.4 Thiết kế cold start và thay đổi an toàn (HG2, HG3): 3.4.1 Rút ngắn cold start (mức L0, L2) · 3.4.2 Tắt pod và cập nhật không rớt request (graceful shutdown cho streaming; rolling update khi hết GPU) · 3.5 Thiết kế giám sát và cảnh báo (HG4): 3.5.1 SLI và cảnh báo theo burn rate (gồm dashboard) · 3.5.2 Định tuyến cảnh báo, runbook và người trực · 3.6 Thiết kế đánh giá: 3.6.1 Tải và kịch bản tải (KB1–KB3) · 3.6.2 Phép đo, chỉ số và quy tắc so sánh (ĐG1–ĐG3; chỉ số theo đề cương: P95, P99, TTFT, TPOT, throughput, GPU-giờ, token/GPU-giờ, GPU utilization; điều kiện hợp lệ của lượt đo và lý do) · 3.6.3 Kịch bản vận hành và cách chấm cảnh báo (VH1–VH6; định nghĩa page giả; LT1–LT8) | 13–15 |
| **4. Triển khai và vận hành** | Mỗi mục theo khung sáu bước ([quy tắc viết §2.1](../luan-van/quy-tac-viet.md#21-chương-4-không-được-là-nhật-ký-cài-đặt)); sáu bước là thứ tự các đoạn, không đặt thành tiêu đề. 4.1 Hạ tầng và quy trình triển khai (HG5): 4.1.1 Dựng cluster bằng Ansible và k3s · 4.1.2 GitOps với Argo CD và CI · 4.1.3 Bí mật, bảo vệ tối thiểu và dựng lại từ máy trắng · 4.2 Phục vụ vLLM trên GPU · 4.3 Autoscaling (HG1): 4.3.1 Đưa tải đồng thời của vLLM vào HPA qua KEDA · 4.3.2 Thử autoscaling và fallback trên simulator trước khi thuê GPU · 4.4 Rút ngắn cold start (HG2) · 4.5 Scale-down và cập nhật không rớt request (HG3) · 4.6 Giám sát, cảnh báo và runbook (HG4): 4.6.1 Thu thập metric và dashboard · 4.6.2 Quy tắc cảnh báo, unit test và gửi Telegram · 4.6.3 Runbook và xử lý sự cố · 4.7 Công cụ đánh giá: 4.7.1 Máy tạo tải và runner · 4.7.2 Kiểm tính hợp lệ và phân tích số liệu · Kết chương có bảng "vấn đề riêng của GPU/LLM → cách xử lý ở chương 4 → bằng chứng ở chương 5" ([§9.3](#93-phân-tích-sâu-các-rủi-ro-đáng-chú-ý), [Bài toán §13](01-bai-toan-yeu-cau.md#13-câu-hỏi-hội-đồng-có-thể-đặt-ra)) | **19–22** |
| 5. Đánh giá | 5.1 Môi trường và điều kiện đo (phiên V2; tính hợp lệ: 17/17 lượt; máy RTX 4060 Ti thay cho A4000; chi phí nếu đã có số) · 5.2 Năng lực một replica (ĐG1; LT1–LT3, ghi điều kiện đo của từng LT) · 5.3 Autoscaling so với cấu hình tĩnh (ĐG2: bảng chỉ số đề cương theo ô, lấy từ `runs.csv`; LT5–LT7): 5.3.1 Tải đồng thời so với GPU utilization làm tín hiệu (TĐ1) · 5.3.2 Tải ổn định: tiết kiệm GPU-giờ mà vẫn đạt SLO (TĐ2) · 5.3.3 Tải tăng đột ngột: vì sao SLO chỉ đạt khoảng 80% (TĐ2) · 5.4 Cold start (ĐG3; LT4) · 5.5 Kịch bản vận hành (TĐ3; LT8): 5.5.1 Scale-down và cập nhật không rớt request (N4: pha giảm tải của KB2, thay cho VH1 ở nhà theo ADR-007; VH2 kèm ca đối chứng VH2c; graceful shutdown kèm ca đối chứng grace 5 s) · 5.5.2 Tự phục hồi và dựng lại (N6: VH3, VH4, VH5) · 5.5.3 Cảnh báo kịp thời, không báo giả (N7: VH6) · 5.6 Tổng hợp: bảng nghiệm thu, bảng kiểm chứng LT1–LT8 (dự đoán, số đo, độ lệch, giải thích), khuyến nghị cấu hình · 5.7 Hạn chế của phép đo | 14–17 |
| 6. Kết luận và hướng phát triển | 6.1 Kết luận theo TĐ1–TĐ3 · 6.2 Hạn chế của hệ thống và phạm vi (cân bằng tải round-robin, tối đa 4 replica, các phần bảo mật đã lược) · 6.3 Hướng phát triển, chọn theo phát hiện ([§12](#12-hướng-mở-rộng)): E1 định tuyến theo hàng đợi (nguyên nhân của TĐ2), E3 khởi động nhanh và scale-to-zero, E5 autoscaling dự báo, E13 đánh giá mở rộng | 3 |

Chương 2–5 kết bằng mục "Kết chương" (một đoạn). Tiểu mục cấp 3 trong bảng là dự kiến: chỉ giữ khi mục cấp 2 đạt khoảng 2 trang (khoảng 1.000 chữ) và mỗi tiểu mục đạt khoảng 1 trang (khoảng 500 chữ) ([quy tắc viết §2](../luan-van/quy-tac-viet.md#2-mỗi-chương-nói-gì)); không đạt thì viết thành đoạn.

**Phần đầu** (theo hai đồ án mẫu của khoa, chỗ khác mẫu và lý do ở [quy tắc viết §1](../luan-van/quy-tac-viet.md#1-khuôn-trình-bày)): bìa chính, bìa phụ · Lời cảm ơn · hai trang nhận xét, đánh giá, cho điểm (người hướng dẫn, giảng viên phản biện) · Mục lục · Danh mục thuật ngữ, chữ viết tắt và mã định danh (lấy từ [Kiến thức nền §7](02-kien-thuc-nen.md#7-bảng-thuật-ngữ)) · Danh mục hình vẽ, bảng biểu.

**Phần cuối:** Tài liệu tham khảo · Phụ lục A. Manifest chính (Deployment vLLM, ScaledObject A2) · B. Quy tắc cảnh báo và unit test · C. Runbook mẫu · D. Bảng phiên bản · E. Số liệu từng lượt (ĐG2, ĐG3, VH, kèm bảng chi tiết như thời gian từ vi phạm tới page) · F. Kế hoạch và phân công · G. Ảnh chụp dashboard trên simulator.

**Độ dài** (thay đoạn "Cân đối" và ADR-004 K12 từ 24/11/2026). Độ dài của mỗi mục do phần nội dung lõi của nó quyết định, không theo ngân sách trang. Mục mang một thông điệp TĐ1–TĐ3 hoặc một hướng giải HG1–HG5 được trình bày đủ lý do và bằng chứng. Phần ngoại vi (thủ tục cài đặt, danh sách cấu hình, số của từng lượt) viết ngắn hoặc đưa xuống phụ lục. Cột "Trang" là khoảng định hướng để soát, đo bằng Word theo khuôn T ở [quy tắc viết §1](../luan-van/quy-tac-viet.md#1-khuôn-trình-bày) (A4, Times New Roman 13 pt, giãn dòng 1,15). Cộng các khoảng của chương 1–6 được 62–74 trang, nên định hướng chung là **60–75 trang thân bài, trần 85**; Mở đầu (1,5–2 trang) không tính vào thân bài. Trước ngày 24/11/2026 các khoảng này đo theo khuôn B (14 pt, giãn 1,5 dòng) bằng Typst và cộng được 73–89 trang, định hướng 70–90, trần 100; sau khi có hai đồ án mẫu của khoa thì đổi sang khuôn T, mỗi khoảng nhân khoảng 0,85 rồi làm tròn, nội dung không đổi. Căn cứ: [ĐH Khoa học Tự nhiên TP.HCM](https://www.ctda.hcmus.edu.vn/wp-content/uploads/2022/06/CTTT_Quy-dinh-trinh-bay-KLTN-1.pdf) quy định 50–100 trang; Trường ĐH Công nghệ Thông tin và Truyền thông quy định 60–80 trang, không kể phụ lục ([bản hướng dẫn của một khoa](https://docs.google.com/document/d/159wNzTsl6HJAaL6fCSIgnl015no7umNc/export?format=pdf), đăng trên Google Docs); [Khoa CNTT, ĐH Kinh tế Quốc dân](https://fit.neu.edu.vn/post/mot-so-quy-dinh-viet-bao-cao-khoa-luan) quy định tối thiểu 50 trang. Chưa tìm thấy quy định công khai của PTIT, nên con số cuối cùng theo GVHD hoặc khoa. Hai đồ án mẫu của khoa dài 74 và 113 trang thân bài, trong đó 42 và 65 trang là chương phân tích và thiết kế, chủ yếu là sơ đồ và đặc tả use case. Khuôn ảnh hưởng nhiều tới số trang ([quy tắc viết §1](../luan-van/quy-tac-viet.md#1-khuôn-trình-bày)), nên phần ngoại vi được đặt ở cuối mục hoặc ở phụ lục ngay từ đầu, để cắt nhanh nếu trường đặt trần thấp hơn.

**Truy vết yêu cầu → mục:**

| Yêu cầu | Thiết kế | Triển khai | Đánh giá |
|---|---|---|---|
| F1 phục vụ API streaming | 3.2 | 4.2 | 5.6 |
| F2 autoscaling | 3.3 | 4.3 | 5.3 |
| F3 triển khai, rollback qua Git | 3.2 | 4.1, 4.5 | 5.5 (VH2) |
| F4 dựng từ máy trắng | 3.2 | 4.1 | 5.5 (VH5) |
| F5 dashboard | 3.5 | 4.6 | 5.6 |
| F6 cảnh báo và runbook | 3.5 | 4.6 | 5.5 (VH6) |
| F7 bảo vệ tối thiểu | 3.2 | 4.1 | 5.6 |
| N1 chất lượng, N3 hiệu quả GPU | 3.3 | 4.3 | 5.3 |
| N2 phản ứng (gồm cold start) | 3.3, 3.4 | 4.3, 4.4 | 5.3, 5.4 |
| N4 0 lỗi khi scale-down và cập nhật | 3.4 | 4.5 | 5.5 (scale-down, VH2) |
| N5 cold start | 3.4 | 4.4 | 5.4 |
| N6 tự phục hồi và dựng lại | 3.3 (fallback), 3.5 | 4.1 (dựng lại), 4.3 (fallback), 4.6 (sự cố) | 5.5 (VH3, VH4, VH5) |
| N7 cảnh báo kịp, không báo giả | 3.5, 3.6 | 4.6 | 5.5 (VH6) |
| N8 tái lập và chi phí | 3.2 | 4.1 | 5.1, 5.5 (VH5) |
| Bảy mục tiêu của đề cương | 1.2 (bảng ánh xạ) | – | 5.6 |
| Chỉ số của đề cương | 3.6 | 4.7 | 5.3 (bảng chỉ số), Phụ lục E |

Ranh giới để không viết trùng một nội dung ở hai mục: [quy tắc viết §8](../luan-van/quy-tac-viet.md#8-phối-hợp-giữa-hai-người).

**Người viết và lộ trình.** Từ 22/11/2026, Trình viết bản base toàn bộ luận văn; khi base xong, Quang review, sửa và cập nhật số. Người sở hữu tính năng soát kỹ mục tương ứng (bảng ở [§5.1](#51-phân-công)). Lượt 1 (tới mốc M4, 29/11) đưa mọi mục của dàn ý tới bản base, theo thứ tự chương 3 → 4 → 5 → 2 → 1 → 6 → Mở đầu, trong đó chương 2 viết song song với chương 4. Phần lõi đã cắt khỏi chương 3, 5 trước ngày 24/11 được khôi phục theo đề mục mới, tới trước hạn nộp. Lượt 2 đào sâu theo góp ý. Mỗi chương ghép thành một PR để người đọc đọc trọn chương. Tới bước định dạng (W9), bản gốc là Markdown trong `docs/luan-van/`; góp ý qua review PR hoặc comment trên file `.docx` ghép thử.

**Lý do các thay đổi chính so với dàn ý trước:**
- Thêm xương sống TĐ1–TĐ3 và HG1–HG5 xuyên chương 3–6, để luận văn có một mạch thay vì một chuỗi thành phần rời rạc.
- Chương 2 thêm 2.2 Hàng đợi và năng lực phục vụ, là cơ sở của A2 và của cách chọn threshold.
- Chương 3: giá trị SLO lên 3.1; autoscaling thành mục riêng; cold start và thay đổi an toàn gộp ở 3.4; "Môi trường" đổi thành Thiết kế đánh giá (3.6), có chỉ số của đề cương; môi trường hai tầng chuyển vào 3.2.
- Chương 4 gom 11 mục còn 7, để mỗi mục đủ dày cho khung sáu bước (rủi ro R21, §9.3).
- Chương 5 thêm 2 trang và mục 5.7; LT1–LT8 đặt ở mục có khẳng định tương ứng và được tổng hợp ở 5.6; giữ đủ các ca đối chứng (§8).
- Chương 6 viết theo TĐ1–TĐ3; hướng phát triển chọn theo phát hiện, không theo thứ tự xếp hạng ở §12.1.
- Ngân sách tính theo trang, gồm cả bảng và hình, thay cho ước tính 300 chữ mỗi trang (bổ sung 23/11). Dàn trang thử bốn bản nháp đầu tiên của chương 3 (3.1, 3.3, 3.5, 3.6): 6.609 chữ văn xuôi và 17 bảng chiếm 22–29 trang, gấp 2,75–3,6 lần ngân sách 8 trang của bốn mục này, và đã vượt 10–12 trang của cả sáu mục. Văn xuôi chiếm 13–16 trang, bảng chiếm 9–13 trang.
- Bổ sung 24/11: bỏ ngân sách trang của từng mục, thay bằng khoảng định hướng theo chương (đoạn **Độ dài**). Đo các bản base viết theo ngân sách cũ: phần lớn tiểu mục cấp 3 chỉ có 55–300 chữ (⅛–⅔ trang), vì mỗi mục 2 trang bị chia ba tiểu mục; thông điệp TĐ1 ở chương 5 chỉ còn 110 chữ, ở tiểu mục cuối của 5.3; nhiều phần lý do và giải thích bị cắt (5.3 từ 3.500 còn 830 chữ). Đề mục theo quy tắc mới ở [quy tắc viết §2](../luan-van/quy-tac-viet.md#2-mỗi-chương-nói-gì): chương 1 gộp 6 mục còn 4 (còn 3 sau khi mục 1.4 chuyển sang Mở đầu, ý cuối của danh sách này); chương 4 bỏ tiêu đề theo bước của khung; 5.3 đưa TĐ1 lên đầu; 5.5 gom 7 tiểu mục theo mã VH thành 3 tiểu mục theo chỉ tiêu N4, N6, N7, và scale-down chuyển từ 5.3 sang 5.5.1.
- Bổ sung 24/11 (khuôn T): GVHD gửi hai đồ án tốt nghiệp mẫu của khoa. Nhóm chọn khuôn T từ hai mẫu ([quy tắc viết §1](../luan-van/quy-tac-viet.md#1-khuôn-trình-bày)) và đo lại bằng Word: cùng nội dung, khuôn T bằng khoảng 0,85 trang khuôn B cũ, nên cột "Trang" và đoạn **Độ dài** đổi sang khuôn T; phần đầu quyển theo hai mẫu, giữ Lời cam đoan và Tóm tắt (hai mẫu không có), bỏ *Abstract* và nhiệm vụ đồ án. Lời cam đoan và Tóm tắt bị bỏ sau đó (ý ngay dưới).
- Bổ sung 24/11 (Mở đầu): thêm phần Mở đầu không đánh số, theo mẫu tiếng Việt, để dẫn dắt người đọc trước chương 1 và mô tả nhanh từng chương. Mục "Cấu trúc luận văn" chuyển từ chương 1 sang Mở đầu nên nội dung không lặp; chương 1 còn 3–4 trang. Bỏ trang Lời cam đoan và trang Tóm tắt như hai mẫu: Mở đầu đã dẫn dắt, còn kết quả chính kèm số nằm ở mục 1.3. Luận văn không có đoạn khai báo dùng công cụ AI, trừ khi GVHD hoặc khoa yêu cầu ([quy tắc viết §9](../luan-van/quy-tac-viet.md#9-dùng-ai-agent-khi-viết)).

**Danh mục hình đề xuất cho luận văn:** Hình 1–17 của bộ tài liệu này (thay bản minh hoạ bằng số liệu thật ở Hình 5 và 15), cộng các biểu đồ kết quả C1–C6, ảnh chụp dashboard và một tin nhắn cảnh báo thật.

### 11.2. Slide bảo vệ (15–20 trang)

| # | Slide | Thời gian |
|---|---|---|
| 1 | Tên đề tài, nhóm | 0:30 |
| 2–3 | Bài toán: bối cảnh tự host, trade-off (Hình 1), vì sao khó với GPU (Hình 10, 12) | 2:00 |
| 4 | Yêu cầu F/N (tóm tắt) | 1:00 |
| 5–6 | Kiến trúc (Hình 2), vòng lặp autoscaling (Hình 4) | 2:00 |
| 7 | Chọn tín hiệu scale: vì sao A2 mà không phải GPU utilization (Hình 14, định luật Little) | 1:00 |
| 8–9 | Vận hành: SLO → cảnh báo → runbook (Hình 7); scale-down an toàn (Hình 13); cập nhật khi hết GPU (Hình 16) | 2:00 |
| 10–12 | Kết quả: C1, C4, C5, kịch bản vận hành | 3:00 |
| 13 | Bảng nghiệm thu, khuyến nghị cấu hình | 1:00 |
| 14 | Hạn chế, hướng phát triển | 1:00 |
| 15 | Ai làm gì | 0:30 |
| – | Demo (hình thức chốt sau) | 3–5:00 |

### 11.3. Demo

Hình thức demo **chốt sau** ([ADR-004](../adr/004-dieu-kien-thuc-te-va-pham-vi-rut-gon.md) K13). Định hướng hiện tại: **video 4–5 phút**, cộng một phần **live khoảng 2 phút bằng simulator** (không cần GPU hay Internet). Bản nháp các cảnh của video:

1. `make bootstrap` (tua nhanh, lấy từ VH5).
2. `curl` có streaming qua Traefik.
3. KB2-mini: hàng đợi tăng, desired 1 → 4, pod ContainerCreating → Ready.
4. `LLMSLOBurnFast` tới Telegram → mở runbook → chẩn đoán "đang cold start" → cảnh báo tự tắt.
5. Giảm tải → chờ 300 s (tua nhanh) → 4 → 1 replica, 0 lỗi.
6. PR đổi tham số → Argo CD sync → 0 lỗi; ở nhà: cấu hình kiểu web bị Pending, `LLMPodPending` kêu.
7. VH4: chặn Prometheus → fallback lên max replica.

Các cảnh dùng vLLM thật (model 3B) quay trong phiên V2 (phần ban ngày); phần còn lại quay ở nhà.

**Phần live bằng simulator:** trên laptop trình chiếu chạy kind + `llm-d-inference-sim` + KEDA + Grafana; bơm tải để thấy scale 1 → 3.

### 11.4. Checklist trước khi nộp

- [ ] Mọi số liệu trong luận văn đều truy được về `analysis/` và tag `v1.0`.
- [x] Hình minh hoạ (Hình 5, 15) đã được thay bằng số đo thật, hoặc ghi rõ là minh hoạ (27/11: cả hai vẽ lại từ số ĐG3, ĐG1 trên V2).
- [x] Mọi cảnh báo có runbook; runbook được review lần cuối sau phiên V2 (28/11: soát 7 runbook với sự cố V1, V2, VH, sửa 6).
- [ ] Không còn TODO hay placeholder (`vX.Y.Z`, `<org>`) trong repo công khai. Quét lần 1 ngày 28/11 trên `main` (`TODO`, `FIXME`, `vX.Y.Z`, `<org>`, "chưa viết"): ngoài nhật ký chỉ còn hai chỗ đúng nghĩa, là tên thư mục `shellcheck-vX.Y.Z/` trong gói tải ở `ci.yaml` và chính dòng này; quét lại trên bản nộp. Quét lần 2 ngày 28/11 (sau PR #113): thêm một chỗ còn mở là "[Trình viết]" ở Lời cảm ơn (`docs/luan-van/phan-dau/01-bia-loi-cam-on.md`), Trình viết trước khi nộp.
- [x] Link trong tài liệu không hỏng (CI `docs`) (28/11: job `docs` trên `main` xanh; lychee kiểm cả link nội bộ lẫn link ngoài, không bỏ qua đường dẫn nào, sau khi đổi 52 link của W2 sang bố cục `common/`, `envs/`, `ansible/`: 860/861 đạt; link còn lại là trang tin trường VU trong một mục nhật ký 26/11, trả 404 vì trang đã gỡ, giữ nguyên vì nhật ký không sửa lại).
- [ ] Bộ dữ liệu có README, checksum và giấy phép. Đóng gói thử 28/11 đạt: `analysis.dataset` chép 9 phiên, 851 file, 38 MB, quét bí mật sạch; `--check` và `sha256sum -c` khớp cả 853 dòng; `dataset/README.md` có mục giấy phép CC BY 4.0. Còn đăng gói dữ liệu và link tới nó từ README.
- [ ] Không có kubeconfig, token hay khoá Sealed Secrets trong lịch sử Git. Quét lần 1 ngày 28/11 (mọi blob đến được từ các ref đã fetch, gồm head của mọi PR; mẫu token Telegram, Hugging Face, GitHub, Tailscale, khoá riêng, trường kubeconfig, JWT, khoá AWS/R2, cặp khoá = giá trị, IP công khai): không có bí mật thật. Quét lại trên bản nộp, sau khi fetch cả `refs/pull/*/head`.
- [ ] Đã review toàn bộ luận văn (Quang review bản base của Trình); đã kiểm tra chính tả.

---

## 12. Hướng mở rộng

### 12.1. Xếp hạng

| Mã | Hướng | Giá trị | Công sức | Điều kiện cần | Gợi ý |
|---|---|---|---|---|---|
| E1 | Định tuyến nhận biết LLM | Cao | Trung bình (1–2 tuần) | Envoy Gateway hoặc llm-d | **Nếu dư 2 tuần** |
| E5 | Autoscaling dự báo | Cao | Trung bình | Trace thật (E13) | **Nếu dư 2 tuần** |
| E6 | Scale theo SLO, nhiều trigger | Trung bình | **Thấp** (vài ngày) | Hạ tầng hiện có | **Nếu dư 1 tuần** |
| E11 | Pod deletion cost khi scale-down | Trung bình | **Thấp** | Hạ tầng hiện có | **Nếu dư 1 tuần** |
| E3 | Scale-to-zero và khởi động nhanh | Cao | Cao | Tối ưu cold start sâu | Luận văn tiếp theo |
| E4 | So sánh với KServe / Knative KPA | Trung bình | Trung bình | Cài KServe | – |
| E2 | Autoscaling mức node | Trung bình | Trung bình–cao | Managed K8s (GKE/EKS) | – |
| E7 | Chia sẻ GPU (MIG, time-slicing) | Trung bình | Trung bình | GPU hỗ trợ MIG (A100/H100) | – |
| E8 | Nhiều model, LoRA | Trung bình | Cao | – | – |
| E9 | Tách prefill/decode | Cao | Rất cao | Nhiều GPU, mạng nhanh | Nghiên cứu sâu |
| E10 | Tối ưu chi phí bằng spot | Trung bình | Trung bình | Cloud có spot GPU | – |
| E12 | A3 (KV-cache) và so sánh đầy đủ các tín hiệu | Trung bình | **Thấp** (thêm vài lượt) | Hạ tầng hiện có | **Nếu dư ngân sách** |
| E13 | Đánh giá mở rộng: trace thật, nhiều lượt, độ nhạy tham số | Trung bình | Trung bình (thêm GPU-giờ) | Trace công khai | Luận văn tiếp theo |

### 12.2. Viết mục "Hướng phát triển" trong luận văn

Mỗi hướng nên viết 3–5 câu theo thứ tự: **hạn chế hiện tại → hướng đề xuất → kỳ vọng → cách đánh giá**. Ví dụ:

> *Đồ án dùng round-robin nên các pod có thể lệch tải (quan sát được độ lệch `running` tới X ở KB3). Hướng tiếp theo là dùng định tuyến dựa trên độ dài hàng đợi (Gateway API Inference Extension). Kỳ vọng năng lực hiệu dụng tăng, cho phép target cao hơn và tiết kiệm thêm GPU-giờ. Có thể đánh giá bằng chính ma trận đánh giá và các chỉ số của đồ án.*

**Ưu tiên nêu:** E1, E5, E3 (liên hệ trực tiếp với kết quả về tín hiệu scale và cold start), rồi E2, E9 (mở rộng quy mô).

### 12.3. Chi tiết từng hướng

#### E1. Định tuyến có nhận biết LLM
- **Động cơ:** round-robin làm lệch tải giữa các pod ([Kiến trúc §3.4](03-kien-truc-autoscaling.md#34-service-và-cân-bằng-tải)), khiến năng lực thực tế thấp hơn N × C; request đã kẹt trong hàng đợi của pod cũ cũng không được chuyển sang pod mới.
- **Cách làm:** (a) Envoy Gateway dùng thuật toán `LEAST_REQUEST`; (b) Gateway API Inference Extension hoặc llm-d, định tuyến theo độ dài hàng đợi và KV-cache của từng pod.
- **Đo:** độ lệch `running` giữa các pod; SLO attainment và GPU-giờ ở KB3 và với trace thật; C "hiệu dụng" khi có N replica; thời gian hồi phục SLO ở KB2.
- **Kỳ vọng:** định tuyến thông minh làm tăng năng lực hiệu dụng, cho phép dùng target cao hơn, nên tiết kiệm thêm GPU-giờ.

#### E2. Autoscaling mức node
- **Động cơ:** trên cloud công cộng, thêm replica có thể cần thêm node GPU, và việc này cộng thêm vài phút.
- **Cách làm:** GKE hoặc EKS có node pool GPU, dùng Cluster Autoscaler hoặc Karpenter; đo thời gian từ lúc pod Pending tới khi node Ready và có GPU.
- **Đo:** phân rã cold start thành "cấp node" cộng 8 pha hiện tại; chi phí node chạy không (idle).

#### E3. Scale-to-zero và khởi động nhanh
- **Động cơ:** các model ít được dùng không nên giữ GPU suốt ngày.
- **Cách làm:** KEDA `minReplicaCount: 0` và `activationThreshold`; kết hợp các kỹ thuật khởi động nhanh: sleep mode của vLLM (dời weights sang CPU rồi "đánh thức"), stream weights (`--load-format runai_streamer`), snapshot hoặc checkpoint nhanh (ý tưởng từ ServerlessLLM [4]).
- **Đo:** TTFT của request đầu tiên sau khoảng nghỉ; GPU-giờ tiết kiệm được; độ trễ kích hoạt từ 0 lên 1.

#### E4. So sánh với KServe / Knative KPA
- **Cách làm:** triển khai cùng model bằng KServe ở chế độ serverless (KPA theo request đồng thời, có panic mode); chạy KB2 và KB3.
- **Đo:** so với A2 (cùng loại tín hiệu); ảnh hưởng của activator và panic mode.

#### E5. Autoscaling dự báo
- **Động cơ:** cold start dài thì phản ứng sau khi tải đã tăng luôn là muộn. **Dự báo** tải để scale trước.
- **Cách làm:** mô hình đơn giản (Holt-Winters, hồi quy theo giờ trong ngày) dự báo λ(t + D), với D là thời gian cold start. Đưa kết quả thành external metric (qua KEDA metrics-api scaler hoặc một exporter riêng); lấy giá trị lớn hơn giữa dự báo và A2.
- **Đo:** vi phạm SLO lúc tải tăng với trace thật; GPU-giờ thêm do dự báo sai.

#### E6. Scale theo SLO và kết hợp nhiều trigger
- **Cách làm:** ScaledObject có hai trigger: A2 (chính) và TTFT p95 (chốt chặn, ví dụ threshold 1,5 s). HPA lấy desired **lớn nhất** trong các trigger.
- **Đo:** có giảm vi phạm SLO ở KB2 không; có gây scale thừa do tín hiệu TTFT đi trễ không.
- **Ưu điểm:** hạ tầng hiện có dùng được luôn; làm trong vài ngày.

#### E7. Chia sẻ GPU (MIG, time-slicing)
- **Động cơ:** đơn vị scale nhỏ hơn 1 GPU cho model nhỏ.
- **Cách làm:** MIG trên A100/H100 (ví dụ `1g.10gb`), mỗi replica một lát MIG; hoặc time-slicing (không cô lập).
- **Đo:** độ mịn khi scale so với hiệu năng mỗi lát; cô lập hiệu năng giữa các replica.

#### E8. Nhiều model và LoRA
- **Cách làm:** vLLM phục vụ nhiều LoRA adapter trên một base model; hoặc nhiều Deployment, mỗi model một Deployment, dùng chung nhóm GPU.
- **Đo:** autoscaling khi các model tranh nhau GPU; chính sách ưu tiên.

#### E9. Tách prefill và decode
- **Động cơ:** prefill (nặng sức tính) và decode (nặng băng thông) có nhu cầu khác nhau, nên có thể scale riêng hai nhóm.
- **Cách làm:** llm-d hoặc NVIDIA Dynamo; hai nhóm pod và KV-cache được chuyển giữa chúng.
- **Đo:** SLO và GPU-giờ so với serving gộp; chi phí truyền KV-cache.

#### E10. Tối ưu chi phí bằng spot
- **Cách làm:** giữ replica nền trên máy on-demand, còn replica tăng thêm chạy trên spot; xử lý khi spot bị thu hồi (drain nhanh).
- **Đo:** chi phí trên 1 triệu token; vi phạm SLO khi bị thu hồi.

#### E11. Pod deletion cost khi scale-down
- **Động cơ:** ReplicaSet có thể xoá đúng pod đang **bận nhất**, làm nhiều request phải drain lâu.
- **Cách làm:** một controller nhỏ định kỳ gắn annotation `controller.kubernetes.io/pod-deletion-cost` theo `num_requests_running` của từng pod, để pod rảnh nhất bị xoá trước.
- **Đo:** thời gian drain, lỗi trong pha giảm tải của KB2.

#### E12. Cấu hình A3 và so sánh đầy đủ các tín hiệu
- **Động cơ:** đồ án chỉ đánh giá A1 và A2 trên GPU thuê. KV-cache (A3) phản ánh số token trong hệ thống, có thể tốt hơn A2 khi prompt rất dài.
- **Cách làm:** thêm A3 × KB1–KB3 vào ma trận; thêm một kịch bản prompt dài (2.000–4.000 token).
- **Đo:** như ĐG2; so sánh A2 và A3 theo độ dài prompt.

#### E13. Đánh giá mở rộng: trace thật, nhiều lượt, độ nhạy tham số
- **Động cơ:** đồ án dùng tải tổng hợp, mỗi ô 1–3 lượt, tham số cố định. Đủ để nghiệm thu, nhưng chưa đủ để khẳng định các khác biệt nhỏ.
- **Cách làm:** (a) phát lại trace Azure LLM Inference hoặc BurstGPT, nén thời gian về 30 phút, chuẩn hoá đỉnh theo năng lực tối đa; (b) 5–10 lượt mỗi ô, báo cáo khoảng tin cậy; (c) thử hệ số target của A2 ∈ {0,6; 0,8; 0,95}, `stabilizationWindowSeconds` ∈ {60, 300, 600}, chu kỳ sync HPA 5 s và 15 s.
- **Đo:** như ĐG2; kèm khoảng tin cậy cho hiệu số giữa các cấu hình.

---

## 13. Câu hỏi hội đồng có thể đặt ra

**Vì sao dồn toàn bộ phần đánh giá trên GPU thuê vào một lần thuê?**
Để mọi số liệu chính đến từ **cùng một máy**, và chỉ phải dựng cluster, tải image và model một lần. Đổi lại, nền tảng phải thật ổn định từ trước; điều này được đảm bảo bằng phần vận hành thử ở nhà và trên simulator, cùng hai phiên thuê nhỏ V0, V1.

**Nếu kết quả đo năng lực cho thấy SLO quá dễ hoặc quá khó thì sao?**
Đo năng lực nằm ở đầu phiên V2 và cả nhóm theo dõi trực tiếp; ĐG1 cũng đã được chạy thử ở V1. Nếu cần, nhóm chỉnh SLO **một lần** (ghi ADR-003) trước khi chạy ma trận.

**Vì sao viết luận văn song song với xử lý số liệu?**
Chương 2, 3 và 4 (lý thuyết, thiết kế, triển khai và vận hành) không phụ thuộc kết quả đánh giá, nên viết sớm để giảm áp lực cuối kỳ. Chương 5 chỉ viết sau khi dữ liệu đã đóng băng.

**Rủi ro lớn nhất của đồ án là gì?**
Là **thời gian** (R24) và **khả năng có máy GPU đúng loại vào đúng cuối tuần** (R2). Hai rủi ro này được giảm bằng phạm vi rút gọn, đóng băng dữ liệu sớm, và hai mức dự phòng cho máy thuê. Rủi ro lớn nhất khi bảo vệ là đồ án bị xem là thiên về cài đặt (R21), được giảm bằng cách trình bày theo cặp vấn đề – cách xử lý – số đo.

**Người khác có thực sự tái lập được không?**
Được. Toàn bộ hạ tầng và nền tảng được mô tả bằng code và dựng bằng vài lệnh `make`. Kịch bản VH5 đo chính việc này: một thành viên dựng lại cluster chỉ theo README, và nền tảng trên máy thuê được dựng từ VM trắng.

**Runbook và cảnh báo có phải chỉ để trưng bày?**
Không. Chúng được dùng trong các kịch bản VH, trong phiên đánh giá V2, và trong phần demo. Lịch sử sửa runbook nằm trong Git.

**Đóng góp của từng thành viên thể hiện ở đâu?**
Ở lịch sử commit và PR (ai viết, ai review), các issue được gán, nhật ký tuần và các mục luận văn của mỗi người. Mọi PR đều có người kia review, nên khi bảo vệ cả hai đều trả lời được về toàn hệ thống.

**Nếu có thêm thời gian, nhóm sẽ làm gì trước?**
E6 và E11: công sức thấp, dùng lại được toàn bộ hạ tầng, và nhắm thẳng vào hai điểm yếu dễ thấy nhất ở KB2 (vi phạm SLO lúc tải tăng, drain lúc scale-down). Sau đó là E1 hoặc E5.
