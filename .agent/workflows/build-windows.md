---
description: Comment compiler l'application pour Windows
---

Ce workflow explique comment générer le fichier exécutable (.exe) pour Windows.

1. Assurez-vous d'être sur un ordinateur Windows avec Visual Studio 2022 installé.
2. Ouvrez un terminal à la racine du projet.
3. Générez les icônes (optionnel si déjà fait) :
   ```powershell
   dart run flutter_launcher_icons
   ```
4. Lancez la compilation en mode Release :
   ```powershell
   flutter build windows
   ```
5. Une fois la compilation terminée, vous trouverez l'exécutable et ses dépendances dans le dossier :
   `build\windows\x64\runner\Release`

Note : Pour distribuer l'application, vous devez copier TOUT le contenu du dossier `Release`, pas seulement le fichier `.exe`.
