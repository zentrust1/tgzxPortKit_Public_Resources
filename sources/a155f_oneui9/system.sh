#!/bin/bash
#
# sources/a155f_oneui9/system.sh
#
# Script partisi system untuk ROM SM-A155F One UI 9. Jalan untuk semua
# target, sesudah common/global/system.sh + common/sdk37/system.sh dan
# sebelum system.advan_x1.sh / script device.
#
# Script ini sengaja konservatif: hanya perubahan yang aman tanpa melihat
# isi firmware dulu. Blok aktif ditandai jelas; sisanya template di komentar
# untuk diaktifkan setelah probe/boot pertama menunjukkan masalahnya.
#

# ── Argumen ─────────────────────────────────────────────────────────────────
projectDir=$1        # partition tree system yang dibangun (diubah)
sourceDir=$2         # partition system Samsung utuh (read-only)
deviceSourceDir=$3   # folder recipe ini
buildType=$4
toolsDirectory=$5
featureConfig=$6     # DEVICE_FEATURE_CONFIG target

sys=$projectDir
if [ -d $projectDir/system/etc ]; then
    sys=$projectDir/system
fi
srcSys=$sourceDir
if [ -d $sourceDir/system/etc ]; then
    srcSys=$sourceDir/system
fi

# ── 1. Folder prism Samsung (bila ada di root image system sumber) ─────────
# Beberapa build Samsung menaruh data region/CSC di folder prism/ pada root
# system image. Root yang dibangun adalah milik Advan (SAR), jadi prism
# sumber tidak ikut kecuali disalin. OPTIONAL: hanya bila ada di sumber.
if [ -d $sourceDir/prism ]; then
    sudo cp -a $sourceDir/prism $projectDir/prism
fi

# ── 2. build.prop: penanda port ─────────────────────────────────────────────
# ro.tgzx.* sudah punya konteks properti dari common/global/system.sh.
sudo chmod 666 $sys/build.prop
echo "
# Added by sources/a155f_oneui9/system.sh
ro.tgzx.source_model=SM-A155F
ro.tgzx.oneui=9
" | sudo tee -a $sys/build.prop > /dev/null
sudo chmod 600 $sys/build.prop
sudo chcon u:object_r:system_file:s0 $sys/build.prop

# ── 2b. Buang file oat/vdex/art precompile (hemat ruang plain EROFS) ───────
# Image sekarang plain EROFS sebesar isi file aslinya; build terakhir
# butuh 9810763776 byte super, lebih 156MB dari kapasitas 9654231040.
# File oat/vdex adalah hasil kompilasi ART di pabrik Samsung — ART akan
# membuatnya ulang sendiri saat first boot, jadi aman dibuang untuk
# menghemat ruang (konsekuensinya first boot pertama lebih lama).
for d in $sys/app/*/oat $sys/priv-app/*/oat; do
    if [ -d "$d" ]; then
        sudo rm -rf $d
    fi
done
for f in $sys/framework/arm/boot* $sys/framework/arm64/boot*; do
    if [ -f "$f" ]; then
        sudo rm -f $f
    fi
done

# ── 3. TODO dari boot log pertama (aktifkan bila terbukti perlu) ───────────
# a) Properti Samsung yang memaksa hardware Samsung, contoh pola:
#      sudo sed -i "s/^ro\.samsung\.feature\.camera=/&/" ... (hati-hati)
#    Cari di build.prop sumber dengan: grep -E "samsung|sec_" $srcSys/build.prop
# b) Policy platform yang tidak dikenal vendor Android 14, contoh:
#      sudo sed -i "/nama_type_asing/d" $sys/etc/selinux/plat_sepolicy.cil
#    Nama type asing terlihat di logcat ("unknown type ...") dan di
#    work/logs/selinux/ build yang gagal secilc.
# c) Patch jar (services.jar/framework.jar) untuk melewati cek hardware
#    yang tidak ada di Advan — polanya ada di
#    common/patches/example_jar_patch/patch.sh (APKEditor + sed smali).
#    Aktifkan dengan flag "samsung_jar_patch" di DEVICE_FEATURE_CONFIG
#    setelah patch-nya ditulis; selama flag kosong blok ini tidak jalan.
if [[ $featureConfig == *samsung_jar_patch* ]]; then
    echo "samsung_jar_patch aktif tapi patch belum ditulis — lihat TODO 3c" >&2
    exit 1
fi
