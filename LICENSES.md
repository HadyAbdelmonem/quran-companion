# LICENSES.md — جرد التراخيص

كل مكتبة وأصل في المشروع مسجل هنا قبل دمجه (§16). الترخيص غير
الواضح = ما يندمجش. آخر مراجعة: 23 ديسمبر 2026 (Phase 7: جرد مقفل مولّد كامل 222 حزمة في آخر الملف بأداة tool/license_inventory.py، LC-01 PASS؛ قبلها Phase 6: تثبيت flutter_local_notifications 23.2.0 + flutter_timezone 5.1.1 + timezone 0.11.2 بإصدارات مثبتة، قُرئت تراخيصها في pub cache في نفس اليوم؛ قبلها Phase 4: record 7.2.0 وtilawa_sdk 2.5.1).
التفاصيل والأدلة في `docs/phase0/`.

## كود المشروع نفسه

| البند | الحالة |
|---|---|
| رخصة الكود | **غير محددة — كل الحقوق محفوظة افتراضيًا** لحد قرار صاحب المشروع (D-19). الريبو عام حاليًا (D-24)؛ الظهور العام لا يمنح أي حق استخدام. |

## أدوات ومكتبات (إصدارات Phase 0 المتحقق منها)

| الاسم | الإصدار | المصدر | الترخيص | ملاحظات |
|---|---|---|---|---|
| Flutter / Dart | 3.50.4 / 3.14.4 | flutter.dev | BSD-3-Clause | إصدار متحقق من releases JSON الرسمي 23/12/2026 |
| Rust | 1.100.1 | rust-lang.org | MIT OR Apache-2.0 | |
| flutter_rust_bridge | 2.13.0 (pub + crate + codegen) | pub.dev / crates.io | MIT | تطابق إصدار تام إلزامي |
| Android Gradle Plugin / Gradle / Kotlin | 9.3.1 / 9.5.0 / 2.4.20 | Google / JetBrains | Apache-2.0 | قالب Flutter 3.50 |
| flutter_riverpod | 3.5.0 | pub.dev | MIT | |
| go_router | 18.2.1 | pub.dev | BSD-3-Clause | Flutter ≥3.44 |
| drift / drift_dev | 2.36.0 | pub.dev | MIT | |
| sqlite3 (حزمة Dart) | 3.9.3 | pub.dev | MIT (SQLite نفسه Public Domain) | بديل `sqlite3_flutter_libs` المنتهية — ممنوع استخدامها |
| just_audio | 0.10.6 | pub.dev | MIT + Apache-2.0 (ExoPlayer) | **مثبتة Phase 3** — تشغيل وسرعة؛ مرشح Phase 0 أعيد التحقق منه 23/12/2026 |
| audio_service | 0.18.19 | pub.dev | MIT | **مثبتة Phase 3** — خلفية وشاشة قفل؛ ملحوظة صادقة: الاعتماد الانتقالي `js` 0.7.2 ما زال يظهر في pubspec.lock (عبر audio_service_web) رغم انتهائه — يُراجع قبل الإطلاق (LC-01) |
| audio_session | 0.2.4 | pub.dev | MIT | **مثبتة Phase 3** — مقاطعات الصوت (مكالمة/سماعة) |
| record | 7.2.0 | pub.dev | BSD-3-Clause | **مثبتة Phase 4** — تسجيل WAV 16kHz أحادي؛ record_android 2.3.0 minSdk 24، record_darwin 2.0.0 لآيفون؛ كل حزم record الفرعية BSD-3-Clause (LICENSE مقروء في pub cache) |
| tilawa_sdk | 2.5.1 | pub.dev (ناشر موثّق tilawa.dev) | MIT | **مثبتة Phase 4** خلف واجهة المحرك — تجريبية باعتراف المشروع، Flutter ≥3.41، أندرويد API 24، آيفون 15.4 (قرار حد iOS لسه للمالك)؛ telemetry مقفولة إجباريًا وتقارير المشاكل غير موصّلة أبدًا |
| path_provider | 2.1.7 | pub.dev | BSD-3-Clause | |
| shared_preferences | — | pub.dev | BSD-3-Clause | **غير مثبتة** (ليست في pubspec.lock؛ الإعدادات في Drift) — مرشح فقط |
| flutter_local_notifications | 23.2.0 | pub.dev | BSD-3-Clause | **مثبتة Phase 6** — تذكيرات محلية اختيارية (§45/AD-04)، جدولة غير دقيقة بلا إذن exact-alarm؛ يفرض compileSdk 37 (يتحقق بالبناء BLD-01)؛ حزمها الفرعية linux 9.0.0/windows 4.1.0/web 2.1.1/platform_interface 13.0.0 كلها BSD-3-Clause (LICENSE مقروء في pub cache 23/12/2026) |
| flutter_timezone | 5.1.1 | pub.dev | Apache-2.0 | **مثبتة Phase 6** — اسم المنطقة الزمنية IANA للجهاز لجدولة wall-clock (NT-01)؛ LICENSE مقروء في pub cache |
| timezone | 0.11.2 | pub.dev | BSD-2-Clause | **مثبتة Phase 6** (اعتماد مباشر + انتقالي) — قاعدة بيانات المناطق الزمنية؛ LICENSE مقروء في pub cache |
| equatable / dbus / petitparser / xml | 3.0.0 / 0.8.1 / 7.3.0 / 7.2.0 | pub.dev | MIT / MPL-2.0 / MIT / MIT | اعتماديات انتقالية جديدة Phase 6 (عبر flutter_timezone وflutter_local_notifications_linux)؛ LICENSEs مقروءة في pub cache |
| permission_handler | — | pub.dev | MIT | **غير مثبتة** (ليست في القفل؛ الأذونات عبر record/flutter_local_notifications) |
| material_ui / cupertino_ui | 1.14.0 / 1.1.8 (القفل) | pub.dev | BSD-3-Clause | مكتبات واجهة Flutter 3.50 المستقلة |
| build_runner | 2.17.2 | pub.dev | BSD-3-Clause | أداة توليد كود (dev) |
| crypto | 3.0.8 | pub.dev | BSD-3-Clause (Dart project authors; LICENSE read in pub cache 23/12/2026) | SHA-256 لبذرة المحتوى (Phase 2)؛ كان اعتمادًا انتقاليًا في القفل أصلًا |
| cargokit (rust_builder) | مع flutter_rust_bridge 2.13.0 | مدمج في الريبو | MIT/Apache-2.0 (ملفاته في rust_builder/cargokit) | بناء Rust لأندرويد/آيفون |
| flutter_onnxruntime | — | pub.dev | MIT (يتحقق عند التثبيت) | **غير مثبتة**؛ تفرض iOS 16 — غير معتمدة، قرار صاحب مشروع |

