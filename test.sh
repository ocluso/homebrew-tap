#!/bin/sh
# Tries update.sh against the real latest release of ocluso/ocluso, in a copy of this
# folder: nothing here is changed. Run on every pull request, and by hand: ./test.sh
# (needs gh signed in, and ruby).
set -eu
cd "$(dirname "$0")"
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
fail() { echo "FAILED: $*" >&2; exit 1; }
at() { sed -n 's/^ *version "\(.*\)"$/\1/p' "$1" | head -1; }
# A copy in which FILE claims to be at version 0.0.0, so that update.sh has work to do.
copy() {
  rm -rf "$T/tap"; mkdir "$T/tap"
  cp -R update.sh Formula Casks "$T/tap/"
  sed -i.bak 's/^\( *version \)".*"$/\1"0.0.0"/' "$T/tap/$1" && rm "$T/tap/$1.bak"
  [ "$(at "$T/tap/$1")" = 0.0.0 ] || fail "could not prepare $1"
}
latest=$(gh api repos/ocluso/ocluso/releases/latest --jq .tag_name)
latest=${latest#v}

echo "== up to date: nothing is written"
rm -rf "$T/tap"; mkdir "$T/tap"; cp -R update.sh Formula Casks "$T/tap/"
if [ "$(at Formula/ocluso.rb)" = "$latest" ] && [ "$(at Casks/ocluso-app.rb)" = "$latest" ]; then
  "$T/tap/update.sh" | grep -q '^nothing to do' || fail "it did not say that there is nothing to do"
  diff -r Formula "$T/tap/Formula" && diff -r Casks "$T/tap/Casks" || fail "it changed a file"
  echo "nothing to do, and nothing changed"
else
  echo "skipped: this tap is not at $latest"
fi

echo "== the formula, from $latest"
copy Formula/ocluso.rb
"$T/tap/update.sh" || fail "update.sh could not write the formula"
[ "$(at "$T/tap/Formula/ocluso.rb")" = "$latest" ] || fail "the formula is not at $latest"
[ "$(grep -c '^ *sha256 "[0-9a-f]\{64\}"$' "$T/tap/Formula/ocluso.rb")" -eq 4 ] || fail "the formula does not have four checksums"
ruby -c "$T/tap/Formula/ocluso.rb" >/dev/null || fail "the formula is not Ruby"
if [ "$(at Formula/ocluso.rb)" = "$latest" ]; then
  diff Formula/ocluso.rb "$T/tap/Formula/ocluso.rb" || fail "the formula it writes for $latest is not the one here"
  echo "the same as Formula/ocluso.rb"
fi

echo "== the cask, from $latest"
copy Casks/ocluso-app.rb
if "$T/tap/update.sh"; then
  if [ "$(at "$T/tap/Casks/ocluso-app.rb")" = 0.0.0 ]; then
    echo "the release has no Ocluso.zip yet, and the cask was left alone"
  else
    [ "$(at "$T/tap/Casks/ocluso-app.rb")" = "$latest" ] || fail "the cask is not at $latest"
    grep -q '^  sha256 "[0-9a-f]\{64\}"$' "$T/tap/Casks/ocluso-app.rb" || fail "the cask has no checksum"
    ruby -c "$T/tap/Casks/ocluso-app.rb" >/dev/null || fail "the cask is not Ruby"
    if [ "$(at Casks/ocluso-app.rb)" = "$latest" ]; then
      diff Casks/ocluso-app.rb "$T/tap/Casks/ocluso-app.rb" || fail "the cask it writes for $latest is not the one here"
      echo "the same as Casks/ocluso-app.rb"
    fi
  fi
else
  # An Ocluso.zip that the release workflow did not build, such as one attached by hand
  # (0.16.0 and earlier): it must be refused, with nothing written.
  [ "$(at "$T/tap/Casks/ocluso-app.rb")" = 0.0.0 ] || fail "the cask moved although Ocluso.zip was refused"
  echo "Ocluso.zip of $latest was refused, and the cask was left alone"
fi
echo "ok"
