#!/bin/sh
# Writes Formula/ocluso.rb and Casks/ocluso-app.rb from the latest release of
# ocluso/ocluso. .github/workflows/update.yml runs it every hour and commits what
# changed; by hand it is ./update.sh, with gh signed in (it only reads public data).
#
# The formula and the cask are made here, from the two texts at the end of this file.
# To change one, change it here: an edit to the .rb file alone is written over by the
# next release.
#
# Nothing is taken on trust from the release page. Each file must carry GitHub's signed
# statement that the release workflow of ocluso/ocluso built it from that tag; a file
# without one stops everything, and nothing is written. So no key or token of this tap
# is known to ocluso/ocluso, or the other way round.
#   - the formula moves when the four archives and checksums.txt are there and proven
#   - the cask moves when Ocluso.zip is there and proven; until then it stays as it is
#   - neither ever moves back to an older version
set -eu
cd "$(dirname "$0")"
SRC=ocluso/ocluso
SIGNER=$SRC/.github/workflows/release.yml

die() { echo "update.sh: $*" >&2; exit 1; }
sha() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi | awk '{print $1}'; }
# The version a formula or cask is at; nothing if the file is not there.
at() { [ ! -f "$1" ] || sed -n 's/^ *version "\(.*\)"$/\1/p' "$1" | head -1; }
# Is version $1 newer than $2?
newer() { [ "$1" != "$2" ] && [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | tail -1)" = "$1" ]; }

T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT

# "latest" is never a draft or a prerelease, so a tag like v0.17.0-rc1 changes nothing here.
gh api "repos/$SRC/releases/latest" --jq '.tag_name, .assets[].name' > "$T/release"
tag=$(head -1 "$T/release")
printf '%s\n' "$tag" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+$' || die "the latest release is called \"$tag\", not vX.Y.Z"
version=${tag#v}
has() { sed 1d "$T/release" | grep -Fqx "$1"; }

# GitHub's statement for a file: the release workflow built it, from this tag.
proven() {
  gh attestation verify "$1" --repo "$SRC" --signer-workflow "$SIGNER" --source-ref "refs/tags/$tag" \
    --deny-self-hosted-runners > "$T/verify.out" 2>&1 || {
    cat "$T/verify.out" >&2
    die "${1##*/} of $tag is not proven to come from the release workflow: nothing is written"
  }
  echo "proven: ${1##*/}"
}

formula_at=$(at Formula/ocluso.rb)
cask_at=$(at Casks/ocluso-app.rb)
do_formula=; do_cask=
if newer "$version" "$formula_at"; then do_formula=1; fi
if newer "$version" "$cask_at"; then do_cask=1; fi
if [ -z "$do_formula$do_cask" ]; then
  echo "nothing to do: the latest release is $version, the formula is at ${formula_at:-nothing}, the cask at ${cask_at:-nothing}"
  exit 0
fi

# Everything is read and checked first, and written only at the end.
if [ -n "$do_formula" ]; then
  archives="ocluso_${version}_darwin_arm64.tar.gz ocluso_${version}_darwin_amd64.tar.gz ocluso_${version}_linux_arm64.tar.gz ocluso_${version}_linux_amd64.tar.gz"
  for f in checksums.txt $archives; do
    has "$f" || die "$tag has no $f yet"
    gh release download "$tag" --repo "$SRC" --dir "$T" --pattern "$f"
    proven "$T/$f"
  done
  # The four checksums come from checksums.txt, and each archive must match its line.
  for f in $archives; do
    listed=$(awk -v f="$f" '$2 == f || $2 == "./" f || $2 == "*" f { print $1 }' "$T/checksums.txt")
    [ -n "$listed" ] || die "checksums.txt of $tag does not list $f"
    [ "$listed" = "$(sha "$T/$f")" ] || die "$f of $tag does not match checksums.txt"
    case "$f" in
    *_darwin_arm64.*) darwin_arm64=$listed ;;
    *_darwin_amd64.*) darwin_amd64=$listed ;;
    *_linux_arm64.*) linux_arm64=$listed ;;
    *_linux_amd64.*) linux_amd64=$listed ;;
    esac
  done
fi
if [ -n "$do_cask" ]; then
  if has Ocluso.zip; then
    gh release download "$tag" --repo "$SRC" --dir "$T" --pattern Ocluso.zip
    proven "$T/Ocluso.zip"
    app=$(sha "$T/Ocluso.zip")
  else
    echo "$tag has no Ocluso.zip yet: the cask stays at ${cask_at:-nothing}"
    do_cask=
  fi
fi

if [ -n "$do_formula" ]; then
  mkdir -p Formula
  cat > Formula/ocluso.rb <<EOF
class Ocluso < Formula
  desc "Keeps API keys out of files, chats and logs; commands and AI agents can use them"
  homepage "https://ocluso.com/"
  version "$version"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://github.com/ocluso/ocluso/releases/download/v$version/ocluso_${version}_darwin_arm64.tar.gz"
      sha256 "$darwin_arm64"
    end
    on_intel do
      url "https://github.com/ocluso/ocluso/releases/download/v$version/ocluso_${version}_darwin_amd64.tar.gz"
      sha256 "$darwin_amd64"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/ocluso/ocluso/releases/download/v$version/ocluso_${version}_linux_arm64.tar.gz"
      sha256 "$linux_arm64"
    end
    on_intel do
      url "https://github.com/ocluso/ocluso/releases/download/v$version/ocluso_${version}_linux_amd64.tar.gz"
      sha256 "$linux_amd64"
    end
  end

  def install
    bin.install "ocluso"
    libexec.install "ocluso-touch-id" if OS.mac?
    man1.install "ocluso.1"
    generate_completions_from_executable(bin/"ocluso", "completion")
  end

  def caveats
    <<~EOS
      Set everything up (it shows the plan first):
        ocluso
      Before uninstalling, undo that with this; it lists what still needs ocluso:
        ocluso teardown
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ocluso version")
  end
end
EOF
  echo "wrote Formula/ocluso.rb: ${formula_at:-nothing} -> $version"
fi
# The same cask as gui/publish-app.sh in ocluso/ocluso writes for an app published by hand.
if [ -n "$do_cask" ]; then
  mkdir -p Casks
  cat > Casks/ocluso-app.rb <<EOF
cask "ocluso-app" do
  version "$version"
  sha256 "$app"

  url "https://github.com/ocluso/ocluso/releases/download/v#{version}/Ocluso.zip"
  name "Ocluso"
  desc "Menu bar app that keeps API keys out of files, chats and logs"
  homepage "https://ocluso.com/"

  depends_on macos: :sonoma

  app "Ocluso.app"
  # The CLI inside the app, so that the formula is not needed. If it is installed, its CLI stays.
  binary "#{appdir}/Ocluso.app/Contents/Resources/ocluso"

  # ~/.config/ocluso is left alone: it lists the keys in your keychain.
  # Run ocluso teardown before you uninstall.
end
EOF
  echo "wrote Casks/ocluso-app.rb: ${cask_at:-nothing} -> $version"
fi
