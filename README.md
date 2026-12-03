# Hauskreis 24 – Starter 0.1.0

Monorepo-Starter für eine Community-Plattform mit Next.js (Web), Expo (Mobile) und Supabase (Backend).

## Voraussetzungen
- Node.js 20+
- pnpm 9+
- Supabase-Projekt (für Anmeldung und Datenbank)
- Für Mobile: Expo Go oder iOS Simulator / Android Emulator

## Installation
```bash
pnpm install
cp .env.example apps/web/.env.local
```
Trage `NEXT_PUBLIC_SUPABASE_URL` und `NEXT_PUBLIC_SUPABASE_ANON_KEY` in `apps/web/.env.local` ein.

## Datenbank einrichten
1. Lege ein Supabase-Projekt an.
2. Öffne den SQL Editor.
3. Führe `supabase/migrations/0001_initial.sql` vollständig aus.
4. Führe danach `supabase/migrations/0002_platform_modules_and_premium.sql` aus.
5. Optional: `supabase/seed.sql` für lokale Beispieldaten (nur mit vorhandenen User-IDs anpassen).

## Web starten
```bash
pnpm dev:web
```
Öffne http://localhost:3000.

## Mobile starten
```bash
pnpm dev:mobile
```

## Sicherheitsregeln
- Niemals den Supabase Service-Role-Key in Browser oder Mobile App verwenden.
- RLS ist für alle anwendungsbezogenen Tabellen aktiviert.
- Private Hausdaten sind nur für aktive Mitglieder sichtbar.
- Öffentliche Nachbarschaften gewähren keinen Zugriff auf private Hausdaten.
- Premium-Status wird serverseitig geprüft; UI-Flags sind keine Zugriffskontrolle.

## Enthaltene Module
- Authentifizierte Benutzerprofile (Grundlage)
- Häuser, Wohneinheiten und Mitgliedschaften
- Private Haus- und öffentliche Nachbarschafts-Scopes
- Beiträge und Kommentare
- Abonnements als Datenmodell (Zahlungsanbieter noch nicht integriert)
- API-Route für Feed-Abfrage
- Erste Web-Dashboard-Oberfläche
- Expo Mobile-Grundgerüst

## Noch nicht produktionsfertig
Dies ist ein technischer Startpunkt, kein fertiger oder sicherheitsgeprüfter Markteinführungsstand. Vor realen Nutzerdaten sind insbesondere Penetrationstest, Datenschutzprüfung, E-Mail-/Passwort-Wiederherstellung, Moderation, Rate Limits, Backups, Upload-Scanning und vollständige Testabdeckung erforderlich.

## Premium
- `/pricing` zeigt die Tarifübersicht.
- `/premium` zeigt die Premium-Landingpage.
- `0002_platform_modules_and_premium.sql` ergänzt Chat-, Event-, Ticket-, Marktplatz-, Moderations- und Entitlement-Tabellen.
- Echte Zahlungsabwicklung ist noch nicht aktiviert; Preise sind Konzeptwerte.
