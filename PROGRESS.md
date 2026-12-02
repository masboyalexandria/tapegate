# PROGRESS — OKX Web3 Developer Challenge / X Layer TapeOut Accelerate

## Current status (updated 2 Dec 2026)

**SUBMITTED 28 Nov 2026** via the official submission form (confirmation
received). Deadline: 7 Dec 2026, 23:59 UTC. Demo video:
https://youtu.be/9qVzP7ejQrs

- M2 testnet anchor DONE 28 Nov: `TapeGateAnchor` live on X Layer testnet
  (chain 1952) at `0x1F0a5b061A9efFF3d27bCEfCe16E5F890b73f6A9`, deploy tx
  `0xe34403cb1c4635a34338b6edbdee5e4ecce942c59e7b4bea5e9e729acaedc1cd`;
  attestation #0 tx
  `0x3b9eaab162fa8bb29ac0590344cae862189176abf9b5e4e2d57eb289b4f7d758`
  (`release = true`); `attestationCount() = 1` (re-verified via RPC 2 Dec 2026).
- Circuit: 7 NAND gates, exhaustive 16/16 tests pass.
- **M3 mainnet tape-out DONE 2 Dec 2026 ~22:41 WITA (Rute A):** circuit **6**
  on processor `0x10af08dc3a03076d6e58054392c357ba22873c24`, mainnet anchor
  `0x2424639753f73b56781127522cf8b61f0905d03c`, tape-out tx
  `0xd524a2f3d37ae71d21d02ada7896ab556f511160af01babcd0f599324612c184`;
  eval 16/16 verified independently; total 0.002048145480907274 OKB, leftover
  0.022192834519071726 OKB returned to the builder wallet (ops wallet = 0).
  Details: §6c below + `docs/DEPLOYMENT.md`.
- The build log below is the original 18 Nov 2026 record, kept for history;
  statements like "not yet submitted" in it predate the 28 Nov submission.

---

Terakhir diperbarui: **18 Nov 2026, ~04:15 WITA** (cek halaman resmi: crawl 17 Nov 2026 20:06 UTC)
Pemilik: Mas · Builder: masboyalexandria (solo) · Wallet koleksi (publik): `0xdcd738BCe2c3047D723527B98455AB731E5B7CA7`

**Batasan yang dipatuhi sejauh ini:** tanpa KYC apa pun · tanpa belanja uang ·
tanpa top-up gas dari kantong siapa pun · **belum submit apa pun** · tidak ada
kredensial yang dicetak/disimpan di repo ini.

---

## 1. Status pendaftaran

**BELUM TERDAFTAR — dan memang tidak ada pendaftaran terpisah yang bisa dilakukan saat ini.**

- Halaman resmi hanya mengenal satu gerbang masuk: **formulir submisi**
  ("Submit through the submission form before December 7, 2026, at 23:59 UTC").
  Tidak ditemukan portal registrasi builder, tombol "register", atau kewajiban
  membuat akun OKX di halaman resmi.
- Sumber sekunder yang merangkum halaman resmi (OpenGrants, Hack123) menyebut
  formulir itu adalah **Google Form** yang ditautkan dari halaman Build X.
- **GERBANG (untuk parent agent):** URL persis formulir tidak bisa diekstrak
  dari teks halaman yang ter-fetch (tautan ter-strip), dan Google Form butuh
  browser interaktif (+ kemungkinan login Google). Subagen ini tidak bisa
  mengoperasikan browser live. **Parent agent perlu:** buka
  https://web3.okx.com/xlayer/build-x-series di browser live, klik tautan
  submission form, catat semua field-nya — **jangan submit** (submisi final
  hanya setelah laporan + persetujuan).
- Karena submisi = pendaftaran, "mendaftar" sekarang sama artinya dengan
  mensubmit proyek yang belum jadi. Keputusan yang diambil: **bangun dulu,
  submit sekali di akhir (Milestone 5, setelah persetujuan).**

