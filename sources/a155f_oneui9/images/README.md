# Firmware sumber: Samsung SM-A155F One UI 9

Workflow GitHub Actions mengunduh firmware ke folder ini dengan nama tetap
`firmware.zip` (lihat `.github/workflows/build-oneui9.yml`). Isinya boleh:

- firmware.zip Samsung utuh (BL + AP + CP + CSC), atau
- hanya `AP_*.tar.md5` One UI 9 dari firmware yang sama.

AP tar berisi `super.img.lz4` (dan `vbmeta.img.lz4` dst) — tgzx men-decompress
lz4 dan mengambil partisi `system_a`, `product_a`, `system_ext_a`, `vendor_a`,
`odm_a` dst dari super-nya. File BL/CP tidak dibutuhkan untuk port ini.

Pilih CSC XID (Indonesia) bila build One UI 9-nya sudah rilis untuk region
itu; region lain juga bisa dipakai — CSC carrier Samsung tinggal dibuang
dari product/system_ext lewat exclude list bila perlu.

File di folder ini diabaikan git (termasuk `*.img`, `*.zip`, `*.tar.md5`).
Untuk build lokal manual: taruh file dengan nama persis `firmware.zip`
di sini, lalu `tgzx make a155f_oneui9 advan_x1 debug`.
