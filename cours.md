## 1. Principes et mots-clés

**Auteur : Idriss Kriouile, Tech Lead Automation et QA chez ALTEN, ingénieur QA senior.**

Ce support accompagne les douze vidéos du cours. Il va à l'essentiel : les règles, le code à retrouver vite, les pannes et des exercices corrigés. Les exemples utilisent Robot Framework 7.5.1, SeleniumLibrary 6.9.0 et RequestsLibrary 0.9.7 avec Python 3.11, sur une petite boutique locale fournie avec les TP.

:::def Robot Framework
Outil libre d'automatisation de tests. Il lit des fichiers texte, exécute les mots-clés qu'ils contiennent, puis produit un rapport. Il ne connaît ni le web ni les bases de données : ce sont des **bibliothèques** qui agissent.
:::

:::def Mot-clé (keyword)
Action qui porte un nom. Elle peut recevoir des arguments, renvoyer une valeur et appeler d'autres mots-clés.
:::

```mermaid Les couches d'un projet
flowchart LR
  A["Tests : quoi ?"] --> B["Mots-clés métier : comment ?"]
  B --> C["Bibliothèques : technique"]
  C --> D["Application"]
```

| Situation | Bon choix | Pourquoi |
|---|---|---|
| Équipe mixte, métier et technique | Robot Framework | tests relisibles par tous |
| Parcours écran, API et base | Robot Framework | un seul outil, un seul rapport |
| Équipe uniquement TypeScript | Playwright Test | même langage que l'application |
| Calcul isolé, nombreux cas | tests unitaires | rapides, au plus près du code |
| Milliers d'utilisateurs simultanés | outil de charge | Robot n'est pas fait pour cela |

:::retenir
Un test raconte ce que l'on vérifie. Le détail technique, sélecteur ou attente, vit dans la couche en dessous.
:::

:::exo 1.1 | Trouver la bonne couche | facile
L'identifiant du champ e-mail change. Vingt tests se connectent. Combien de fichiers corriges-tu dans un projet bien organisé, et lequel ?
:::

:::sol 1.1
Un seul : la ressource de la page de connexion, qui contient le sélecteur. Si tu dois ouvrir les tests, c'est qu'ils contiennent de la technique. Modifier la bibliothèque serait faux : elle sait écrire dans un champ, elle ne connaît pas ta page.
:::

## 2. Installer

```powershell
# Créer un Python isolé dans le dossier .venv
py -3.11 -m venv .venv
# Installer les paquets, aux versions fixées
.venv\Scripts\python -m pip install -r requirements.txt
# Vérifier Robot Framework, puis la compatibilité des paquets
.venv\Scripts\python -m robot --version
.venv\Scripts\python -m pip check
# Dans une deuxième fenêtre : démarrer la boutique
node site\server.mjs
```

La troisième commande doit répondre `Robot Framework 7.5.1 (Python 3.11.x on win32)`, la quatrième `No broken requirements found.`, et la dernière affiche l'adresse du site sans rendre la main.

:::def Environnement virtuel
Dossier qui contient un Python et ses propres paquets. Deux projets peuvent utiliser deux versions différentes sans se gêner. Pour désinstaller, on supprime le dossier.
:::

| Panne | Cause | Solution |
|---|---|---|
| `No module named robot` | Python du système utilisé | appeler `.venv\Scripts\python` |
| activation refusée par PowerShell | scripts désactivés | ne pas activer, donner le chemin complet |
| `EADDRINUSE` | port occupé | garder l'autre fenêtre, ou changer `PORT` et `BOUTIQUE_URL` |
| `ERR_CONNECTION_REFUSED` | site arrêté | relancer `node site\server.mjs` |

```mermaid Diagnostiquer dans l'ordre
flowchart TD
  A(["robot --version répond ?"]) -->|non| B["Corriger Python ou .venv"]
  A -->|oui| C(["Le test sans navigateur passe ?"])
  C -->|non| D["Voir les paquets et la syntaxe"]
  C -->|oui| E(["Le site répond ?"])
  E -->|non| F["Voir la fenêtre et le port"]
  E -->|oui| G["Lire le journal du test"]
```

