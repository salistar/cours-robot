# TP 3. Diagnostiquer, accélérer et automatiser

**Auteur : Idriss Kriouile, Tech Lead Automation et QA.**

- **À faire après** : modules 10 à 12 du cours, et le TP 2.
- **Résultat** : tu sais choisir tes tests, lire un échec, traiter un test instable, lancer en parallèle et préparer la CI.

## 1. Préparer

Ce TP utilise des échecs **volontaires**, rangés dans la solution.

```powershell
# Depuis la racine du dépôt : copier les démonstrations dans ton projet
Copy-Item -Recurse tp\projet\solution\demos C:\tp-qa\tp-robot\demos
```

**Résultat** : rien ne s'affiche. Le dossier `demos` contient quatre fichiers.

```powershell
# Copier aussi le fichier d'options de la série de fumée
Copy-Item tp\projet\solution\fumee.args C:\tp-qa\tp-robot
```

**Résultat** : rien ne s'affiche. Vérifie que le site répond toujours, comme au TP 2.

## 2. Choisir les tests

Reviens dans `C:\tp-qa\tp-robot`.

```powershell
# Lancer un seul test d'après son nom ; les guillemets protègent les espaces
.venv\Scripts\python -m robot -d resultats --test "Panier Vidé" tests
```

**Résultat** : `1 test, 1 passed`. `contains no tests matching name` : le nom est mal écrit.

```powershell
# Garder seulement les tests qui portent le tag fumee
.venv\Scripts\python -m robot -d resultats --include fumee tests
```

**Résultat** : `5 tests, 5 passed`, un par grande fonction.

```powershell
# Garder les cas négatifs, mais retirer ceux qui ouvrent un navigateur
.venv\Scripts\python -m robot -d resultats --include negatif --exclude web tests
```

**Résultat** : `3 tests, 3 passed`, les erreurs de l'API. L'exclusion l'emporte toujours.

```powershell
# Lire les options dans un fichier, pour ne pas les retaper
.venv\Scripts\python -m robot --argumentfile fumee.args tests
```

**Résultat** : la suite s'appelle « Fumée » et les rapports vont dans `resultats-fumee`.

```powershell
# Mélanger l'ordre des tests ; 1234 fixe le tirage pour pouvoir le rejouer
.venv\Scripts\python -m robot -d resultats --randomize tests:1234 tests\30_panier.robot
```

**Résultat** : `3 tests, 3 passed`, dans un autre ordre que celui du fichier. Un test qui échoue seulement ici dépend d'un autre test.

### Exercice 3.1. Trouver la bonne option

Écris l'option qui lance : a) les tests négatifs de l'interface web ; b) les tests d'API ou de panier ; c) tous les tests dont le nom commence par « Recherche ».

## 3. Lire un échec

```powershell
# Lancer la démonstration d'échec
.venv\Scripts\python -m robot -d resultats demos\demo_echec.robot
```

**Résultat** : `2 tests, 1 passed, 1 failed`. Le message dit : le texte aurait dû être `99,90 €` mais il était `99,80 €`.

```powershell
# Ouvrir le journal détaillé, déjà déplié sur l'étape en échec
Invoke-Item resultats\log.html
```

**Résultat** : l'étape rouge est visible sans chercher.

