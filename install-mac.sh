#!/usr/bin/env bash
set -euo pipefail

REPO="MAICXEN-STUDIOS/ESM-Software-releases"
APP_NAME="nuXmv Studio.app"
DEST_APP="/Applications/${APP_NAME}"

# Resolve GITHUB_TOKEN (env var or GitHub CLI `gh auth token` if authenticated)
TOKEN="${GITHUB_TOKEN:-}"
if [[ -z "${TOKEN}" ]] && command -v gh >/dev/null 2>&1; then
  TOKEN="$(gh auth token 2>/dev/null || true)"
fi

ARCH_RAW="$(uname -m)"
if [[ "${ARCH_RAW}" == "arm64" ]]; then
  ARCH="arm64"
else
  ARCH="x64"
fi

echo "==> Rilevata architettura macOS: ${ARCH}"
echo "==> Ricerca ultima release su GitHub (${REPO})..."

CURL_AUTH=()
if [[ -n "${TOKEN}" ]]; then
  CURL_AUTH=(-H "Authorization: Bearer ${TOKEN}")
fi

HTTP_CODE="$(curl -sS -o /tmp/nuxmv_rel.json -w "%{http_code}" \
  -H "Accept: application/vnd.github+json" \
  "${CURL_AUTH[@]}" \
  "https://api.github.com/repos/${REPO}/releases/latest")"

if [[ "${HTTP_CODE}" == "404" || "${HTTP_CODE}" == "401" || "${HTTP_CODE}" == "403" ]]; then
  rm -f /tmp/nuxmv_rel.json
  echo "Errore HTTP ${HTTP_CODE} durante la lettura della release." >&2
  echo "Se il repository è privato, imposta GITHUB_TOKEN prima di eseguire lo script:" >&2
  echo "  GITHUB_TOKEN=ghp_... ./install-mac.sh" >&2
  exit 1
fi

RELEASE_JSON="$(cat /tmp/nuxmv_rel.json)"
rm -f /tmp/nuxmv_rel.json

# For private repos, GitHub requires downloading via asset["url"] with Accept: application/octet-stream
ASSET_INFO="$(python3 -c '
import json, sys
data = json.loads(sys.stdin.read())
arch = sys.argv[1]
assets = data.get("assets", [])
match = next((a for a in assets if a["name"].endswith(".dmg") and arch in a["name"].lower()), None)
if not match:
    match = next((a for a in assets if a["name"].endswith(".dmg")), None)
if match:
    print(data.get("tag_name", "latest"))
    print(match.get("url", ""))
    print(match.get("browser_download_url", ""))
' "${ARCH}" <<< "${RELEASE_JSON}")"

TAG_NAME="$(sed -n '1p' <<< "${ASSET_INFO}")"
ASSET_API_URL="$(sed -n '2p' <<< "${ASSET_INFO}")"
BROWSER_URL="$(sed -n '3p' <<< "${ASSET_INFO}")"

if [[ -z "${ASSET_API_URL}" && -z "${BROWSER_URL}" ]]; then
  echo "Errore: nessun installer .dmg trovato nella release ${TAG_NAME:-latest}." >&2
  exit 1
fi

TMP_DIR="$(mktemp -d /tmp/nuxmv-studio-install.XXXXXX)"
DMG_PATH="${TMP_DIR}/nuxmv-studio.dmg"
MOUNT_DIR="${TMP_DIR}/mnt"

cleanup() {
  hdiutil detach -quiet "${MOUNT_DIR}" 2>/dev/null || true
  rm -rf "${TMP_DIR}" 2>/dev/null || true
}
trap cleanup EXIT

echo "==> Download nuXmv Studio (${TAG_NAME})..."
if [[ -n "${TOKEN}" && -n "${ASSET_API_URL}" ]]; then
  curl -fL --progress-bar \
    -H "Authorization: Bearer ${TOKEN}" \
    -H "Accept: application/octet-stream" \
    "${ASSET_API_URL}" -o "${DMG_PATH}"
else
  curl -fL --progress-bar "${BROWSER_URL}" -o "${DMG_PATH}"
fi

echo "==> Montaggio immagine DMG..."
mkdir -p "${MOUNT_DIR}"
hdiutil attach -nobrowse -quiet -mountpoint "${MOUNT_DIR}" "${DMG_PATH}"

SRC_APP="$(find "${MOUNT_DIR}" -maxdepth 2 -name "*.app" | head -n 1)"
if [[ -z "${SRC_APP}" ]]; then
  echo "Errore: nessun bundle .app trovato dentro il DMG." >&2
  exit 1
fi

echo "==> Installazione in ${DEST_APP}..."
if [[ -w "/Applications" ]]; then
  rm -rf "${DEST_APP}"
  ditto "${SRC_APP}" "${DEST_APP}"
  xattr -cr "${DEST_APP}" 2>/dev/null || true
else
  sudo rm -rf "${DEST_APP}"
  sudo ditto "${SRC_APP}" "${DEST_APP}"
  sudo xattr -cr "${DEST_APP}" 2>/dev/null || true
fi

echo "==> Verifica firma del bundle..."
codesign --verify --deep --strict "${DEST_APP}" 2>/dev/null || true

echo ""
echo "Installazione completata: ${DEST_APP} (${TAG_NAME})"
echo "Avvia l'applicazione da Applicazioni oppure con: open \"${DEST_APP}\""