## 2. Konfirmasi KYC: TIDAK ADA KYC DI MUKA

Diverifikasi dari syarat resmi di halaman event (Terms §3 dan §8):

- §3 Eligibility: peserta ≥18 tahun / usia mayoritas; *Restricted Persons*
  menurut X Layer Terms of Service tidak eligible; **"The Organizer may verify
  eligibility and require winners to complete identity checks"** — pemeriksaan
  identitas hanya untuk **pemenang**.
- §8 Compliance checks: penyelenggara **dapat** meminta informasi verifikasi
  dan menahan pembayaran bila diwajibkan hukum / syarat tidak terpenuhi.
- Tidak ada syarat akun OKX terverifikasi, tidak ada KYC saat daftar/submit
  yang tertulis di halaman resmi. Ini cocok dengan persetujuan Mas:
  **verifikasi identitas hanya bila menang** — dan langkah itu tetap tangan Mas sendiri.

Syarat lain yang relevan:

- §6: hadiah dibayar **bertahap berbasis milestone** setelah event + verifikasi
  eligibility, jadwal disepakati per tim. Bukan pembayaran sekaligus.
- §7: pemenang wajib menyediakan **self-custodial wallet** milik sendiri dan
  mengonfirmasi alamat + jaringan penerima. (Wallet koleksi Mas memenuhi ini.)
- §10: plagiarisme / **fungsi atau data yang difabrikasi** = diskualifikasi.
  → Jangan pernah mengklaim circuit ID mainnet yang belum benar-benar ada.
- §11: pajak & semua biaya partisipasi (termasuk Demo Day offline untuk
  shortlist) ditanggung peserta.
- FAQ resmi: boleh pakai processor/circuit/tool TapeOut yang sudah ada
  (tidak wajib bikin processor sendiri); komputasi/interface boleh di luar
  circuit; proyek belum berpenghasilan boleh ikut; proyek lama boleh ikut
  asal ada pengembangan baru substansial selama event.

## 3. Ringkasan aturan + tautan resmi

- **Event:** X Layer TapeOut Accelerate (seri Build X), online; tim shortlist
  menghadiri **Demo Day offline**. Solo/individu boleh, tim juga boleh.
- **Pool:** 100.000 USDT — Juara 1: 20.000 (1) · Juara 2: 10.000 ×5 ·
  Juara 3: 6.000 ×5. Pool bisa bertambah dari founder/tim/komunitas TapeOut.
- **Deadline submisi:** **7 Des 2026, 23:59 UTC** — halaman resmi menandainya
  **"provisional"**, tanggal final dikonfirmasi di halaman event.
- **Syarat proyek:** membangun di ekosistem TapeOut dan (pakai circuit /
  kontrak / data on-chain TapeOut di X Layer) **atau** berjalan di X Layer
  DeWEB. Deskripsi wajib menjelaskan: produk, target pengguna + cara
  menjangkaunya, model pendapatan, alasan pengguna membayar & bertahan.
  Proyek circuit wajib menyertakan **alamat kontrak processor + circuit ID**;
  website/app/tool wajib menyertakan link akses + penjelasan fitur TapeOut
  yang dipakai.
- **Kriteria judging:** (1) User Value & Commercial Potential ·
  (2) Innovation · (3) Ecosystem Integration (DeWEB, FabX, TapeCode, TapeKit,
  TapeSend — tidak ada yang wajib spesifik) · (4) Product Readiness & UX ·
  (5) Demo Video ≤3 menit (masalah, demo fitur inti, target user + model
  bisnis, cara pakai TapeOut).
- **Dukungan teknis resmi:** channel Telegram event (tautan di halaman resmi).
- Tautan:
  - Resmi: https://web3.okx.com/xlayer/build-x-series
  - TapeOut: https://tapeout.net/ · TapeKit: https://tapekit.org/ ·
    GitHub: https://github.com/TapeOutProtocol/TapeKit (SPEC tape:// v0.2)
  - X Layer: mainnet chain 196, RPC `https://rpc.xlayer.tech`, gas OKB ·
    testnet chain 1952, RPC `https://testrpc.xlayer.tech`, faucet resmi
    0,2 OKB/hari: https://web3.okx.com/xlayer/faucet/xlayerfaucet

