<!-- Mục đích: Phụ lục G, ảnh dashboard Grafana mà mục 4.6, 5.8 và Bảng 5.4 (dòng F5) dẫn tới. G.1–G.6: ảnh trên GPU thật, phiên V3 (4 × RTX 4070 SUPER, 04/12/2026). G.7–G.9: ảnh trên simulator (Trình viết 28/11), giữ vì cho thấy chỗ simulator lệch vLLM thật (mục 4.6). Đổi tên từ g-anh-dashboard-sim.md ngày 04/12 theo hinh-can-bo-sung.md §3. Người viết: Trình (phần simulator), Quang (phần V3, AI agent soạn 04/12). -->
<!-- Ảnh V3: docs/images/anh-chup/v3-*.png, chép từ runs/v3-evidence/shots/ (INDEX.tsv ghi khoảng thời gian từng ảnh, chụp bằng envs/cloud/provision/capture.sh); đã kiểm không có IP công khai, token hay API key. Không đưa vào: ảnh Telegram (A4) và ảnh VH4 (A7) của V3, theo quyết định của Quang 04/12. -->

# Phụ lục G. Ảnh chụp dashboard {.unnumbered}

Phụ lục này ghi ảnh ba dashboard ở Bảng 4.6. Các ảnh G.1–G.6 chụp trên GPU thật, trong phiên lặp lại V3 trên 4 × RTX 4070 SUPER (mục 5.8). Đây không phải phiên đo chính, nên số trên ảnh khác số ở Bảng 5.2. Số tổng trên dashboard, như GPU-giờ hay số request, tính theo khoảng thời gian đang xem, nên cũng khác số mà công cụ phân tích tính cho riêng phần được chấm của lượt. Các ảnh G.7–G.9 chụp trên simulator trước đó, khi chưa có ảnh trên GPU thật.
<!-- nguồn: runs/v3-evidence/shots/INDEX.tsv (khoảng thời gian từng ảnh); runs/v3-4070s/tables/runs.csv (A2-KB2-1 gpu_h 1,20 so với 1,37 trên ảnh G.3, vì ảnh xem 00:17:16–00:51:25, rộng hơn lượt) -->

## G.1. Tải tăng đột ngột với A2 (phiên V3)

Ba ảnh dưới đây chụp cùng lượt A2 × KB2 của mục 5.8. Hình G.1 cho thấy chuỗi phản ứng của autoscaling. Khi tải tăng, tín hiệu tổng lên khoảng 1.250 request, gấp hơn 7 lần threshold, HPA đặt 4 replica, và ba pod mới Ready sau 1,5–1,7 phút kể từ lúc được tạo. Sau khi tải giảm, số replica về 1 theo từng bước. Dòng 2,33 phút trong bảng cold start là của pod có sẵn từ trước lượt đo.
<!-- nguồn: docs/images/anh-chup/v3-a1-autoscaling-a2kb2.png (khoảng xem 00:17:16–00:47:25; tín hiệu đỉnh ≈ 1250; tỷ lệ tín hiệu ÷ target đỉnh ≈ 7; desired 1 → 4 → 3 → 2 → 1; bảng "Cold start từng pod": gs92v 1,67, 77f9m 1,58, w9wrn 1,50 phút; pztxs 2,33 phút là pod tạo lúc dựng cluster); runs/v3-4070s/tables/runs.csv (create_to_ready_s 90 cho pod mới đầu tiên) -->

![Hình G.1. Dashboard Autoscaling trong lượt A2 × KB2 của phiên V3: số replica HPA đặt và số replica Ready, tín hiệu so với threshold nhân số replica, trạng thái từng pod, và thời gian cold start của từng pod.](../../images/anh-chup/v3-a1-autoscaling-a2kb2.png)

