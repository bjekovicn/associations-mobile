# Pipeline za Android Release

Ovaj dokument opisuje kako da ručno pokrenete build i publish aplikacije na Google Play Store direktno iz GitHub-a.

## Automatske CI provere

Pored ručnog release workflow-a, projekat sada ima i poseban `Mobile CI` workflow koji se pokreće na svaki `push` i `pull_request`. On pre release-a proverava `flutter analyze`, regularne testove i Android integration testove, tako da probleme možete uhvatiti ranije, pre nego što uopšte pokrenete publish.

## Arhitektura workflow-a

Release workflow koristi **4 joba** koji rade paralelno radi maksimalne brzine:

```
┌─────────────────────┐  ┌──────────────────┐  ┌──────────────────────┐
│ integration-tests   │  │ quality-checks   │  │ build-android-release│
│ (emulator, ~10 min) │  │ (analyze + test) │  │ (AAB build, ~8 min)  │
│ OPCIONI (default ON)│  │ OPCIONI          │  │ OBAVEZAN             │
└────────┬────────────┘  └────────┬─────────┘  └───────────┬──────────┘
         │                        │                        │
         └────────────────────────┼────────────────────────┘
                                  ▼
                     ┌────────────────────────┐
                     │ deploy-to-play         │
                     │ (upload AAB + notes)   │
                     │ OPCIONI                │
                     └────────────────────────┘
```

- **integration-tests** — Pokreće Android emulator i integration testove. Uključen po defaultu, može se isključiti kvačicom.
- **quality-checks** — Pokreće `flutter analyze` i `flutter test`. Kontroliše se opcijom `Run analyze and tests`.
- **build-android-release** — Gradi release AAB i čuva ga kao artifact.
- **deploy-to-play** — Preuzima AAB artifact, čita release notes iz `whatsnew/` direktorijuma i šalje sve na Google Play.

## Kako pokrenuti Release

1. Ažurirajte release notes u `whatsnew/` direktorijumu (videti sekciju ispod).
2. Otvorite vaš GitHub repozitorijum u browseru.
3. Kliknite na tab **Actions** u gornjem meniju.
4. Sa leve strane, u listi Workflows, kliknite na **Android Release Build**.
5. Sa desne strane videćete dugme **Run workflow**. Kliknite na njega.

## Opcije za Publish

Kada kliknete na **Run workflow**, otvoriće se meni sa sledećim opcijama:

- **App version (e.g. 2.2.0):**
  - Unesite verziju aplikacije koja će biti vidljiva korisnicima na Google Play-u (npr. `2.2.0`).
  - Ostavite prazno da se koristi verzija iz `pubspec.yaml`.
  - Interni `versionCode` se automatski izračunava iz GitHub run broja + offset i ne može se ručno menjati.

- **Run Android integration tests (emulator):**
  - `Check` (štiklirano, default): Pokreće integration testove na Android emulatoru paralelno sa build-om.
  - `Uncheck`: Preskače integration testove. Korisno kada želite brz release bez čekanja na emulator (~10 min uštede).

- **Run analyze and tests:**
  - `Check` (štiklirano, default): Pokreće `quality-checks` job (`flutter analyze` + `flutter test`) paralelno sa ostalim jobovima.
  - `Uncheck`: Preskače quality-checks job.

- **Deploy to Google Play:**
  - Izaberite track na koji želite da pošaljete aplikaciju, ili `none` da preskočite deploy:
    - `none` (Default - samo pravi AAB artifact, ne šalje na Store)
    - `internal` (Interno testiranje - Najbrže, za vas i tim)
    - `closed-testing` (Zatvoreno testiranje - samo pozvani testeri / email lista)
    - `open-testing` (Otvoreno testiranje - javno testiranje preko Play Store-a)
    - `production` (Produkcija - Live verzija za sve korisnike)

## Pokretanje

Nakon što podesite opcije, kliknite na zeleno dugme **Run workflow**.

---

## Release Notes (What's New)

Release notes se automatski šalju na Google Play pri svakom deploy-u. Lokalizovani su za sva 3 jezika aplikacije.

### Kako ažurirati

Pre pokretanja release workflow-a, izmenite fajlove u `whatsnew/` direktorijumu:

| Fajl | Jezik | Google Play lokalizacija |

| `whatsnew/whatsnew-en-US` | Engleski | English (United States)
| `whatsnew/whatsnew-de-DE` | Nemački | Deutsch (Deutschland)
| `whatsnew/whatsnew-sr` | Srpski | Srpski

### Pravila

- Svaki fajl je običan tekst (bez markdown-a ili HTML-a).
- **Maksimalno 500 karaktera** po fajlu (Google Play ograničenje).
- Commit-ujte izmenjene fajlove na granu sa koje pokrećete release.
- Workflow automatski čita ove fajlove i šalje ih na Google Play zajedno sa AAB-om.

### Primer

`whatsnew/whatsnew-sr`:

```
Dodate nove kategorije asocijacija.
Poboljšana brzina učitavanja.
Ispravljena greška pri promeni jezika.
```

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
