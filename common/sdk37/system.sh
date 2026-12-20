#!/bin/bash
#
# common/sdk37/system.sh
#
# Jalan untuk SETIAP build dengan source ROM Android 17 (SDK 37), sesudah
# common/global/system.sh dan sebelum script source. Perbaikan yang berlaku
# untuk semua port Android 17 ada di sini.
#

# ── Argumen ─────────────────────────────────────────────────────────────────
projectDir=$1        # partition tree system yang dibangun
sdkDir=$2            # folder ini: common/sdk37
buildType=$3
toolsDirectory=$4
isSar=$5             # DEVICE_SYSTEM_AS_ROOT target
featureConfig=$6

rootSystem=""
if [ "$isSar" == "true" ]; then
    rootSystem="system/"
fi
sys=$projectDir/${rootSystem}

# Penanda build; konteks propertinya (ro.tgzx.*) sudah ditambahkan
# common/global/system.sh, yang selalu jalan lebih dulu.
sudo chmod 666 ${sys}build.prop
echo "
# Added by common/sdk37/system.sh
ro.tgzx.sdk_fixes=37
" | sudo tee -a ${sys}build.prop > /dev/null
sudo chmod 600 ${sys}build.prop
sudo chcon u:object_r:system_file:s0 ${sys}build.prop
