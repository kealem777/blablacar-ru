# Project Standards: БЛАБЛАКАР.РУ

## 1. Storage & Locations
- All development files, caches, and build outputs MUST be on Drive `D:`.
- Main project path: `D:\Projects\БЛАБЛАКАР.РУ`.
- Mobile App (Flutter): `D:\Projects\БЛАБЛАКАР.РУ\mobile_app`.
- Backend (Node.js/Supabase/REST): `D:\Projects\БЛАБЛАКАР.РУ\backend`.

## 2. Architecture & Documentation
- Context & tracking folder: `docs/`.
  - `docs/architecture.md` - architecture, schema, api endpoints.
  - `docs/progress.md` - completed tasks, active tasks, upcoming milestones.
  - `docs/notes.md` - launch commands, test accounts, run instructions.

## 3. Security
- NEVER commit secrets, tokens, API keys, service roles, or passwords.
- All secrets go to `.env` or `docs/private/`.
- Pre-commit audit: verify `git status` and `git diff` before committing.
