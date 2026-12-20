# Port One UI 9 (SM-A155F) ke Advan X1 — pakai tgzx + GitHub Actions

Dokumen ini pasangan dari branch `oneui9-advan-x1`. Isi branch:

- `.github/workflows/build-oneui9.yml` — workflow Actions (probe + debug + release)
- `sources/a155f_oneui9/` — recipe sumber: Galaxy A15 SM-A155F, One UI 9/Android 17
- `base_devices/sdk37/advan_x1/` — recipe device: Advan X1 (Android 17 = SDK 37)
- `common/sdk37/` — perbaikan bersama untuk semua port Android 17

Keduanya sama-sama MT6789/Helio G99 + Mali-G57 MC2 + UFS 2.2, jadi vendor
(HAL, kernel module) tetap dari Advan X1; dari Samsung hanya diambil
`system`, `system_ext`, `product`.

## 1. Push branch ini ke fork kamu

Workflow `workflow_dispatch` hanya muncul di tab Actions bila filenya ada
di branch default repo. Jadi salah satu:

1. Push branch `oneui9-advan-x1` ke `zentrust1/tgzxPortKit_Public_Resources`,
   lalu merge ke `cli-release` (branch default), atau
2. Settings → Branches → jadikan `oneui9-advan-x1` sebagai default.

Workflow akan checkout repo `zentrust1/tgzxPortKit-CLI` (branch `main`)
sendiri untuk membangun binary `tgzx` — tidak perlu push apa-apa ke sana.

## 2. Siapkan dua link firmware (secret)

Settings → Secrets and variables → Actions:

| Secret | Isi |
|---|---|
| `SOURCE_FIRMWARE_URL` | link unduh firmware SM-A155F One UI 9: paket `.zip` utuh atau `AP_*.tar.md5`-nya saja. CSC XID bila build One UI 9 untuk region itu sudah keluar. |
| `DEVICE_FIRMWARE_URL` | link unduh firmware stock Advan X1 yang sama build-nya dengan HP kamu. |
| `TBP_KEY_B64` | opsional, hanya bila config device diganti ke format `tbp`. |

Catatan jujur: samfw/SamMobile memblokir bot (Cloudflare). Link yang lolos
di Actions biasanya mirror langsung tanpa login (Hugging Face, server
file langsung, dll). Simpan firmware di mirror seperti itu dulu, lalu isi
link-nya. Ukuran firmware utuh Samsung biasanya 6–8 GB — unduhan di runner
bisa belasan menit sendiri.

Firmware tidak pernah masuk git: workflow menyimpannya sebagai
`sources/a155f_oneui9/images/firmware.zip` dan
`base_devices/sdk37/advan_x1/images/super.img` di runner.

## 3. Run pertama: probe (jangan langsung build)

Actions → *Port One UI 9 SM-A155F ke Advan X1* → Run workflow →
`probe_only = true`.

Probe mengunduh firmware Samsung, men-decompress `super.img` dari AP,
lalu menulis ke ringkasan run + artifact `probe-*`:

- daftar partisi super A155F dan ukurannya,
- root image `system_a` (ada folder `system/`? → SAR, cocok dengan config),
- `ro.build.version.sdk` (harus **37** untuk One UI 9/Android 17).

Bila SDK ternyata bukan 37, recipe device harus dipindah ke
`base_devices/sdk37/` → folder `sdk<N>` yang benar (rename), dan sesuaikan
input build. Bila layout system bukan SAR, ubah `SOURCE_SYSTEM_AS_ROOT`
di `sources/a155f_oneui9/config` menjadi `false`.

## 4. Build debug pertama

Run workflow lagi dengan `probe_only = false`, `build_type = debug`.

Hasil di Artifacts: `super.img` + image per partisi + `BUILD_INFO.txt` +
`FLASHING.txt`. Flash dari fastboot (bootloader terbuka, backup dulu!):

```bash
fastboot flash super super.img
fastboot reboot
```

Build pertama port hampir selalu belum boot — itu normal dan memang alur
kerjanya tgzx: flash → ambil log → perbaiki script → build ulang.
`adb logcat`/`dmesg` yang dicari, urut prioritas:

1. `servicemanager: ... not found` / VINTF — HAL yang diharapkan Samsung
   tidak ada di vendor MTK. Tangani di `vendor.advan_x1.sh` (template
   ganti-HAL ada di komentarnya; sample asli di
   `sources/sample_a0_device/vendor.sample_device.sh` blok 1/2/4).
