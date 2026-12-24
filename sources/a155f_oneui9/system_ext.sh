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

# ── Tipe yang dipakai vendor Advan tetapi tidak ada di policy One UI ───────
# Tanpa ini init mati: "secilc: Failed to resolve allow statement ...
# vendor_sepolicy.cil" (contoh: mcd_data_file). Daftarnya dibuat dari policy HP;
# hanya tipe yang belum dideklarasikan di system/system_ext/product yang ditambah.
sepolicy=$projectDir/etc/selinux/system_ext_sepolicy.cil
if [ -f $sepolicy ]; then
    ada=""
    for f in $projectDir/../system_build/system/etc/selinux/plat_sepolicy.cil \
             $projectDir/../system_build/etc/selinux/plat_sepolicy.cil \
             $projectDir/../product_build/etc/selinux/product_sepolicy.cil \
             $projectDir/etc/selinux/mapping/31.0.cil \
             $sepolicy; do
        if [ -f $f ]; then ada="$ada $f"; fi
    done
    case "$ada" in
        *plat_sepolicy.cil*) ;;
        *) echo "plat_sepolicy.cil tidak ditemukan"; exit 1 ;;
    esac
    # awk bawaan tgzx hanya bisa print, jadi dipakai grep dan loop shell.
    punya=$projectDir/../tipe_ada.txt
    tambah=$projectDir/../tipe_vendor.cil
    cat $ada | grep -E '^\((type|typeattribute|typealias) ' > $punya
    : > $tambah
    cat "$deviceSourceDir/system_ext_types_vendor.txt" | while read -r tipe atribut; do
        case "$tipe" in ""|";"*) continue ;; esac
        if grep -qE "^\((type|typeattribute|typealias) $tipe\)" $punya; then continue; fi
        echo "(type $tipe)" >> $tambah
        echo "(roletype object_r $tipe)" >> $tambah
        for a in $atribut; do
            if grep -qE "^\(typeattribute $a\)" $punya; then
                echo "(typeattributeset $a ($tipe))" >> $tambah
            fi
        done
    done
    echo "tipe vendor ditambahkan: $(grep -c '^(type ' $tambah)"
    sudo chmod 666 $sepolicy
    cat $tambah | sudo tee -a $sepolicy > /dev/null
    rm -f $tambah $punya
    sudo chmod 644 $sepolicy
    sudo chcon u:object_r:system_file:s0 $sepolicy
fi

# ── Buang oat aplikasi di system_ext (hemat ruang plain EROFS, lihat system.sh) ──
for d in $projectDir/app/*/oat $projectDir/priv-app/*/oat; do
    if [ -d "$d" ]; then
        sudo rm -rf $d
    fi
done

echo "system_ext.sh (a155f_oneui9): deklarasi mapping 31.0 ditambahkan, oat dibuang"