Hình G.2 xem phần đỉnh tải của cùng lượt trên dashboard Serving và GPU. Request chờ chỉ dồn ở pod có sẵn, lên khoảng 1.100, trong khi ba pod mới gần như không có request chờ. Cả bốn GPU đều bận suốt đỉnh tải. Đây là hình ảnh của nguyên nhân đã nêu ở mục 5.3.3.
<!-- nguồn: docs/images/anh-chup/v3-a2-serving-gpu-a2kb2.png (= runs/v3-evidence/shots/v3-a2-serving-gpu-a2kb2-peak.png, khoảng xem phút 3–16 của pha chính); analysis.dg2_a2 trên runs/v3-4070s (hàng đợi pod cũ đỉnh 1124, pod mới ≤ 13) -->

![Hình G.2. Dashboard Serving và GPU lúc đỉnh tải của lượt A2 × KB2 (phiên V3): request chờ theo từng pod và mức dùng của bốn GPU.](../../images/anh-chup/v3-a2-serving-gpu-a2kb2.png)

Hình G.3 là dashboard SLO và chi phí của cùng lượt, xem thêm 5 phút sau khi lượt kết thúc. Tỷ lệ request đạt ngưỡng TTFT trên cửa sổ 5 phút tụt xuống gần 57%, burn rate vượt ngưỡng 4 trên cả hai cửa sổ, và `LLMSLOBurnFast` chuyển sang firing trong khoảng 6 phút quanh đỉnh tải. Ngân sách lỗi TTFT trong khoảng xem bị dùng quá mức (−389%), đúng với một đợt vi phạm SLO kéo dài vài phút.
<!-- nguồn: docs/images/anh-chup/v3-a3-slo-cost-a2kb2.png (= shots/v3-a3-slo-cost-a2kb2-full.png; khoảng xem 00:17:16–00:51:25; SLI TTFT cửa sổ 5 phút thấp nhất ≈ 57%; burn rate 1 phút đỉnh ≈ 20, 5 phút ≈ 8; "Cảnh báo LLM theo thời gian": LLMSLOBurnFast firing ≈ 00:29–00:35, LLMAtMaxReplicas pending, LLMPodNotReady pending; ngân sách lỗi TTFT −389,1%; 13.832 request; GPU-giờ 1,37; đồng thời cao nhất 1298); alerts-summary.tsv (LLMSLOBurnFast A2 × KB2 00:28–00:35) -->

![Hình G.3. Dashboard SLO và chi phí của lượt A2 × KB2 (phiên V3), khoảng xem gồm cả lượt và 5 phút sau đó. Hàng chi phí tính theo đơn giá giả định 0,5 USD mỗi GPU-giờ, không phải giá thuê thật.](../../images/anh-chup/v3-a3-slo-cost-a2kb2.png)

## G.2. Tải thấp với A1 và A2 (phiên V3)

Hình G.4 và G.5 đặt hai cấu hình cạnh nhau dưới cùng tải 0,5 C. A1, scale theo GPU utilization, lên 4 replica, còn A2 giữ 1 replica suốt lượt (mục 5.3.1, 5.8).
<!-- nguồn: docs/images/anh-chup/v3-a5-autoscaling-a1kb1.png, v3-a6-autoscaling-a2kb1.png; runs/v3-4070s/tables/runs.csv (A1-KB1-1 replicas_ready_mean 3,07; A2-KB1-1 1,0); KB1 = 0,5 C = 3,125 req/s (matrix-v3.yaml) -->

![Hình G.4. Dashboard Autoscaling của A1 dưới tải thấp ổn định (phiên V3): số replica lên 4 dù một replica là đủ.](../../images/anh-chup/v3-a5-autoscaling-a1kb1.png)

![Hình G.5. Dashboard Autoscaling của A2 dưới cùng tải (phiên V3): giữ 1 replica suốt lượt.](../../images/anh-chup/v3-a6-autoscaling-a2kb1.png)

## G.3. Cập nhật phiên bản và cảnh báo pod kẹt (phiên V3)

Hình G.6 là dashboard SLO và chi phí trong lượt rolling update bị kẹt vì không còn GPU trống (mục 5.5.1). Cảnh báo `LLMPodPending` chuyển từ pending sang firing sau đúng 10 phút, trong khi SLO vẫn đạt vì pod cũ tiếp tục phục vụ.
<!-- nguồn: docs/images/anh-chup/v3-vh2c-slo-cost-alerts.png; runs/v3-evidence/vh-vh2c.txt, alerts.json (LLMPodPending pending 01:53:45, firing 02:03:45, hết 02:05:15; 4708 request, 0 lỗi) -->