![Le journal ouvert sur l'échec](../captures/journal-echec.png)

Suis cet ordre : message, étape rouge, capture d'écran, étapes précédentes, puis code.

### Exercice 3.2. Qui a tort ?

Un clavier coûte 49,90 €. Le site ou le test ? Corrige le bon, dans une copie du fichier, et relance.

```powershell
# Relancer en enregistrant tout, mais en affichant le niveau INFO à l'ouverture
.venv\Scripts\python -m robot -d resultats --loglevel TRACE:INFO demos\demo_echec.robot
```

**Résultat** : le même échec. Dans le journal, le menu en haut à droite permet de passer à TRACE et de lire les échanges avec le navigateur. Ce journal peut contenir des mots de passe : relis-le avant de le partager.

```powershell
# Lire et contrôler les fichiers sans exécuter les mots-clés
.venv\Scripts\python -m robot --dryrun --output NONE --log NONE --report NONE tests
```

**Résultat** : tous les tests en `PASS`, en quelques secondes. Cela prouve que les noms et les arguments sont justes, rien de plus.

## 4. Un test instable

`demos\demo_instable.robot` fait le même contrôle deux fois, sans attente puis avec attente :

```robotframework
*** Settings ***
Documentation       Un test sans attente, puis le même avec la bonne attente.
Resource            ../resources/produits.resource
Suite Setup         Ouvrir La Boutique
Suite Teardown      Fermer La Boutique
Test Setup          Repartir De Zéro


*** Test Cases ***
Sans Attente
    Go To    ${URL}/produits
    # Mauvais : la liste met environ 400 ms à arriver, on regarde trop tôt.
    Le Nombre De Produits Doit Être    4

Avec Attente
    Go To    ${URL}/produits
    # Bon : on attend la première carte, sans durée fixe.
    Wait Until Element Is Visible    ${CARTE_PRODUIT}
    Le Nombre De Produits Doit Être    4
```

```powershell
# Comparer le même contrôle sans attente et avec attente
.venv\Scripts\python -m robot -d resultats demos\demo_instable.robot
```

**Résultat** : `2 tests, 1 passed, 1 failed`. Le premier regarde la page avant l'arrivée des produits, le second attend la première carte. Une pause fixe cacherait le problème sans le régler.

Pour la relance, `demo_hasard.robot` échoue exprès au premier passage.

```powershell
# Premier passage : un échec voulu
.venv\Scripts\python -m robot -d resultats demos\demo_hasard.robot
```

**Résultat** : `2 tests, 1 passed, 1 failed`. Si tout est vert, une exécution précédente avait laissé sa marque dans le dossier temporaire : relance une fois, l'échec revient.

```powershell
# Relancer les seuls échecs, dans d'autres fichiers, pour garder les premières preuves
.venv\Scripts\python -m robot -d resultats --rerunfailed resultats\output.xml --output relance.xml --log relance.html --report NONE demos\demo_hasard.robot
```

**Résultat** : `1 test, 1 passed`. Un seul test a été rejoué.

```powershell
# Fusionner les deux passages en un seul rapport
.venv\Scripts\python -m robot.rebot -d resultats --merge resultats\output.xml resultats\relance.xml
```

**Résultat** : `2 tests, 2 passed`. Ouvre le journal : l'ancien échec y est toujours écrit.

![La fusion garde l'ancien statut](../captures/journal-fusion.png)

### Exercice 3.3. Que faire de ce vert ?

Le rapport fusionné est vert. Écris en trois phrases ce que tu dis à ton équipe.

## 5. Aller plus vite

```powershell
# Mesurer la durée d'une exécution normale ; Measure-Command masque la sortie des tests
Measure-Command { .venv\Scripts\python -m robot -d resultats tests } | Select-Object TotalSeconds
```

**Résultat** : une durée en secondes. Pour le cours, la mesure était de 29,7 secondes. La tienne sera différente.

```powershell
# Trois fichiers à la fois au plus ; --command dit à pabot quel robot utiliser
.venv\Scripts\pabot --command .venv\Scripts\robot.exe --end-command --processes 3 -d resultats-pabot tests
```

**Résultat** : `23 passed`, puis `Total testing` (le travail additionné) et `Elapsed time` (le temps attendu). Pour le cours : 40,19 et 17,19 secondes. « Le fichier spécifié est introuvable » : la partie `--command` manque.

## 6. Le code de retour et les autres outils

```powershell
# Lancer la démonstration d'échec, puis afficher le code de retour
.venv\Scripts\python -m robot -d resultats demos\demo_echec.robot; $LASTEXITCODE
```

**Résultat** : `1` à la fin, car un test a échoué. C'est ce nombre que lit la CI.

```powershell
# Provoquer le code 252 avec un tag qui n'existe pas
.venv\Scripts\python -m robot -d resultats --include inconnu tests; $LASTEXITCODE
```

**Résultat** : `contains no tests matching tag 'inconnu'`, puis `252`. La commande est fausse, aucun test n'a été lancé.

```powershell
# Ajouter un fichier au format xUnit, lu par les outils d'intégration continue
.venv\Scripts\python -m robot -d resultats --xunit xunit.xml tests\40_api.robot
```

**Résultat** : une ligne `XUnit:` s'ajoute aux emplacements des rapports.

## 7. L'intégration continue

Le fichier `.github/workflows/robot.yml` de la solution fait le travail du début à la fin :

```yaml
name: Tests Robot Framework

# Quand lancer : à chaque envoi de code et à chaque demande de fusion.
on: [push, pull_request]

jobs:
  tests:
    runs-on: ubuntu-latest
    timeout-minutes: 15
    steps:
      # 1. Récupérer le code du dépôt.
      - uses: actions/checkout@v4
      # 2. Installer Python et Node.js.
      - uses: actions/setup-python@v5
        with:
          python-version: "3.11"
          cache: pip
      - uses: actions/setup-node@v4
        with:
          node-version: "24"
      # 3. Installer les mêmes versions que sur ton PC.
      - run: python -m pip install -r requirements.txt
      # 4. Contrôler le style, puis lire les tests sans les exécuter.
      - run: robocop check tests resources
      - run: robot --dryrun --output NONE --log NONE --report NONE tests
      # 5. Démarrer le site en arrière-plan et attendre qu'il réponde.
      - run: |
          node site/server.mjs &
          curl --retry 10 --retry-connrefused --retry-delay 1 -fsS http://localhost:4300/ > /dev/null
      # 6. Lancer les tests. Chrome est déjà présent sur ubuntu-latest.
      - run: robot --outputdir resultats --xunit xunit.xml tests
      # 7. Garder les rapports, surtout en cas d'échec.
      - uses: actions/upload-artifact@v4
        if: always()
        with:
          name: rapports-robot
          path: resultats/
```

Ce fichier n'a **pas** été exécuté sur GitHub pendant la préparation du cours. Seules les commandes `robocop` et `robot` ont été lancées, en local. À ton premier envoi, lis le journal de chaque étape.

### Exercice 3.4. Réparer une chaîne qui ment

Une équipe utilise `robot tests || true`, ne garde que `report.html`, et attend 70 minutes à chaque demande de fusion. Propose une organisation en quatre actions.

## 8. Quand rien ne marche

```powershell
# Provoquer la panne : viser un port où rien ne répond, pour cette fenêtre seulement
$env:BOUTIQUE_URL = "http://localhost:4399"; .venv\Scripts\python -m robot -d resultats tests\01_premiere_page.robot
```

**Résultat** : un échec avec `ERR_CONNECTION_REFUSED`. Quand tous les tests web échouent ainsi, le problème vient de l'environnement.

```powershell
# Effacer la variable pour revenir à l'adresse par défaut
Remove-Item Env:BOUTIQUE_URL
```

**Résultat** : rien ne s'affiche. Relance le même fichier : il redevient vert.

## 9. Solutions

### Solution 3.1

a) `--include negatifANDweb` ; b) `--include apiORpanier` ; c) `--test "Recherche*"`. `AND` et `OR` s'écrivent en majuscules, sans espace. Deux `--include` séparés veulent dire « ou », pas « et ».

