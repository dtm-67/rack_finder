#!/bin/bash
# Makes the key that signs uploads to Google Play. Run it once, in a terminal.
# The password is typed here and saved only in android/key.properties, which
# git ignores.
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."

# Outside the repository, so it can never be committed.
store="${1:-$(cd .. && pwd)/signing/upload-keystore.jks}"
properties=android/key.properties
keytool="/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/keytool"
[ -x "$keytool" ] || keytool=keytool

for file in "$store" "$properties"; do
  if [ -e "$file" ]; then
    echo "$file already exists. Nothing was changed."
    exit 1
  fi
done

echo "Choose a password: 8 or more letters, numbers or . _ - characters."
read -rsp "Password: " password; echo
read -rsp "Same password again: " again; echo
if [ "$password" != "$again" ]; then
  echo "The passwords are different. Nothing was changed."
  exit 1
fi
if ! [[ "$password" =~ ^[A-Za-z0-9._-]{8,}$ ]]; then
  echo "That password is too short or has other characters. Nothing was changed."
  exit 1
fi

mkdir -p "$(dirname "$store")"
UPLOAD_PASSWORD="$password" "$keytool" -genkeypair -storetype PKCS12 \
  -keystore "$store" -storepass:env UPLOAD_PASSWORD -alias upload \
  -keyalg RSA -keysize 4096 -validity 10950 -dname "CN=Rack Finder"
printf 'storeFile=%s\nstorePassword=%s\nkeyAlias=upload\n' \
  "$store" "$password" > "$properties"

echo
echo "Done. The key is at $store"
echo "Keep a copy of that file and the password somewhere safe."
