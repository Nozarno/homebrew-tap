# Version et empreinte SHA-256 de l'archive Blackmagic : écrites par le workflow
# .github/workflows/davinci.yml, uniquement après vérification de la signature.
cask "davinci-resolve" do
  version "21.2.1,9661e02bb5bd0f3de5e17ca64570547fc4588a9ce00438db9efaf14f4ddc56b8"
  sha256 "6e418dc5933a11f6ae6104b9b16f3ad5cf1e18e44af5b25ce38cd7a8da2a770e"

  url "https://raw.githubusercontent.com/Nozarno/homebrew-tap/84e8511ab5e1b914879167c73d018a1e83063b26/apps/davinci/installer.sh",
      verified: "raw.githubusercontent.com/Nozarno/homebrew-tap/"
  name "DaVinci Resolve"
  desc "Montage et étalonnage vidéo, version gratuite"
  homepage "https://www.blackmagicdesign.com/products/davinciresolve"

  conflicts_with cask: "davinci-resolve-studio"

  installer script: {
    executable: "/bin/bash",
    args:       ["#{staged_path}/installer.sh", "free", version.csv.first, version.csv.second],
    sudo:       true,
  }

  uninstall delete: "/Applications/DaVinci Resolve"
end
