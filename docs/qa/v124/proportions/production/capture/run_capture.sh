#!/usr/bin/env bash
# Noroi + İnsan Shilda tekrarlanabilir Godot 4.7.2 oyun içi çekim ve doğrulama aracı.
# İzole /tmp/trr_* çalışma alanında çalışır; oyun dosyalarına ve .godot önbelleğine dokunmaz.
#
# Kısa kullanım:
#   bash docs/qa/v124/proportions/production/capture/run_capture.sh [OUT_DIR] [ROOM_ID]
set -euo pipefail
export PATH="$HOME/.local/bin:$PATH"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../../../../../.." && pwd)"
OUT_DIR="${1:-/tmp/trr_prop_capture_out}"
ROOM_ID="${2:-core}"

for bin in godot gamescope ffmpeg python3 rsync; do
  if ! command -v "$bin" >/dev/null 2>&1; then
    echo "HATA: Gerekli araç bulunamadı: $bin" >&2
    exit 1
  fi
done

TMP_ROOT="$(mktemp -d /tmp/trr_prop_capture_XXXXXX)"
TMP_PROJ="$TMP_ROOT/proj"
TMP_DATA="$TMP_ROOT/xdg_data"
TMP_RAW="$TMP_ROOT/raw"
mkdir -p "$TMP_PROJ" "$TMP_DATA" "$TMP_RAW" "$OUT_DIR"
trap 'rm -rf "$TMP_ROOT"' EXIT

echo "[1/5] İzole proje kopyası hazırlanıyor: $TMP_PROJ"
rsync -a \
  --exclude '.git' \
  --exclude 'android' \
  --exclude 'build' \
  --exclude 'docs' \
  --exclude '*.apk' \
  --exclude 'assets/_src' \
  "$REPO_ROOT/" "$TMP_PROJ/"

# Noroi ve Shilda/Keeper varlıklarının güncel halini ana repoya dokunmadan izole kopyada yeniden içe aktar:
rm -f "$TMP_PROJ/.godot/imported/"*noroi* "$TMP_PROJ/.godot/imported/"*keeper* "$TMP_PROJ/.godot/imported/"*shilda* "$TMP_PROJ/.godot/imported/"*body_carried* 2>/dev/null || true
# Noroi karelerinin önbellek adları karakter adını içermez (00.png-<hash>.ctex).
mkdir -p "$TMP_PROJ/.godot/imported"
find "$TMP_PROJ/.godot/imported" -type f \( -name '[0-9][0-9].png-*' -o -name 'body_echo.png-*' -o -name 'body_carried.png-*' \) -delete
cp "$SCRIPT_DIR/capture_in_game.gd.txt" "$TMP_PROJ/_capture_in_game.gd"

export XDG_DATA_HOME="$TMP_DATA"
export TORIMON_TEST=1
export TORIMON_FRESH=1
export TORIMON_NO_AUTO_DIALOGUE=1
export TORIMON_TOUCH_UI=0

echo "[2/5] Godot 4.7.2 izole varlık içe aktarımı..."
if ! timeout 180 godot --headless --path "$TMP_PROJ" --import >"$TMP_ROOT/import.log" 2>&1; then
  tail -n 30 "$TMP_ROOT/import.log" >&2
  exit 1
fi

echo "[3/5] Oyun içi çekim + animasyon/ayak denetimi (640x360, oda=$ROOM_ID)..."
timeout 180 gamescope --backend headless -W 640 -H 360 -- \
  godot --path "$TMP_PROJ" --fixed-fps 60 --audio-driver Dummy --resolution 640x360 \
  -s res://_capture_in_game.gd -- "$TMP_RAW" "640x360" 640 360 1 "$ROOM_ID"

echo "[4/5] Oyun içi çekim (1280x720, oda=$ROOM_ID)..."
timeout 180 gamescope --backend headless -W 1280 -H 720 -- \
  godot --path "$TMP_PROJ" --fixed-fps 60 --audio-driver Dummy --resolution 1280x720 \
  -s res://_capture_in_game.gd -- "$TMP_RAW" "1280x720" 1280 720 1 "$ROOM_ID"

echo "[5/5] GIF/MP4 paketleme, hareket ve ayak hizası doğrulaması..."
python3 "$SCRIPT_DIR/postprocess.py" "$TMP_RAW" "$OUT_DIR"
