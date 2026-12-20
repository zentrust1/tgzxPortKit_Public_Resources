# Firmware target: stock Advan X1

Workflow GitHub Actions mengunduh firmware stock Advan X1 ke folder ini
dengan nama tetap `super.img` (lihat `.github/workflows/build-oneui9.yml`).
Bentuk yang diterima tgzx:

- super image stock (raw/sparse), atau
- zip/payload yang berisi super.img, atau
- zip berisi image per partisi: `system_a.img`, `vendor_a.img`,
  `vendor_dlkm_a.img`, `odm_dlkm_a.img`, `product_a.img`, `system_ext_a.img`.

Yang benar-benar wajib ada: `system_a` (root SAR-nya dipakai), `vendor_a`,
`vendor_dlkm_a`, `odm_dlkm_a` — sisanya hanya warning bila tidak ditemukan.

Sumber file: paket firmware stock Advan X1 yang persis sama dengan build
yang sedang di HP, atau dump partisi dari HP sendiri via custom recovery
(dump `super` lalu `tgzx utils lpunpack`). Vendor harus cocok dengan boot
image/kernel di HP; jangan pakai vendor dari build Android yang berbeda.

File di folder ini diabaikan git.
