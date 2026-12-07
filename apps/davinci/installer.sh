#!/usr/bin/env bash
# Télécharge, vérifie et installe DaVinci Resolve (gratuit ou Studio).
#
# Usage :
#   installer.sh <free|studio> <version> <sha256>   installe, après vérification
#   installer.sh --verifier <free|studio>           télécharge la dernière version,
#                                                   la vérifie, affiche « version sha256 »
#                                                   (utilisé par le workflow GitHub)
#
# Vérifications, toutes obligatoires :
#   1. la version proposée par Blackmagic est celle validée dans la recette ;
#   2. l'archive a l'empreinte SHA-256 inscrite dans la recette ;
#   3. le paquet .pkg est signé par Blackmagic Design (équipe 9ZGFBWLSYP) ;
#   4. le paquet est notarisé par Apple.
set -euo pipefail

EQUIPE="9ZGFBWLSYP" # Blackmagic Design Inc
UA="Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"

erreur() {
  echo "✗ DaVinci : $1" >&2
  exit 1
}

VERIFIER=false
if [[ "${1:-}" == "--verifier" ]]; then
  VERIFIER=true
  shift
fi
PRODUIT="${1:-}"
case "$PRODUIT" in
  studio) API="davinci-resolve-studio" NOM="DaVinci Resolve Studio" ;;
  free) API="davinci-resolve" NOM="DaVinci Resolve" ;;
  *) erreur "produit inconnu : « $PRODUIT » (free ou studio)." ;;
esac
if ! $VERIFIER; then
  ATTENDUE="${2:-}"
  SHA_ATTENDU="${3:-}"
  [[ "$SHA_ATTENDU" =~ ^[0-9a-f]{64}$ ]] || erreur "empreinte absente de la recette : version pas encore validée par le tap."
fi

dl() { curl -fsS --proto '=https' --tlsv1.2 -A "$UA" "$@"; }

echo "==> $NOM : version publiée par Blackmagic"
INFO=$(dl "https://www.blackmagicdesign.com/api/support/latest-stable-version/$API/mac")
read -r VERSION ID < <(python3 -I -c 'import json, sys; d = json.load(sys.stdin)["mac"]; print("%s.%s.%s" % (d["major"], d["minor"], d["releaseNum"]), d["downloadId"])' <<<"$INFO")
[[ -n "$ID" ]] || erreur "réponse inattendue de l'API Blackmagic."
echo "    $VERSION"

if ! $VERIFIER && [[ "$VERSION" != "$ATTENDUE" ]]; then
  erreur "Blackmagic propose $VERSION, le tap a validé $ATTENDUE. Le workflow du tap doit d'abord vérifier la nouvelle version (sous 24 h) : relancez ensuite la mise à jour."
fi

echo "==> Lien de téléchargement"
# Blackmagic exige un formulaire d'enregistrement pour fournir le lien.
FORM="{\"firstname\":\"Nix\",\"lastname\":\"User\",\"email\":\"user@domain.com\",\"phone\":\"0000000000\",\"country\":\"fr\",\"state\":\"IDF\",\"city\":\"Paris\",\"street\":\"1 rue\",\"product\":\"$NOM\"}"
URL=$(dl -X POST "https://www.blackmagicdesign.com/api/register/us/download/$ID" \
  -H "Origin: https://www.blackmagicdesign.com" \
  -H "Referer: https://www.blackmagicdesign.com/support/family/davinci-resolve-and-fusion" \
  -H "Content-Type: application/json;charset=UTF-8" \
  -d "$FORM" | tr -d '"\n')
[[ "$URL" == https://* ]] || erreur "lien de téléchargement invalide."

TMP=$(mktemp -d)
MONTAGE="$TMP/montage"
nettoyer() {
  hdiutil detach "$MONTAGE" -quiet 2>/dev/null || true
  rm -rf "$TMP"
}
trap nettoyer EXIT

echo "==> Téléchargement"
curl -fL --proto '=https' --tlsv1.2 -A "$UA" -# -o "$TMP/resolve.zip" "$URL"

echo "==> Vérification de l'empreinte"
SHA=$(shasum -a 256 "$TMP/resolve.zip" | cut -d' ' -f1)
if ! $VERIFIER && [[ "$SHA" != "$SHA_ATTENDU" ]]; then
  erreur "empreinte différente de celle validée par le tap ($SHA). Installation annulée."
fi
echo "    $SHA"

echo "==> Vérification de la signature"
unzip -q "$TMP/resolve.zip" -d "$TMP/zip"
DMG=$(find "$TMP/zip" -name '*.dmg' | head -n 1)
[[ -n "$DMG" ]] || erreur "aucune image disque dans l'archive."
mkdir "$MONTAGE"
hdiutil attach "$DMG" -mountpoint "$MONTAGE" -nobrowse -readonly -quiet
PKG=$(find "$MONTAGE" -maxdepth 1 -name '*.pkg' | head -n 1)
[[ -n "$PKG" ]] || erreur "aucun paquet .pkg dans l'image disque."

SIG=$(pkgutil --check-signature "$PKG") || erreur "paquet non signé."
grep -Eq "Developer ID Installer: .*\($EQUIPE\)" <<<"$SIG" ||
  erreur "paquet signé par un autre éditeur que Blackmagic ($EQUIPE)."
spctl -a -t install "$PKG" 2>/dev/null || erreur "paquet refusé par Gatekeeper (non notarisé)."
echo "    signé par Blackmagic ($EQUIPE) et notarisé par Apple"

if $VERIFIER; then
  echo "RESULTAT $VERSION $SHA" # dernière ligne, lue par le workflow
  exit 0
fi

echo "==> Installation"
[[ $EUID -eq 0 ]] || erreur "l'installation doit tourner en root (Homebrew le fait via sudo)."
installer -pkg "$PKG" -target /
echo "✓ $NOM $VERSION installé."
