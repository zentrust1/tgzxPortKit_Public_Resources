#!/bin/bash
#
# sources/a155f_oneui9/product.sh
# Script partisi product Samsung One UI 9 (jalan untuk semua target).
# build.prop product ada di etc/build.prop.
#

# ── Argumen ─────────────────────────────────────────────────────────────────
projectDir=$1
sourceDir=$2
deviceSourceDir=$3
buildType=$4
toolsDirectory=$5
featureConfig=$6

# ── TODO dari isi firmware / boot log ───────────────────────────────────────
# 1) Overlay framework-res hasil generate untuk panel A15
#    (cutout 1080x2340 AMOLED) sebaiknya dibuang di Advan — nama file
#    pastinya dilihat dari isi product/overlay saat probe, lalu:
#      sudo rm -f $projectDir/overlay/framework-res__a15*auto_generated*.apk
# 2) Aplikasi carrier/CSC region Samsung yang tidak relevan untuk XID
#    dibuang lewat excludes/product.list (buat file itu bila perlu),
#    bukan dari script ini.
# 3) Boot animation Samsung dipertahankan dulu apa adanya.

# ── Buang oat aplikasi di product (hemat ruang plain EROFS, lihat system.sh) ──
for d in $projectDir/app/*/oat $projectDir/priv-app/*/oat; do
    if [ -d "$d" ]; then
        sudo rm -rf $d
    fi
done

echo "product.sh (a155f_oneui9): oat product dibuang, belum ada perubahan lain"
