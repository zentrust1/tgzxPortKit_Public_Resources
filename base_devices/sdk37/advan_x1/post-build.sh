#!/bin/bash
#
# base_devices/sdk37/advan_x1/post-build.sh
# Sesudah semua image (dan super bila dibuat), sebelum release zip.
# Menaruh panduan flash singkat di folder output.
#

outDirectory=$1      # folder induk output (work/out)
outName=$2           # advan_x1_out: <rom>_<device>_out
deviceDir=$3         # base_devices/sdk37/advan_x1
buildType=$4
toolsDirectory=$5

out=$outDirectory/$outName

echo "Port One UI 9 (SM-A155F) untuk Advan X1 — build ${buildType}

DEBUG (fastboot):
  fastboot flash super super.img
  fastboot reboot
  (super.img ada di folder ini; partisi terpisah ada di images/)

RELEASE:
  Flash zip *_release_ota.zip lewat custom recovery (OrangeFox/TWRP)
  yang mendukung dynamic slot. Zip memeriksa model 6781/ADVAN_X1.

Peringatan: build awal port belum tentu boot. Simpan backup recovery
sebelum flash pertama, dan ambil log dari build sebelumnya bila gagal.
" > $out/FLASHING.txt