:::exo 2.1 | Le port change | moyen
Tu démarres le site avec `$env:PORT = "4305"`. Il répond dans ton navigateur, mais tous les tests web échouent. Pourquoi, et que fais-tu ?
:::

:::sol 2.1
Les tests cherchent toujours le port 4300, leur valeur par défaut. Dans la fenêtre des tests, écris `$env:BOUTIQUE_URL = "http://localhost:4305"`. Une variable d'environnement ne vaut que pour la fenêtre où elle est écrite : la définir dans celle du site ne suffit pas.
:::

## 3. Le premier test

```robotframework
*** Settings ***
Documentation       Premier test avec un navigateur.
Library             SeleniumLibrary

*** Variables ***
${URL}              %{BOUTIQUE_URL=http://localhost:4300}
${NAVIGATEUR}       headlesschrome

*** Test Cases ***
La Page De Connexion S'ouvre
    [Tags]    fumee    web
    Open Browser    ${URL}    ${NAVIGATEUR}
    Title Should Be    Connexion | Boutique TP
    Page Should Contain Element    id:email
    [Teardown]    Close Browser
```

| Section | Contenu |
|---|---|
| `*** Settings ***` | bibliothèques, ressources, préparation, tags |
| `*** Variables ***` | valeurs nommées |
| `*** Test Cases ***` | les tests, absents d'une ressource |
| `*** Keywords ***` | tes mots-clés |

:::piege Un seul espace
Il faut **au moins deux espaces** entre un mot-clé et ses valeurs, quatre par usage. Avec un seul, `Log Bonjour` devient un nom de mot-clé, et Robot répond `No keyword with name 'Log Bonjour' found`.
:::

:::def Assertion
Vérification qui compare la valeur obtenue avec la valeur attendue. Sans elle, un script est une démonstration, pas un test.
:::

Chaque test suit quatre temps : préparer, agir, vérifier, nettoyer. Avant de lui faire confiance, on fausse la valeur attendue une fois. Le message `119.7 != 120.0` se lit : obtenu, différent de, attendu.

:::astuce Trouver un mot-clé sans Internet
`python -m robot.libdoc SeleniumLibrary list "*Title*"` cherche dans les noms, et `show "Title Should Be"` affiche les arguments.
:::

:::exo 3.1 | Réparer trois lignes | facile
Corrige : `${n} = Evaluate    2 + 3`, puis `Should Be Equal    ${n}    5`, puis `Log Le nombre est bon`.
:::

:::sol 3.1
`${n} =    Evaluate    2 + 3`, avec une vraie séparation avant `Evaluate`. `Should Be Equal    ${n}    ${5}`, car `5` écrit seul est un texte. `Log    Le nombre est bon`. L'erreur fréquente est de corriger les espaces et d'oublier le type.
:::

## 4. Syntaxe, variables et types

| Écriture | Contient | Exemple |
|---|---|---|
| `${NOM}` | une valeur | `${CLIENT}` |
| `@{NOMS}` | une liste | `${VILLES}[0]`, `${VILLES}[-1]` |
| `&{FICHE}` | des paires clé et valeur | `${COMPTE}[solde]` |
| `%{ENV=défaut}` | l'environnement | `%{PORT=4300}` |

`${EMPTY}` est un texte vide, `${SPACE}` un espace, `${CURDIR}` le dossier du fichier en cours.

:::piege Cinq n'est pas cinq
Tout ce que tu écris directement dans un fichier est un texte. `5 (integer) != 5 (string)` se corrige avec `${5}`, avec `type=int`, ou avec `Should Be Equal As Integers`.
:::

```robotframework
VAR    ${age: int}=    42
VAR    ${prix: Decimal}=    19.90
VAR    ${jeton}=    abc123    scope=TEST
```

