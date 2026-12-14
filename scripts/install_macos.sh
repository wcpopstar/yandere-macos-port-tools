#!/bin/bash
set -euo pipefail
export LC_ALL=C

fail() {
  printf '%s\n' "$*" >&2
  exit 1
}

if [[ "${1:-}" == --help ]]; then
  echo "Usage: bash install_macos.sh [archive directory or HTTPS release download URL]"
  echo "Set YANDERE_APPLICATIONS_DIR to choose a different installation directory."
  exit 0
fi
[[ $# -le 1 ]] || fail "Use --help for usage."
[[ "$(/usr/bin/uname -s)" == Darwin ]] || fail "This installer requires macOS."
macos_version="$(/usr/bin/sw_vers -productVersion)"
(( ${macos_version%%.*} >= 12 )) || fail "This preview requires macOS 12 or later."

source_path="${1:-$(dirname "$0")}"
app=YandereSimulator.app
archive=YandereSimulator-macOS-universal.tar.xz
manifest=SHA256SUMS.txt
install_dir="${YANDERE_APPLICATIONS_DIR:-/Applications}"
if [[ -z "${YANDERE_APPLICATIONS_DIR:-}" && ! -w "$install_dir" ]]; then
  install_dir="$HOME/Applications"
fi
mkdir -p "$install_dir"
install_dir="$(cd "$install_dir" && pwd -P)"
destination="$install_dir/$app"
if [[ -e "$destination" || -L "$destination" ]]; then
  fail "An app already exists at $destination. Move it elsewhere before installing."
fi

stage="$(mktemp -d "$install_dir/.yandere-install.XXXXXX")"
trap 'rm -rf "$stage"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
mkdir "$stage/extracted"

download() {
  printf 'Downloading %s\n' "$1"
  /usr/bin/curl -q --proto '=https' --proto-redir '=https' \
    --fail --location --retry 2 --progress-bar --show-error \
    --output "$parts_dir/$1" "${source_path%/}/$1"
}

if [[ "$source_path" == https://* ]]; then
  parts_dir="$stage/download"
  mkdir "$parts_dir"
  download "$manifest"
else
  [[ -d "$source_path" ]] || fail "Archive directory not found: $source_path"
  parts_dir="$(cd "$source_path" && pwd -P)"
fi
[[ -f "$parts_dir/$manifest" ]] || fail "Missing $manifest in $parts_dir."

pattern='^[0-9a-fA-F]{64}  (YandereSimulator-macOS-universal\.tar\.xz(\.part-[a-z]{2})?)$'
parts=()
previous=""
while IFS= read -r line || [[ -n "$line" ]]; do
  [[ "$line" =~ $pattern ]] || fail "Unexpected entry in $manifest."
  name="${BASH_REMATCH[1]}"
  if [[ -z "$previous" ]]; then
    [[ "$name" == "$archive" || "$name" == "$archive.part-aa" ]] ||
      fail "The archive must start with $archive or $archive.part-aa."
  else
    [[ "$previous" == "$archive.part-"* && "$name" == "$archive.part-"* &&
       "$name" > "$previous" ]] || fail "Unexpected archive order in $manifest."
  fi
  parts+=("$parts_dir/$name")
  previous="$name"
done < "$parts_dir/$manifest"
[[ -n "$previous" ]] || fail "$manifest is empty."

for part in "${parts[@]}"; do
  if [[ "$source_path" == https://* ]]; then
    download "${part##*/}"
  fi
  [[ -f "$part" ]] || fail "Missing archive file: ${part##*/}."
done
(
  cd "$parts_dir"
  /usr/bin/shasum -a 256 -c "$manifest"
)

printf 'Extracting %s\n' "$app"
/bin/cat "${parts[@]}" |
  /usr/bin/tar -xf - -C "$stage/extracted" --no-same-owner
candidate="$stage/extracted/$app"
[[ -d "$candidate" && ! -L "$candidate" ]] || fail "The archive does not contain $app."
/usr/bin/codesign --verify --deep --strict "$candidate"
/bin/mv -n "$candidate" "$install_dir/"
[[ ! -e "$candidate" ]] || fail "An app already exists at $destination."
printf 'Installed %s\n' "$destination"
printf 'To open the game, run: open %q\n' "$destination"
