#!/usr/bin/env bash
# Generates niri colors.kdl from Noctalia's live colors.json and reloads niri config.
# Intended to be called from Noctalia's wallpaperChange hook.

set -euo pipefail

COLORS_JSON="${HOME}/.config/noctalia/colors.json"
OUTPUT="${HOME}/.config/niri/colors.kdl"

if [[ ! -f "${COLORS_JSON}" ]]; then
    echo "noctalia-niri-colors: ${COLORS_JSON} not found, skipping"
    exit 0
fi

mPrimary=$(jq -r '.mPrimary // "#ffffff"' "${COLORS_JSON}")
mOutline=$(jq -r '.mOutline // "#888888"' "${COLORS_JSON}")
mError=$(jq -r '.mError // "#ff0000"' "${COLORS_JSON}")
mShadow=$(jq -r '.mShadow // "#000000"' "${COLORS_JSON}")

cat > "${OUTPUT}" <<- EOF
layout {
    gaps 8
    always-center-single-column
    background-color "transparent"
    center-focused-column "never"

    preset-column-widths {
        proportion 0.33333
        proportion 0.5
        proportion 0.66667
    }

    default-column-width { proportion 0.5; }

    focus-ring {
        width 4
        active-color "${mPrimary}"
        inactive-color "${mOutline}"
        urgent-color   "${mError}"
    }

    border {
        active-color   "${mPrimary}"
        inactive-color "${mOutline}"
        urgent-color   "${mError}"
        width 4
    }

    shadow {
        softness 30
        spread 5
        offset x=0 y=5
        color "${mShadow}70"
    }

    struts { }

    tab-indicator {
        active-color   "${mPrimary}"
        inactive-color "${mOutline}"
        urgent-color   "${mError}"
    }

    insert-hint {
        color "${mPrimary}80"
    }
}
EOF

niri msg action load-config-file 2>/dev/null || true
