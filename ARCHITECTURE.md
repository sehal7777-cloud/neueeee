# Architektur

## Leitlinien
1. Ein Supabase/PostgreSQL-Backend für Web und Mobile.
2. RLS als maßgebliche Datenzugriffskontrolle.
3. `scope_type` und `scope_id` trennen private Hausbereiche von öffentlichen Nachbarschaften.
4. Premium-Entitlements werden serverseitig aus vertrauenswürdigen Abrechnungsdaten abgeleitet.
5. Mobile und Web teilen API-Verträge und TypeScript-Domänenmodelle.

## Datenfluss
Client → Supabase Auth → Postgres mit RLS.
Schreiboperationen mit erhöhten Rechten laufen später über geprüfte Server-Endpunkte.
