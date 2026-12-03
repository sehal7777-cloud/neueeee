# Premium und Freemium

## Tarifentwurf
- Basis: 0 €/Monat
- Bewohner Premium: 4,99 €/Monat oder später Jahresoption
- Verwaltung: ab 29,90 €/Monat, abhängig von Objekten und Umfang

Preise sind Konzeptwerte und vor Launch markt-, steuer- und rechtsseitig zu validieren.

## Feature-Entitlements
`feature_entitlements` enthält Plan-zu-Funktion-Zuordnungen. Die Tabelle ist nur lesbar für angemeldete Benutzer. Sie darf nicht allein die Entscheidung über individuelle Zugriffsrechte treffen.

## Zahlungsintegration
Noch nicht enthalten: echter Checkout, Zahlungsanbieter-Webhooks, Kündigungsportal, Rechnungen, Steuern und Rückerstattungen.
Bei Integration:
1. Checkout serverseitig erzeugen.
2. Webhook-Signatur verifizieren.
3. Event-ID idempotent in `subscription_events` speichern.
4. Subscription-Status serverseitig aktualisieren.
5. Premium-Funktionen serverseitig prüfen.
6. Bei Kündigung oder Zahlungsausfall definierte Kulanz- und Downgrade-Regeln anwenden.

Service-Role-Key ausschließlich in geschützter Serverumgebung.