## 4. Apa itu TapeOut (hasil riset docs)

- Protokol "pabrik chip on-chain" (oleh Blonskr, sejak Agu 2026; awalnya BNB
  Chain, kini juga X Layer & Base): logika digital dibangun dari **NAND**
  (hitung) + **LATCH** (ingat/state).
- **Processor** = kontrak "pabrik/toko" tersendiri (koleksi circuit ERC-721);
  di dalamnya transistor dijual sebagai ERC-1155. Membuka processor di
  X Layer berharga flat **0,0066 OKB**. Merakit transistor sesuai netlist lalu
  **tape-out** menghasilkan **circuit NFT** bernomor (mis. `3.2.245`) dengan
  **Container** (akun ERC-6551) yang bisa memegang aset + website on-chain.
- Circuit bisa **dijalankan/dicek read-only secara gratis** oleh siapa pun —
  ini fondasi ide proyek di bawah.
- Alur bikin circuit kecil (docs komunitas 21 NAND): tulis logika (boleh
  Verilog → sintesis Yosys → netlist NAND-only) → pilih processor → beli
  transistor sejumlah gate → tape-out dalam 1 transaksi → circuit dapat nomor
  + container. Contoh nyata: circuit 3.829 gate di X Layer, fee tape-out
  0,0013 OKB; harga transistor median di X Layer ≈0,00066 OKB/gate.
- Ekosistem: **TapeKit** (kernel browser untuk website on-chain `tape://`,
  file disimpan di SiteRegistry milik container), **DeWEB** (website on-chain
  tanpa server/DNS), **TapeCode** (tool AI pembuat app/circuit), **TapeSend**
  (lapisan pesan DeWEB), **FabX** (miner komunitas di X Layer), PoD/BEM
  (ekonomi mining berpusat di BNB Chain — **bukan** sumber nilai di X Layer).
- **Factory TapeOut di X Layer mainnet:** `0x1f09daefa827f02cbb40967cc91b259763760761`
  (RPC alternatif resmi TapeOut: `https://tapeout.net/rpc-xlayer`).
- **Verifikasi live oleh agen (18 Nov 2026, read-only, tanpa gas):**
  `scripts/read_factory.py` membaca factory di block **76.177.083** →
  **426 processor** (konsisten dengan snapshot publik tapeout.work: 426
  processor · 11.885 circuit di X Layer).

## 5. Rencana proyek: TapeGate

**Satu kalimat:** gerbang pelepasan escrow P2P/freelance yang logikanya berupa
circuit TapeOut mungil di X Layer sehingga siapa pun bisa menjalankan ulang
dan memverifikasi keputusan "lepas / jangan lepas" secara gratis.

- **Masalah:** pelepasan dana escrow diputuskan logika platform yang opak /
  kepercayaan pada satu pihak; sengketa diselesaikan dengan screenshot.
- **Aturan circuit (7 gate NAND, `circuits/`):**
  `release = delivery_confirmed AND deadline_passed AND NOT dispute_open AND amount_within_limit`
- **Arsitektur:**
  1. `circuits/` — sumber Verilog + sintesis NAND murni Python + simulator;
     **uji exhaustif 16/16 kombinasi input LULUS** (Python & JS).
  2. `app/` — web statis tanpa build step: membaca data TapeOut live dari
     factory X Layer + simulator gate yang identik dengan circuit; setelah
     tape-out, app juga mengeksekusi circuit on-chain dan membandingkan hasil.
     Siap di-host sebagai DeWEB (file statis kecil).
  3. `contracts/TapeGateAnchor.sol` — log atestasi di X Layer: mencatat
     referensi circuit kanonis + hash tiap verifikasi. **Sengaja tidak
     memegang dana di v1** (escrow pemegang dana = pasca-hackathon, wajib audit).
