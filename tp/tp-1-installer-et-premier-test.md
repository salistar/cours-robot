# TP 1. Installer Robot Framework et lancer un premier test

**Auteur : Idriss Kriouile, Tech Lead Automation et QA.**

- **À faire après** : modules 1 à 5 du cours.
- **Résultat** : un projet isolé, un site à tester, un test dans un vrai navigateur et tes premiers mots-clés.
- **Matériel** : Windows, PowerShell, Python 3.11, Node.js 20 ou plus, Chrome.

Chaque commande suit le même ordre : le commentaire `#` dit ce qu'elle fait, le texte « Résultat » dit comment lire la réponse. PowerShell ignore ce qui suit `#`, tu peux donc copier le tout.

```mermaid
flowchart LR
  A["Vérifier les outils"] --> B["Copier le projet"]
  B --> C["Installer"]
  C --> D["Test sans navigateur"]
  D --> E["Démarrer le site"]
  E --> F["Test dans Chrome"]
```

## 1. Vérifier les outils

```powershell
# Afficher la version exacte de Python 3.11 (py est le lanceur Windows de Python)
py -3.11 --version
```

**Résultat** : `Python 3.11.x`. Si `py` est inconnu ou si la version manque, installe Python 3.11 depuis python.org, puis rouvre PowerShell.

```powershell
# Afficher la version de Node.js, qui fait tourner le site d'entraînement
node --version
```

**Résultat** : un numéro comme `v24.19.0`. Une version 20 ou plus récente suffit. Le site n'a aucune dépendance à installer.

```powershell
# Lire la version de Chrome dans son fichier, sans ouvrir le navigateur
(Get-Item 'C:\Program Files\Google\Chrome\Application\chrome.exe').VersionInfo.ProductVersion
```

**Résultat** : un numéro de version. Tu n'as pas à chercher un pilote de la même version, Selenium s'en charge. « Chemin introuvable » : Chrome est absent ou installé ailleurs, par exemple dans `$env:LOCALAPPDATA\Google\Chrome\Application`.

## 2. Copier le projet de départ

Ouvre PowerShell **à la racine de ce dépôt**.

```powershell
# Créer le dossier parent ; -Force évite une erreur s'il existe déjà
New-Item -ItemType Directory -Force C:\tp-qa
```

**Résultat** : Windows affiche le dossier. « Accès refusé » : choisis un emplacement dans tes documents et adapte les chemins.

```powershell
# Copier le projet de départ sous le nom tp-robot
Copy-Item -Recurse tp\projet\depart C:\tp-qa\tp-robot
```

**Résultat** : rien ne s'affiche, c'est normal. Si le chemin est introuvable, tu n'es pas à la racine du dépôt. Ne lance la commande qu'une fois : si `tp-robot` existe déjà, la copie irait à l'intérieur.

```powershell
# Entrer dans le projet : toutes les commandes suivantes partent d'ici
Set-Location C:\tp-qa\tp-robot
```

**Résultat** : l'invite se termine par `tp-robot>`.

```powershell
# Lister le contenu du projet
Get-ChildItem
```

**Résultat** : tu dois voir `donnees`, `libraries`, `resources`, `site`, `tests` et `requirements.txt`.

| Élément | Contenu |
|---|---|
| `site/server.mjs` | la boutique à tester |
| `tests/` | les fichiers de tests, lancés dans l'ordre alphabétique |
| `resources/` | les mots-clés partagés |
| `libraries/` | les mots-clés écrits en Python |
| `donnees/` | les cas de connexion au format CSV |
| `requirements.txt` | les paquets et leurs versions exactes |

## 3. Installer dans un environnement isolé

```powershell
# Créer une copie légère de Python dans le dossier .venv
py -3.11 -m venv .venv
```

**Résultat** : rien ne s'affiche et l'invite revient après quelques secondes. Le dossier `.venv` existe maintenant. Pour tout désinstaller plus tard, il suffira de le supprimer.

```powershell
# Installer les paquets listés dans le fichier, avec le Python de .venv
.venv\Scripts\python -m pip install -r requirements.txt
```

**Résultat** : la fin contient `Successfully installed`. Il y a plus de cinq paquets, car pip ajoute les dépendances comme `selenium`. En cas d'erreur, lis la première ligne qui contient `ERROR`.

```powershell
# Demander sa version à Robot Framework
.venv\Scripts\python -m robot --version
```

**Résultat** : `Robot Framework 7.5.1 (Python 3.11.x on win32)`. `No module named robot` : ta commande n'utilise pas le Python de `.venv`.

