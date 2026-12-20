#!/bin/bash
#
# base_devices/sdk37/advan_x1/vendor.sh
#
# Script device untuk vendor Advan X1: vendor yang dibangun (DEVICE_USE_IMAGE)
# disesuaikan untuk semua source ROM. Jalan sesudah vendor sumber dan
# sebelum vendor.<device>.sh sumber.
#

# ── Argumen ─────────────────────────────────────────────────────────────────
projectDir=$1        # vendor Advan X1 yang dibangun
targetDir=$2         # vendor stock Advan X1 (read-only)
deviceTargetDir=$3   # folder recipe device ini
buildType=$4
toolsDirectory=$5
featureConfig=$6

# ── 1. Lepas flag AVB di fstab (flag no_avb_check di config device) ─────────
# Tanpa ini, vbmeta_system stock di HP akan menolak system hasil port saat
# mount pertama. Nama fstab Advan adalah fstab.mt6789 (dari device tree).
# OPTIONAL berdasarkan flag: config saat ini mengaktifkannya — matikan
# flagnya di DEVICE_FEATURE_CONFIG bila nanti build sudah membawa
# vbmeta sendiri yang valid.
if [[ $featureConfig == *no_avb_check* ]] && [ -f $projectDir/etc/fstab.mt6789 ]; then
    sudo sed -i -e "s/,avb=vbmeta_system//g" -e "s/,avb_keys=[^,]*//g" -e "s/,avb//g" \
        $projectDir/etc/fstab.mt6789
fi

# ── 2. Pertahankan identitas vendor stock ───────────────────────────────────
# Baris fingerprint/ro.vendor.build.* vendor TIDAK diubah di sini: vendor
# harus tetap cocok dengan boot/kernel Advan. Yang diubah hanya penanda
# port (dari script vendor sumber).

echo "vendor.sh (advan_x1): fstab avb flag sesuai feature config"
