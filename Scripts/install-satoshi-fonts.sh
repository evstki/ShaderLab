#!/bin/sh

set -eu

font_url="https://api.fontshare.com/v2/fonts/download/satoshi"
font_archive="${DERIVED_FILE_DIR}/Satoshi.zip"
font_staging="${DERIVED_FILE_DIR}/Satoshi"
font_destination="${TARGET_BUILD_DIR}/${UNLOCALIZED_RESOURCES_FOLDER_PATH}"

mkdir -p "${font_staging}" "${font_destination}"

if [ -f "${font_archive}" ] && ! unzip -tq "${font_archive}" >/dev/null 2>&1; then
    rm "${font_archive}"
fi

if [ ! -f "${font_archive}" ]; then
    curl \
        --fail \
        --location \
        --retry 3 \
        --silent \
        --show-error \
        "${font_url}" \
        --output "${font_archive}"
fi

install_font() {
    weight="$1"
    expected_hash="$2"
    filename="Satoshi-${weight}.otf"
    staged_font="${font_staging}/${filename}"

    if [ ! -f "${staged_font}" ]; then
        unzip \
            -joq \
            "${font_archive}" \
            "Satoshi_Complete/Fonts/OTF/${filename}" \
            -d "${font_staging}"
    fi

    actual_hash="$(shasum -a 256 "${staged_font}" | awk '{print $1}')"
    if [ "${actual_hash}" != "${expected_hash}" ]; then
        echo "error: ${filename} failed its integrity check." >&2
        exit 1
    fi

    install -m 0644 "${staged_font}" "${font_destination}/${filename}"
}

install_font "Regular" "711c6243cdc5431f9cc966e4de18bfb940365bad81acffd1e7948dbe3f254386"
install_font "Medium" "93330866d109f6b2e298748958ec6fa4010cacef586783f281a0b268cab7fc6e"
install_font "Bold" "50e4f9b7c1864c50761d729d6001bfac708c80457fa6fc41559a8ab1bd2573ff"
