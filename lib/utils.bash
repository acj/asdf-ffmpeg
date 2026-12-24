#!/usr/bin/env bash

set -euo pipefail

RELEASE_URL="https://ffmpeg.org/releases"
GH_REPO="https://github.com/FFmpeg/FFmpeg"
TOOL_NAME="ffmpeg"
TOOL_TEST="ffmpeg -version"

fail() {
  echo -e "asdf-$TOOL_NAME: $*"
  exit 1
}

curl_opts=(-fsSL)

sort_versions() {
  sed 'h; s/[+-]/./g; s/.p\([[:digit:]]\)/.z\1/; s/$/.z/; G; s/\n/ /' |
    LC_ALL=C sort -t. -k 1,1n -k 2,2n -k 3,3n -k 4,4n -k 5,5n | awk '{print $2}'
}

list_all_versions() {
  curl "${curl_opts[@]}" https://ffmpeg.org/releases/ | sed -rn 's/^.*ffmpeg-([[:digit:]]+\.[[:digit:]]+(\.[[:digit:]]+)?)\.tar\.gz[^\.].*$/\1/p'
}

download_release() {
  local version filename url
  local resume_opts=(-C -)
  version="$1"
  filename="$2"
  ext=".tar.gz"

  if [ "$version" = "snapshot" ]; then
    ext=".tar.bz2"
    # The snapshot changes over time, so resuming could join two different archives
    resume_opts=()
    rm -f "$filename"
  fi

  url="$RELEASE_URL/ffmpeg-${version}${ext}"

  echo "* Downloading $TOOL_NAME release $version..."
  curl "${curl_opts[@]}" -o "$filename" ${resume_opts[@]+"${resume_opts[@]}"} "$url" || fail "Could not download $url"
}

configure_addon_options() {
  local enabled_options

  enabled_options=()

  for lib in $(echo ${ASDF_FFMPEG_ENABLE:-}); do
    enabled_options+=("--enable-${lib}")
  done

  echo "${enabled_options[@]:-}"
}

suggest_options() {
  local known lib matches

  known="$(./configure --help | sed -nE 's/^ *--(enable|disable)-([a-z0-9_-]+).*/\2/p')"

  for lib in ${ASDF_FFMPEG_ENABLE:-}; do
    # Skip options that take a value, such as decoder=h264
    if [[ "$lib" == *=* ]] || grep -qxF -e "$lib" <<<"$known"; then
      continue
    fi

    matches="$(grep -E -e "^lib.*${lib}\$" <<<"$known" | xargs echo || true)"
    if [[ -n "$matches" ]]; then
      echo "* '$lib' is not listed in ffmpeg's configure options. Did you mean: $matches?"
    else
      echo "* '$lib' is not listed in ffmpeg's configure options."
    fi
  done
}

install_version() {
  local install_type="$1"
  local version="$2"
  local install_path="${3%/bin}/bin"
  local enabled_options="$(configure_addon_options)"

  if [ "$install_type" != "version" ]; then
    fail "asdf-$TOOL_NAME supports release installs only"
  fi

  (
    mkdir -p "$install_path"

    cd "$ASDF_DOWNLOAD_PATH"
    if [[ -n "${enabled_options:-}" ]]; then
      echo "* Configuring ffmpeg with options: ${enabled_options}"
    else
      echo "* Configuring ffmpeg with default options"
    fi

    ./configure --prefix="${install_path%/bin}" ${enabled_options} ${ASDF_FFMPEG_OPTIONS_EXTRA:-} || {
      suggest_options
      exit 1
    }

    for tool in ${ASDF_FFMPEG_ENABLE_TOOLS:-}; do
      make -n "tools/${tool}" >/dev/null || fail "Cannot build tool '${tool}'. Check ASDF_FFMPEG_ENABLE_TOOLS."
    done

    MAKEFLAGS="-j$ASDF_CONCURRENCY" make install || exit 1

    local tool_cmd
    tool_cmd="$(echo "$TOOL_TEST" | cut -d' ' -f1)"
    test -x "$install_path/$tool_cmd" || fail "Expected $install_path/$tool_cmd to be executable."

    echo "$TOOL_NAME $version installation was successful!"

    for tool in $(echo ${ASDF_FFMPEG_ENABLE_TOOLS:-}); do
      MAKEFLAGS="-j$ASDF_CONCURRENCY" make tools/${tool} || exit 1
      cp tools/${tool} $install_path || exit 1
      echo "${tool} installation was successful!"
    done
  ) || (
    rm -rf "$install_path"
    fail "An error occurred while installing $TOOL_NAME $version."
  )
}
