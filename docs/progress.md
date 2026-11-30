# Project Progress: БЛАБЛАКАР.РУ

## Checklist & Milestones

- [x] Check environment (Flutter 3.50.1, Dart 3.14, Android SDK, Java JDK 17, Node.js v24.20).
- [x] Create project structure on Drive `D:\Projects\БЛАБЛАКАР.РУ`.
- [x] Initialize documentation (`docs/architecture.md`, `docs/progress.md`, `docs/notes.md`).
- [x] Setup `.gitignore` and security rules.
- [x] Initialize Git repository locally and link with GitHub remote: https://github.com/kealem777/blablacar-ru.
- [ ] Propose and finalize Backend + Database stack (Supabase PostgreSQL + Node.js / Serverless).
- [ ] Create Backend / Database migrations & mock seed data.
- [ ] Create Flutter mobile application project with modular architecture.
- [x] Implement UI/UX screens according to specs:
  - [x] Onboarding (all 4 Figma screens: Welcome `Онбординг 1`, Map Pin `Онбординг 2`, Car Register `Онбординг 3`, Role Selection `Онбординг 4` — Driver/Passenger)
  - [x] City Selection (`Выбор города` — search, alphabetical grouping А, Б, В..., badges, responsive list)
  - [ ] Auth & Profile setup (SMS code `111111`, name, photo, gender, smoking)
  - [ ] Catalog of routes (filter by city/region, suggest route)
  - [ ] Route details & map view
  - [ ] Driver subscription flow & car profile creation
  - [ ] Passenger search & booking (10-min countdown, mock payment, reveal contacts)
  - [ ] In-app Chat with text & image attachments
  - [ ] My Trips (driver & passenger tabs, archive, repeat booking)
  - [ ] Reviews system (with "5 звезд, нет отзывов" fallback)
  - [ ] Admin panel (staff, route publish/unpublish, suggestions)
- [ ] Test build (Windows/web + APK generation).
- [ ] Prepare archive and delivery bundle instructions.