```powershell
# Contrôler que les paquets installés sont compatibles entre eux
.venv\Scripts\python -m pip check
```

**Résultat** : `No broken requirements found.` Sinon, pip nomme le paquet en cause. Supprime `.venv` et recommence.

## 4. Le premier test, sans navigateur

Ouvre `tests\00_sans_navigateur.robot` :

```robotframework
*** Settings ***
Documentation       Premier fichier : il prouve que Robot Framework marche, sans navigateur ni site.


*** Test Cases ***
Le Calcul Fonctionne
    # Evaluate confie le calcul à Python et range le résultat dans ${total}.
    ${total}=    Evaluate    49.9 * 2 + 19.9
    # La vérification : sans elle, le test passerait toujours.
    Should Be Equal As Numbers    ${total}    119.7

Le Texte Est Lu Avec Ses Accents
    # Ce test échoue si le fichier n'est pas enregistré en UTF-8.
    Should Contain    Écran, souris, clavier    Écran
```

Ce fichier n'a besoin ni de Chrome ni du site. S'il échoue, le problème vient de l'installation.

```powershell
# Lancer ce seul fichier ; -d range les rapports dans le dossier resultats
.venv\Scripts\python -m robot -d resultats tests\00_sans_navigateur.robot
```

**Résultat** : deux lignes `PASS`, puis `2 tests, 2 passed, 0 failed`. Les trois dernières lignes donnent l'emplacement des rapports.

### Exercice 1.1. Prouver que le test sait échouer

Remplace `119.7` par `120`, relance la même commande, lis le message, puis remets la bonne valeur.

## 5. Démarrer le site

Ouvre une **deuxième** fenêtre PowerShell et garde-la ouverte.

```powershell
# Dans la deuxième fenêtre : aller dans le projet
Set-Location C:\tp-qa\tp-robot
```

**Résultat** : l'invite se termine par `tp-robot>`.

```powershell
# Démarrer le site ; la fenêtre reste occupée tant qu'il tourne
node site\server.mjs
```

**Résultat** : `Boutique TP : http://localhost:4300`. La commande ne rend pas la main, c'est normal. `Ctrl + C` arrête le site. Si tu lis `EADDRINUSE`, va à la section 9.

```powershell
# Dans la première fenêtre : demander l'accueil et n'afficher que le code de réponse
(Invoke-WebRequest http://localhost:4300 -UseBasicParsing).StatusCode
```

**Résultat** : `200`, la page est servie. « Impossible de se connecter » : le site est arrêté, ou il écoute un autre port.

![La page de connexion de la boutique](../captures/site-connexion.png)

Le compte affiché sur la page ne sert qu'à ce site local.

## 6. Le premier test dans Chrome

Ouvre `tests\01_premiere_page.robot` et repère les trois temps, agir, vérifier, nettoyer.

```robotframework
*** Settings ***
Documentation       Premier test avec un navigateur : tout est dans un seul fichier.
Library             SeleniumLibrary


*** Variables ***
# L'adresse vient de la variable d'environnement BOUTIQUE_URL, sinon port 4300.
${URL}              %{BOUTIQUE_URL=http://localhost:4300}
# headlesschrome = Chrome sans fenêtre. Mets chrome pour voir la page.
${NAVIGATEUR}       headlesschrome


*** Test Cases ***
La Page De Connexion S'ouvre
    [Tags]    fumee    web
    # Agir : ouvrir la page.
    Open Browser    ${URL}    ${NAVIGATEUR}
    # Vérifier : le titre de l'onglet et la présence du champ e-mail.
    Title Should Be    Connexion | Boutique TP
    Page Should Contain Element    id:email
    # Nettoyer : le Teardown s'exécute même si une vérification échoue.
    [Teardown]    Close Browser
```

```powershell
# Lancer le test web ; au premier passage, Selenium télécharge le pilote de Chrome si besoin
.venv\Scripts\python -m robot -d resultats tests\01_premiere_page.robot
```

**Résultat** : `1 test, 1 passed, 0 failed`. Chrome a travaillé sans fenêtre. `ERR_CONNECTION_REFUSED` : le site n'est pas démarré.

```powershell
# Relancer en montrant le navigateur : -v remplace la valeur d'une variable
.venv\Scripts\python -m robot -v NAVIGATEUR:chrome -d resultats tests\01_premiere_page.robot
```

**Résultat** : une fenêtre de Chrome s'ouvre et se referme vite. Le bilan reste `1 passed`.

```powershell
# Ouvrir le bilan dans ton navigateur
Invoke-Item resultats\report.html
```