`VAR` existe depuis la version 7.0, les types dans les variables depuis la 7.3, le type `Secret` depuis la 7.4. `Secret` masque la valeur dans le journal, mais ne la chiffre pas. Pour l'argent, `Decimal` évite les petites erreurs des nombres à virgule flottante.

:::def Portée (scope)
Zone où une variable est visible : `LOCAL` (par défaut), `TEST`, `SUITE`, `SUITES`, `GLOBAL`. Garder la plus petite possible, et faire sortir une valeur avec `RETURN`.
:::

```mermaid Du plus fort au plus faible
flowchart TD
  A["Option --variable ou -v"] --> B["Fichier --variablefile"]
  B --> C["Section Variables du fichier de test"]
  C --> D["Ressources importées"]
```

:::exo 4.1 | Quelle valeur gagne ? | moyen
`NAVIGATEUR` vaut `firefox` dans une ressource et `chrome` dans le fichier de test. On lance avec un fichier de variables où il vaut `edge`. Quelle valeur est utilisée ? Et si l'on ajoute `-v NAVIGATEUR:safari` ?
:::

:::sol 4.1
`edge`, car un fichier donné à la commande passe avant le fichier de test. Avec `-v`, c'est `safari` : l'option directe l'emporte toujours. Quand une valeur te surprend, regarde d'abord la commande qui a lancé les tests, surtout en CI.
:::

## 5. Mots-clés utilisateur et ressources

```robotframework
*** Keywords ***
Calculer Le Prix
    [Documentation]    Prix TTC avec 20 % de TVA.
    [Arguments]    ${ht: Decimal}    ${remise: Decimal}=0
    IF    not 0 <= $remise <= 100    Fail    Remise invalide : ${remise}
    ${ttc}=    Evaluate    $ht * (100 - $remise) / 100 * 120 / 100
    RETURN    ${ttc}
```

| Argument | Sens |
|---|---|
| `${nom}` | obligatoire |
| `${ville}=Rabat` | facultatif |
| `@{noms}` | autant de valeurs que l'on veut |
| `&{options}` | arguments nommés non déclarés |
| `${montant: int}` | converti, ou refusé avant la première action |

:::def Ressource
Fichier `.resource` qui contient des mots-clés, des variables et des imports, sans aucun test. Usage conseillé : une ressource par page, plus une ressource commune.
:::

```mermaid Les dépendances vont dans un seul sens
flowchart LR
  A["30_panier.robot"] --> B["produits.resource"]
  A --> C["panier.resource"]
  B --> D["commun.resource"]
  C --> D
  D --> E["SeleniumLibrary"]
```

`Suite Setup` s'exécute une fois avant les tests du fichier, `Test Setup` avant chaque test. On ouvre le navigateur dans le premier, on remet l'état à zéro dans le second.

:::astuce Bien nommer
Une action commence par un verbe : `Payer La Commande`. Une vérification dit ce qui doit être vrai : `Le Panier Doit Être Vide`. Un nom avec plusieurs « et » annonce un mot-clé à découper.
:::

:::exo 5.1 | Deux mots-clés du même nom | moyen
Robot répond `Multiple keywords with name 'Calculer Le Prix' found`. Donne une solution immédiate et une solution durable.
:::

:::sol 5.1
Immédiate : écrire le nom complet, `05_prix.Calculer Le Prix`, avec le nom du fichier de ressource. Durable : renommer, par exemple `Calculer Le Prix Export`, pour que chaque nom dise ce qu'il fait. Robot refuse de choisir au hasard, et c'est une bonne protection.
:::

## 6. Tests web

Un clic rend la main dès qu'il est fait. La réponse du serveur, elle, arrive plus tard. C'est l'origine de beaucoup de tests instables.

```mermaid Le décalage à connaître
sequenceDiagram
  participant T as Test
  participant C as Chrome
  participant S as Site
  T->>C: cliquer
  C->>S: envoyer le formulaire
  C-->>T: clic terminé
  S-->>C: réponse, plus tard
```

