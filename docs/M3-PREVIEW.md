# M3 — Pratinjau Eksekusi Tape-Out Mainnet TapeGate

Disusun 2 Des 2026 malam WITA. **Semua angka di bawah hasil simulasi nyata** di fork
X Layer mainnet (anvil, fork block 77.451.705) dengan wallet operasional
`0x723C179BF1359e484ACf6E624837673cBa37F247` didanai tepat 0,02 OKB. Tidak ada
transaksi mainnet yang dikirim dan tidak ada OKB yang dikeluarkan untuk pratinjau ini.

## Ringkasan untuk Mas

Ada dua rute. **Rekomendasi: Rute A** — hasil on-chain-nya sama kuatnya untuk lomba
(circuit TapeOut asli + alamat processor + circuit ID + NFT milik kita + bisa di-eval
siapa pun), biayanya ±10× lebih murah, dan seluruhnya di dalam persetujuan 0,02 OKB
yang sudah Mas berikan.

| | Rute A — processor yang sudah ada | Rute B — buka processor "TapeGate" sendiri |
|---|---|---|
| Total biaya | **0,002048 OKB ≈ Rp3.300** | 0,001338 OKB + beli BNB/BEM ≈ **Rp38.000** |
| Yang Mas kirim | 0,02 OKB ke wallet operasional | 0,02 OKB + ±0,004 BNB (jaringan BSC) |
| Sisa kembali ke Mas | **±0,01795 OKB** | ±0,01866 OKB + sisa BNB receh |
| Circuit ID hasil | ID berikutnya di processor "Tapeout" (simulasi: 6) | 1 (di processor kita sendiri) |
| Persetujuan tambahan | tidak ada | pembelian BNB + BEM (di luar persetujuan 0,02 OKB) |
| Waktu | ±5 transaksi, beberapa menit | + beli BNB, swap BEM, bridge LayerZero (±menit–puluhan menit) |

Kenapa Rute B lebih mahal: factory TapeOut di X Layer sudah di-upgrade — membuka
processor sekarang tidak lagi dibayar OKB, melainkan menarik token **BEM**
(`deployFee()` = 0,10 BEM) dan mint transistor di processor baru juga dibayar BEM
(`protocolFee()` = 0,01 BEM). BEM hanya likuid di BNB Chain (PancakeSwap, ±$8,5/BEM),
jadi harus beli BNB → swap BEM → bridge LayerZero ke X Layer. Rute A memakai processor
lama (pra-upgrade) yang mint-nya masih dibayar OKB, jadi tidak butuh BEM sama sekali.

## Bukti simulasi (sudah dijalankan, bukan perkiraan)

1. **Encoding netlist terbukti.** Format TAP-02 (spesifikasi resmi TapeOutProtocol):
   record NAND = opcode `0x00` + 2 indeks sinyal u24 big-endian (7 byte); sinyal
   0/1 = konstanta, 2..5 = input kita, lalu satu sinyal per gate; output = sinyal
   terakhir. Netlist TapeGate (49 byte):
   `0x00000004000004000000020000030000000700000700000006000005000000090000090000000800000a0000000b00000b`
   (tersimpan di `circuits/release_gate.tapeout.json`).
   Pembuktian: netlist circuit 1 milik ViperX yang dibaca dari mainnet
   (`netlist(1)` di processor `0xb57b56034e2dc25161e2512CfC40b24EA3bee1Fb`)
   identik byte-per-byte dengan file repo mereka; evaluator referensi TAP-02
   mereproduksi fungsi circuit itu untuk **seluruh 65.536 input**; dan
   `processor.eval` on-chain cocok dengan evaluator pada titik-titik batas
   (0, 1, 1999, 2000, 2001, 65535).
2. **TapeGate lulus 16/16.** Evaluator referensi: `release=1` hanya pada input
   word 11 (`delivery=1, deadline=1, dispute=0, within=1`), 0 mismatch dari 16.
   Di fork mainnet, setelah tape-out sungguhan, `eval` untuk ke-16 input cocok
   semuanya — di kedua rute.
3. **Kedua rute dieksekusi penuh di fork** (mint → tapeout → deploy anchor →
   setCircuit → attest → verifikasi baca): semua status sukses, `ownerOf(circuit)`
   = wallet operasional, `circuitInfo` = (4, 1, 0, 7), netlist tersimpan identik,
   anchor terbaca benar (owner, factory, processor, circuitId, attestationCount=1).
4. **Semantik mint lama terukur persis:** `mint(0,7)` di processor Rute A menuntut
   nilai ≥ `mintPrice×7 + protocolFee` = 730.000.000.000.000 wei (uji 1 wei di
   bawahnya revert "insufficient").

## Rute A — transaksi berurutan (rekomendasi)

Processor: **"Tapeout"** `0x10af08dc3a03076d6e58054392c357ba22873c24`
(factory index 12; 5 circuit sudah ada; transistor tersedia 999.975;
`mintPrice` 0,00001 OKB/gate, `protocolFee` 0,00066 OKB — dibaca live 2 Des).

