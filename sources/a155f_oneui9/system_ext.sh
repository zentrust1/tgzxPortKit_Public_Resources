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

echo "system_ext.sh (a155f_oneui9): belum ada perubahan aktif"
