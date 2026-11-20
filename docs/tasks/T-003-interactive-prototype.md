# T-003: Interactive prototype

| | |
|---|---|
| Sprint / date | Proposal · 2026-11-01 – 02 |
| Output | [`prototype/`](../../prototype/) (open `index.html` in a browser) |

## Goal

Validate the screens and the data-handling design before writing Flutter code, and give the instructor something to click.

## Steps

1. Split the prototype into the same layers as the planned app:
   - `js/domain.js`: pure business rules (intervals, next due, odometer estimate, validation);
   - `js/data.js`: a mock server with access rules like the Security Rules, a simulated network that logs every request, a cache-first repository, retries with backoff, optimistic writes and an offline queue;
   - `js/screens.js`: one render and mount function per screen;
   - `js/app.js`: navigation, the guided tour, the numbered markers and the network panel.
2. Built 14 screens covering both roles, in Arabic and English, light and dark.
3. Added a guide panel that explains every screen, with numbered markers pointing at each element.
4. Tested: the full owner → QR → workshop → owner-notification loop, offline mode with a queued write and sync, a forced server error with an automatic retry, RTL, and phone width.
5. After review, moved the markers out of the screen into a side rail with leader lines, and scaled the phone to fit laptop screens.

## Files

| File | Purpose |
|---|---|
| `prototype/index.html` | page shell |
| `prototype/css/styles.css` | design tokens (light and dark), layout, animations |
| `prototype/js/*.js` | domain, data, screens and app shell, as above |

## Decisions and problems

- `localStorage` stands in for Firestore, so the prototype runs without a server.
- The domain rules in `domain.js` became the specification for the Dart implementation ([spec MAINT-03](../specs/MAINT-03-next-service-calculation.md)).

## ملخص بالعربي

البروتوتايب مبني بنفس طبقات التطبيق الحقيقي: طبقة القواعد (domain)، وطبقة البيانات (خادم وهمي، وذاكرة مؤقتة، وإعادة المحاولة، والحفظ دون اتصال)، وطبقة الواجهة. فيه 14 شاشة بالعربي والإنجليزي، وكل شاشة لها شرح بعلامات مرقّمة. وقواعد حساب موعد الصيانة فيه هي نفسها التي سننقلها إلى Dart.
