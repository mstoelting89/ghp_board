# CLAUDE.md

Diese Datei gibt Claude Code (claude.ai/code) Hinweise für die Arbeit mit dem Code in diesem Repository.

## Repository-Aufbau

- Das Verzeichnis ist ein Wrapper-Repo (`origin: mstoelting89/ghp_board`).
- `frontend/` ist ein **eigenständiges, verschachteltes Git-Repo** (`mstoelting89/ghp_board_frontend`). Dort liegt die gesamte Webseite, und dort wird committet. Git-Befehle deshalb aus `frontend/` heraus ausführen.
- Das frühere Spring-Boot-Backend wurde entfernt. Der Code ist weiterhin auf GitHub unter `mstoelting89/ghp_board_backend`.
- `JSON_Stand_*/` ist der Roh-Export der alten Datenbank. Er enthält personenbezogene Daten (Nutzer-E-Mails, Tokens) und darf **nie committet oder nach `public/` kopiert** werden.

## Befehle (in `frontend/`)

```
./start.sh            # Docker: Build + nginx → http://localhost:8080
./start.sh dev        # Docker: Vite-Dev-Server mit Hot-Reload → http://localhost:5173
./start.sh stop
npm run dev | build | preview | lint
npm run convert-export -- ../JSON_Stand_2026-06-20   # Export → public/data + public/upload/images
```

Es gibt keine Tests. Prüfen lässt sich die Seite mit `npm run lint`, `npm run build` und einem Blick im Browser.

## Architektur

- Vite 8, Vue 3.5 (Options API), vue-router 5, Pinia, Bootstrap 5.3, FontAwesome 6.
  - FontAwesome bewusst **nicht** auf v7 heben: v7 stellt Icons standardmäßig mit fester Breite dar und verändert damit das Layout.
- **Daten:** `src/service/*Service.js` laden statische JSON-Dateien über `loadJson()` (`src/service/loadJson.js`) aus `public/data/`. Die Stores in `src/stores/` (Pinia) halten sie. Die JSON-Struktur entspricht den früheren API-Antworten (`blogImages: [{id, url}]`, `instrumentImage: url`). Bilder sind statische Dateien unter `public/upload/images/`.
- **Seiten:** Die Routen sind `/`, `/satzung` und `/impressum`; alle anderen Pfade (auch die früheren `/login` und `/dashboard`) leiten auf `/` um.
  - Die Startseite `src/views/Home.vue` setzt sich aus den Komponenten in `src/components/landing-page/` zusammen.
- **Kontakt:** `src/components/ContactModal.vue` verschickt über `mailto:` (kein Backend). Die Bewerben-/Spenden-Sidebar sitzt in `src/components/navigation/Navigation.vue`.
- **Oberste Regel:** Das Aussehen der Seite entspricht dem Stand von Commit `79000bb` (bis auf den entfernten Footer-Link „Mitglieder-Login“) und soll sich nicht ungewollt ändern.
  - Bei Abhängigkeits-Updates auf CSS-Nebenwirkungen achten. Beispiel: FontAwesome 6 setzt `box-sizing: content-box` auf SVGs; die Social-Icons in `Home.vue` setzen deshalb ausdrücklich `border-box`.
- **Bekannte, aus dem Original übernommene Eigenheiten:**
  - Der Fade-in-Scroll-Handler in `Home.vue` (`splice` in `forEach`) löst je nach Timing nicht für alle Elemente aus.
  - Das Instrument-Modal lässt sich nicht per Klick daneben oder per Escape schließen.
- UI-Texte und Kommentare sind auf Deutsch.

## Docker und Deployment

- Docker in `frontend/`:
  - `Dockerfile` ist ein Multi-Stage-Build: `node:24-alpine` baut, `nginx:alpine` liefert aus, mit SPA-Fallback in `nginx.conf`.
  - `Dockerfile.dev` startet den Vite-Dev-Server.
  - `docker-compose.yml` hat die Profile `prod` und `dev`.
- `bin/live-deploy.sh` führt `npm ci && npm run build` aus und kopiert `dist/` per `scp` auf den SSH-Host `ionos-vps` (`/var/www/html`, der vorherige Stand bleibt als `dist_old` erhalten).