- **Kelayakan submisi berlapis:** (a) hari ini juga sudah memakai **data
  on-chain TapeOut di X Layer** (jalur yang diakui aturan); (b) circuit sendiri
  menambah bobot Ecosystem Integration + Innovation; (c) hosting DeWEB =
  stretch goal. Interface/komputasi di luar circuit diizinkan eksplisit oleh FAQ.
- **Model pendapatan (wajib di deskripsi):** verifikasi selalu gratis;
  Pro = atestasi ter-anchor per deal (~0,5 USDT) + API untuk marketplace.
- **Target user:** trader P2P, freelancer & kliennya, marketplace/OTC desk
  kecil di X Layer; jangkauan via repo open-source + komunitas Telegram resmi.

Detail submisi: `docs/SUBMISSION_DRAFT.md` · Naskah video: `docs/DEMO_SCRIPT.md`.

## 6. Yang sudah dibangun (18 Nov 2026)

Di `~/workspace/okx-xlayer/`:

- [x] `circuits/release_gate.v` + `netlist.py` (sintesis NAND + simulator) +
      `test_release_gate.py` — **semua tes lulus, exhaustif 16/16**
- [x] `circuits/release_gate.netlist.json` (netlist 7 gate, hasil ekspor terverifikasi)
- [x] `contracts/TapeGateAnchor.sol` (kerangka, belum dikompilasi/dideploy)
- [x] `app/` (index.html + app.js + style.css) — pembaca factory live + simulator;
      simulator JS terverifikasi exhaustif 16/16
- [x] `scripts/read_factory.py` — **dijalankan live: 426 processor terbaca**
- [x] `README.md`, `docs/SUBMISSION_DRAFT.md`, `docs/DEMO_SCRIPT.md`, file ini
- [x] Uang dibelanjakan: **0** · Gas dipakai: **0** (semua bacaan read-only)

## 6b. Update 28 Nov 2026 — Milestone 2 (deploy testnet)

- [x] `foundry.toml` + `forge build` — `TapeGateAnchor` terkompilasi bersih
      (solc 0.8.24; hanya lint warnings); artefak `out/TapeGateAnchor.sol/`
- [x] `scripts/deploy-testnet.sh` — deploy + verifikasi on-chain otomatis
      (tolak chain selain 1952, cek alamat deployer, cek saldo, tulis record
      ke `docs/DEPLOYMENT.md`); dry run penuh di Anvil **LULUS**
      (deploy + `attest()` + read-back; 2 bug script ditemukan & diperbaiki:
      `forge create` butuh `--broadcast`, `--constructor-args` harus terakhir)
- [x] `app/app.js` + `app/index.html` — seksi anchor testnet: baca
      `owner()`/`tapeoutFactory()`/`attestationCount()` live dari anchor
      (placeholder alamat nol sampai deploy nyata; UI jujur "not deployed yet");
      simulator JS diverifikasi ulang exhaustif 16/16
- [x] `docs/DEPLOYMENT.md` — status, bukti API faucet, langkah browser persis
- [x] **M2 DONE 28 Nov ~16:56:** faucet claim 0.2 OKB via browser captcha,
      deploy script ran clean — anchor
      `0x1F0a5b061A9efFF3d27bCEfCe16E5F890b73f6A9`, tx
      `0xe34403cb1c4635a34338b6edbdee5e4ecce942c59e7b4bea5e9e729acaedc1cd`
      (block 47397343), owner + tapeoutFactory verified on-chain,
      `ANCHOR_TESTNET` filled in `app/app.js`, verifier wired live.
      Deploy cost ~0.000008 OKB. **Attestation #0 recorded 28 Nov ~17:07
      WITA: tx `0x3b9eaab162fa8bb29ac0590344cae862189176abf9b5e4e2d57eb289b4f7d758`
      (block 47397381), attestationCount now 1, read back via
      `attestations(0)` (release=true).** Record appended in `docs/DEPLOYMENT.md`.
