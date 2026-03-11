# Pipeline za Android Release

Ovaj dokument opisuje kako da ručno pokrenete build i publish aplikacije na Google Play Store direktno iz GitHub-a.

## Kako pokrenuti Release

1. Otvorite vaš GitHub repozitorijum u browseru.
2. Kliknite na tab **Actions** u gornjem meniju.
3. Sa leve strane, u listi Workflows, kliknite na **Android Release Build**.
4. Sa desne strane videćete dugme **Run workflow**. Kliknite na njega.

## Opcije za Publish

Kada kliknete na **Run workflow**, otvoriće se meni sa sledećim opcijama:

- **Use workflow from:**
  - Ostavite na `main` (ili grani koju želite da deploy-ujete).

- **Optional Android versionCode override:**
  - Ostavite prazno da se broj verzije generiše automatski.

- **Run analyze and tests:**
  - `Check` (štiklirano): Pokreće testove pre build-a (preporučeno).
  - `Uncheck`: Preskače testove (samo za hitne fixeve).

- **Upload the generated AAB to Google Play:**
  - **OBAVEZNO ŠTIKLIRATI** ako želite da se aplikacija pojavi na Google Play-u.
  - Ako nije štiklirano, workflow će samo napraviti `.aab` fajl (artifact) koji možete skinuti sa GitHub-a, ali ga neće poslati na Store.

- **Google Play track:**
  - Izaberite gde želite da pošaljete aplikaciju:
    - `internal` (Interno testiranje - Najbrže, za vas i tim)
    - `alpha` (Closed Testing - Zatvoreno, za testere sa email liste)
    - `beta` (Open Testing - Javno testiranje, svako može da pristupi)
    - `production` (Produkcija - Live verzija za sve korisnike)

## Pokretanje

Nakon što podesite opcije, kliknite na zeleno dugme **Run workflow**.

---

## ⚠️ Podešavanje (Jednokratno)

Da bi opcija "Upload to Google Play" radila, morate imati podešen **Service Account**.

### 1. Kreiranje Service Account-a (Google Cloud Console)
1. Idite na Google Cloud Console projekat povezan sa vašom aplikacijom.
2. Idite na **IAM & Admin** -> **Service Accounts**.
3. Kliknite **Create Service Account**.
4. Dajte mu ime (npr. `github-actions-deployer`).
5. Dodelite mu rolu **Service Account User**.
6. Kliknite **Done**.
7. Kliknite na tri tačkice pored novog naloga -> **Manage keys**.
8. **Add Key** -> **Create new key** -> **JSON**.
9. Sačuvajte fajl na kompjuter (npr. `api-key.json`).

### 2. Povezivanje sa Google Play Console
1. Idite na **Google Play Console** -> **Users and permissions**.
2. Kliknite **Invite new users**.
3. Unesite email adresu Service Account-a koji ste upravo napravili (završava se na `@...iam.gserviceaccount.com`).
4. U tabu **App permissions**, dodajte vašu aplikaciju.
5. U tabu **Account permissions**, dajte mu **Admin** prava (ili bar "Releases" -> sve opcije za release).
6. Kliknite **Invite user**.

### 3. Dodavanje u GitHub Secrets
1. Otvorite `api-key.json` fajl u tekst editoru.
2. Kopirajte ceo sadržaj.
3. Pretvori sadržaj u Base64 format (možete koristiti online konverter ili terminal).
4. Idite na GitHub Repo -> **Settings** -> **Secrets and variables** -> **Actions**.
5. Napravite novi secret: `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON_B64`.
6. Nalepite Base64 string unutra.

**Napomena:** Prvi release aplikacije (inicijalni upload) se MORA uraditi ručno kroz Play Console. Tek nakon toga ovaj automatizovani proces može da radi update-ove.