| Sélecteur | Exemple | Avis |
|---|---|---|
| identifiant | `id:email` | stable et court |
| attribut de test | `css:[data-testid="total"]` | prévu pour cela |
| rôle | `css:[role="alert"]` | proche de l'utilisateur |
| texte | `xpath://h2[.="Clavier"]` | dépend de la langue |
| position | `xpath://div[2]/button[1]` | casse au moindre changement |

:::def Attente explicite
Attendre un état précis, avec une durée maximale. Le test continue dès que l'état est atteint. Exemple : `Wait Until Element Is Visible`.
:::

:::piege Sleep
Deux secondes de pause dans deux cents tests font presque sept minutes à chaque exécution. Et si le serveur met trois secondes, le test échoue quand même. Attends un état, jamais une durée.
:::

```robotframework
Ajouter Au Panier
    [Arguments]    ${nom}
    Click Button    css:button[aria-label="Ajouter ${nom}"]
    Wait Until Element Contains    ${MESSAGE}    ${nom} ajouté au panier.
```

`not found` : l'élément n'existe pas à cet instant, donc sélecteur faux, mauvaise page ou lecture trop tôt. `not visible after 2 seconds` : on a attendu en vain, la capture d'écran dira pourquoi.

**SeleniumLibrary ou Browser Library ?** Browser s'appuie sur Playwright et attend automatiquement avant une action ; son installation demande une étape de plus. Elle mérite d'être étudiée pour un projet neuf. Pour une grande suite existante qui fonctionne, migrer demande une vraie raison.

:::exo 6.1 | Une fois sur vingt | moyen
Un test attend une seconde, puis compte les produits. Il échoue parfois. Écris la bonne version et explique pourquoi cinq secondes ne règlent rien.
:::

:::sol 6.1
`Wait Until Element Is Visible    ${CARTE_PRODUIT}`, puis le comptage. L'attente s'arrête dès l'arrivée de la première carte, et échoue avec un message clair après le délai. Cinq secondes ralentissent toutes les exécutions et échoueront encore le jour où le serveur en prendra six. Mettre l'attente dans `Ouvrir La Page Produits` évite de l'oublier. Si les cartes arrivent une par une, attends plutôt le nombre attendu.
:::

## 7. Tests d'API

| Code | Sens | Qui doit agir ? |
|---|---|---|
| 200 | accepté | personne |
| 400 | demande mal formée | le client |
| 401 | identité refusée | le client |
| 404 | adresse inconnue | le client |
| 500 | erreur interne | le serveur, c'est une anomalie |

```robotframework
*** Settings ***
Library             RequestsLibrary
Suite Setup         Create Session    boutique    ${URL}

*** Test Cases ***
Connexion Refusée
    VAR    &{corps}=    email=testeur@example.com    mdp=faux
    ${reponse}=    POST On Session    boutique    /api/connexion
    ...    json=${corps}    expected_status=401
    Should Be Equal    ${reponse.json()}[erreur]    Identifiants incorrects
```

:::piege Le refus oublié
Sans `expected_status`, un code 4xx ou 5xx fait échouer l'appel avec `HTTPError: 401`. Si le refus est la bonne réponse, il faut le déclarer.
:::

```mermaid Quatre questions, dans l'ordre
flowchart LR
  A["Code"] --> B["Forme"]
  B --> C["Valeurs"]
  C --> D["Effet"]
```

Un prix négatif a une forme parfaite, et il est pourtant faux. Un serveur peut répondre « créé » sans rien enregistrer : relis l'objet avec une deuxième demande.

Pour tester l'affichage d'une panne, on remplace la réponse **dans le navigateur** avant d'ouvrir la page. Le serveur ne reçoit rien, les autres tests ne sont pas dérangés. La panne se retire dans le `Test Teardown`.

