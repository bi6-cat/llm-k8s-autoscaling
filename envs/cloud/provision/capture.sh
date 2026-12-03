#!/usr/bin/env bash
# ──────────────────────────────────────────────────────────────────────────────
# envs/cloud/provision/capture.sh
# Khái niệm: Chụp dashboard Grafana bằng Chrome headless (trình duyệt chạy không cửa sổ) qua port-forward.
#            Grafana đòi đăng nhập, nên tạm bật quyền xem ẩn danh (anonymous Viewer) rồi tắt lại khi xong,
#            như lần chụp trên simulator ngày 27/11.
# Mục đích:  Phiên V3: ảnh dashboard trên GPU thật cho Phụ lục G và khung hình để ghép video scale.
# Dùng:      export KUBECONFIG=~/.kube/llm-cloud.yaml
#            envs/cloud/provision/capture.sh on                        # bật anonymous Viewer
#            envs/cloud/provision/capture.sh shot llm-autoscaling a.png [from_ms to_ms]   # mặc định 30 phút gần nhất
#            envs/cloud/provision/capture.sh frames llm-autoscaling <thư mục> [giây]       # chụp liên tục tới Ctrl+C
#            envs/cloud/provision/capture.sh off                       # tắt anonymous Viewer
#            uid dashboard: llm-autoscaling, llm-serving-gpu, llm-slo-cost
# Tham khảo: docs/nhat-ky/van-hanh.md mục 27/11 (cách chụp trên simulator); kế hoạch phiên MH §3 bước 4
# ──────────────────────────────────────────────────────────────────────────────
set -euo pipefail
cd "$(dirname "$0")/../../.."

PORT=${PORT:-3001}
CHROME=${CHROME:-google-chrome}
SIZE=${SIZE:-1600,2200}

grafana_env() { kubectl -n monitoring set env deploy/kps-grafana "$@"; kubectl -n monitoring rollout status deploy/kps-grafana --timeout=180s; }

# Mở port-forward nếu cổng chưa mở; kubectl port-forward chạy nền, chết theo script
ensure_pf() {
  curl -s -o /dev/null "http://localhost:$PORT/api/health" && return
  kubectl -n monitoring port-forward svc/kps-grafana "$PORT:80" >/dev/null 2>&1 &
  PF=$!; trap 'kill $PF 2>/dev/null' EXIT
  for _ in $(seq 30); do curl -s -o /dev/null "http://localhost:$PORT/api/health" && return; sleep 1; done
  echo "port-forward Grafana không lên" >&2; exit 1
}

# kiosk: ẩn menu và thanh URL; --virtual-time-budget: cho trang 25 s ảo để các panel tải xong truy vấn
shot() {
  local uid=$1 file=$2 from=${3:-now-30m} to=${4:-now}
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --window-size="$SIZE" \
    --virtual-time-budget=25000 --screenshot="$file" \
    "http://localhost:$PORT/d/$uid?orgId=1&kiosk&from=$from&to=$to" >/dev/null 2>&1
  echo "$file"
}

case ${1:?lệnh: on|off|shot|frames} in
  on) grafana_env GF_AUTH_ANONYMOUS_ENABLED=true GF_AUTH_ANONYMOUS_ORG_ROLE=Viewer ;;
  off) grafana_env GF_AUTH_ANONYMOUS_ENABLED- GF_AUTH_ANONYMOUS_ORG_ROLE- ;;
  shot) ensure_pf; shot "${2:?uid}" "${3:?file.png}" "${4:-now-30m}" "${5:-now}" ;;
  frames)
    ensure_pf
    dir=${3:?thư mục}; every=${4:-5}; mkdir -p "$dir"; i=0
    # Mỗi khung là cửa sổ 30 phút trượt tới hiện tại, như màn hình người trực đang xem
    while true; do
      shot "${2:?uid}" "$(printf '%s/%05d.png' "$dir" "$i")" >/dev/null &
      i=$((i + 1)); sleep "$every"
    done ;;
  *) echo "lệnh không hợp lệ" >&2; exit 2 ;;
esac
