#!/bin/bash
#
# sources/a155f_oneui9/post-build.advan_x1.sh
# Sesudah image dibangun, sebelum post-build device. Catat identitas build
# di samping image supaya tidak bingung membedakan hasil run.
#

outDirectory=$1      # folder induk output (work/out)
outName=$2           # <rom>_<device>_out
recipeDir=$3         # sources/a155f_oneui9
buildType=$4
toolsDirectory=$5
deviceDir=$6         # base_devices/sdk37/advan_x1

out=$outDirectory/$outName

echo "source: a155f_oneui9 (SM-A155F One UI 9 / Android 17)
device: advan_x1
build type: ${buildType}
date: $(date +%Y-%m-%d)
tgzx: dibuat oleh GitHub Actions (build-oneui9.yml)" > $out/BUILD_INFO.txt
