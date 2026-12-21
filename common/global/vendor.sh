#!/bin/bash
#
# common/global/vendor.sh
#
# Runs for EVERY build, first among the scripts of the vendor partition.
# In this sample the vendor is the phone's own (DEVICE_USE_IMAGE), so this
# script changes the stock vendor of whatever device you build for.
#

# ── Arguments (same list as common/global/system.sh) ────────────────────────
projectDir=$1        # the vendor partition being built
commonDir=$2         # common/global
buildType=$3
toolsDirectory=$4
isSar=$5             # not used for vendor: vendor files are always at the top
builderName=$6
builderMachine=$7
sourceCodeName=$8
deviceCodeName=$9
featureConfig=${10}

# ── 1. Port marker property: REMOVED in this fork ───────────────────────────
# The sample added ro.vendor.tgzx.* here plus a ro.vendor.tgzx. context.
# On Android 17 init that aborts second stage with:
#   "Unable to serialize property contexts: Duplicate prefix match
#    detected for 'ro.vendor.tgzx.'" -> InitFatalReboot (kernel panic).
# (Our source vendor.sh added the same prefix a second time, making it
# an exact duplicate in vendor_property_contexts.) No vendor marker
# property is worth a bootloop: system ro.tgzx.* already identifies
# the port. Do not re-add a vendor prefix here.

# ── 2. Remove the precompiled SELinux policy ────────────────────────────────
# The stock vendor ships a policy compiled together with the STOCK system.
# init only uses it while the system policy hashes next to it still match;
# a ported system never matches, but removing the files makes it plain that
# init must compile the policy at boot from the new system + this vendor.
sudo rm -f $projectDir/etc/selinux/precompiled_sepolicy
sudo rm -f $projectDir/etc/selinux/precompiled_sepolicy.plat_sepolicy_and_mapping.sha256
sudo rm -f $projectDir/etc/selinux/precompiled_sepolicy.system_ext_sepolicy_and_mapping.sha256
sudo rm -f $projectDir/etc/selinux/precompiled_sepolicy.product_sepolicy_and_mapping.sha256
