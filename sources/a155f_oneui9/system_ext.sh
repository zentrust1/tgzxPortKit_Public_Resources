#!/bin/bash
#
# sources/a155f_oneui9/system_ext.sh
# Script partisi system_ext Samsung One UI 9 (jalan untuk semua target).
#

# ── Argumen ─────────────────────────────────────────────────────────────────
projectDir=$1
sourceDir=$2
deviceSourceDir=$3
buildType=$4
toolsDirectory=$5
featureConfig=$6

# ── Policy system_ext untuk vendor yang lebih tua ───────────────────────────
# system_ext punya file mapping sendiri (etc/selinux/mapping/<versi>.cil)
# yang menerjemahkan nama policy antra versi. Bila log boot/secilc menyebut
# type asing, hapus barisnya di sini, contoh pola (sesuaikan nama dari log):
#
# for f in etc/selinux/system_ext_sepolicy.cil etc/selinux/mapping/34.0.cil; do
#     if [ -f $projectDir/$f ]; then
#         sudo chmod 666 $projectDir/$f
#         sudo sed -i "/nama_type_asing/d" $projectDir/$f
#         sudo chmod 644 $projectDir/$f
#         sudo chcon u:object_r:system_file:s0 $projectDir/$f
#     fi
# done

# ── Perbaiki deklarasi yang hilang di mapping/31.0.cil (secilc) ────────────
# Vendor Advan X1 mendeklarasikan plat_sepolicy_vers 31.0, jadi tgzx
# mengompilasi mapping/31.0.cil dari partisi ini. File Samsung-nya memuat
# 311 expandtypeattribute, tetapi 241 di antaranya tidak punya deklarasi
# (typeattribute NAME) di file mana pun pada policy gabungan — secilc
# berhenti di baris pertama: "Failed to resolve expandtypeattribute
# statement .../mapping/31.0.cil:619" (CustomFrequencyManager_service_31_0).
# File system_ext_mapping31_decls.txt di folder recipe ini berisi daftar
# deklarasi yang hilang itu (dihasilkan dari firmware A155FXXSDFZK3);
# tempelkan di depan mapping/31.0.cil sebelum tahap cek SELinux.
mappingFile=$projectDir/etc/selinux/mapping/31.0.cil
if [ -f $mappingFile ]; then
    cat $deviceSourceDir/system_ext_mapping31_decls.txt $mappingFile | sudo tee $mappingFile.fixed > /dev/null
    sudo mv $mappingFile.fixed $mappingFile
    sudo chmod 644 $mappingFile
    sudo chcon u:object_r:system_file:s0 $mappingFile
fi

# ── Buang oat aplikasi di system_ext (hemat ruang plain EROFS, lihat system.sh) ──
for d in $projectDir/app/*/oat $projectDir/priv-app/*/oat; do
    if [ -d "$d" ]; then
        sudo rm -rf $d
    fi
done

echo "system_ext.sh (a155f_oneui9): deklarasi mapping 31.0 ditambahkan, oat dibuang"
