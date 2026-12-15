# Backstage als eigene Website mit Login

In diesem Ordner liegt alles, was du brauchst:

- `index.html`: die App mit Login
- `bericht.html`: das Berichtsheft
- `supabase-setup.sql`: legt die Tabelle für deine Daten an

## 1. Supabase vorbereiten (einmalig, ca. 5 Minuten)

1. Öffne dein Projekt **Backstage** im Supabase-Dashboard.
2. Geh links auf **SQL Editor** und dann auf **New query**. Kopier den Inhalt von `supabase-setup.sql` hinein und klick auf **Run**. Damit ist die Tabelle `backstage_docs` angelegt. Jede Person kann darin nur ihre eigenen Daten sehen.
3. Prüf unter **Authentication → Sign In / Providers**, ob **Email** aktiviert ist. Das ist normalerweise schon so.

## 2. Website hochladen

Am einfachsten geht es mit **Netlify Drop** (kostenlos):

1. Öffne https://app.netlify.com/drop und melde dich an.
2. Zieh den entpackten Ordner `backstage-web` auf die Seite.
3. Nach ein paar Sekunden bekommst du eine Adresse wie `https://irgendwas.netlify.app`. Unter „Site configuration“ kannst du den Namen ändern.

GitHub Pages geht genauso: Lad die Dateien in ein Repository hoch und schalte unter **Settings → Pages** die Veröffentlichung ein.

## 3. Adresse bei Supabase eintragen

Unter **Authentication → URL Configuration**:

- Bei **Site URL** trägst du deine neue Adresse ein, z. B. `https://backstage-azubi.netlify.app`.
- Unter **Redirect URLs** fügst du dieselbe Adresse noch einmal hinzu.

Das ist wichtig, weil die Links in den Bestätigungs- und Passwort-Mails sonst nicht zu deiner App führen.

## 4. Fertig

Öffne deine Adresse, klick auf **Registrieren**, bestätige die E-Mail und melde dich an. Fortschritt und Berichtsheft werden jetzt in Supabase gespeichert und sind auf jedem Gerät da, auf dem du dich anmeldest.

**Hinweise**

- Der Schlüssel in der App ist der *publishable key*. Er darf öffentlich sein, weil der Zugriffsschutz in der Datenbank sitzt. Den *secret key* gibst du nie heraus.
- Supabase verschickt im kostenlosen Tarif nur wenige Mails pro Stunde. Wenn viele Azubis die App nutzen sollen, richte unter **Authentication → Emails → SMTP Settings** einen eigenen Mailversand ein.
- Fortschritt aus der Claude-Version wird nicht automatisch übernommen, weil das zwei getrennte Speicher sind.