- [x] Uang dibelanjakan: **0** · Gas dipakai: **0** (dry run lokal saja)

## 6c. Update 2 Des 2026 — Milestone 3 (tape-out mainnet, Rute A)

- [x] Preview fork mainnet (`docs/M3-PREVIEW.md`): encoding TAP-02 terbukti
      terhadap netlist on-chain ViperX + evaluator referensi (65.536 input);
      kedua rute dieksekusi penuh di fork; Rute A total 0,002048 OKB.
- [x] Mas menyetujui Rute A 2 Des 22:26 WITA dan mendanai wallet operasional
      0,02424182 OKB di X Layer mainnet (chain 196).
- [x] Eksekusi `scripts/tapeout-mainnet.sh --route A` (run pertama berhenti
      sebelum transaksi apa pun terkirim karena format output `cast` baru
      menganotasi angka `[1e13]` — terverifikasi nonce 0/saldo utuh, parser
      diperbaiki, lalu dijalankan ulang): mint tx
      `0x699f49eb6e050bb62d9b4cb5137b3de488f67c50cf15b0af1c6f29094ce170f9`,
      tapeout tx `0xd524a2f3d37ae71d21d02ada7896ab556f511160af01babcd0f599324612c184`
      → **circuit ID 6** di processor `0x10af08dc3a03076d6e58054392c357ba22873c24`,
      anchor `0x2424639753f73b56781127522cf8b61f0905d03c` (deploy
      `0xa8fa3d1a106fc63b356354c22461ea54abca66bd9cb6cdbcf2cccaecc81bf73f`,
      setCircuit `0x028aa7409564d01ca44c6f3524bd2d0340413d5d7b3e3e460fa523c4f692f034`,
      attest `0x26ae3fd05fe5fc05f2dfc9ab6ad9eb09290d6b86add7ad9e5149bd4ddc20acb1`).
- [x] Verifikasi independen via JSON-RPC: `ownerOf(6)` = wallet operasional,
      `circuitInfo(6) = (4, 1, 0, 7)`, netlist identik, **eval 16/16** (release
      hanya word 11), anchor owner/factory/processor/circuitId/circuitSet/
      attestationCount=1 semua benar.
- [x] Biaya tape-out persis **0,002048145480907274 OKB** (di bawah cap
      0,0021); sisa **0,022192834519071726 OKB** dikembalikan ke wallet utama
      Mas (tx `0x53c49e0f364e99b67092cf9fbc4859bf3a36891f1204f4e99b97df86303f7e21`
      + sweep `0xb3b0297d05e9b80b7e5a6c14bfc2cae45ad4799f3930721819fc0914867a45e6`);
      wallet operasional berakhir tepat 0.
- [x] Bukti publik diperbarui: README (processor + circuit ID + anchor +
      tautan OKLink + hasil eval + perintah verifikasi RPC), `docs/DEPLOYMENT.md`
      (tabel tx + rekonsiliasi biaya), verifier `app/` membaca anchor + circuit
      mainnet dan membandingkan eval on-chain 16/16 dengan simulator secara
      live (teruji di Node terhadap RPC mainnet).

## 7. Milestone menuju 7 Des 2026

