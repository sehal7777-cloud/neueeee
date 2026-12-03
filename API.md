# API-Spezifikation v1

Alle Endpunkte unter `/api/v1`. Authentifizierung über Supabase Bearer Token.

| Methode | Pfad | Zweck |
|---|---|---|
| GET | `/feed?scopeType=building&scopeId=<uuid>` | Beiträge für einen erlaubten Scope |
| POST | `/posts` | Beitrag erstellen; RLS prüft Schreibrecht |
| GET | `/buildings` | Häuser, zu denen der Nutzer Zugang hat |
| GET | `/neighborhoods` | Öffentliche Nachbarschaften / Mitgliedschaften |
| POST | `/memberships/request` | Beitrittsanfrage |
| GET | `/me` | Profil des angemeldeten Nutzers |
| POST | `/ai/ask` | Später: KI-Anfrage mit serverseitiger Berechtigungsprüfung |

## Fehlerformat
```json
{ "error": { "code": "BAD_REQUEST", "message": "Ungültige Eingabe" } }
```

## Regeln
- UUIDs validieren.
- Eingaben serverseitig validieren.
- Keine Service-Role-Schlüssel im Client.
- Pagination verpflichtend für Listen.
- Schreiboperationen idempotent gestalten, wo sinnvoll.
