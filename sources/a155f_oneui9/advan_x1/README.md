# File khusus pasangan One UI 9 + Advan X1

Folder ini adalah `$pairDir` yang dibaca `system.advan_x1.sh` dan
`vendor.advan_x1.sh`. Kosong dulu — isi sesuai kebutuhan dari log boot:

- `system/etc/*.xml` — disalin script system ke `/system/etc/` (guarded).
- `vendor/etc/selinux/advan_x1_pair.cil` — bila ada, ditambahkan ke
  `vendor_sepolicy.cil` oleh vendor.advan_x1.sh.
- `vendor/lib64/*.so` — shim library yang kamu buat sendiri (cek simbol
  hilang dulu dengan readelf, jangan menebak).
- `overlay/<NamaOverlay>/<NamaOverlay>.apk` — RRO untuk panel Advan
  (cutout 1080×2460 dsb.), dibangun lokal dengan aapt2+apksigner.

Jangan menaruh file hasil extract firmware mentah di sini kecuali memang
ingin mengship ulang file itu apa adanya; file besar lebih baik tetap di
direktori `images/` masing-masing recipe (di luar git).
