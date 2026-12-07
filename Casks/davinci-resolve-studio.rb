# Version et empreinte SHA-256 de l'archive Blackmagic : écrites par le workflow
# .github/workflows/davinci.yml, uniquement après vérification de la signature.
cask "davinci-resolve-studio" do
  version "21.2.1,a-verifier"
  sha256 "6e418dc5933a11f6ae6104b9b16f3ad5cf1e18e44af5b25ce38cd7a8da2a770e"

  url "https://raw.githubusercontent.com/Nozarno/homebrew-tap/0b217e98d4b9d209166e9cd0ff6abc884eff5fbe/apps/davinci/installer.sh",
      verified: "raw.githubusercontent.com/Nozarno/homebrew-tap/"
  name "DaVinci Resolve Studio"
  desc "Montage et étalonnage vidéo, version Studio (licence requise)"
  homepage "https://www.blackmagicdesign.com/products/davinciresolve"

  conflicts_with cask: "davinci-resolve"

  installer script: {
    executable: "/bin/bash",
    args:       ["#{staged_path}/installer.sh", "studio", version.csv.first, version.csv.second],
    sudo:       true,
  }

  uninstall delete: "/Applications/DaVinci Resolve"
end
