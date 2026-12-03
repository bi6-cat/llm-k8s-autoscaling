#!/usr/bin/env bash
# ──────────────────────────────────────────────────────────────────────────────
# envs/cloud/provision/pod-watch.sh
# Khái niệm: Ghi mốc thời gian vòng đời từng pod vLLM (tạo, Ready, bắt đầu tắt, biến mất) và log của pod
#            đang tắt, chạy trên máy dev qua kubeconfig của VM. "Bắt đầu tắt" = lúc API server đặt
#            deletionTimestamp, ngay trước khi kubelet chạy preStop rồi gửi SIGTERM.
# Mục đích:  Phiên V3, luận điểm LĐ6: đo pod cũ giữ GPU bao lâu sau lệnh xoá trên VM (V2 chỉ ghi mốc đầu và
#            cuối cả lần rolling update). Chạy song song với kịch bản VH, dừng bằng Ctrl+C.
# Dùng:      KUBECONFIG=~/.kube/llm-cloud.yaml envs/cloud/provision/pod-watch.sh runs/v3-evidence/watch-vh2b
#            Ra: <thư mục>/pods.tsv (mỗi dòng một thay đổi trạng thái), <thư mục>/logs/<pod>.log
# Tham khảo: docs/huong-dan/phien-v3-kich-ban-luan-diem.md §1 LĐ6
# ──────────────────────────────────────────────────────────────────────────────
set -euo pipefail
cd "$(dirname "$0")/../../.."

out=${1:?thư mục ghi kết quả}
ns=${NS:-llm-serving}
mkdir -p "$out/logs"
tsv="$out/pods.tsv"
[ -s "$tsv" ] || printf 'unix_s\tpod\tphase\tready\tdeleting\n' > "$tsv"

# Theo dõi log của pod đang tắt: một tiến trình `kubectl logs -f --timestamps` mỗi pod, tự dừng khi pod mất.
# --timestamps gắn mốc RFC3339 của kubelet vào từng dòng, nên biết vLLM in gì và lúc nào sau SIGTERM.
declare -A following=()
trap 'jobs -p | xargs -r kill 2>/dev/null; exit 0' INT TERM

declare -A last=()
while true; do
  now=$(date +%s.%N)
  # jsonpath in mỗi pod một dòng: tên, phase, trạng thái Ready, có deletionTimestamp hay không
  lines=$(kubectl get pods -n "$ns" -l app=vllm -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.status.phase}{"\t"}{.status.conditions[?(@.type=="Ready")].status}{"\t"}{.metadata.deletionTimestamp}{"\n"}{end}' 2>/dev/null || true)
  declare -A seen=()
  while IFS=$'\t' read -r name phase ready deleting; do
    [ -n "$name" ] || continue
    seen[$name]=1
    state="$phase	${ready:-None}	${deleting:+yes}"
    if [ "${last[$name]:-}" != "$state" ]; then
      printf '%s\t%s\t%s\n' "$now" "$name" "$state" >> "$tsv"
      last[$name]=$state
    fi
    if [ -n "$deleting" ] && [ -z "${following[$name]:-}" ]; then
      kubectl logs -f --timestamps -n "$ns" "$name" -c vllm > "$out/logs/$name.log" 2>&1 &
      following[$name]=1
    fi
  done <<< "$lines"
  # Pod không còn trong danh sách: ghi mốc biến mất (lúc này GPU của nó đã được trả)
  for name in "${!last[@]}"; do
    if [ -z "${seen[$name]:-}" ] && [ "${last[$name]}" != "GONE" ]; then
      printf '%s\t%s\tGONE\t-\t-\n' "$now" "$name" >> "$tsv"
      last[$name]=GONE
    fi
  done
  unset seen
  sleep 1
done
