#!/bin/bash
#
# base_devices/sdk37/advan_x1/system.sh
#
# Script device untuk system Advan X1: jalan TERAKHIR di antara script
# system, untuk semua source ROM. Kepentingan terakhir ada di sini.
#

# ── Argumen ─────────────────────────────────────────────────────────────────
projectDir=$1        # partition tree system yang dibangun
targetDir=$2         # system stock Advan X1 (read-only)
deviceTargetDir=$3   # folder recipe device ini
buildType=$4
toolsDirectory=$5
featureConfig=$6

sys=$projectDir
if [ -d $projectDir/system/etc ]; then
    sys=$projectDir/system
fi

# ── 1. Density panel Advan X1 ───────────────────────────────────────────────
# DEVICE_LCD_DENSITY=480 di config (TARGET_SCREEN_DENSITY di BoardConfig).
# Nilai Samsung di build.prop dikomentari lalu nilai Advan ditambahkan
# SEBAGAI baris baru — baris lama yang dikomentari menang dibaca init
# hanya bila muncul terakhir, karena itu urutannya penting.
if [ -f $sys/build.prop ]; then
    sudo chmod 666 $sys/build.prop
    sudo sed -i "s/^ro.sf.lcd_density=/#ro.sf.lcd_density=/" $sys/build.prop
    echo "
# base_devices/sdk37/advan_x1/system.sh
ro.sf.lcd_density=480
" | sudo tee -a $sys/build.prop > /dev/null
    sudo chmod 600 $sys/build.prop
    sudo chcon u:object_r:system_file:s0 $sys/build.prop
fi

# ── 2. File permission XML khusus device (bila disiapkan) ───────────────────
# OPTIONAL: taruh base_devices/sdk37/advan_x1/system/etc/advan_x1_permissions.xml
# bila memang perlu; blok ini diam bila filenya tidak ada.
if [ -f $deviceTargetDir/system/etc/advan_x1_permissions.xml ]; then
    sudo cp $deviceTargetDir/system/etc/advan_x1_permissions.xml \
        $sys/etc/permissions/advan_x1_permissions.xml
    sudo chown 0:0 $sys/etc/permissions/advan_x1_permissions.xml
    sudo chmod 644 $sys/etc/permissions/advan_x1_permissions.xml
    sudo chcon u:object_r:system_file:s0 $sys/etc/permissions/advan_x1_permissions.xml
fi

# Angka 480 ditulis eksplisit (shell tgzx tidak membaca env config);
# ubah bersama DEVICE_LCD_DENSITY di config bila berubah.
echo "system.sh (advan_x1): density 480 diterapkan"
