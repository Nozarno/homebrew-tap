# Homebrew Tap - Nozarno

[![Vérifier DaVinci Resolve](https://github.com/Nozarno/homebrew-tap/actions/workflows/davinci.yml/badge.svg)](https://github.com/Nozarno/homebrew-tap/actions/workflows/davinci.yml)

Recettes Homebrew personnelles pour macOS : DaVinci Resolve, gratuit ou Studio,
téléchargé chez Blackmagic et **vérifié** avant installation.

## Installation

```bash
brew tap nozarno/tap
brew install --cask davinci-resolve-studio   # ou davinci-resolve (gratuit)
```

Une seule des deux versions à la fois. Studio demande une licence Blackmagic
(clé ou dongle) au premier lancement.

Avec nix-darwin : `homebrew.taps = [ { name = "nozarno/tap"; trusted = true; } ];`
puis `"nozarno/tap/davinci-resolve-studio"` dans `homebrew.casks`.

## Comment les versions sont vérifiées

Blackmagic ne fournit pas de lien de téléchargement fixe : la recette lance donc
un script (`apps/davinci/installer.sh`), qui doit passer toutes ces étapes :

| Étape | Où | Contrôle |
|---|---|---|
| 1 | GitHub, chaque jour | une nouvelle version est téléchargée ; son paquet doit être **signé par Blackmagic** (équipe `9ZGFBWLSYP`) et **notarisé par Apple** |
| 2 | GitHub | la version et l'**empreinte SHA-256** de l'archive sont alors inscrites dans la recette |
| 3 | votre Mac | Homebrew vérifie l'empreinte du script, épinglé sur un commit précis |
| 4 | votre Mac | le script vérifie que la version et l'empreinte de l'archive sont celles de la recette, puis refait le contrôle de signature et de notarisation |

Au moindre écart, rien n'est installé. Quand Blackmagic publie une version, elle
n'est proposée qu'après sa vérification par le workflow (sous 24 h).

Le workflow `.github/workflows/davinci.yml` peut être relancé à la main
(onglet Actions → « Run workflow ») pour tout revérifier.

## Mettre à jour

```bash
brew update && brew upgrade --cask davinci-resolve-studio
```
