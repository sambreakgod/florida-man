#!/usr/bin/env bash
set -euo pipefail

tool_dir=${1:?Pass an absolute tool directory}
mkdir -p "$tool_dir"
cd "$tool_dir"
release=https://github.com/godotengine/godot-builds/releases/download/4.3-stable
engine=Godot_v4.3-stable_linux.x86_64.zip
templates=Godot_v4.3-stable_export_templates.tpz

fetch() {
  local file=$1 checksum=$2
  if [[ ! -f "$file" ]]; then
    curl --fail --location --retry 3 "$release/$file" -o "$file.partial"
    mv "$file.partial" "$file"
  fi
  printf '%s  %s\n' "$checksum" "$file" | sha512sum --check -
}

fetch "$engine" fd52bb4ba8acc30ca5accd1c566d470ad7282f891ccc0995dfafabcf92bcf76280ce182bf9d80ebd885f3ed2165d01e1fc3f2928436b15498dfbd98656c2a45a
fetch "$templates" 476366caf0fd45a8f24136cf9cf1dc0bc2b96f7c82d53e5f82200b55aefd07b286d283fd6f1ce29e0de70648c5a51d3b12f96c6d4fafd4e8c4878ecda6406d6a
unzip -oq "$engine"
template_dir="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/4.3.stable"
mkdir -p "$template_dir"
unzip -joq "$templates" 'templates/web_nothreads_*.zip' -d "$template_dir"