2. `unknown type` di sepolicy / build gagal di tahap SELinux — jenis
   policy Android 17 yang tidak dikenal vendor Android 14. Hapus barisnya
   lewat script sumber (pola di `system.sh` TODO 3b / `system_ext.sh`).
3. Crash `system_server` beruntun di satu service Samsung (telephony,
   kamera, fingerprint, Knox) — patch jar per
   `common/patches/example_jar_patch/patch.sh`, aktifkan flag
   `samsung_jar_patch` bila sudah ditulis (script sengaja gagal bila flag
   itu diaktifkan sebelum patch ada).
4. Layar nyala tapi sentuh/kamera/audio mati — masalah config vendor/
   overlay: kamera Samsung biasanya butuh app kamera target; ambil dari
   partition stock target lewat script device (`$targetDir/...`), jangan
   menebak nama app-nya dari ingatan.

Log kegagalan build (bukan boot) otomatis terupload sebagai artifact
`build-logs-*` (`work/logs/` berisi hasil cek SELinux bila gagal di situ).

## 5. Build release

Bila debug sudah boot: run lagi dengan `build_type = release`. Output-nya
zip `*_release_ota.zip` flashable dari custom recovery (dynamic-zip,
format data `br` — tanpa kunci, langsung bisa di-flash; updater memeriksa
model `6781`/`ADVAN_X1`).

Zip ini hanya menulis partisi super ke slot aktif; boot/dtbo HP tidak
disentuh. Jangan pernah menambahkan boot.img Samsung ke zip.

## 6. Soal disk GitHub Actions — batasan yang disadari

Runner standar `ubuntu-latest` = 4 CPU, RAM 16 GB, SSD **14 GB** (docs
resmi GitHub), sedangkan build tgzx README sendiri bilang butuh disk
besar. Workflow ini memakai diet berikut supaya muat di runner standar:

- `free-disk-space` membuang tool bawaan runner di awal,
- cargo di-cache, tools java di-fetch sekali,
- firmware hanya disimpan satu copy per sisi (sebagai file di `images/`),
  hasil extract tgzx di-cache di `work/inputs`,
- workspace build dihapus tgzx setelah sukses (tanpa `--keep-work`),
- output hanya `super.img` sparse / zip, bukan keduanya sekaligus
  (debug menghasilkan super; release tetap menghasilkan image dulu lalu
  zip — bila disk habis di tengah release, itu batasnya).

Bila run pertama gagal `No space left on device`, jangan dipaksa dengan
trik lain: pindahkan build ke self-hosted runner (PC/VPS dengan disk
≥80 GB) — cukup ganti `runs-on: ubuntu-latest` menjadi label runner kamu.
Minutes di repo publik gratis/tidak terbatas, tapi timeout job tetap
maksimum 6 jam per run.

## 7. Verifikasi nilai Advan X1 di HP kamu (sekali, sebelum percaya config)

```bash
adb shell getprop ro.product.model                 # harus 6781
adb shell getprop ro.vendor.build.version.sdk     # stock: 34
adb shell ls /dev/block/by-name                   # daftar partisi nyata
adb shell 'cat /sys/class/block/$(basename $(readlink /dev/block/by-name/super))/size'
# hasil di atas (sektor 512B) x 512 harus = 9654231040 (DEVICE_SUPER_SIZE)
adb shell getprop ro.sf.lcd_density               # harus 480
```

Nilai-nilai itu sudah ditulis di `base_devices/sdk37/advan_x1/config`
dari device tree `android_device_advan_X1` (BoardConfig.mk). Bila di HP
berbeda, HP yang menang — ubah config-nya.

## 8. Yang sengaja belum dikerjakan di skeleton ini

Recipe ini kerangka yang bisa di-build, bukan port yang sudah terbukti
boot. Berikut pekerjaan iterasi boot pertama, semuanya
ditandai TODO di script masing-masing:

- patch services.jar/framework.jar Samsung untuk hardware non-Samsung,
- keputusan per-HAL (ganti dengan binary Samsung vs patch framework
  supaya tidak menuntut HAL itu),
- app kamera/fingerprint/telephony pengganti dari stock Advan,
- overlay RRO untuk panel 1080×2460 + refresh 120Hz,
- policy sepolicy hasil perang dengan secilc/logcat versi Android 14←17.

Port ColorOS 17 yang sedang kamu pakai adalah buatan orang lain dan tidak
membawa recipe ini — jadi tidak ada jalan pintas dari sana; yang bisa
dibawa hanyalah bukti bahwa Advan X1 bisa booting system Android yang
jauh lebih baru dari vendor stock-nya.
