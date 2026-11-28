# Persistent Android development signing

The existing automatic PR builds use throwaway debug keys. A separate, manual main-branch mode re-signs the exported APK using a private persistent development certificate and verifies its SHA-256 fingerprint before publishing. The private key is never part of Git, APK artifacts, or diagnostic logs. This is not Play Store signing.

## One-time owner setup (locally, outside the repository)

Use JDK keytool in a trusted terminal. Keep the keystore and its backup private. Choose a strong unique password; do not paste it into ChatGPT or commit it.

```powershell
keytool -genkeypair -storetype PKCS12 -keystore ryu-dev.p12 -alias ryu-dev -keyalg RSA -keysize 3072 -validity 10000 -dname "CN=Roads Yet Unknown Development"
keytool -list -v -keystore ryu-dev.p12 -alias ryu-dev
[Convert]::ToBase64String([IO.File]::ReadAllBytes((Resolve-Path .\ryu-dev.p12)))
```

Save the Base64 result as repository Actions secret `RYU_DEV_KEYSTORE_B64`, the keystore password as secret `RYU_DEV_KEYSTORE_PASSWORD`, and the SHA256 certificate fingerprint printed by keytool as repository Actions variable `RYU_DEV_CERT_SHA256`. Use the same key and store password. Do not send the Base64 value or key/password in chat. Back up the key securely offline.

Settings > Secrets and variables > Actions. Review who has repository write access and protect main; workflow editors could access repository secrets in future workflows. Restrict signing to a protected environment if the team's permissions require stronger isolation.

After the workflow is merged into main, open Actions > Android prototype APK > Run workflow, select main, and enable stable_signing. Missing credentials or fingerprint mismatch fail the build; the mode does not silently fall back to a temporary key. The artifact name contains stable-dev. Automatic test builds never request the signing secrets.

## Upgrade limitations

The package ID remains com.foxeygames.roadsyetunknown.dev. A device with a previous temporary-signed APK cannot normally upgrade to the first persistent-signed build. Back up saves before uninstalling; no verified export/import flow exists yet. Once the persistent build is installed, subsequent builds with the same certificate and nondecreasing version code can normally update in place. Do not replace it with a temporary build. Test an actual two-version update and save roundtrip before claiming success.

## Validation

Verify artifact SIGNATURE.txt matches the pinned public fingerprint, SIGNING_MODE.txt says persistent-development, manifest package/version code match, and verify on a physical Android device. The owner setup and a two-version install test are still outstanding.

## Portable save transfer (0.2.1 candidate)

The new in-game Save transfer menu exports the last saved world as a text code. Keep a private external copy before uninstalling, then import from the title menu and select Continue. The 0.2.1 implementation is pending validation; older builds lack this menu. It is not cloud sync or a guaranteed migration from previously temporary-signed builds.