كل إصدار مثبت في `pubspec.lock`/`Cargo.lock`، والجرد الكامل
(مباشر + انتقالي، Dart + Rust) مولّد في آخر الملف بأداة
`tool/license_inventory.py` ويفحصه `tool/security_audit.py`
(LC-01 PASS Phase 7). أي اعتماد جديد يدخل الجرد قبل الدمج.

## محتوى وأصول

| الأصل | المصدر | الترخيص/الحالة | مدمج ولا منزّل | ملاحظات |
|---|---|---|---|---|
| نص المصحف (بيانات المطورين) | مجمع الملك فهد — حزمة UthmanicHafs_v2-0 (Hafs data v2.0، 2022-09-07، تحديث 13.0) | **غير محسوم كتابيًا — لا ترخيص منشور للنص؛ يُعامل كـ«كل الحقوق محفوظة» لحد رد المجمع** | مدمج كبذرة محلية (`assets/content/seed.json`) — **لم يُرفع** | ملف البيانات الرسمي وصل عبر أرشيف «نسخة طبق الأصل» لموقع المجمع؛ ZIP sha256 `a7b0e559…d72c`، CSV sha256 `7e259a10…1c75`، بصمة المجموعة في البذرة `a0ddb5c4…c62b`. التفاصيل والحسابات في `docs/content-provenance/SOURCE-NOTES.md` |
| خط حفص | مجمع الملك فهد — نفس حزمة v2.0 (`uthmanic_hafs_v20.ttf`) | EULA داخل ملف الخط: استخدام/نسخ/توزيع مجاني، ممنوع البيع والتعديل والتجزئة، يوزع كما هو بلا تغيير | مدمج: `assets/fonts/uthmanic_hafs_v20.ttf` (sha256 `d560bbbc…d041`، بايت-ببايت) | من نفس إصدار البيانات (D-02)؛ لازم لرسم علامة رقم الآية (U+FC00..U+FD1D) اللي النص بيحملها |
| نص تنزيل Tanzil v1.1 | tanzil.net | CC BY 3.0 + شروط حرفية: لا تغيير، نسبة ورابط وإشعار | مرجع تحقق فقط | ليس مصدر العرض؛ بياناته الوصفية للأحزاب |
| صوت الحصري والمنشاوي | everyayah.com | **لا ترخيص استخدام تطبيق وُجد — BLOCKED للنشر العام** | منزّل عند الطلب | إذن مكتوب قبل أي نشر؛ ممنوع التجميع/إعادة الاستضافة. مسودة الطلب في `AUDIO_SOURCE.md` |
| نموذج وكود Tilawa الحالي | github.com/yazinsai/tilawa | MIT (كود وأوزان v3/v5 الحالية) + إشعارات طرف ثالث | منزّل عند الطلب | **Phase 4:** النموذج المثبت tilawa-v3-lite-c16-l256-int8@1 (24,869,045 بايت، sha256 532f6195…9533a كاملًا في model_adapter.dart) + مرجع 8,517,268 بايت، تنزيل بطلب المستخدم فقط من tilawa.dev؛ أصول 0.x القديمة NPL-1.2 لا تشحن ولا تستخدم أبدًا؛ نطق/تجويد V5 مقفول (D-13) فلا يُنزَّل مُتحقِّقه قصدًا — يُتحقق على الجهاز |
| حصن المسلم (أذكار) | IslamHouse وغيره | **لا ترخيص مفتوح — إذن مكتوب معتاد** | مدمج (مخطط) | لحد الإذن: أذكار قرآنية فقط (D-05) |
| IBM Plex Sans Arabic | IBM / Google Fonts | SIL OFL 1.1 (اسم محفوظ "Plex") | مدمج (مخطط — T-38) | خط الواجهة؛ ملف الخط نفسه لسه مش موجود في الريبو (الثيم يسميه مع بدائل نظام)، والتضمين بانتظار ملف موثّق — لا رابط خارجي في التطبيق |
| Material Symbols (مرشح أيقونات) | Google | Apache 2.0 | مدمج | مرشح؛ يثبت عند اعتماد التصميم |
| أيقونة التطبيق وشاشة البداية DS-01 (Phase 8) | رسم أصلي داخل المشروع (`tool/generate_icons.py`، هندسة نجمية/مصحف من رموز DS-01 v4) | كل الحقوق محفوظة مع الكود (D-19) | مدمج | لا أصل خارجي ولا خط ولا نص ديني مرسوم؛ 40 PNG + مرايا base64 في `binary-mirrors/` |
| تفسير | — | غير موجود في v1 (§38) | — | كتاب مسمى وترخيص واعتماد مالك قبل v1.1 |