| # | Tujuan | Fungsi | Nilai (OKB) | Gas (terukur) | Biaya gas @0,02 gwei (OKB) |
|---|---|---|---|---|---|
| A1 | Transistors `0xE4D868fa888A4B7E2Ca61877C250d23Cd53A807c` | `mint(0, 7)` | 0,000730 | 86.399 | 0,00000173 |
| A2 | Processor `0x10af08dc…73c24` | `tapeout(netlist, 4, 1)` | 0,001300 | 238.807 | 0,00000478 |
| A3 | — (deploy) | `TapeGateAnchor(factory)` | 0 | 376.611 | 0,00000753 |
| A4 | Anchor hasil A3 | `setCircuit(processor, circuitId)` | 0 | 91.990 | 0,00000184 |
| A5 | Anchor hasil A3 | `attest(dealId, inputsHash, true)` | 0 | 113.467 | 0,00000227 |
| | **Total** | | **0,002030** | **907.274** | **0,00001815** |

**Total Rute A: 0,002048 OKB ≈ Rp3.300** (OKB Rp1,59–1,60 jt).
Dari 0,02 OKB yang Mas kirim, **±0,01795 OKB kembali** ke wallet utama Mas
`0xdcd738BCe2c3047D723527B98455AB731E5B7CA7` (skrip mengembalikan sisanya otomatis
setelah verifikasi; gas transaksi pengembalian ±0,0000004 OKB sudah diperhitungkan).

Catatan alamat hasil (dihitung dari nonce wallet operasional = 0 saat pratinjau):
anchor Rute A akan beralamat `0x2424639753F73b56781127522Cf8b61F0905d03c` bila tidak
ada transaksi mainnet lain dari wallet operasional sebelum eksekusi. Circuit ID:
`nextId` processor saat ini 5 → circuit kita ID **6** bila dieksekusi sekarang;
skrip membaca ID aktual dari hasil tapeout, tidak mengasumsikan angka.

## Rute B — transaksi berurutan (buka processor sendiri)

Parameter processor yang akan terukir publik selamanya (perlu persetujuan Mas):
nama `TapeGate`, simbol `TGATE`, story "TapeGate: verifiable escrow release gate.
A 7-NAND-gate circuit deciding P2P/freelance escrow release from 4 public inputs;
anyone can re-run it for free.", supplyCap 1000, mintPrice 0 (mint gratis untuk
orang lain, seperti pilihan ViperX).

Akuisisi BEM (quote live 2 Des 2026 via adapter LayerZero BSC
`0xa84b8d3893de6e9922f2b29be1e1b115845f5e72`, EID X Layer 30274):
kirim 0,110553 BEM dari BSC → tiba 0,11 BEM di X Layer; fee bridge 0,002265 BNB.
Harga BEM ±$8,5 (PancakeSwap V3 BSC, pool BEM/BSC-USD). BNB yang dibutuhkan:
swap ±0,00169 + fee bridge 0,002265 + gas BSC ±0,00002 ≈ **0,004 BNB (±Rp36.000)**.
Mas cukup mengirim ±0,004 BNB ke alamat wallet operasional di jaringan BSC;
swap + bridge dikerjakan Maya dari wallet operasional setelah pratinjau disetujui.

| # | Tujuan | Fungsi | Nilai | Gas (terukur) |
|---|---|---|---|---|
| B1 | BEM `0x60e62Efa9405d6873C5deaBD4E6CC91c25363952` | `approve(factory, 0,10 BEM)` | — | 46.393 |
| B2 | Factory `0x1f09daef…60761` | `createCPU("TapeGate","TGATE",story,1000,0)` | 0,10 BEM (ditarik) | 799.551 |
| B3 | BEM | `approve(transistors, 0,01 BEM)` | — | 46.393 |
| B4 | Transistors baru | `mint(0, 7)` | 0,01 BEM (ditarik) | 166.599 |
| B5 | Processor baru | `tapeout(netlist, 4, 1)` | 0,0013 OKB | 255.907 |
| B6 | — (deploy) | `TapeGateAnchor(factory)` | 0 | 376.611 |
| B7 | Anchor hasil B6 | `setCircuit(processor, 1)` | 0 | 91.990 |
| B8 | Anchor hasil B6 | `attest(dealId, inputsHash, true)` | 0 | 113.467 |
| | **Total** | | **0,11 BEM + 0,0013 OKB** | **1.896.911** |

**Total Rute B: 0,001338 OKB (±Rp2.130) + ±0,004 BNB (±Rp36.000) ≈ Rp38.000.**
Sisa OKB kembali ±0,01866; sisa BNB receh kembali. Anchor Rute B terprediksi
`0x224dF6cF21E0E80eEc6B07F050fAfB79eDcCD252` (nonce saat pratinjau).

## Cukupkah 0,02 OKB?

