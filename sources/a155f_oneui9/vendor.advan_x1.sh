#!/bin/bash
#
# sources/a155f_oneui9/vendor.advan_x1.sh
#
# Khusus pasangan One UI 9 di Advan X1 — script vendor paling berat.
# Jalan PALING AKHIR untuk vendor (sesudah device vendor.sh). Tugasnya
# mempertemukan HAL MediaTek Advan dengan ekspektasi framework Samsung.
#
# Tidak ada blok aktif spekulatif di sini: HAL mana yang bentrok hanya
# diketahui dari boot log pertama (cari "servicemanager", "VINTF",
# "cannot find", nama HAL vendor.linux.*/vendor.samsung.*). Template cara
# menangani tiap kasus ada di komentar bawah; aktifkan per kasus.
#

# ── Argumen ─────────────────────────────────────────────────────────────────
projectDir=$1        # vendor Advan X1 yang dibangun
sourceDir=$2         # vendor Samsung sumber (read-only)
deviceSourceDir=$3
buildType=$4
toolsDirectory=$5
deviceDir=$6
featureConfig=$7

pairDir=$deviceSourceDir/advan_x1

# Helper penyalinan dengan label yang benar (dari pola sample tgzx).
copyConfig() {
    sudo cp $1 $2
    sudo chown 0:0 $2
    sudo chmod 0644 $2
    sudo chcon u:object_r:vendor_configs_file:s0 $2
}
copyLib() {
    sudo cp $1 $2
    sudo chown 0:0 $2
    sudo chmod 0644 $2
    sudo chcon u:object_r:vendor_file:s0 $2
}

# ── 1. build.prop odm Samsung ke folder odm/ vendor (bila foldernya ada) ───
# Advan tidak punya partisi odm; beberapa vendor MTK punya folder odm/ di
# dalam image vendor. OPTIONAL dan hanya bila folder tujuan memang ada.
if [ -f $sourceDir/../odm_src/etc/build.prop ] && [ -d $projectDir/odm/etc ]; then
    sudo cp -a $sourceDir/../odm_src/etc/build.prop $projectDir/odm/etc/build.prop
fi

# ── 2. Policy tambahan khusus pasangan (bila file .cil disiapkan) ──────────
# Taruh file .cil di advan_x1/vendor/etc/selinux/ di recipe ini; script
# akan menambahkannya plus konteks file/service/property satu file itu
# bila kamu menulis baris konteksnya di file yang sama-sama disiapkan.
# Contoh bentuk .cil ada di common/hals/example_module/sepolicy/.
if [ -f $pairDir/vendor/etc/selinux/advan_x1_pair.cil ]; then
    sudo chmod 666 $projectDir/etc/selinux/vendor_sepolicy.cil
    cat $pairDir/vendor/etc/selinux/advan_x1_pair.cil | sudo tee -a $projectDir/etc/selinux/vendor_sepolicy.cil > /dev/null
    sudo chmod 644 $projectDir/etc/selinux/vendor_sepolicy.cil
    sudo chcon u:object_r:vendor_sepolicy_file:s0 $projectDir/etc/selinux/vendor_sepolicy.cil
fi

# ── TEMPLATE (nonaktif): ganti satu HAL service dengan milik Samsung ───────
# Untuk HAL yang benar-benar harus versi Samsung (biasanya vibrator/
# health/secure element), salin 4 bagiannya dari $sourceDir dan hapus
# versi MTK-nya. CEK DULU binary Samsung bisa jalan di vendor MTK:
#   readelf --dyn-syms -W <binary-samsung> | grep UND   (simbol kosong di
#   lib vendor Advan = butuh shim, lihat common/hals + catatan di sample
#   sources/sample_a0_device/vendor.sample_device.sh blok 6)
#
# svc=vendor.samsung.hardware.<nama>-service
# if [ -f $sourceDir/bin/hw/$svc ]; then
#     sudo rm -f $projectDir/bin/hw/android.hardware.<nama>-service.mtk
#     sudo rm -f $projectDir/etc/init/android.hardware.<nama>-service.mtk.rc
#     sudo rm -f $projectDir/etc/vintf/manifest/android.hardware.<nama>-service.mtk.xml
#     sudo cp $sourceDir/bin/hw/$svc $projectDir/bin/hw/$svc
#     sudo chown 0:2000 $projectDir/bin/hw/$svc
#     sudo chmod 0755 $projectDir/bin/hw/$svc
#     sudo chcon u:object_r:hal_<nama>_default_exec:s0 $projectDir/bin/hw/$svc
#     copyConfig $sourceDir/etc/init/$svc.rc $projectDir/etc/init/$svc.rc
#     copyConfig $sourceDir/etc/vintf/manifest/$svc.xml \
#         $projectDir/etc/vintf/manifest/$svc.xml
# fi
#
# Lawan katanya: bila HAL tidak bisa diganti, HAPUS blok <hal>-nya dari
# manifest vendor target supaya VINTF tidak menuntut versi yang tidak ada.
# Teknik sed penghapus blok <hal> ada di sample vendor.sample_device.sh
# blok 2. Service context + file context untuk nama baru wajib ditambah
# (pola di sources/sample_a0_device/vendor.sample_device.sh blok 4).

echo "vendor.advan_x1.sh: template saja, belum ada HAL yang diganti"
