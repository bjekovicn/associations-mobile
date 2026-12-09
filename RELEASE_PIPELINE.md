# Pipeline za Android Release

Ovaj dokument opisuje kako da ručno pokrenete build i publish aplikacije na Google Play Store direktno iz GitHub-a.

## Automatske CI provere

`.github/workflows/ci.yml` se pokreće na push na `main`/`develop` i na svaki pull request: pravila, `flutter analyze` i `flutter test`. Izmjene samo u `*.md`, `docs/` i `whatsnew/` ga ne pokreću.

## Workflow

Koraci nisu u ovom repozitorijumu: `.github/workflows/ci.yml` i `android-release.yml` samo
pozivaju dijeljene workflow-e iz `flutter-guidelines` (`@main`), pa svaka izmjena tamo
odmah važi i ovdje. Pravila za brzinu i sigurnost su u `guidelines/docs/ci.md`.

- **guard** (sekunde): provjerava ulaze. Closed testing, open testing i production idu
  samo sa `main` ili `develop`.
- **quality-checks**: guidelines najnoviji, pravila, `flutter analyze`, `flutter test`.
  Ide paralelno sa buildom.
- **build**: potpisani AAB samo za telefone (arm, arm64), sa provjerom 16 KB poravnanja.
  NDK, CMake, Gradle, Flutter i pub su keširani. Fajlovi van gita (`.env`, Firebase)
  dolaze iz `tool/ci/restore_config.sh`.
- **deploy**: šalje AAB i release notes iz `whatsnew/` na Play.
- **tag**: poslije uspješnog deploya pravi tag `v<verzija>+<build>` i GitHub Release.

Gradle i NDK keš se upisuju samo sa `main`, zato release pokreći sa `main`.

## Kako pokrenuti release

Iz terminala, sa `main` koji je isti kao na GitHub-u:

```sh
tool/release.sh internal
tool/release.sh closed-testing
tool/release.sh production inProgress 0.2   # postepeni rollout na 20 %
```

Ili na GitHub-u: **Actions → Android Release Build → Run workflow**.

| Ulaz | Vrijednosti | Default |
|------|-------------|---------|
| `track` | `skip`, `internal`, `closed-testing`, `open-testing`, `production` | `internal` |
| `release_status` | `completed`, `draft`, `inProgress` (postepeni rollout) | `completed` |
| `user_fraction` | `0.01`–`0.99`, samo uz `inProgress` | prazno |
| `version` | naziv verzije, prazno = iz `pubspec.yaml` | prazno |
| `run_checks` | `true`/`false` | `true` |

`closed-testing` je Play track `alpha`, `open-testing` je `beta`. versionCode je
GitHub run broj + `ANDROID_BUILD_NUMBER_OFFSET`.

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