- **Rute A: sangat cukup** — kebutuhan 0,002048 OKB, anggaran 0,02 OKB ≈ 9,8× lipat.
  Bahkan bila gas price naik 10× lipat (0,2 gwei), total hanya ±0,00221 OKB.
- **Rute B: OKB cukup** (0,001338 dari 0,02), **tetapi butuh pembelian BNB/BEM
  terpisah ±Rp36.000** yang belum termasuk persetujuan Mas saat ini.

## Form Google — bisa diedit?

Form terkirim 28 Nov **tidak memiliki field alamat processor/circuit ID** (13 field:
nama, kewarganegaraan, nama proyek, logo, Telegram, X, email, jumlah tim, latar
belakang, elevator pitch, link GitHub, link video, website opsional). Tautan edit
jawaban tidak tersimpan di berkas kita, jadi jawaban dianggap **tidak bisa diedit**.
Itu tidak masalah: syarat resmi "circuit projects must submit the processor contract
address and circuit ID" dipenuhi lewat repo GitHub yang ditautkan di form. Setelah
eksekusi, Maya memperbarui: README repo (status mainnet + alamat processor + circuit
ID + tautan OKLink), `docs/DEPLOYMENT.md`, dan verifier app agar membaca circuit
mainnet. Mengirim form kedua tidak dilakukan (berisiko duplikasi).

## Risiko & ketidakpastian tersisa

1. **Circuit ID Rute A bisa bergeser** bila orang lain tape-out di processor yang
   sama sebelum kita. Skrip membaca ID aktual dari `nextId`/event dan memverifikasi
   `ownerOf` + netlist sebelum lanjut — tidak ada asumsi angka.
2. **Harga/fee bisa berubah** antara pratinjau dan eksekusi (`mintPrice`,
   `protocolFee`, `TAPEOUT_FEE`, `deployFee`). Skrip membaca ulang semuanya saat
   eksekusi dan **berhenti** bila total melebihi batas aman (Rute A: mint+fee
   > 0,004 OKB; Rute B: deployFee+protocolFee ≠ 0,11 BEM).
3. **Gas price** saat pratinjau 0,02 gwei (20.000.001 wei). Buffer anggaran
   menampung kenaikan besar; skrip memakai estimasi live ×1,5 per langkah.
4. **Rute B:** harga BEM & fee bridge dikutip ulang saat eksekusi; minimum
   penarikan BNB dari exchange bisa memaksa beli lebih dari 0,004 BNB (sisanya
   tetap milik Mas dan dikembalikan). Bridge LayerZero butuh waktu menit–puluhan
   menit; eksekusi menunggu BEM benar-benar tiba di X Layer.
5. **Processor Rute A milik pihak lain** — tapi circuit adalah NFT ERC-721 milik
   wallet operasional kita, `eval` bersifat publik dan tidak bisa dicabut pemilik
   processor. Supply transistor 999.975, jauh di atas kebutuhan 7.
6. Tape-out bersifat **irreversible** (transistor dibakar). Karena itu skrip
   memverifikasi encoding netlist dari file JSON proyek dan mencocokkannya dengan
   konstanta hex yang sudah terbukti 16/16 sebelum transaksi apa pun.

## Verifikasi pasca-eksekusi (dijalankan skrip, dilaporkan ke Mas)

1. `circuitInfo(id)` = (4, 1, 0, 7); `netlist(id)` identik byte-per-byte;
   `ownerOf(id)` = wallet operasional.
2. `eval(id, x)` untuk x = 0..15: release hanya di x=11 (16/16).
3. Anchor: `owner`, `tapeoutFactory`, `processor`, `circuitId`, `circuitSet=true`,
   `attestationCount=1`, `attestations(0)` terbaca persis (dealId
   `0x784fb737…c18b1`, inputsHash `0x2d69b745…55f68`, release=true).
4. Saldo akhir wallet operasional + transaksi pengembalian sisa ke wallet utama
   Mas, dengan tautan OKLink untuk setiap transaksi.
5. README + DEPLOYMENT.md diperbarui dan di-push; status "belum tape-out mainnet"
   diganti bukti mainnet.

## Yang dibutuhkan dari Mas

1. Pilih rute (rekomendasi: **Rute A**).
2. Kirim **0,02 OKB** ke wallet operasional `0x723C179BF1359e484ACf6E624837673cBa37F247`
   di jaringan **X Layer** (dari OKX Wallet). Untuk Rute B tambahkan ±0,004 BNB ke
   alamat yang sama di jaringan **BSC**, dan setujui teks nama/simbol/story processor.
3. Setelah dana tiba, Maya menjalankan `scripts/tapeout-mainnet.sh` dengan flag
   konfirmasi, memverifikasi semua langkah, mengembalikan sisa, dan melaporkan
   tautan buktinya. Tenggat lomba 7 Des 23:59 UTC — eksekusi sebaiknya jauh sebelum itu.
