# Store privacy declarations — draft (RL-02)

Draft answers for Google Play Data Safety and Apple App Privacy,
prepared Phase 7 (23 Dec 2026) **from the allowlists**, not from
memory. `tool/security_audit.py` verifies this file names every
allowlisted host and permission and states the no-collection
answers, so the draft demonstrably matches PR-01/PR-03 (RL-02).
The owner re-checks these answers in the store consoles at
submission time against the then-current forms (§43); forms and
target-SDK rules change.

Sources: `docs/security/permissions_allowlist.json`,
`docs/security/network_allowlist.json`, `docs/release/privacy-policy.md`.

## Facts the declarations rest on

- No account, no backend, no analytics, no ads, no crash upload.
- Network: user-initiated downloads only from **everyayah.com**
  (audio) and **tilawa.dev** (one-time model). No app data,
  recording, or identifier is sent; recordings are **never uploaded**.
- Permissions (Android): `INTERNET`,
  `RECORD_AUDIO` (only at recitation-session start),
  `WAKE_LOCK`, `FOREGROUND_SERVICE`,
  `FOREGROUND_SERVICE_MEDIA_PLAYBACK`, `POST_NOTIFICATIONS`
  (only at first reminder creation), `RECEIVE_BOOT_COMPLETED`.
  No location, contacts, calendar, photos, broad storage,
  advertising ID, or exact-alarm permission.
- iOS: microphone purpose string (session start only),
  background audio mode, local-notification authorization (first
  reminder only).
- OS backup includes study data; recordings, recitation
  sessions, downloaded audio and the model are excluded (§26.2).

## Google Play — Data Safety (draft answers)

- Does your app collect or share any of the required user data
  types? **No.**
- **No data collected** by the developer. **No data shared**
  with third parties.
- Audio recordings: created and stored **on device only**,
  never uploaded, never collected/shared. (Play's form asks
  about data leaving the device; on-device-only data is not
  "collected" — owner confirms current form wording.)
- Data encrypted in transit: downloads use HTTPS
  (everyayah.com, tilawa.dev); cleartext traffic is disabled.
- Data deletion: in-app «Clear all local data» + uninstall;
  no account exists to delete.
- Privacy policy URL: **[OWNER TO PROVIDE public URL]**

## Apple — App Privacy labels (draft answers)

- Data collection: **Data Not Collected** — the developer does
  not collect data from this app.
- Tracking: **No** — no tracking, no advertising identifier.
- Privacy policy URL: **[OWNER TO PROVIDE public URL]**
- Privacy manifest (required-reason APIs): owner/CI to generate
  and verify at submission; third-party SDK manifests
  (tilawa_sdk, record, flutter_local_notifications, audio
  packages) must be reviewed in the signed build — NOT_RUN in
  the VM (no macOS).

## Permission-by-permission justification (store review notes)

| Permission | When requested | Why |
|---|---|---|
| INTERNET | install-time | User-initiated audio/model downloads from everyayah.com / tilawa.dev only |
| RECORD_AUDIO | recitation session start only | Record the user's own recitation on-device; never uploaded |
| WAKE_LOCK | install-time | Background audio playback (audio_service) |
| FOREGROUND_SERVICE | install-time | Background audio playback |
| FOREGROUND_SERVICE_MEDIA_PLAYBACK | install-time | Media-playback foreground service type (Android 14+) |
| POST_NOTIFICATIONS | first reminder creation only | Opt-in local reminders; no push server |
| RECEIVE_BOOT_COMPLETED | install-time | Reschedule opt-in local reminders after reboot |

Age rating: owner answers the store questionnaires honestly at
submission (no user-generated content sharing, no ads, no
purchases in v1). No rating is claimed here.