![Hình G.6. Dashboard SLO và chi phí trong lượt cập nhật bị kẹt (phiên V3): `LLMPodPending` firing sau 10 phút Pending, SLO vẫn đạt.](../../images/anh-chup/v3-vh2c-slo-cost-alerts.png)

## G.4. Trên simulator

Ba ảnh cuối chụp trên cluster kind của simulator, chạy trên máy cá nhân, trong đó simulator thay cho vLLM và không có GPU. Chúng được giữ lại vì cho thấy những chỗ simulator khác vLLM thật mà mục 4.6 nhắc tới.
<!-- nguồn: docs/nhat-ky/van-hanh.md mục 27/11 (kind llm-sim trên laptop, simulator thay vLLM, không có GPU); 04-06-giam-sat-canh-bao.md (simulator lệch vLLM ở tên nhãn và TTFT) -->

Cấu hình autoscaling là A2, với giới hạn trên 3 replica và threshold 10 request mỗi replica, hai giá trị chỉnh riêng cho simulator. Máy tạo tải giữ 25 request đồng thời trong 240 s và nhận về 971 response thành công. Mỗi ảnh xem khoảng 15 phút gần nhất, chụp ngay sau lượt tải.
<!-- nguồn: docs/nhat-ky/van-hanh.md mục 27/11 (make sim-test-load C=25 DUR=240s, 23:23:50–23:27:59, 971 response 200, A2 scale 1 → 3, from=now-15m); envs/sim/autoscaling/kustomization.yaml (maxReplicaCount 3, threshold "10"); common/autoscaling/a2/scaledobject-a2.yaml dòng 43 (stabilizationWindowSeconds 300); common/observability/alerts/llm.yaml (LLMAtMaxReplicas for: 15m) -->

### Serving và GPU

Hình G.7 là dashboard Serving và GPU. Hàng tổng quan cho thấy 3 pod Ready, TTFT p95 khoảng 0,24 s, còn biểu đồ thời gian chờ cho thấy request phải chờ trong hàng đợi khoảng 4,5 s ở p95. TTFT vẫn thấp vì TTFT của simulator không tính thời gian chờ này. Mục 4.6.1 nêu cùng hiện tượng ở một lượt quá tải khác, với thời gian chờ p95 4,7 s.
<!-- nguồn: docs/images/anh-chup/dashboard-serving-gpu-sim.png (Pod vLLM Ready 3; TTFT p95 (1 phút) 242.50 ms; panel "Thời gian chờ hàng đợi và toàn request", đường "chờ hàng đợi p95" ≈ 4,5 s); docs/luan-van/04-06-giam-sat-canh-bao.md dòng 34 (TTFT của simulator không tính thời gian chờ; lượt quá tải khác: TTFT p95 0,24 s, chờ p95 4,7 s) -->

![Hình G.7. Dashboard Serving và GPU trên simulator kind (không phải GPU thật), chụp ngày 27/11/2026 sau lượt tải 25 request đồng thời, khoảng xem 15 phút.](../../images/anh-chup/dashboard-serving-gpu-sim.png)

Hàng GPU ghi "No data" vì cluster không có GPU, và các panel chỉ có số khi request đi qua Traefik, như lỗi 5xx, ghi "–". Các panel theo pod chỉ có số ở pod đầu tiên. Máy tạo tải gửi request qua `kubectl port-forward`, vốn chỉ nối tới một pod, nên hai pod mới Ready nhưng không nhận request. Ảnh vì vậy không minh hoạ việc chia tải giữa các pod.
<!-- nguồn: dashboard-serving-gpu-sim.png (hàng GPU "No data"; "Huỷ hoặc lỗi (5 phút)" "–"; "Request đang chạy", "Token/s theo pod" chỉ có số ở vllm-76677bd5d7-765vz); common/observability/dashboards/README.md mục "Thiếu dữ liệu ở môi trường nào" (panel GPU, 5xx trống trên kind); nhật ký Trình tuần 08 mục 27/11 "Ảnh ba dashboard trên kind" (Incidents: port-forward chỉ nối tới một pod) -->

