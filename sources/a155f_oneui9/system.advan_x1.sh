#!/bin/bash
#
# sources/a155f_oneui9/system.advan_x1.sh
#
# Khusus pasangan One UI 9 di Advan X1: jalan sesudah system.sh sumber,
# sebelum script device. Perbedaan hardware yang ditangani di sini:
# panel Advan 1080x2460 120Hz (A15: 1080x2340 90Hz), density 480 (device),
# kamera/sensor/fingerprint sesuai vendor MTK.
#

# ── Argumen ─────────────────────────────────────────────────────────────────
projectDir=$1
sourceDir=$2
deviceSourceDir=$3
buildType=$4
toolsDirectory=$5
deviceDir=$6         # folder recipe device: base_devices/sdk37/advan_x1
featureConfig=$7

sys=$projectDir
if [ -d $projectDir/system/etc ]; then
    sys=$projectDir/system
fi
pairDir=$deviceSourceDir/advan_x1

# ── 1. Refresh rate di floating_feature.xml Samsung ─────────────────────────
# A15 maks 90Hz; panel Advan X1 60/120Hz. OPTIONAL: nama elemen Samsung
# berbeda antar versi One UI — verifikasi nama persisnya dari dump:
#   grep -i refresh $sys/etc/floating_feature.xml
# Pola di bawah menutupi dua nama elemen yang umum; nilai diubah 90 -> 120
# hanya pada baris yang memuat nama itu. Bila log menunjukkan refresh rate
# tetap terkunci, periksa juga overlay framework-res Advan.
featureXml=$sys/etc/floating_feature.xml
if [ -f $featureXml ]; then
    sudo sed -i \
        -e 's|<SEC_FLOATING_FEATURE_FRAMEWORK_CONFIG_REFRESH_RATE>[^<]*<|<SEC_FLOATING_FEATURE_FRAMEWORK_CONFIG_REFRESH_RATE>60,120<|' \
        -e 's|<SUPPORTED_REFRESH_RATE>[^<]*<|<SUPPORTED_REFRESH_RATE>60,120<|' \
        $featureXml
fi

# ── 2. File khusus pasangan dari folder advan_x1/ recipe ini ────────────────
# OPTIONAL: loop ini tidak melakukan apa-apa sampai kamu menaruh file
# (mis. advan_x1/system/etc/feature.xml) dan tidak ada file wajib.
for f in $pairDir/system/etc/*.xml; do
    if [ -f $f ]; then
        sudo cp $f $sys/etc/
        sudo chown 0:0 $sys/etc/$(basename $f)
        sudo chmod 644 $sys/etc/$(basename $f)
        sudo chcon u:object_r:system_file:s0 $sys/etc/$(basename $f)
    fi
done

echo "system.advan_x1.sh: refresh rate + file pasangan selesai"