## قواعد

- ترخيص النص لا يغطي الخط أو الصور أو الصوت؛ كل أصل لوحده (§16).
- النية الشخصية/غير التجارية لا تمنح حقوق إعادة نشر.
- أي بند حالته غير محسومة يمنع شحن الأصل، لا يمنع التطوير المحلي.

<!-- BEGIN GENERATED LOCKED INVENTORY (tool/license_inventory.py) -->

## جرد مقفل مولّد — Locked inventory (generated, LC-01)

مولّد آليًا من `pubspec.lock` و`rust/Cargo.lock` بأداة
`tool/license_inventory.py` (تصنيف من ملف LICENSE المحلي /
حقل license في سجل cargo المحلي، دون شبكة). أي بند
`UNVERIFIED` يفشل الأداة ولا يُشحن. التبعيات المباشرة
موثقة أيضًا في الجدول أعلاه بملاحظاتها.

### Dart / Flutter (`pubspec.lock`)

| الحزمة | الإصدار | النوع | الترخيص |
|---|---|---|---|
| `_fe_analyzer_shared` | 112.0.0 | transitive | BSD-3-Clause |
| `analyzer` | 14.8.0 | transitive | BSD-3-Clause |
| `args` | 2.7.0 | transitive | BSD-3-Clause |
| `async` | 2.13.1 | transitive | BSD-3-Clause |
| `audio_service` | 0.18.19 | direct main | MIT |
| `audio_service_platform_interface` | 0.1.3 | transitive | MIT |
| `audio_service_web` | 0.1.4 | transitive | MIT |
| `audio_session` | 0.2.4 | direct main | MIT |
| `boolean_selector` | 2.1.2 | transitive | BSD-3-Clause |
| `build` | 5.0.0 | transitive | BSD-3-Clause |
| `build_cli_annotations` | 2.1.1 | transitive | MIT |
| `build_config` | 1.4.0 | transitive | BSD-3-Clause |
| `build_daemon` | 4.1.7 | transitive | BSD-3-Clause |
| `build_runner` | 2.17.2 | direct dev | BSD-3-Clause |
| `built_collection` | 6.0.0 | transitive | BSD-3-Clause |
| `built_value` | 8.13.1 | transitive | BSD-3-Clause |
| `characters` | 1.4.1 | transitive | BSD-3-Clause |
| `charcode` | 1.4.0 | transitive | BSD-3-Clause |
| `checked_yaml` | 2.0.4 | transitive | BSD-3-Clause |
| `cli_util` | 0.6.2 | transitive | BSD-3-Clause |
| `clock` | 1.1.3 | transitive | Apache-2.0 |
| `code_assets` | 2.2.0 | transitive | BSD-3-Clause |
| `collection` | 1.19.1 | transitive | BSD-3-Clause |
| `convert` | 3.1.2 | transitive | BSD-3-Clause |
| `crypto` | 3.0.8 | direct main | BSD-3-Clause |
| `cupertino_icons` | 1.0.9 | direct main | MIT |
| `cupertino_ui` | 1.1.8 | direct main | BSD-3-Clause |
| `dart_style` | 3.1.14 | transitive | BSD-3-Clause |
| `dbus` | 0.8.1 | transitive | MPL-2.0 |
| `drift` | 2.36.0 | direct main | MIT |
| `drift_dev` | 2.36.0 | direct dev | MIT |
| `equatable` | 3.0.0 | transitive | MIT |
| `fake_async` | 1.3.3 | transitive | Apache-2.0 |
| `ffi` | 2.2.0 | transitive | BSD-3-Clause |
| `file` | 7.0.1 | transitive | BSD-3-Clause |
| `fixnum` | 1.1.1 | transitive | BSD-3-Clause |
| `flutter` | 0.0.0 | direct main | BSD-3-Clause (Flutter SDK) |
| `flutter_cache_manager` | 3.6.0 | transitive | MIT |
| `flutter_lints` | 6.0.0 | direct dev | BSD-3-Clause |
| `flutter_local_notifications` | 23.2.0 | direct main | BSD-3-Clause |
| `flutter_local_notifications_linux` | 9.0.0 | transitive | BSD-3-Clause |
| `flutter_local_notifications_platform_interface` | 13.0.0 | transitive | BSD-3-Clause |
| `flutter_local_notifications_web` | 2.1.1 | transitive | BSD-3-Clause |
| `flutter_local_notifications_windows` | 4.1.0 | transitive | BSD-3-Clause |
| `flutter_localizations` | 0.0.0 | direct main | BSD-3-Clause (Flutter SDK) |
| `flutter_riverpod` | 3.5.0 | direct main | MIT |
| `flutter_rust_bridge` | 2.13.0 | direct main | MIT |
| `flutter_test` | 0.0.0 | direct dev | BSD-3-Clause (Flutter SDK) |
| `flutter_timezone` | 5.1.1 | direct main | Apache-2.0 |
| `flutter_web_plugins` | 0.0.0 | transitive | BSD-3-Clause (Flutter SDK) |
| `glob` | 2.2.0 | transitive | BSD-3-Clause |
| `go_router` | 18.2.1 | direct main | BSD-3-Clause |
| `graphs` | 2.3.2 | transitive | BSD-3-Clause |
| `hooks` | 2.2.0 | transitive | BSD-3-Clause |
| `http` | 1.7.0 | transitive | BSD-3-Clause |
| `http_multi_server` | 3.2.3 | transitive | BSD-3-Clause |
| `http_parser` | 4.1.3 | transitive | BSD-3-Clause |
| `intl` | 0.20.3 | transitive | BSD-3-Clause |
| `io` | 1.1.0 | transitive | BSD-3-Clause |
| `jni` | 1.3.0 | transitive | BSD-3-Clause |
| `jni_flutter` | 1.1.1 | transitive | BSD-3-Clause |
| `jni_util` | 1.0.1 | transitive | BSD-3-Clause |
| `js` | 0.7.2 | transitive | BSD-3-Clause |
| `json_annotation` | 4.12.0 | transitive | BSD-3-Clause |
| `just_audio` | 0.10.6 | direct main | Apache-2.0 |
| `just_audio_platform_interface` | 4.6.0 | transitive | MIT |
| `just_audio_web` | 0.4.16 | transitive | MIT |
| `leak_tracker` | 11.0.2 | transitive | BSD-3-Clause |
| `leak_tracker_flutter_testing` | 3.0.10 | transitive | BSD-3-Clause |
| `leak_tracker_testing` | 3.0.2 | transitive | BSD-3-Clause |
| `lints` | 6.1.0 | transitive | BSD-3-Clause |
| `listen` | 1.0.1 | transitive | BSD-3-Clause |
| `logging` | 1.3.0 | transitive | BSD-3-Clause |
| `matcher` | 0.12.20 | transitive | BSD-3-Clause |
| `material_color_utilities` | 0.13.0 | transitive | Apache-2.0 |
| `material_ui` | 1.14.0 | direct main | BSD-3-Clause |
| `meta` | 1.19.0 | transitive | BSD-3-Clause |
| `mime` | 2.1.0 | transitive | BSD-3-Clause |
| `native_toolchain_c` | 0.19.7 | transitive | BSD-3-Clause |
| `objective_c` | 9.6.4 | transitive | BSD-3-Clause |
| `package_config` | 3.0.0 | transitive | BSD-3-Clause |
| `path` | 1.9.1 | transitive | BSD-3-Clause |
| `path_provider` | 2.1.7 | direct main | BSD-3-Clause |
| `path_provider_android` | 2.3.2 | transitive | BSD-3-Clause |
| `path_provider_foundation` | 2.6.1 | transitive | BSD-3-Clause |
| `path_provider_linux` | 2.2.3 | transitive | BSD-3-Clause |
| `path_provider_platform_interface` | 2.1.3 | transitive | BSD-3-Clause |
| `path_provider_windows` | 2.3.1 | transitive | BSD-3-Clause |
| `petitparser` | 7.3.0 | transitive | MIT |
| `platform` | 3.2.0 | transitive | BSD-3-Clause |
| `plugin_platform_interface` | 2.1.8 | transitive | BSD-3-Clause |
| `pool` | 1.5.3 | transitive | BSD-3-Clause |
| `process` | 5.0.6 | transitive | BSD-3-Clause |
| `pub_semver` | 2.2.1 | transitive | BSD-3-Clause |
| `pubspec_parse` | 1.7.0 | transitive | BSD-3-Clause |
| `recase` | 4.1.0 | transitive | BSD-2-Clause |
| `record` | 7.2.0 | direct main | BSD-3-Clause |
| `record_android` | 2.3.0 | transitive | BSD-3-Clause |
| `record_darwin` | 2.0.0 | transitive | BSD-3-Clause |
| `record_linux` | 2.2.0 | transitive | BSD-3-Clause |
| `record_platform_interface` | 2.2.0 | transitive | BSD-3-Clause |
| `record_use` | 1.1.1 | transitive | BSD-3-Clause |
| `record_web` | 2.2.1 | transitive | BSD-3-Clause |
| `record_windows` | 2.4.0 | transitive | BSD-3-Clause |
| `riverpod` | 3.5.0 | transitive | MIT |
| `rust_lib_quran_companion` | 0.0.1 | direct main | own code (D-19 undecided) |
| `rxdart` | 0.28.0 | transitive | Apache-2.0 |
| `shelf` | 1.4.3 | transitive | BSD-3-Clause |
| `shelf_web_socket` | 3.0.0 | transitive | BSD-3-Clause |
| `sky_engine` | 0.0.0 | transitive | BSD-3-Clause (Flutter SDK) |
| `source_gen` | 4.3.1 | transitive | BSD-3-Clause |
| `source_span` | 1.10.2 | transitive | BSD-3-Clause |
| `sqflite` | 2.4.8 | transitive | BSD-2-Clause |
| `sqflite_android` | 2.4.8 | transitive | BSD-2-Clause |
| `sqflite_common` | 2.5.19 | transitive | BSD-2-Clause |
| `sqflite_darwin` | 2.4.6 | transitive | BSD-2-Clause |
| `sqflite_platform_interface` | 2.4.4+1 | transitive | BSD-2-Clause |
| `sqlite3` | 3.9.3 | direct main | MIT |
| `sqlparser` | 0.46.0 | transitive | MIT |
| `stack_trace` | 1.12.2 | transitive | BSD-3-Clause |
| `state_notifier` | 1.0.0 | transitive | MIT |
| `stream_channel` | 2.1.4 | transitive | BSD-3-Clause |
| `stream_transform` | 2.1.2 | transitive | BSD-3-Clause |
| `string_scanner` | 1.4.1 | transitive | BSD-3-Clause |
| `synchronized` | 3.6.1+3 | transitive | MIT |
| `term_glyph` | 1.2.2 | transitive | BSD-3-Clause |
| `test_api` | 0.7.14 | transitive | BSD-3-Clause |
| `tilawa_sdk` | 2.5.1 | direct main | MIT |
| `timezone` | 0.11.2 | direct main | BSD-2-Clause |
| `typed_data` | 1.4.0 | transitive | BSD-3-Clause |
| `uuid` | 4.7.0 | transitive | MIT |
| `vector_math` | 2.4.4 | transitive | BSD-3-Clause |
| `vm_service` | 15.4.0 | transitive | BSD-3-Clause |
| `watcher` | 1.2.1 | transitive | BSD-3-Clause |
| `web` | 1.1.2 | transitive | BSD-3-Clause |
| `web_socket` | 1.0.1 | transitive | BSD-3-Clause |
| `web_socket_channel` | 3.0.3 | transitive | BSD-3-Clause |
| `xdg_directories` | 1.1.0 | transitive | BSD-3-Clause |
| `xml` | 7.2.0 | transitive | MIT |
| `yaml` | 3.1.4 | transitive | MIT |
| `yaml_edit` | 2.2.4 | transitive | BSD-3-Clause |