### Solution 3.2

Deux fois 49,90 font 99,80. Le site a raison, le test a tort. On corrige la valeur attendue parce que la règle métier le confirme, et non pour obtenir du vert. La version corrigée :

```robotframework
*** Settings ***
Documentation       La version corrigée de demo_echec.robot.
Resource            ../resources/produits.resource
Resource            ../resources/panier.resource
Suite Setup         Ouvrir La Boutique
Suite Teardown      Fermer La Boutique
Test Setup          Repartir De Zéro


*** Test Cases ***
Total De Deux Claviers
    Ouvrir La Page Produits
    Ajouter Au Panier    Clavier
    Ajouter Au Panier    Clavier
    Ouvrir La Page Panier
    # Corrigé : 2 x 49,90 € font 99,80 €.
    Le Total Doit Être    99,80 €

Panier Vide
    Ouvrir La Page Panier
    Le Panier Doit Être Vide
```

### Solution 3.3

Exemple : « Le test a échoué une fois, puis réussi sans changement du code. Il est noté comme instable, avec une personne responsable et une date. On cherche la cause avec le premier journal, que nous avons gardé. » Dire seulement « c'est vert » cacherait l'information.

### Solution 3.4

1. Retirer `|| true`, pour qu'un échec bloque.
2. Garder tout le dossier de résultats, avec `if: always()`.
3. À chaque fusion, lancer le style, la fumée et l'API ; lancer le reste la nuit, en parallèle.
4. Avant de bloquer les fusions, isoler et réparer les tests instables, sinon l'équipe contournera la chaîne.

## Avant de partager ton projet

- [ ] `.venv` et les dossiers `resultats*` sont dans `.gitignore`.
- [ ] Aucun mot de passe réel dans les fichiers ni dans les journaux.
- [ ] `requirements.txt` fixe les versions.
- [ ] Une autre personne peut tout lancer avec le README.
