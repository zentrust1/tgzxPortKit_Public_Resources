#!/bin/bash
#
# sources/a155f_oneui9/vendor.sh
#
# Script vendor untuk ROM ini. Vendor yang dibangun adalah vendor Advan X1
# (DEVICE_USE_IMAGE), jadi script ini menyesuaikan vendor target dengan apa
# yang system Samsung harapkan — bukan menyalin vendor Samsung mentah-mentah.
# Pekerjaan besar per-HAL ada di vendor.advan_x1.sh.
#

# ── Argumen ─────────────────────────────────────────────────────────────────
projectDir=$1        # vendor Advan X1 yang dibangun
sourceDir=$2         # vendor Samsung sumber (read-only)
deviceSourceDir=$3
buildType=$4
toolsDirectory=$5
featureConfig=$6

# ── 1. Penanda di vendor build.prop + konteks propertinya ───────────────────
if [ -f $projectDir/build.prop ]; then
    sudo chmod 666 $projectDir/build.prop
    echo "
# sources/a155f_oneui9/vendor.sh
ro.vendor.tgzx.port=1
" | sudo tee -a $projectDir/build.prop > /dev/null
    sudo chmod 600 $projectDir/build.prop
    sudo chcon u:object_r:vendor_file:s0 $projectDir/build.prop
fi
if [ -f $projectDir/etc/selinux/vendor_property_contexts ]; then
    sudo chmod 666 $projectDir/etc/selinux/vendor_property_contexts
    echo "
ro.vendor.tgzx. u:object_r:build_vendor_prop:s0
" | sudo tee -a $projectDir/etc/selinux/vendor_property_contexts > /dev/null
    sudo chmod 644 $projectDir/etc/selinux/vendor_property_contexts
    sudo chcon u:object_r:vendor_configs_file:s0 $projectDir/etc/selinux/vendor_property_contexts
fi

# ── 2. File konfigurasi dari vendor Samsung ─────────────────────────────────
# HANYA file yang terbukti dibutuhkan system Samsung dan tidak bentrok
# dengan HAL MediaTek (jangan timpa media_codecs/audio policy MTK dengan
# versi Samsung tanpa uji). Tambahkan nama per file di loop ini bila log
# boot memintanya, contoh bentuknya:
#
# for f in etc/nama_file.xml; do
#     if [ -f $sourceDir/$f ]; then
#         sudo cp -a $sourceDir/$f $projectDir/$f
#     fi
# done

echo "vendor.sh (a155f_oneui9): penanda vendor ditambahkan"