:::exo 7.1 | Les cas d'une création | difficile
`POST /clients` demande un nom et accepte une ville. Liste six cas avec le résultat attendu.
:::

:::sol 7.1
Nom et ville : accepté. Nom seul : accepté. Nom absent : refusé. Nom vide : refusé, ce n'est pas le même cas. Corps qui n'est pas du JSON : refusé. Deux envois identiques : la règle est à demander au métier. Pour les cas acceptés, relire le client avec un `GET`. Les codes exacts, 201 ou 200, 400 ou 422, viennent de la spécification, pas d'une habitude.
:::

## 8. Tests pilotés par les données

```robotframework
*** Settings ***
Test Template       La Connexion Est Refusée Avec

*** Test Cases ***              EMAIL                  MOT DE PASSE
Mot De Passe Faux               ${EMAIL}               faux
Compte Inconnu                  inconnu@example.com    ${MOT_DE_PASSE}
Espace En Trop                  ${EMAIL}               ${MOT_DE_PASSE}${SPACE}

*** Keywords ***
La Connexion Est Refusée Avec
    [Arguments]    ${email}    ${mdp}
    Se Connecter    ${email}    ${mdp}
    La Connexion Doit Être Refusée
```

| Écriture | Résultat | Usage |
|---|---|---|
| `Test Template` dans les réglages | un test par ligne | cas importants, à nommer |
| `[Template]` dans un test | un seul test, toutes les lignes jouées | petites variations |
| `FOR` ordinaire | s'arrête au premier échec | étapes liées |
| `[Template]` et `FOR` | tous les échecs listés | cas lus dans un fichier |

:::def Valeur limite
Valeur placée au bord d'une règle. Pour un âge accepté de 18 à 65 ans : 17, 18, 65 et 66.
:::

```axe Âge accepté de 18 à 65 ans
Refusé | moins de 18 | | ko
Accepté | 18 | 65 | ok
Refusé | plus de 65 | | ko
17 ! ko
18 ! ok
65 ! ok
66 ! ko
```

:::retenir
Donne un nom à chaque ligne de données, et fais-le apparaître dans le message d'échec. N'utilise jamais de données réelles de clients.
:::

:::exo 8.1 | Frais de livraison | moyen
Livraison à 5 € sous 50 € d'achat, gratuite de 50 € à 200 € inclus, avec un cadeau au-delà de 200 €. Quels montants testes-tu ?
:::

:::sol 8.1
49,99 (5 €), 50,00 (gratuit), 200,00 (gratuit), 200,01 (gratuit et cadeau). Le plus petit pas est le centime. Sans le mot « inclus », il faudrait poser la question avant d'écrire le test.
:::

## 9. Une bibliothèque Python

Quand il faut calculer, trier ou lire un format, une fonction Python est plus courte et plus facile à tester qu'une suite de mots-clés.

```python
from decimal import Decimal

from robot.api.deco import keyword, library


@library(scope="SUITE")
class BoutiqueOutils:
    @keyword
    def convertir_prix(self, texte: str) -> Decimal:
        """Transforme « 119,70 € » en nombre décimal exact 119.70."""
        return Decimal(texte.replace("€", "").replace(",", ".").strip())
```

- `@library` sur la classe et `@keyword` sur chaque méthode publiée : le reste demeure privé.
- Les types déclarés guident la conversion. `deux cents` pour un `Decimal` est refusé avant l'appel.
- Une exception fait échouer le mot-clé, et son texte devient le message du test.
- `AssertionError` pour une vérification ratée, `ValueError` pour une donnée impossible.

| Portée | Objet neuf pour | Usage |
|---|---|---|
| `TEST` | chaque test | choix par défaut, le plus sûr |
| `SUITE` | chaque fichier | ressource partagée dans le fichier |
| `GLOBAL` | toute l'exécution | connexion coûteuse, avec prudence |

:::piege Lire la première erreur
`Library ... does not exist` s'affiche en haut, puis `No keyword with name ... found` dans le test. La seconde n'est qu'une conséquence. Corrige le chemin de la bibliothèque.
:::

