# Qur'an Audio Source — Phase 0 Research (Stream B)

- **Project:** Quran Companion, spec v4.1 (owner-approved 23 December 2026)
- **Locked decisions in scope:** D-04 (one MP3 per ayah; first reciters
  Al-Husary and Al-Minshawi, murattal; candidate source everyayah.com; no
  app-use licence found; never bundle or re-host; written permission
  required before any public release; verify basmala handling per reciter;
  data-driven catalog), §26.1 (basmala heard once at surah start),
  §44 (audio catalog runbook), AU-01/AU-03/AU-05.
- **Access date for every source below:** 23 December 2026.
- **Method:** public pages and file headers (HEAD) plus a handful of small
  sample MP3s fetched to `/tmp/qc-phase0/audio/` for size/duration/hash
  inspection only. Nothing was committed, bundled, re-hosted, or sent to
  anyone. No permission letter was sent; §9 is a draft for the owner.
- **Status vocabulary:** `VERIFIED` = observed at the cited source on the
  access date. `UNVERIFIED` = secondary/inferred, needs confirmation.
  `BLOCKED` = cannot proceed without the owner or rights holder. (These
  are evidence marks for research claims; test/phase states use the
  spec's `PASS`/`FAIL`/`NOT_RUN`/`PENDING_HUMAN`/`BLOCKED`.)

## 0. Executive summary

| Question | Answer | Status |
|---|---|---|
| URL pattern | `https://everyayah.com/data/{folder}/{SSS}{AAA}.mp3` — surah and ayah each 3-digit zero-padded (`SSSAAA.mp3`). Index: `https://everyayah.com/data/recitations.js` (79 recitations; ayah counts sum to 6,236). | `VERIFIED` |
| Husary murattal folder | `Husary_128kbps` (also `Husary_64kbps`). The site labels it only "Husary", distinct from "Husary Mujawwad" and "Husary (Muallim)" — murattal identity is by elimination, not by an explicit label. | Folder `VERIFIED`; "murattal" label `UNVERIFIED` |
| Minshawi murattal folder | `Minshawy_Murattal_128kbps`, explicitly named murattal. (Low-bitrate `Menshawi_16kbps`/`Menshawi_32kbps` also exist; style unlabelled.) | `VERIFIED` |
| Basmala handling | **Different per reciter** (see §4): Husary has no per-surah basmala files — the basmala is inside each surah's first-ayah file (strong structural + duration evidence). Minshawi has a separate `SSS000.mp3` basmala file for every surah except 9 (113 files). Playlist logic must be per-reciter data, exactly as D-04 requires. | Structural facts `VERIFIED`; audio content not listened to — `UNVERIFIED` by ear, confirm in AU-03 device test |
| Total size (whole Qur'an, one reciter) | Husary 128 kbps ≈ **2.47 GB**; Husary 64 kbps ≈ **1.23 GB**; Minshawi murattal 128 kbps ≈ **1.67 GB** (server ZIP sizes; method/caveats §3). Never bundle; download per surah/juz on demand. | `VERIFIED` as ZIP sizes; exact current-folder totals `UNVERIFIED` (ZIPs dated 2023, some files newer) |
| HTTP Range / resume | **Yes.** `Accept-Ranges: bytes` on files and ZIPs; a ranged GET returned `206 Partial Content` with correct `Content-Range`. | `VERIFIED` |
| Checksums published? | Yes: `000_checksum.md5` per folder (Husary 128: 6,239 entries; Minshawi murattal: 6,349). Use MD5 to verify downloads, then store SHA-256 of the first verified copy per §44. | `VERIFIED` |
| Licence / permission | **No app-use licence found on the site.** The only licence text found covers the *timings files* (link-back required) and points to a licence URL that now returns 404. Recordings' rights holders are not named. **BLOCKED for public release** until written permission (D-04). | **BLOCKED** (public release) |
| Contact route | "Contact Us" links to `https://quran.zendesk.com/hc/en-us`. No email address is published on the pages checked. | `VERIFIED` |

## 1. Catalog and URL pattern

- Site: https://everyayah.com/ — navigation offers Quran text, text
  images, timings files, tools, XML, and recitations (Ayat MP3 / Page MP3).
  The machine-readable index is https://everyayah.com/data/recitations.js
  (10,907 B fetched; SHA-256 in §8): an `ayahCount` array (114 entries,
  sum 6,236) plus 79 recitation entries `{subfolder, name, bitrate}`.
- Per-ayah file: `https://everyayah.com/data/{subfolder}/{SSS}{AAA}.mp3`
  where `SSS` = surah 001–114 and `AAA` = ayah within surah, both
  zero-padded to 3 digits. Example shape only: `…/Husary_128kbps/002255.mp3`.
- Each folder also publishes `000_versebyverse.zip` (whole recitation),
  `000_checksum.md5`, and a `zips/` directory (per-surah ZIPs, per the
  Ayat MP3 index page https://everyayah.com/recitations_ayat.html).
- Sample files are MP3, 44.1 kHz, stereo, at the folder's nominal bitrate
  (ffprobe on samples, §8). No ID3/licence metadata was inspected; do not
  rely on file metadata for rights or identity.

Relevant folders in the index (IDs are the index's own keys):

| ID | Name on site | Subfolder | Bitrate | Project use |
|---|---|---|---|---|
| 19 | Husary | `Husary_64kbps` | 64 kbps | Candidate (smaller downloads) |
| 20 | Husary | `Husary_128kbps` | 128 kbps | Candidate (quality) |
| 21/22 | Husary Mujawwad | `Husary_Mujawwad_64kbps`, `Husary_128kbps_Mujawwad` | 64/128 | Not D-04 murattal |
| 65 | Husary (Muallim) | `Husary_Muallim_128kbps` | 128 | Teaching style; not D-04 |
| 30/31 | Menshawi | `Menshawi_16kbps`, `Menshawi_32kbps` | 16/32 | Style unlabelled; do not assume murattal |
| 32/33 | Minshawy Mujawwad | `Minshawy_Mujawwad_64kbps`, `Minshawy_Mujawwad_192kbps` | 64/192 | Not D-04 murattal |
| 34 | Minshawy Murattal | `Minshawy_Murattal_128kbps` | 128 | **D-04 candidate** |

Owner decision needed: Husary 64 vs 128 kbps as the shipped default
(quality vs download size; both can be catalog entries). The catalog must
store folder + bitrate + basmala rule per reciter so the source can be
replaced without code changes (D-04).

## 2. Sample file sizes (HEAD, 23 Dec 2026)

Content-Length in bytes; `—` = file does not exist (HTML 404 response).
All existing files returned `audio/mpeg` with `Accept-Ranges: bytes`.

| File | Husary_128kbps | Husary_64kbps | Minshawy_Murattal_128kbps |
|---|---:|---:|---:|
| `001000.mp3` | 84,671 | 43,257 | 115,067 |
| `001001.mp3` | 82,164 | 42,003 | 79,540 |
| `001007.mp3` | 243,296 | 120,371 | 219,138 |
| `002000.mp3` | — | — | 77,450 |
| `002001.mp3` | 162,631 | 80,038 | 104,378 |
| `002255.mp3` | 971,883 | 486,712 | 1,086,404 |
| `009000.mp3` | — | — | — |
| `009001.mp3` | 318,111 | 157,778 | 200,748 |
| `036000.mp3` | — | — | 72,435 |
| `036001.mp3` | 86,980 | 42,003 | 58,224 |
| `095000.mp3` | — | — | 82,884 |
| `095001.mp3` | 99,937 | 48,691 | 63,240 |
| `097000.mp3` | — | — | 85,810 |
| `097001.mp3` | 194,395 | 95,920 | 151,011 |
| `112001.mp3` | 97,428 | 47,437 | 51,537 |
| `114006.mp3` | 140,061 | 68,753 | 81,212 |

Notes: file `Last-Modified` dates are mostly Jan 2023, but some files are
newer (e.g. Husary `002255.mp3` Sep 2025; Minshawi `001000.mp3` Jan 2025),
so the folders are living data — pin checksums (§5), never assume
immutability. No `ETag` was returned on samples.

## 3. Total size estimate for 6,236 files — method and caveats

Method: HEAD on each folder's `000_versebyverse.zip` (the server's own
whole-recitation archive). MP3 data is effectively incompressible, so ZIP
size ≈ sum of MP3 sizes + small ZIP overhead + the extra non-ayah files
listed in §4.

| Folder | ZIP Content-Length (B) | ≈ GB / GiB | ZIP Last-Modified | Average per ayah file* |
|---|---:|---|---|---:|
| `Husary_128kbps` | 2,473,661,710 | 2.47 GB / 2.30 GiB | 2023-01-20 | ≈397 KB |
| `Husary_64kbps` | 1,230,965,926 | 1.23 GB / 1.15 GiB | 2023-01-20 | ≈197 KB |
| `Minshawy_Murattal_128kbps` | 1,667,534,510 | 1.67 GB / 1.55 GiB | 2023-01-20 | ≈267 KB |
| `Menshawi_32kbps` (reference) | 410,295,649 | 0.41 GB / 0.38 GiB | 2023-01-20 | ≈66 KB |

\* ZIP size ÷ 6,236; includes basmala/intro files, so it slightly
overstates the per-ayah average. Use only for order-of-magnitude UI
estimates until the catalog carries real per-file sizes from the MD5
manifest download pass.

Caveats: (1) ZIPs are dated Jan 2023 while individual files have been
replaced since (§2), so current folder totals may differ by small
amounts — `UNVERIFIED` to the byte. (2) Averages hide huge variance:
short ayahs ≈40–100 KB at 128 kbps, long ayahs ≈1 MB. The download UI
must estimate per surah/juz from actual file sizes (§44 storage honesty),
warn on metered connections, and never offer "download everything"
without showing the multi-GB total. (3) Audio is downloaded on demand to
the device; it is never bundled in the app binary and never re-hosted
(D-04) — these totals are user-device storage, not app size.

## 4. Basmala handling per reciter (§26.1, AU-05)

Requirement: starting a surah other than 1 or 9, the basmala is heard
once; surah 1's basmala is ayah 1:1; surah 9 has none. The two reciters'
file structures differ, so the playlist rule is per-reciter catalog data:

### 4.1 Husary (`Husary_128kbps`, same structure at 64 kbps)

- `000_checksum.md5` lists **6,239 files**: 6,236 ayah files +
  `001000.mp3` + `audhubillah.mp3` + `bismillah.mp3`. There are **no**
  `SSS000.mp3` files for surahs 2–114 (HEAD 404 for 002/009/036/095/097).
- Hash identity (samples in `/tmp`, §8): `001000.mp3` is byte-identical
  to `audhubillah.mp3` (the isti'adha, 5.28 s), and `bismillah.mp3` is
  byte-identical to `001001.mp3` (5.13 s). So `001000` is **not** a
  basmala file; it is the isti'adha.
- First-ayah files of other surahs are long enough to contain the
  basmala plus the ayah: e.g. `002001.mp3` is 9.91 s vs the 5.13 s
  standalone basmala. Conclusion (`UNVERIFIED` by ear, strong structural
  evidence): **the basmala is prepended inside `SSS001.mp3`** for surahs
  other than 1 and 9.
- Playlist rule: play `SSS001.mp3` as-is; **never** insert `bismillah.mp3`
  before it (that would double the basmala). Decide separately, with the
  owner, whether the isti'adha (`audhubillah.mp3`) is offered at
  listening-session start; it is not part of §26.1. Repeat-ayah mode
  caveat: repeating `SSS001` repeats the basmala with it — acceptable if
  documented, or the catalog flags `basmala_inside_first_ayah: true` so
  the UI can disclose it.

### 4.2 Minshawi murattal (`Minshawy_Murattal_128kbps`)

- `000_checksum.md5` lists **6,349 files**: 6,236 ayah files + **113**
  `SSS000.mp3` files (every surah except 9; `009000.mp3` HEAD 404,
  `002000`/`036000`/`095000`/`097000` exist). No `audhubillah.mp3` /
  `bismillah.mp3` (HEAD 404).
- Durations: `002000.mp3` 4.84 s (basmala-sized), `002001.mp3` 6.52 s;
  `001001.mp3` 4.97 s, `001000.mp3` 7.19 s. Conclusion (`UNVERIFIED` by
  ear): **`SSS000.mp3` is the standalone basmala** for surahs 2–114
  except 9, and `SSS001.mp3` starts directly with the ayah. What
  `001000.mp3` contains (isti'adha is the likely candidate) is
  `UNVERIFIED` — do not play it by default until listened to and labelled.
- Playlist rule: at surah start (surah ∉ {1, 9}) play `SSS000.mp3` once,
  then ayahs from `SSS001.mp3`. For surah 1 play ayahs only (basmala is
  1:1); surah 9 ayahs only. Mid-surah starts and single-ayah repeat do
  not insert `SSS000` (AU-05 tests encode exactly this).

### 4.3 Verification still owed

Nobody listened to the samples in this research (agent has no ears;
durations/hashes only). Before Phase 3 acceptance, a human listens to:
Husary `002001`, `009001`, `001000`; Minshawi `002000`, `002001`,
`009001`, `001000` — and confirms basmala presence/absence and the
identity of Minshawi `001000`. Record the result against AU-03/AU-05;
until then both rules above stay `UNVERIFIED` by ear.

## 5. Range, resume, and integrity

- `Accept-Ranges: bytes` present on MP3s, ZIPs, and MD5 files. A ranged
  GET (`Range: bytes=1000-1999` on Husary `002255.mp3`) returned
  **206 Partial Content**, `Content-Range: bytes 1000-1999/971883`,
  exactly 1,000 bytes. Resume-after-interruption is therefore supported
  server-side (AU-01); the client must still handle a server ignoring
  Range (200 instead of 206) by restarting that file.
- CORS headers were present on the ranged response
  (`Access-Control-Allow-Headers/Expose-Headers` including `Range`);
  irrelevant for native apps, noted for completeness.
- Integrity: download `000_checksum.md5` per folder (Husary 128:
  280,763 B, 6,239 lines; Minshawi murattal: 285,705 B, 6,349 lines;
  SHA-256 of both manifests in §8). Verify each MP3's MD5 against the
  manifest; on first verified download store its SHA-256 and require
  later downloads to match it; a mismatch deletes the file and reports,
  never plays (§44). Note the Husary 64 kbps manifest is larger
  (368,109 B) — manifests are per-folder, never shared across bitrates.
  `Menshawi_32kbps` has **no** `000_checksum.md5` (404) — another reason
  not to adopt unlabelled folders.
- No HTTPS/HSTS or rate-limit behaviour was tested beyond ordinary
  requests. The downloader must be polite: bounded concurrency, backoff
  on 429/5xx, no bulk scraping of the whole catalog in CI. If permission
  is granted for direct-from-EveryAyah downloads, ask about preferred
  rate/hosting in the same letter (§9).

## 6. Licence and permission status — BLOCKED for public release

What was found on the site (23 Dec 2026):

- **No licence, terms, or copyright notice for the recordings** on the
  homepage, the Ayat MP3 index, or `recitations.js`. The recordings'
  rights holders (reciters' estates, original publishers/labels,
  EveryAyah/VerseByVerseQuran as compiler) are not named.
- The only licence text found is for the **timings files**
  (https://everyayah.com/data/timings_files/000_disclaimer.txt):
  "(C) VerseByVerseQuran.com. You must link back to our site from your
  product and web-site to use these timings." It points to a full licence
  at `versebyversequran.com/site/license`, which **redirects to a 404**
  today. Timings are not needed for per-ayah playback; if ever used,
  link-back plus fresh permission are required.
- Secondary sources agree no open licence exists for these recordings
  (e.g. a 2026 per-ayah audio survey: "Nobody grants an open licence for
  the recordings"). Widespread reuse by other apps is not a licence.

Position (D-04, unchanged): **never bundle, never re-host, no public
release without written permission.** Downloading to the user's device
directly from EveryAyah at the user's request is still a use that needs
covering in that permission — do not assume "streaming is fine". The
catalog stays data-driven so a permitted source can replace EveryAyah
without code changes. Closed/personal testing does not create rights.

## 7. Contact / permission route

- Published route: "Contact Us" → https://quran.zendesk.com/hc/en-us
  (Zendesk help centre; presumably the Quran.com/EveryAyah support desk —
  the relationship is `UNVERIFIED` from the pages checked).
- No email address is published on the homepage or Ayat MP3 index.
- The owner sends the request (HUMAN action, §44). Draft in §9, in Arabic
  and English. Ask explicitly about: app use (free and any paid tier),
  download-to-device vs streaming-only, bundling/re-hosting (expected
  answer: no — confirm), credit wording/link, preferred host/rate limits,
  whether they can grant rights for both reciters or only point to the
  rights holders, and timings files if wanted later.

## 8. Files fetched for inspection (all in `/tmp`, none committed)

| File | Source | Size (B) | SHA-256 |
|---|---|---:|---|
| `everyayah-home.html` | https://everyayah.com/ | 4,217 | `01aac4855b891fcff017f6de38738941e1e97a2323a57f2d272bb5c046e7c195` |
| `recitations.js` | https://everyayah.com/data/recitations.js | 10,907 | `cde8cc62f7a6d830bd61934d279d8c4ab890d9db440087d1db51a9bd55864ee6` |
| `husary128.md5` | `…/Husary_128kbps/000_checksum.md5` | 280,763 | `806c9f80ed77914f4c17272397d51a4d4e88df48dbc2488dc35cb232e4980d9e` |
| `minshawy.md5` | `…/Minshawy_Murattal_128kbps/000_checksum.md5` | 285,705 | `047266e16f7c41df1dd1745c9f1450d32b75c74313da52828c0319e645473c30` |
| `Husary_128kbps_001000.mp3` (= `audhubillah.mp3`) | EveryAyah | 84,671 | `7687775b2e0f5018ea1cb68c3edd8fb7263a36d504686c2c7f06f50de125a5c7` |
| `Husary_128kbps_001001.mp3` (= `bismillah.mp3`) | EveryAyah | 82,164 | `a32088d34381989c1eae4e927d9d1d569e6dcc4f35d29eee414c6d12d2f32a1f` |
| `Husary_128kbps_002001.mp3` | EveryAyah | 162,631 | `bbde1b5930164339b2f292a9da7e966802ab8e7fd2c34d7e6ecd0982363cc93c` |
| `Husary_128kbps_009001.mp3` | EveryAyah | 318,111 | `87610386f97fb2565bfeacae959bc94b65c957228ab86102403df4fe8309428c` |
| `Minshawy_Murattal_128kbps_001000.mp3` | EveryAyah | 115,067 | `c9290350997e7554bf3bbb7111c263ae0151d976732398a334a54275221a6107` |
| `Minshawy_Murattal_128kbps_001001.mp3` | EveryAyah | 79,540 | `7a762d2da25b7440adbbbe0a7f81724c4eb2857f4df72c3f00c25d238b3891b8` |
| `Minshawy_Murattal_128kbps_002000.mp3` | EveryAyah | 77,450 | `e6fd7f669d12f63a4dadbad6a89acfede6f22f8b6e4551f20dd37f63ccc1379c` |
| `Minshawy_Murattal_128kbps_002001.mp3` | EveryAyah | 104,378 | `3cf950ad538d47dd1b24fc7562a0e67cc9cfac1048262569d0d52b485169f59e` |
| `Minshawy_Murattal_128kbps_009001.mp3` | EveryAyah | 200,748 | `9fea95a2b23daa5aa9ebcd8d9401e608dcc5d5e3d9e0333e7540a9af8ce55ad1` |

Durations (ffprobe): Husary `001000` 5.28 s, `001001` 5.13 s, `002001`
9.91 s, `009001` 19.63 s; Minshawi `001000` 7.19 s, `001001` 4.97 s,
`002000` 4.84 s, `002001` 6.52 s, `009001` 12.55 s.

## 9. Draft permission-request letter (owner to send — NOT sent)

Placeholders in `[brackets]` are for the owner to complete. Send via the
published contact route (§7) or to a rights holder they identify. Keep
the reply with the project records; no public release before a written
yes that covers the exact uses asked about.

### 9.1 English

> Subject: Permission request — per-ayah recitation audio in a Qur'an
> reading app (Al-Husary and Al-Minshawi, murattal)
>
> Assalamu alaikum,
>
> I am [full name], an independent developer in [city, country], building
> a Qur'an reading and memorization app for Android and iOS called
> [app name]. The app has no accounts, no advertising, and no analytics;
> it works offline, and audio is downloaded only when the user asks for
> it. [State honestly: the app will be free / will have a paid tier of
> … / distribution is not decided yet.]
>
> I would like written permission to use the per-ayah MP3 recordings of
> Shaykh Mahmoud Khalil Al-Husary (murattal, your `Husary_128kbps` /
> `Husary_64kbps` folders) and Shaykh Muhammad Siddiq Al-Minshawi
> (murattal, your `Minshawy_Murattal_128kbps` folder) as hosted at
> everyayah.com, in the following way only:
>
> 1. The app downloads individual ayah files directly from everyayah.com
>    to the user's device, at the user's request, for offline listening
>    inside the app. Files are stored unmodified and are never bundled
>    in the app, never re-hosted by me, and never redistributed.
> 2. Playback is ayah-by-ayah with the basmala handling as recorded.
> 3. The app credits [proposed credit wording] and links to
>    everyayah.com in its About/Licences screen — or uses the exact
>    wording you prefer.
>
> Please let me know:
> - whether you can grant this permission, and for which reciters;
> - if not, who the rights holders are and how to contact them;
> - any conditions (credit, link, free vs paid app, download rate or
>   preferred mirror/host, territory, duration, revocation);
> - whether the timings files may also be used, and on what terms.
>
> I will not publish the app with this audio before receiving your
> written reply. Thank you for your work serving the Qur'an.
>
> [Full name] · [email] · [phone/WhatsApp optional] · [date]

### 9.2 العربية

> الموضوع: طلب إذن كتابي — استخدام تلاوة آية-آية في تطبيق لقراءة القرآن
> (الحصري والمنشاوي — مرتل)
>
> السلام عليكم ورحمة الله وبركاته،
>
> أنا [الاسم الكامل]، مطوّر مستقل من [المدينة، الدولة]، وأعمل على تطبيق
> لقراءة القرآن الكريم وحفظه لأندرويد وiOS باسم [اسم التطبيق]. التطبيق
> بلا حسابات وبلا إعلانات وبلا تتبّع، ويعمل دون اتصال، ولا يُنزَّل الصوت
> إلا بطلب المستخدم. [اذكر بصدق: التطبيق مجاني / فيه اشتراك مدفوع بقيمة
> … / لم يُحسم النشر بعد.]
>
> أطلب إذنكم الكتابي باستخدام ملفات التلاوة آية-آية بصوت الشيخ محمود
> خليل الحصري (مرتل، مجلدا `Husary_128kbps` / `Husary_64kbps`) والشيخ
> محمد صديق المنشاوي (مرتل، مجلد `Minshawy_Murattal_128kbps`) كما هي
> مستضافة على موقع everyayah.com، وذلك بالصورة التالية فقط:
>
> 1. يُنزِّل التطبيق ملفات الآيات منفردة من موقع everyayah.com مباشرة
>    إلى جهاز المستخدم وبطلبه، للاستماع داخل التطبيق دون اتصال. تُحفظ
>    الملفات كما هي دون أي تعديل، ولا تُضمَّن في التطبيق، ولا أعيد
>    استضافتها، ولا أعيد نشرها بأي صورة.
> 2. التشغيل آيةً آية مع البسملة كما هي مسجلة.
> 3. يذكر التطبيق المصدر بصيغة [صيغة النسبة المقترحة] مع رابط إلى
>    everyayah.com في شاشة «حول / التراخيص»، أو بالصيغة التي تفضلونها.
>
> أرجو إفادتي:
> - هل تستطيعون منح هذا الإذن، ولأيّ القرّاء؟
> - وإن لم يكن، فمن أصحاب الحقوق وكيف أتواصل معهم؟
> - وما الشروط إن وُجدت (صيغة النسبة، الرابط، مجانية التطبيق أو
>   مدفوعيته، معدل التنزيل أو خادم مفضل، النطاق الجغرافي، المدة،
>   إمكانية الإلغاء)؟
> - وهل يجوز أيضًا استخدام ملفات التوقيتات، وبأي شروط؟
>
> لن أنشر التطبيق بهذا الصوت قبل وصول ردّكم الكتابي. جزاكم الله خيرًا
> على خدمتكم لكتاب الله.
>
> [الاسم الكامل] · [البريد الإلكتروني] · [الهاتف/واتساب اختياري] · [التاريخ]

## 10. Blockers and owner decisions

1. **BLOCKED — public release with EveryAyah audio** until written
   permission (§6). Owner sends §9 (HUMAN) and files the reply.
2. **Decision — Husary bitrate default** (64 vs 128 kbps) and whether both
   ship as catalog options.
3. **Decision — isti'adha playback** (Husary `audhubillah.mp3` exists;
   Minshawi `001000.mp3` unidentified). §26.1 does not cover it; default
   off until decided and listened to.
4. **PENDING_HUMAN — listening verification** of basmala rules (§4.3)
   before AU-03/AU-05 can pass.
5. **UNVERIFIED — "murattal" label for Husary folders** and the identity
   of `Menshawi_16/32kbps`. Confirm in the permission exchange; do not
   label in UI beyond what the source states until then.

## 11. Sources (accessed 23 December 2026)

Primary (EveryAyah itself):

- https://everyayah.com/
- https://everyayah.com/data/recitations.js
- https://everyayah.com/recitations_ayat.html
- https://everyayah.com/data/timings_files/000_disclaimer.txt
- File HEAD/GET evidence in §2/§5/§8 (folders `Husary_128kbps`,
  `Husary_64kbps`, `Minshawy_Murattal_128kbps`, `Menshawi_32kbps`)
- Contact link target: https://quran.zendesk.com/hc/en-us

Secondary (`UNVERIFIED` wherever used):

- Per-ayah audio survey (licence observation) —
  https://github.com/risan/quran-json/blob/HEAD/.works/quran-overhaul/research-audio.md