### Autoscaling

Hình G.8 là dashboard Autoscaling trong cùng lượt. Khi tải tăng, tín hiệu tổng vượt mức threshold nhân số replica, HPA nâng số replica mong muốn từ 1 lên 3 và cả 3 pod Ready.
<!-- nguồn: dashboard-autoscaling-sim.png (panel "Tín hiệu (tổng) so với target × số replica": running + waiting lên 25 > target × replica 10; "Số replica: HPA muốn và thực tế" 1 → 3; "Hiện tại" Ready 3, desired 3, max 3) -->

![Hình G.8. Dashboard Autoscaling trên simulator kind (không phải GPU thật), chụp ngày 27/11/2026 lúc A2 đã scale từ 1 lên 3 replica, khoảng xem 15 phút.](../../images/anh-chup/dashboard-autoscaling-sim.png)

Bảng cold start ghi hai pod mới mất 6 s từ lúc tạo tới lúc Ready, vì simulator không phải tải image và model lên GPU. Con số này không so được với cold start trên GPU ở mục 5.4. Panel đầu chưa có bước giảm replica, vì A2 chỉ giảm sau cửa sổ ổn định 300 s và ảnh chụp trước khi cửa sổ đó kết thúc.
<!-- nguồn: dashboard-autoscaling-sim.png (bảng "Cold start từng pod (tạo → Ready)": 6 s cho vllm-…-6gqm2 và vllm-…-bjnzj); common/autoscaling/a2/scaledobject-a2.yaml dòng 43 (stabilizationWindowSeconds 300); docs/nhat-ky/van-hanh.md mục 27/11 ("Trạng thái sau": 23:33:22 còn 2/2 pod, đang scale-down) -->

### SLO và chi phí

Hình G.9 là dashboard SLO và chi phí. Trong khoảng xem có 972 request đã trả xong. Trên cửa sổ 5 phút cuối, tỷ lệ request đạt cả ngưỡng TTFT và ngưỡng TPOT là 100%, burn rate gần 0. Cảnh báo `LLMAtMaxReplicas` ở trạng thái pending trong lúc có tải, khi số replica đã chạm giới hạn trên và vẫn còn request chờ. Cảnh báo không chuyển sang firing, vì hai điều kiện này chưa giữ đủ 15 phút thì tải đã dừng.
<!-- nguồn: dashboard-slo-cost-sim.png (Request đã trả xong 972 trong khoảng xem; hàng "SLI so với SLO (5 phút gần nhất)": TTFT ≤ 2,5 s 100.0%, TPOT ≤ 100 ms 100.0%; Burn rate TTFT ≈ 0; "Cảnh báo LLM theo thời gian": LLMAtMaxReplicas pending); common/observability/alerts/llm.yaml (LLMAtMaxReplicas: replica hiện tại ≥ max và sum(vllm:num_requests_waiting) > 0, for: 15m); panel "Cảnh báo LLM theo thời gian" có pending khoảng 23:24–23:28, tải dừng 23:27:59 theo van-hanh.md -->

![Hình G.9. Dashboard SLO và chi phí trên simulator kind (không phải GPU thật), chụp ngày 27/11/2026 sau lượt tải 25 request đồng thời, khoảng xem 15 phút. Hàng chi phí không phải chi phí thật.](../../images/anh-chup/dashboard-slo-cost-sim.png)

Hàng chi phí vẫn có số, gồm 0,38 GPU-giờ và 0,19 USD, vì panel coi mỗi pod vLLM đã được xếp lên node là một GPU. Trên simulator không có GPU nào, nên các số này chỉ cho thấy panel tính được, không dùng làm số đo chi phí.
<!-- nguồn: dashboard-slo-cost-sim.png (GPU-giờ 0.38, Chi phí ước tính $0.19 với đơn giá 0,5 USD/GPU-giờ); docs/nhat-ky/van-hanh.md mục 27/11 (panel đếm mỗi pod vllm-* đã xếp lên node là một GPU; trên kind không phải chi phí thật) -->