**Résultat** : une page au fond vert. Clique sur le nom du test pour voir chaque étape dans le journal.

![Le rapport d'une exécution réussie](../captures/rapport-vert.png)

## 7. Tes premiers mots-clés

Crée le fichier `tests\02_mots_cles.robot` :

```robotframework
*** Settings ***
Documentation       Mes premiers mots-clés.


*** Test Cases ***
Une Remise De Dix Pour Cent
    ${prix}=    Appliquer Une Remise    200    10
    Should Be Equal As Numbers    ${prix}    180

Sans Remise Le Prix Ne Change Pas
    ${prix}=    Appliquer Une Remise    200
    Should Be Equal As Numbers    ${prix}    200


*** Keywords ***
Appliquer Une Remise
    [Documentation]    Renvoie le prix après une remise en pour cent.
    [Arguments]    ${prix: float}    ${remise: float}=0
    ${resultat}=    Evaluate    $prix * (100 - $remise) / 100
    RETURN    ${resultat}
```

```powershell
# Lancer ce nouveau fichier
.venv\Scripts\python -m robot -d resultats tests\02_mots_cles.robot
```

**Résultat** : `2 tests, 2 passed, 0 failed`. `No keyword with name` : vérifie qu'il y a au moins deux espaces entre le nom et les valeurs.

### Exercice 1.2. Refuser une remise impossible

Une remise de 120 % donne un prix négatif. Modifie le mot-clé pour qu'il refuse une remise inférieure à 0 ou supérieure à 100, puis écris un test qui prouve ce refus.

## 8. Lire la documentation sans Internet

```powershell
# Chercher les mots-clés d'attente dont le nom contient « Wait Until Element »
.venv\Scripts\python -m robot.libdoc SeleniumLibrary list "*Wait Until Element*"
```

**Résultat** : une liste de noms, un par ligne. Les étoiles veulent dire « n'importe quel texte ».

```powershell
# Afficher la documentation d'un seul mot-clé
.venv\Scripts\python -m robot.libdoc SeleniumLibrary show "Title Should Be"
```

**Résultat** : les arguments, puis l'explication. Un argument suivi de `default:` est facultatif.

## 9. Pannes courantes

| Message | Cause | Solution |
|---|---|---|
| `No module named robot` | mauvais Python | commencer par `.venv\Scripts\python` |
| `ERR_CONNECTION_REFUSED` | site arrêté | relancer `node site\server.mjs` |
| `EADDRINUSE` | port 4300 occupé | changer de port, voir ci-dessous |
| `No keyword with name` | un seul espace, ou faute de frappe | mettre quatre espaces |

```powershell
# Fenêtre du site : choisir le port 4305, pour cette fenêtre seulement, puis démarrer
$env:PORT = "4305"; node site\server.mjs
```

**Résultat** : l'adresse affichée se termine par `4305`.

```powershell
# Fenêtre des tests : donner la même adresse aux tests
$env:BOUTIQUE_URL = "http://localhost:4305"
```

**Résultat** : rien ne s'affiche. La valeur disparaît quand tu fermes la fenêtre.

## 10. Solutions

### Solution 1.1

Le test échoue avec `119.7 != 120.0`. La valeur obtenue vient en premier, la valeur attendue ensuite. Un test que l'on n'a jamais vu échouer n'a encore rien prouvé : il pourrait ne rien vérifier.

### Solution 1.2

Ajoute la vérification **avant** le calcul :

```robotframework
Appliquer Une Remise
    [Documentation]    Renvoie le prix après une remise en pour cent.
    [Arguments]    ${prix: float}    ${remise: float}=0
    Should Be True    0 <= $remise <= 100    La remise doit être entre 0 et 100, reçu : ${remise}
    ${resultat}=    Evaluate    $prix * (100 - $remise) / 100
    RETURN    ${resultat}
```

Et le test du refus, dans `*** Test Cases ***` :

```robotframework
Une Remise De Cent Vingt Pour Cent Est Refusée
    Run Keyword And Expect Error    La remise doit être entre 0 et 100*
    ...    Appliquer Une Remise    200    120
```

Relance la commande de la section 7. Tu dois lire `3 tests, 3 passed`. L'étoile à la fin du message accepte n'importe quelle suite. Erreur fréquente : contrôler le résultat après le calcul, le message parle alors du prix et non de la vraie cause.

## Avant de passer au TP 2

- [ ] `robot --version` répond `7.5.1`.
- [ ] Le test sans navigateur et le test web sont verts.
- [ ] Je sais ouvrir le rapport et retrouver une étape dans le journal.
- [ ] Je sais expliquer la règle des deux espaces.