La bibliothèque a ses propres tests, avec `unittest`, sans lancer Robot. Si elle se trompe, tous les tests se trompent avec elle.

:::exo 9.1 | Masquer une carte | difficile
Écris une méthode qui garde les 6 premiers et les 4 derniers chiffres d'un numéro. Pourquoi ne suffit-elle pas à protéger une vraie carte ?
:::

:::sol 9.1
```python
@keyword
def masquer_carte(self, numero: str) -> str:
    chiffres = numero.replace(" ", "")
    if not chiffres.isdigit() or not 13 <= len(chiffres) <= 19:
        raise ValueError("Numéro de carte invalide")
    return chiffres[:6] + "*" * (len(chiffres) - 10) + chiffres[-4:]
```
Le message d'erreur ne répète pas le numéro. Mais l'argument complet a déjà pu être écrit dans le journal. La vraie protection est de n'utiliser que des numéros de test.
:::

## 10. Contrôle et gestion d'erreurs

| Besoin | Écriture |
|---|---|
| choisir | `IF` / `ELSE IF` / `ELSE` / `END` |
| parcourir | `FOR    ${x}    IN    @{liste}` |
| compter | `IN RANGE    1    5` donne 1, 2, 3, 4 |
| rang et valeur | `IN ENUMERATE` |
| deux listes | `IN ZIP    ${a}    ${b}    mode=STRICT` |
| attendre un état | `Wait Until Keyword Succeeds    5s    200ms    …` |
| boucle limitée | `WHILE    condition    limit=5s` |

```robotframework
TRY
    Fermer Le Bandeau
EXCEPT    Bandeau absent
    Log    Pas de bandeau : la suite est normale
END
```

:::piege Le test menteur
Un `EXCEPT` sans message attrape tout : la panne, la faute de frappe et le vrai défaut. Le test reste vert pour toujours. Nomme l'erreur acceptée, et ne laisse dans le `TRY` que l'étape qui a le droit d'échouer.
:::

Quand l'erreur est le but du test, utilise `Run Keyword And Expect Error    Stock insuffisant*    …`. Le test échoue si aucune erreur n'arrive.

```mermaid Le nettoyage a toujours lieu
flowchart LR
  A["Test Setup"] --> B["Étapes"]
  B -->|réussite| C["Test Teardown"]
  B -->|échec| C
  C --> D["Test suivant, état propre"]
```

Le tag `robot:continue-on-failure` montre tous les échecs d'un test. Il convient à des contrôles indépendants, comme les champs d'une fiche, pas à un parcours où chaque étape dépend de la précédente.

:::exo 10.1 | Boucle bloquée | moyen
Robot affiche `WHILE loop was aborted because it did not finish within the limit of 5 iterations`. Faut-il augmenter la limite ?
:::

:::sol 10.1
Pas tout de suite. Cherche d'abord pourquoi la condition reste vraie : statut jamais mis à jour, faute dans la valeur attendue, traitement réellement bloqué. On augmente la limite seulement si le traitement est normal et plus long que prévu. On ajoute aussi une sortie immédiate si le statut vaut `ERREUR`.
:::

## 11. Rapports et débogage

| Fichier | Répond à |
|---|---|
| `report.html` | combien ? pour l'équipe |
| `log.html` | où et pourquoi ? pour celui qui cherche |
| `output.xml` | données pour `rebot` et les relances |
| capture d'écran | que montrait la page au moment de l'échec ? |

**Ordre de lecture** : premier message, étape rouge, capture, étapes précédentes, puis code.

```mermaid Qui a tort ?
flowchart TD
  A(["La page respecte la règle ?"]) -->|non| B["Défaut : ouvrir une anomalie"]
  A -->|oui| C(["L'attendu est juste ?"])
  C -->|non| D["Corriger le test"]
  C -->|oui| E["Attente, donnée ou environnement"]
```

