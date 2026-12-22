#!/usr/bin/env bash
# Upload hasil build ke Telegram lewat Bot API.
#
# Env yang wajib (dari GitHub Secrets workflow):
#   TELEGRAM_BOT_TOKEN, TELEGRAM_CHAT_ID
# Env dari workflow:
#   TELEGRAM_MODE  upload | notify
#   BUILD_TYPE     debug | release
#   JOB_STATUS     success | failure | cancelled  (job.status GitHub)
#   RUN_URL        URL halaman run di GitHub Actions
#   ARTIFACT_URL   URL unduh langsung artifact (zip berisi super.img/zip + txt)
#
# Bot API membatasi dokumen 50 MB/file. super.img (6,5 GB) dan zip
# release (4,8 GB) karena itu dipecah jadi part 48.000.000 byte,
# dikirim berurutan, dan di pesan pertama/terakhir disertakan
# sha256 file aslinya untuk verifikasi setelah disatukan kembali:
#   cat super.img.part-* > super.img
# Mode notify hanya mengirim pesan ringkasan + file txt kecil tanpa
# mengunggah file besarnya. Secret kosong = step dilewati tanpa gagal.
set -euo pipefail

TOKEN="${TELEGRAM_BOT_TOKEN:-}"
CHAT_ID="${TELEGRAM_CHAT_ID:-}"
MODE="${TELEGRAM_MODE:-upload}"
STATUS="${JOB_STATUS:-success}"

if [ -z "$TOKEN" ] || [ -z "$CHAT_ID" ]; then
    echo "::warning::Secret TELEGRAM_BOT_TOKEN / TELEGRAM_CHAT_ID kosong - upload Telegram dilewati."
    exit 0
fi

API="https://api.telegram.org/bot${TOKEN}"
RUN_URL="${RUN_URL:-$GITHUB_SERVER_URL/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID}"

# PENTING: field teks memakai --form-string, BUKAN -F. Dengan -F, nilai
# yang diawali '<' (pesan HTML diawali <b>) dibaca curl sebagai nama file
# dan gagal dengan error 26 sebelum request terkirim. Document upload
# tetap memakai -F document=@file seperti biasa.
kirim_pesan() {
    curl -s --fail --retry 3 --retry-all-errors --retry-delay 5 \
        --form-string chat_id="$CHAT_ID" \
        --form-string parse_mode=HTML \
        --form-string disable_web_page_preview=true \
        --form-string text="$1" \
        "$API/sendMessage" | jq -e '.ok == true' > /dev/null
}

kirim_dokumen() {
    # $1 = path file, $2 = caption
    curl -s --fail --retry 3 --retry-all-errors --retry-delay 5 \
        --form-string chat_id="$CHAT_ID" \
        -F document=@"$1" \
        --form-string caption="$2" \
        "$API/sendDocument" | jq -e '.ok == true' > /dev/null
}

# ── Cari file hasil ─────────────────────────────────────────────────────────
FILE=""
if [ "$STATUS" = "success" ]; then
    if [ "${BUILD_TYPE:-debug}" = "release" ]; then
        FILE=$(find work/out -name "*_release_ota.zip" | head -1 || true)
    else
        FILE=$(find work/out -name super.img | head -1 || true)
    fi
fi

UKURAN=0
SHA=""
BASE=""
if [ -n "$FILE" ] && [ -f "$FILE" ]; then
    UKURAN=$(stat -c %s "$FILE")
    SHA=$(sha256sum "$FILE" | cut -d' ' -f1)
    BASE=$(basename "$FILE")
fi

# ── Pesan pembuka ───────────────────────────────────────────────────────────
# Link unduh langsung file hasil dari artifact GitHub (zip berisi
# super.img/zip + txt). Artifact hanya bisa diunduh dengan login GitHub.
ARTIFACT_LINK="${ARTIFACT_URL:-}"
case "$ARTIFACT_LINK" in
    */artifacts|*/artifacts/) ARTIFACT_LINK="" ;;
