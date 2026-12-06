#!/bin/bash
set -euo pipefail

# BYOND_MAJOR and BYOND_MINOR can be explicitly set, such as in alt_byond_versions.txt
if [ -z "${BYOND_MAJOR+x}" ]; then
  source dependencies.sh
fi

if [ -d "$HOME/BYOND/byond/bin" ] && grep -Fxq "${BYOND_MAJOR}.${BYOND_MINOR}" $HOME/BYOND/version.txt;
then
  echo "Using cached directory."
else
  echo "Setting up BYOND."
  rm -rf "$HOME/BYOND"
  mkdir -p "$HOME/BYOND"
  cd "$HOME/BYOND"
  curl -fSL --retry 2 -A "Foundation-19/1.0 CI Script" \
    "https://www.byond.com/download/build/${BYOND_MAJOR}/${BYOND_MAJOR}.${BYOND_MINOR}_byond_linux.zip" \
    -o byond.zip \
  || rm -f byond.zip
  if ! [ -f byond.zip ] || ! file byond.zip | grep -qi "Zip archive"; then
    echo "BYOND main download failed/invalid; trying community mirror..."
    rm -f byond.zip
    curl -fSL --retry 3 "https://byond-builds.dm-lang.org/${BYOND_MAJOR}/${BYOND_MAJOR}.${BYOND_MINOR}_byond_linux.zip" -o byond.zip
  fi
  if ! file byond.zip | grep -qi "Zip archive"; then
    echo "BYOND download failed: got $(file byond.zip | cut -d: -f2-)"
    head -c 300 byond.zip || true
    exit 1
  fi
  unzip byond.zip
  rm byond.zip
  cd byond
  make here
  echo "$BYOND_MAJOR.$BYOND_MINOR" > "$HOME/BYOND/version.txt"
  cd ~/
fi
