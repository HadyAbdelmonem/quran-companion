# Store assets — أصول المتاجر (Phase 10 list)

23 December 2026. Inventory of store-facing assets: what exists,
what is missing, and what must never be faked. No store account
exists and nothing was submitted. Listing drafts with claim
caveats: `docs/release/store-listing.md`; privacy labels:
`docs/release/data-safety-and-privacy-labels.md`; signing:
`docs/release/signing-guide-ar.md`.

## Exists now

| Asset | Path | Spec check |
|---|---|---|
| Play store icon | `store-assets/icon-512.png` | 512×512, opaque RGB (colour type 2, no alpha), 5,245 bytes |
| App Store icon | `store-assets/icon-1024.png` | 1024×1024, opaque RGB, 12,973 bytes |
| Android launcher set | `android/app/src/main/res/mipmap-*/` | Adaptive foreground/background/monochrome + legacy, DS-01 identity (Phase 8) |
| iOS icon set | `ios/Runner/Assets.xcassets/AppIcon.appiconset/` | Full size set incl. 1024 marketing icon |
| Splash / launch marks | `android/.../drawable-*/splash_mark.png`, `ios/.../LaunchImage.imageset/` | DS-01 mark on deep-green field |
| Listing text drafts | `docs/release/store-listing.md` | Arabic + English, blocked claims bracketed |
| Privacy policy draft | `docs/release/privacy-policy.md` | Arabic + English, unpublished |
| Data Safety / privacy labels | `docs/release/data-safety-and-privacy-labels.md` | Matches permission/network allowlists (RL-02) |

All 40 PNGs above are binary-mirrored (`binary-mirrors/`) and
restored byte-identically after the snapshot push; icon visual
approval by the owner is still a pending gate.

## Still missing (owner / later phases)

- [ ] Owner visual approval of the DS-01 icon (gate before push).
- [ ] Final app name confirmation (D-20) and bundle/application
      IDs (D-23) — chosen once, before any submission.
- [ ] Google Play feature graphic (1024×500) — not created; must
      use the approved DS-01 identity, no invented claims.
- [ ] Screenshots: real devices, real (licensed) content, Arabic
      first — phone (Play + App Store 6.9"/6.5"), tablet if
      supported. None exist; placeholder/mock screenshots must
      not be submitted as real.
- [ ] Optional preview video — none; only if it shows the real
      submitted build.
- [ ] Privacy-policy public URL on an owner-controlled page and a
      live support email (draft text ready, hosting is owner's).
- [ ] Age-rating questionnaire answers, Data Safety / privacy
      label entry in the store consoles (prepared answers in
      `docs/release/`, entry is owner's).
- [ ] Signed release builds (BLD-03) with owner-held keys, and
      internal/TestFlight smoke tests on real devices.
- [ ] Store accounts (Google Play, Apple Developer) in the
      owner's name — spending/account gate (§41).

## Claim rules (binding)

- No listing bullet may be published until true in the submitted
  build; bracketed caveats in the draft come off only when their
  gate passes (content CT-02, audio permission, adhkar AD-02/03,
  Tilawa RC-04/05/09).
- No invented reviews, ratings, download counts, warranties,
  endorsements, or teacher/AI accuracy claims. AI recitation, if
  enabled, is a practice aid and does not replace a qualified
  teacher — stated in both listing drafts.
