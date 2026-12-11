# Koppla Astralaus till Supabase

Astralaus kan publiceras som en statisk GitHub Pages-sida. Supabase hanterar gemensam lagring, direktpublicering och admininloggning.

## Konfigurera projektet

1. Skapa ett Supabase-projekt.
2. Skapa ditt admin-konto under **Authentication → Users** (lägg till användaren med e-post och lösenord).
3. Öppna SQL Editor och kör innehållet i `supabase/schema.sql`.
4. Kopiera admin-kontots User UID och kör den sista `insert`-raden i SQL-filen med UID:t ifyllt.
5. Hämta projektets URL och anon/public key under **Project Settings → API** och fyll i `supabase-config.js`.
6. Publicera ändringarna till GitHub Pages. Adminpanelen finns på `/admin.html`.

Anon/public key är avsedd att finnas i webbläsarkod. Lägg aldrig in en `service_role`- eller secret key där. Databasens RLS-regler begränsar borttagning till UID:n som finns i `astralaus_admins`.

## Beteende

- Besökare kan läsa och publicera hälsningar direkt.
- En hälsning visas för andra så snart den har sparats.
- Endast administratörskonton kan ta bort hälsningar.
- Borttagning är permanent.
- Filtret **Dina stjärnor** känner igen hälsningar du skickat i den aktuella webbläsarsessionen.
