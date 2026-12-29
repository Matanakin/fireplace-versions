# FFmpeg dans FirePlace

FirePlace est livré avec un programme séparé, FFmpeg 8.1.4 réduit (`ffmpeg.exe` sous Windows, `ffmpeg` sous macOS),
sous licence GNU LGPL 2.1 ou ultérieure. Il n'est compilé avec aucune option GPL ni « nonfree ».
FFmpeg appartient à ses auteurs : <https://ffmpeg.org>. Tu peux le modifier et remplacer celui de FirePlace.

| Fichier | Contenu |
|---|---|
| `ffmpeg-8.1.4.tar.xz` | code source complet et non modifié (étiquette `n8.1.4`), avec le texte de la licence dans `COPYING.LGPLv2.1` |
| `sdr_white.patch` | modification faite pour FirePlace en décembre 2026, sous la même licence ; Windows seulement |
| `construire.sh` | recette du `ffmpeg.exe` fourni pour Windows |
| `construire-mac.sh` | recette du `ffmpeg` fourni pour macOS |

La version Windows utilise aussi les en-têtes [nv-codec-headers](https://github.com/FFmpeg/nv-codec-headers) (NVIDIA)
et [AMF](https://github.com/GPUOpen-LibrariesAndSDKs/AMF) (AMD), sous licence MIT, et la bibliothèque d'exécution de
[mingw-w64](https://www.mingw-w64.org). La recette les télécharge.
