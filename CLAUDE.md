# CLAUDE.md

Diese Datei gibt Claude Code (claude.ai/code) Hinweise für die Arbeit mit dem Code in diesem Repository.

## Repository-Aufbau

- Das Verzeichnis ist ein Wrapper-Repo (`origin: mstoelting89/ghp_board`).
- `frontend/` ist ein **eigenständiges, verschachteltes Git-Repo** (`mstoelting89/ghp_board_frontend`). Dort liegt die gesamte Webseite, und dort wird committet. Git-Befehle deshalb aus `frontend/` heraus ausführen.
- Das frühere Spring-Boot-Backend wurde entfernt. Der Code ist weiterhin auf GitHub unter `mstoelting89/ghp_board_backend`.
- `JSON_Stand_*/` ist der Roh-Export der alten Datenbank. Er enthält personenbezogene Daten (Nutzer-E-Mails, Tokens) und darf **nie committet oder nach `public/` kopiert** werden.

## Zwei Stände parallel

- `/` – alter Stand, eingefroren aus Commit `e92a3aa`, Quellcode in `frontend/legacy/` (nicht weiterentwickeln). Er wird mit `vite.legacy.config.js` gebaut und teilt sich `src/assets` und `public/` mit der neuen Seite.
- `/site/rework/` – überarbeitete Seite (`frontend/src/`). Der Basispfad steht in `APP_BASE` in `vite.config.js`. Die Testversion bekommt automatisch `noindex` und eine `.htaccess`.
  - Absolute Pfade aus den Daten immer über `withBase()` (`src/service/loadJson.js`) auflösen. Interne Links nur per `router-link`.
- `npm run build` baut beide Stände nacheinander in ein gemeinsames `dist/`. Der Livegang der neuen Seite ist in `frontend/legacy/README.md` beschrieben.

## Befehle (in `frontend/`)

```
./start.sh            # Docker: Build + nginx → http://localhost:8080/ (alt) und /site/rework/ (neu)
./start.sh dev        # Docker: Vite-Dev-Server mit Hot-Reload → http://localhost:5173/site/rework/
./start.sh stop
npm run dev | dev:legacy | build | build:rework | preview | lint
npm run convert-export -- ../JSON_Stand_2026-06-20   # Export → public/data + public/upload/images
```

Es gibt keine Tests. Prüfen lässt sich die Seite mit `npm run lint`, `npm run build` und einem Blick im Browser.

## Architektur

- Vite 8, Vue 3.5 (Options API), vue-router 5, Pinia, Bootstrap 5.3 (nur CSS-Reset/Grid/Modals), FontAwesome 6, Open Sans selbst gehostet (`@fontsource-variable/open-sans`).
  - FontAwesome bewusst nicht auf v7 heben: v7 stellt Icons standardmäßig mit fester Breite dar.
- **Gestaltung:** Design-Variablen und wiederverwendbare Klassen stehen in `src/assets/styles/main.css`, z. B. `--ghp-red`, `.ghp-container`, `.ghp-section(--alt)`, `.ghp-title`, `.ghp-btn`, `.ghp-track` und `.legal`.
  - Die Grundschrift wächst fließend über `html { font-size: clamp(…) }`. Deshalb Größen in `rem` angeben.
  - Es dürfen keine externen Ressourcen (CDNs, Fonts, Skripte) eingebunden werden. Die Seite lädt bewusst nichts von Drittanbietern.
- **Einblenden beim Scrollen:** Die Direktive `v-reveal` (`src/directives/reveal.js`, Werte `'left'`/`'right'`, sonst von unten) arbeitet mit IntersectionObserver und `transform`. Horizontaler Überlauf ist zusätzlich per `overflow-x: clip` auf `html/body` verhindert.
- **Daten:** `src/service/*Service.js` laden über `loadJson()` statische JSON-Dateien aus `public/data/`, die Pinia-Stores in `src/stores/` halten sie.
  - Die Struktur entspricht den früheren API-Antworten (`blogImages: [{id, url}]`, `instrumentImage: url`).
  - Die Bilder liegen unter `public/upload/images/`. `convert-export` verkleinert sie auf macOS auf 1600 px und stellt YouTube-Links auf `youtube-nocookie.com` um.
- **Zentrale Angaben:** Kontakt-E-Mail, Adresse, Spendenkonto und Social Links stehen in `src/config/site.js`.
  - `openPanel('apply'|'donate')` aus `src/config/panels.js` öffnet die Panels der Navigation von überall.
- **Seiten:** Die Routen sind `/`, `/satzung` und `/impressum`; alles andere leitet auf `/` um. `App.vue` rendert Navigation, `<main>`, die schwebenden Social Links und den Footer für alle Seiten.
  - Die Startseite `src/views/Home.vue` setzt sich aus den Komponenten in `src/components/landing-page/` zusammen.
  - Blog und Instrumente nutzen `CardTrack.vue`, eine horizontale Liste mit Pfeilen.
- **Modals:** Bootstrap-Modals müssen per `<Teleport to="body">` gerendert werden, sonst liegen sie unter dem Backdrop (siehe `BlogShowModal.vue`).
- **Kontakt** läuft nur über `mailto:`-Links. Ein Formular gibt es nicht.
- Das Redesign und offene inhaltliche Punkte (Impressum usw.) sind in `frontend/docs/REDESIGN.md` beschrieben.
- UI-Texte und Kommentare sind auf Deutsch.

## Docker und Deployment

- Docker in `frontend/`:
  - `Dockerfile` ist ein Multi-Stage-Build: `node:24-alpine` baut, `nginx:alpine` liefert aus, mit SPA-Fallback in `nginx.conf`.
  - `Dockerfile.dev` startet den Vite-Dev-Server.
  - `docker-compose.yml` hat die Profile `prod` und `dev`.
- `bin/live-deploy.sh` führt `npm ci && npm run build` aus und kopiert `dist/` per `scp` auf den SSH-Host `ionos-vps` (`/var/www/html`, der vorherige Stand bleibt als `dist_old` erhalten).