### Rust (`rust/Cargo.lock`)

| الحزمة | الإصدار | الترخيص |
|---|---|---|
| `addr2line` | 0.27.1 | Apache-2.0 OR MIT |
| `adler2` | 2.0.1 | 0BSD OR MIT OR Apache-2.0 |
| `aho-corasick` | 1.1.5 | Unlicense OR MIT |
| `allo-isolate` | 0.1.27 | Apache-2.0 |
| `android_log-sys` | 0.3.2 | MIT OR Apache-2.0 |
| `android_logger` | 0.15.1 | MIT OR Apache-2.0 |
| `anyhow` | 1.0.105 | MIT OR Apache-2.0 |
| `atomic` | 0.5.3 | Apache-2.0/MIT |
| `backtrace` | 0.3.77 | MIT OR Apache-2.0 |
| `bitflags` | 2.13.2 | MIT OR Apache-2.0 |
| `block-buffer` | 0.10.4 | MIT OR Apache-2.0 |
| `build-target` | 0.4.0 | MIT |
| `bumpalo` | 3.20.4 | MIT OR Apache-2.0 |
| `bytemuck` | 1.25.2 | Zlib OR Apache-2.0 OR MIT |
| `byteorder` | 1.5.1 | Unlicense OR MIT |
| `cc` | 1.15.0 | MIT OR Apache-2.0 |
| `cfg-if` | 1.0.5 | MIT OR Apache-2.0 |
| `console_error_panic_hook` | 0.1.7 | Apache-2.0/MIT |
| `crypto-common` | 0.1.7 | MIT OR Apache-2.0 |
| `dart-sys` | 4.1.5 | MIT OR Apache-2.0 |
| `dashmap` | 5.5.3 | MIT |
| `delegate-attr` | 0.3.1 | MIT |
| `digest` | 0.10.7 | MIT OR Apache-2.0 |
| `env_filter` | 0.1.4 | MIT OR Apache-2.0 |
| `find-msvc-tools` | 0.1.18 | MIT OR Apache-2.0 |
| `flutter_rust_bridge` | 2.13.0 | MIT |
| `flutter_rust_bridge_macros` | 2.13.0 | MIT |
| `futures` | 0.3.34 | MIT OR Apache-2.0 |
| `futures-channel` | 0.3.34 | MIT OR Apache-2.0 |
| `futures-core` | 0.3.34 | MIT OR Apache-2.0 |
| `futures-executor` | 0.3.34 | MIT OR Apache-2.0 |
| `futures-io` | 0.3.34 | MIT OR Apache-2.0 |
| `futures-macro` | 0.3.34 | MIT OR Apache-2.0 |
| `futures-sink` | 0.3.34 | MIT OR Apache-2.0 |
| `futures-task` | 0.3.34 | MIT OR Apache-2.0 |
| `futures-util` | 0.3.34 | MIT OR Apache-2.0 |
| `generic-array` | 0.14.7 | MIT |
| `gimli` | 0.34.1 | MIT OR Apache-2.0 |
| `hashbrown` | 0.14.5 | MIT OR Apache-2.0 |
| `hermit-abi` | 0.5.3 | MIT OR Apache-2.0 |
| `hex` | 0.4.3 | MIT OR Apache-2.0 |
| `js-sys` | 0.3.107 | MIT OR Apache-2.0 |
| `lazy_static` | 1.5.1 | MIT OR Apache-2.0 |
| `libc` | 0.2.192 | MIT OR Apache-2.0 |
| `lock_api` | 0.4.14 | MIT OR Apache-2.0 |
| `log` | 0.4.35 | MIT OR Apache-2.0 |
| `md-5` | 0.10.6 | MIT OR Apache-2.0 |
| `memchr` | 2.8.4 | Unlicense OR MIT |
| `miniz_oxide` | 0.9.1 | MIT OR Zlib OR Apache-2.0 |
| `num_cpus` | 1.17.0 | MIT OR Apache-2.0 |
| `object` | 0.40.0 | Apache-2.0 OR MIT |
| `once_cell` | 1.21.4 | MIT OR Apache-2.0 |
| `oslog` | 0.2.0 | MIT |
| `parking_lot_core` | 0.9.12 | MIT OR Apache-2.0 |
| `pin-project-lite` | 0.2.19 | Apache-2.0 OR MIT |
| `portable-atomic` | 1.15.0 | Apache-2.0 OR MIT |
| `proc-macro2` | 1.0.107 | MIT OR Apache-2.0 |
| `quote` | 1.0.47 | MIT OR Apache-2.0 |
| `quran_core` | 0.1.0 | own code (D-19 undecided) |
| `redox_syscall` | 0.5.18 | MIT |
| `regex` | 1.13.2 | MIT OR Apache-2.0 |
| `regex-automata` | 0.4.19 | MIT OR Apache-2.0 |
| `regex-syntax` | 0.8.12 | MIT OR Apache-2.0 |
| `rust_lib_quran_companion` | 0.1.0 | own code (D-19 undecided) |
| `rustc-demangle` | 0.1.28 | MIT/Apache-2.0 |
| `rustversion` | 1.0.23 | MIT OR Apache-2.0 |
| `scopeguard` | 1.2.0 | MIT OR Apache-2.0 |
| `shlex` | 2.0.1 | MIT OR Apache-2.0 |
| `slab` | 0.4.12 | MIT |
| `smallvec` | 1.16.7 | MIT OR Apache-2.0 |
| `syn` | 2.0.119 | MIT OR Apache-2.0 |
| `syn` | 3.0.10 | MIT OR Apache-2.0 |
| `threadpool` | 1.8.1 | MIT/Apache-2.0 |
| `tokio` | 1.55.0 | MIT |
| `typenum` | 1.20.1 | MIT OR Apache-2.0 |
| `unicode-ident` | 1.0.27 | (MIT OR Apache-2.0) AND Unicode-3.0 |
| `version_check` | 0.9.5 | MIT/Apache-2.0 |
| `wasm-bindgen` | 0.2.130 | MIT OR Apache-2.0 |
| `wasm-bindgen-futures` | 0.4.80 | MIT OR Apache-2.0 |
| `wasm-bindgen-macro` | 0.2.130 | MIT OR Apache-2.0 |
| `wasm-bindgen-macro-support` | 0.2.130 | MIT OR Apache-2.0 |
| `wasm-bindgen-shared` | 0.2.130 | MIT OR Apache-2.0 |
| `web-sys` | 0.3.107 | MIT OR Apache-2.0 |
| `windows-link` | 0.2.1 | MIT OR Apache-2.0 |

<!-- END GENERATED LOCKED INVENTORY -->
