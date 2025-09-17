# Plavi Orašar – MVP (Render.com prilagođeno)

Ovo je kompletan projekt: **backend (Node.js/Express + PostgreSQL)** i **mobilna aplikacija (Flutter)**,
prilagođen za **Render.com** besplatni hosting.

## Kako deployati na Render (sažetak)
1. Napravi GitHub repo i pushaj ovaj sadržaj.
2. Na Renderu: New → **PostgreSQL** (Free). Kopiraj `DATABASE_URL` (External Connection).
3. Na Renderu: New → **Web Service** (poveži GitHub repo).
   - Build: `npm install && npm run build`
   - Start: `npm start`
   - Env vars: `DATABASE_URL`, `SMTP_HOST`, `SMTP_PORT`, `SMTP_SECURE`, `SMTP_USER`, `SMTP_PASS`, `SMTP_FROM`
4. U Web Service → **Shell**: `npm run migrate` (inicijalizira tablice i 4 sektora).
5. Test: `https://tvoj-projekt.onrender.com/api/sectors` vraća JSON.
6. Buildaj Android APK: `flutter build apk --dart-define=API_URL=https://tvoj-projekt.onrender.com`

Detaljne upute imamo u chatu. Ne commitaj `.env`—koristi `.env.example` i Render env varijable.
