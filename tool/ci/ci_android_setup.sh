#!/usr/bin/env bash
# CI only. Prepares the two git-ignored Android files a release build needs,
# WITHOUT touching the app's real configuration:
#  * android/app/google-services.json: when the real file is absent (it is
#    kept out of the public repo), a copy is generated from the same public
#    Firebase client values the app already ships in
#    lib/first/firebase_options.dart (project quranapp-52f65). The app itself
#    initialises Firebase from firebase_options.dart.
#  * android/key.properties: when absent, a throwaway keystore is generated
#    for this run only. APKs signed with it are for testing; they cannot
#    update the Play Store install (different signature).
set -euo pipefail
cd "$(dirname "$0")/../.."

if [ ! -f android/app/google-services.json ]; then
  echo "CI: generating android/app/google-services.json from firebase_options.dart"
  cat > android/app/google-services.json <<'JSON'
{
  "project_info": {
    "project_number": "286918907723",
    "firebase_url": "https://quranapp-52f65-default-rtdb.firebaseio.com",
    "project_id": "quranapp-52f65",
    "storage_bucket": "quranapp-52f65.firebasestorage.app"
  },
  "client": [
    {
      "client_info": {
        "mobilesdk_app_id": "1:286918907723:android:c85948318cd45e4f2cbace",
        "android_client_info": { "package_name": "com.al_thaqalayn" }
      },
      "oauth_client": [],
      "api_key": [ { "current_key": "AIzaSyCUGLXOEgZLDCLKoBqwJKBXKsEEXCOSs3M" } ],
      "services": { "appinvite_service": { "other_platform_oauth_client": [] } }
    }
  ],
  "configuration_version": "1"
}
JSON
fi

if [ ! -f android/key.properties ]; then
  echo "CI: no key.properties, generating a throwaway CI keystore"
  ks="$RUNNER_TEMP/ci-throwaway.jks"
  keytool -genkeypair -v -keystore "$ks" -storetype JKS -alias ci \
    -keyalg RSA -keysize 2048 -validity 3650 \
    -storepass ci-password -keypass ci-password \
    -dname "CN=CI test build, O=Al-Thaqalayn CI" >/dev/null
  cat > android/key.properties <<PROPS
storePassword=ci-password
keyPassword=ci-password
keyAlias=ci
storeFile=$ks
PROPS
fi