esac
[ -n "$ARTIFACT_LINK" ] || ARTIFACT_LINK="$RUN_URL#artifacts"
PESAN="<b>Port One UI 9 (SM-A155F) ke Advan X1</b>
Build: ${BUILD_TYPE:-debug} — status: <b>$STATUS</b>
Run: <a href=\"$RUN_URL\">#$GITHUB_RUN_NUMBER</a>"
if [ -n "$FILE" ]; then
    PESAN="$PESAN
File: <code>$BASE</code> ($UKURAN byte)
SHA256: <code>$SHA</code>
Download <code>$BASE</code> (zip artifact): <a href=\"$ARTIFACT_LINK\">link unduh</a>"
fi
if [ -n "${SF_URL:-}" ]; then
    PESAN="$PESAN
SourceForge: <a href=\"$SF_URL\">$SF_URL</a>"
fi
kirim_pesan "$PESAN"

# ── File txt kecil selalu ikut ──────────────────────────────────────────────
for f in work/out/*_out/BUILD_INFO.txt work/out/*_out/FLASHING.txt; do
    if [ -f "$f" ]; then
        kirim_dokumen "$f" "$(basename "$f")" || echo "::warning::gagal kirim $f"
    fi
done

if [ "$STATUS" != "success" ]; then
    kirim_pesan "Build berakhir dengan status <b>$STATUS</b>. Detail ada di halaman run (link di pesan pertama). Log kegagalan terupload sebagai artifact build-logs-*."
    exit 0
fi

if [ -z "$FILE" ]; then
    echo "::error::File hasil tidak ditemukan di work/out padahal build sukses"
    exit 1
fi

if [ "$MODE" = "notify" ]; then
    kirim_pesan "Mode <b>notify</b>: file besar tidak diupload ke Telegram (batas Bot API 50 MB/file). Unduh <code>$BASE</code> dari artifact GitHub: <a href=\"$ARTIFACT_LINK\">link unduh</a> (zip berisi file itu + BUILD_INFO/FLASHING; perlu login GitHub untuk mengunduh artifact)."
    exit 0
fi

# ── Upload file (langsung bila muat, displit bila besar) ────────────────────
BATAS=48000000
if [ "$UKURAN" -le "$BATAS" ]; then
    kirim_dokumen "$FILE" "$BASE (sha256: $SHA)"
    kirim_pesan "Selesai. File <code>$BASE</code> terupload utuh, sha256 ada di pesan pertama."
    exit 0
fi

WORKDIR=$(mktemp -d)
trap 'rm -rf "$WORKDIR"' EXIT
split -b "$BATAS" --suffix-length=4 -d "$FILE" "$WORKDIR/$BASE.part-"
TOTAL=$(find "$WORKDIR" -name "*.part-*" | wc -l)
kirim_pesan "File <code>$BASE</code> ($UKURAN byte) dipecah jadi <b>$TOTAL part</b> (@48MB, batas Bot API). Setelah semua part terunduh dalam satu folder, satukan dengan:
<code>cat $BASE.part-* > $BASE</code>
lalu verifikasi: <code>sha256sum $BASE</code> harus sama dengan SHA256 di pesan pertama."
i=0
for part in "$WORKDIR"/*.part-*; do
    i=$((i + 1))
    echo "Mengirim part $i/$TOTAL: $part"
    kirim_dokumen "$part" "Part $i/$TOTAL - $(basename "$part")"
    sleep 1
done
kirim_pesan "Upload selesai: <b>$TOTAL part</b> untuk <code>$BASE</code>. Satukan dengan <code>cat $BASE.part-* > $BASE</code> lalu cek sha256 (harus <code>$SHA</code>). Untuk flash: debug = <code>fastboot flash super super.img</code>, release = flash zip hasil gabungan dari recovery."
echo "Upload Telegram selesai ($TOTAL part)."