| # | Kapan | Isi | Gerbang |
|---|-------|-----|---------|
| M1 | 18–22 Nov | Scaffold + circuit + simulator + app baca-live | ✅ selesai 18 Nov (inti) |
| M2 | 23–29 Nov | Kompilasi `TapeGateAnchor`, deploy ke **X Layer testnet (1952)** pakai OKB faucet gratis; uji end-to-end | **✅ DONE 28 Nov ~16:56: anchor `0x1F0a5b061A9efFF3d27bCEfCe16E5F890b73f6A9`, tx `0xe34403cb…dc1cd` (block 47397343); owner + factory verified on-chain; verifier wired live.** |
| M3 | 30 Nov–3 Des | **Tape-out circuit di mainnet** pada processor yang sudah ada → dapat processor address + circuit ID untuk submisi | **✅ DONE 2 Des 2026 ~22:41 WITA (Rute A, disetujui Mas 22:26 setelah preview fork): processor `0x10af08dc3a03076d6e58054392c357ba22873c24`, circuit ID 6, anchor mainnet `0x2424639753f73b56781127522cf8b61f0905d03c`, tapeout tx `0xd524a2f3d37ae71d21d02ada7896ab556f511160af01babcd0f599324612c184`; eval 16/16 terverifikasi independen; total 0,002048145480907274 OKB; sisa 0,022192834519071726 OKB dikembalikan ke wallet utama Mas, wallet operasional berakhir 0. Detail: `docs/DEPLOYMENT.md` + `docs/M3-PREVIEW.md`.** |
| M4 | 4–6 Des | Rekam demo ≤3 menit, buat repo GitHub publik (masboyalexandria), finalisasi teks submisi | **✅ DONE 28 Nov ~17:33: repo publik https://github.com/masboyalexandria/tapegate (commit 3fe51b7), video silent 2:16 https://youtu.be/9qVzP7ejQrs (unlisted, verified live), logo 256×256 `tapegate-logo-256.png`, form resmi ditemukan https://forms.gle/EoDNbxQ65dev1wFd9 (13 fields, terpetakan di docs/FORM_MAPPING.md). Tersisa: nama lengkap Mas + persetujuan teks final.** |
| M5 | 7 Des ≤23:59 UTC | Submit via formulir resmi | **✅ SUBMITTED 28 Nov ~17:40 WITA: Google Form "OKX X Layer TapeOut Accelerate: Tapeout Registration" (https://forms.gle/EoDNbxQ65dev1wFd9) — confirmation "Jawaban Anda telah direkam." (formResponse URL on file). Full Name: Reisya Nur Huda. No mainnet circuit/processor claimed.** ⚠️ Deadline konflik: halaman OKX bilang 8 Des, form bilang 7 Des 23:59 UTC — sudah submit jauh sebelum keduanya. |

Jalur cadangan bila M3 tidak disetujui: tetap submit berbasis "developer tool
yang memakai data on-chain TapeOut di X Layer + circuit terdesain/teruji +
anchor testnet", dengan deskripsi jujur (lihat catatan kejujuran di
`docs/SUBMISSION_DRAFT.md`). Peluang menang lebih kecil, biaya tetap 0.

## 8. Gerbang & risiko yang ditemukan

1. **Formulir submisi (Google Form)** — ✅ ditemukan + terpetakan 28 Nov 17:33: https://forms.gle/EoDNbxQ65dev1wFd9, 13 fields di `docs/FORM_MAPPING.md`. Satu isian belum ada: nama lengkap Mas.
2. **M3 butuh OKB mainnet sungguhan** (kecil, tapi uang nyata) + tanda tangan
   wallet operasional. Sesuai aturan Mas: preview dulu, tunggu konfirmasi.
   **Tidak ada top-up yang dilakukan dalam tugas ini.**
3. **Demo Day offline** untuk shortlist — lokasi/biaya belum diumumkan;
   biaya ditanggung peserta (§11). Keputusan menghadiri = keputusan Mas nanti.
4. **Hadiah bertahap berbasis milestone** (§6) — menang ≠ cair sekaligus;
   jadwal dinegosiasikan per tim pasca-menang, setelah verifikasi eligibility.
5. **Deadline "provisional"** — pantau halaman resmi berkala; tanggal bisa berubah.
6. **Restricted Persons (X Layer ToS)** — eligibility geografis belum dinilai
   untuk Mas; bila shortlist/menang, ini bagian dari verifikasi pemenang.
7. TapeOut masih tahap upgradeable (belum "sealed") menurut disclosure resmi —
   risiko protokol pihak ketiga (§4 syarat event menaruh risiko ini ke peserta).