| Outil | Usage |
|---|---|
| `--loglevel TRACE:INFO` | tout enregistrer ; relire avant de partager, les secrets peuvent y être |
| `--dryrun` | contrôler les noms et les arguments sans rien exécuter |
| `--exitonfailure` | s'arrêter au premier échec |
| `--rerunfailed output.xml` | rejouer seulement les échecs |
| `rebot --merge` | réunir les deux passages, en gardant l'ancien échec |

:::def Test instable (flaky)
Test qui change de résultat sans changement du code. Causes fréquentes : attente absente, tests liés, données partagées, date ou hasard.
:::

:::retenir
Relancer donne une information, pas une solution. Chaque test sauvé par une relance reçoit un responsable et une date.
:::

:::exo 11.1 | Vingt-trois échecs d'un coup | facile
Toute la suite échoue en deux secondes, avec le même message. Quel est ton premier contrôle ?
:::

:::sol 11.1
L'environnement : le site répond-il, l'adresse est-elle la bonne, Robot est-il celui du projet ? Vingt-trois tests ne deviennent pas faux en même temps. Ouvrir le code d'un test à ce moment-là fait perdre du temps.
:::

## 12. Tags, parallèle et CI

```powershell
# La série de fumée
.venv\Scripts\python -m robot -d resultats --include fumee tests
# Les cas négatifs, sans navigateur
.venv\Scripts\python -m robot -d resultats --include negatif --exclude web tests
# Un ordre aléatoire, que l'on peut rejouer grâce à la graine 1234
.venv\Scripts\python -m robot -d resultats --randomize all:1234 tests
# Trois fichiers à la fois
.venv\Scripts\pabot --command .venv\Scripts\robot.exe --end-command --processes 3 -d resultats-pabot tests
```

| Code de retour | Sens |
|---|---|
| 0 | tout est vert |
| 1 à 249 | nombre d'échecs |
| 250 | 250 échecs ou plus |
| 252 | commande ou données invalides, par exemple un tag inconnu |
| 253 | exécution interrompue |
| 255 | erreur interne |

```barres Nos 23 tests, durée attendue en secondes
Robot, en série | 29.7 | 29,7 s
Pabot, 3 processus | 17.2 | 17,2 s
```

Ces deux durées ont été mesurées une fois, sur le PC qui a servi à préparer le cours. Trois processus ne divisent pas le temps par trois : il faut ouvrir plusieurs navigateurs, et le fichier le plus long impose son rythme.

:::piege Le parallèle révèle les liens cachés
Un compte partagé, un test qui en prépare un autre, un fichier au nom fixe : tout cela passe en série et casse en parallèle. Lance d'abord la suite dans un ordre aléatoire.
:::

```mermaid Une chaîne d'intégration continue
flowchart LR
  A["Style : robocop"] --> B["Dry run"]
  B --> C["Démarrer le site"]
  C --> D["Tests"]
  D --> E["Garder les rapports, toujours"]
```

Le fichier `.github/workflows/robot.yml` est fourni dans la solution. Il n'a pas été exécuté sur GitHub pendant la préparation du cours : lis le journal de ton premier essai. L'étape qui garde les rapports porte `if: always()`, sinon les preuves disparaissent justement en cas d'échec.

:::exo 12.1 | La chaîne toujours verte | difficile
La commande de CI est `robot tests || true`. Des défauts arrivent en production alors que tout est vert. Que changes-tu, et dans quel ordre ?
:::

:::sol 12.1
D'abord isoler les tests instables, pour que le rouge ait un sens. Puis retirer `|| true`, qui remplace tout échec par un succès. Ensuite garder tout le dossier de résultats. Enfin découper : style, fumée et API à chaque fusion, le reste la nuit. Si l'on bloque les fusions sans traiter les tests instables, l'équipe cherchera à contourner la chaîne.
:::

**Pour continuer** : termine les trois TP, puis choisis une application que tu connais et écris dix tests utiles, que tu sais expliquer un par un.
