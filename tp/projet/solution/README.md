# TP Robot Framework

Auteur : Idriss Kriouile, Tech Lead Automation et QA.

État final du projet des TP 1 à 3 du cours. Chaque commande est précédée d'un commentaire et suivie de ce que tu dois voir.
Ouvre PowerShell dans ce dossier (le chemin conseillé est `C:\tp-qa\tp-robot`).

## 1. Installer

```powershell
# Créer un environnement Python isolé dans le dossier .venv
py -3.11 -m venv .venv
```
Après : rien ne s'affiche et un dossier `.venv` apparaît. Si `py` est inconnu, installe Python 3.11 depuis python.org.

```powershell
# Installer Robot Framework et ses bibliothèques, aux versions écrites dans requirements.txt
.venv\Scripts\python -m pip install -r requirements.txt
```
Après : la dernière ligne commence par `Successfully installed`. Sinon, lis la première ligne qui contient `ERROR`.

```powershell
# Afficher la version de Robot Framework
.venv\Scripts\python -m robot --version
```
Après : `Robot Framework 7.5.1 (Python 3.11.x on win32)`.

## 2. Démarrer le site

```powershell
# Dans une DEUXIÈME fenêtre PowerShell, qui reste ouverte : lancer le site sur le port 4300
node site\server.mjs
```
Après : `Boutique TP : http://localhost:4300`. Si tu lis `EADDRINUSE`, le port est déjà pris : voir ci-dessous.

Autre port, si 4300 est occupé :

```powershell
# Fenêtre du site : choisir le port 4305 puis démarrer
$env:PORT = "4305"; node site\server.mjs
```
Après : l'adresse affichée se termine par `4305`.

```powershell
# Fenêtre des tests : donner la même adresse aux tests
$env:BOUTIQUE_URL = "http://localhost:4305"
```
Après : rien ne s'affiche. La valeur vaut pour cette fenêtre seulement.

## 3. Lancer

```powershell
# Lancer les 23 tests et ranger les rapports dans resultats
.venv\Scripts\python -m robot -d resultats tests
```
Après : `23 tests, 23 passed, 0 failed`. En cas d'échec, ouvre `resultats\log.html`.

```powershell
# Lancer les corrigés des 12 exercices
.venv\Scripts\python -m robot -d resultats exercices
```
Après : `12 tests, 12 passed, 0 failed`.

```powershell
# Lancer un exemple montré dans les vidéos, ici celui du module 8
.venv\Scripts\python -m robot -d resultats exemples\08_modele_boucle.robot
```
Après : `1 test, 1 passed, 0 failed`.

Le dossier `demos` contient des échecs VOLONTAIRES, expliqués dans le TP 3.

Le dossier `exemples` contient le code des modules 3 à 10 ; le numéro du fichier est celui du module. Les fichiers `*_pannes*`, `03_un_seul_espace`, `05_ambigu`, `08_modele_echec`, `09_import` et `10_nettoyage` échouent exprès, pour apprendre à lire les messages.
