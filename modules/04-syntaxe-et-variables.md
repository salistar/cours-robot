# 4. Syntaxe, variables et types
> Utiliser les variables, comprendre pourquoi cinq n'est pas toujours cinq, et choisir la bonne portée.

=== titre | Syntaxe, variables et types
Nommer les valeurs, et comprendre leur nature
@@ Ici Idriss Kriouile, Tech Lead Automation et QA. Une adresse, un prix, un nom de client. Dans un projet de tests, les valeurs sont partout. Aujourd'hui, on apprend à les nommer, à connaître leur type et à décider qui a le droit de les voir. Et on répond à l'énigme, pourquoi cinq n'est pas égal à cinq.

=== points | Pourquoi des variables ?
- Écrire une valeur une seule fois
- Lui donner un nom qui a du sens
- La changer sans toucher aux tests
@@ Une variable, c'est une étiquette posée sur une valeur. Elle apporte trois choses.
@@ La valeur est écrite à un seul endroit. L'adresse du site change, tu corriges une ligne, pas quarante.
@@ Elle porte un nom. Le nombre mille ne veut rien dire tout seul. Solde de départ, tout le monde comprend.
@@ Et surtout, on peut la remplacer depuis la ligne de commande. Le même test tourne sur ta machine, puis sur l'environnement de recette, sans modifier une seule lettre du fichier.

=== tableau | Les quatre écritures
| Écriture | Contient | Exemple d'usage |
|---|---|---|
| `${NOM}` | une valeur | `${CLIENT}` |
| `@{NOMS}` | une liste | `${VILLES}[0]` |
| `&{FICHE}` | des paires clé et valeur | `${COMPTE}[solde]` |
| `%{ENV}` | l'environnement | `%{PORT=4300}` |
@@ Robot utilise quatre signes. Le premier caractère te dit à quoi t'attendre.
@@[1] Le dollar, pour une valeur simple, un texte, un nombre, ou n'importe quel objet. C'est celui que tu écriras le plus souvent.
@@[2] L'arobase, pour une liste. Pour lire un élément, on revient au dollar, suivi de la position entre crochets. Attention, on compte à partir de zéro.
@@[3] L'esperluette, le et commercial, pour un dictionnaire. C'est une fiche avec des paires, une clé et sa valeur. Numéro, solde, ville.
@@[4] Et le pourcentage, pour une variable d'environnement, donc une valeur donnée par le système. Après le signe égal, on peut écrire une valeur de secours, au cas où la variable n'existe pas.

=== code | Les trois formes, en vrai
```robotframework
*** Variables ***
${CLIENT}           Sara
@{VILLES}           Meknès    Rabat    Casablanca
&{COMPTE}           numero=C-104    solde=${1000}

*** Test Cases ***
Lire Les Trois Formes
    Should Be Equal    ${CLIENT}    Sara
    Should Be Equal    ${VILLES}[0]    Meknès
    Should Be Equal    ${VILLES}[-1]    Casablanca
    Length Should Be    ${VILLES}    3
    Should Be Equal    ${COMPTE}[numero]    C-104
    Dictionary Should Contain Key    ${COMPTE}    solde
```
@@[2-4] Voici les trois formes dans un vrai fichier. Un client, trois villes, et la fiche d'un compte.
@@[8] On lit le client avec son nom, tout simplement.
@@[9-10] Dans la liste, zéro donne la première ville, Meknès. Et moins un donne la dernière, Casablanca. C'est pratique quand on ne connaît pas la longueur de la liste.
@@[12-13] Dans le dictionnaire, on demande la clé. Le numéro du compte, ou on vérifie seulement que la clé solde est présente. Ce dernier mot-clé vient de la bibliothèque Collections, qu'il faut importer.

=== comparaison | Passer la liste, ou l'ouvrir ?
## Avec le dollar
- La liste entière, en un seul argument
- Comme donner le sac fermé
## Avec l'arobase
- Chaque élément devient un argument
- Comme vider le sac sur la table
@@ Un piège se cache dans le choix du signe, au moment où tu appelles un mot-clé.
@@[g] Avec le dollar, tu donnes la liste entière. Le mot-clé reçoit un seul argument, le sac fermé. C'est ce que veut un mot-clé qui compte les éléments, par exemple.
@@[d] Avec l'arobase, tu ouvres le sac. Trois villes deviennent trois arguments. Si un message te dit que le mot-clé attendait trois arguments et n'en a reçu qu'un, regarde ce signe en premier. C'est souvent lui.

=== points | Les variables déjà fournies par Robot
- `${EMPTY}` : un texte vide
- `${SPACE}` : un espace que l'on voit
- `${CURDIR}` : le dossier du fichier en cours
- `${True}`, `${False}`, `${None}` : les valeurs de Python
@@ Certaines variables existent sans que tu les crées.
@@ Empty, pour un texte vide. Laisser une case vide dans le fichier ne marche pas, Robot l'ignore. On l'utilisera pour tester un formulaire sans rien saisir.
@@ Space, pour un espace. Robot supprime les espaces en fin de ligne, alors on écrit celui-ci noir sur blanc quand il compte.
@@ Curdir, le dossier du fichier en cours. Grâce à lui, ton test trouve son fichier de données, quel que soit l'endroit d'où tu lances la commande.
@@ Et vrai, faux et rien, les trois valeurs de Python. Écrites sans dollar, ce ne seraient que des mots.

=== terminal | L'énigme : cinq n'est pas cinq
```console
PS> .venv\Scripts\python -m robot -d resultats exemples\04_pannes.robot
==============================================================================
04 Pannes :: Module 4 : trois pannes volontaires sur les variables.
==============================================================================
Cinq N'est Pas Cinq                                                   | FAIL |
5 (integer) != 5 (string)
------------------------------------------------------------------------------
Variable Locale Perdue                                                | FAIL |
Variable '${reste}' not found.
------------------------------------------------------------------------------
Texte Dans Un Nombre                                                  | FAIL |
Setting variable '${age: int}' failed: Value 'quarante' cannot be converted
to integer.
------------------------------------------------------------------------------
3 tests, 0 passed, 3 failed
```
@@ Voici un fichier avec trois pannes volontaires. On va toutes les comprendre avant la fin du module.
@@[5-6] La première est notre énigme. Le message dit, cinq, integer, est différent de cinq, string. Integer, c'est un nombre entier. String, c'est un texte. Pour l'œil, c'est pareil. Pour la machine, l'un se calcule et l'autre s'écrit.
@@[8-9] La deuxième dit qu'une variable n'existe pas, alors qu'on vient de la calculer. Nous verrons que c'est une question de portée.
@@[11-13] La troisième refuse de transformer le mot quarante en nombre entier. Et ça, c'est une bonne nouvelle. L'erreur arrive tout de suite, au bon endroit, avec un message clair.

=== code | Donner le bon type
```robotframework
*** Test Cases ***
Comparer Des Nombres
    ${quantite}=    Evaluate    2 + 3
    # Faux : 5 écrit seul est un texte.
    # Should Be Equal    ${quantite}    5

    # Trois écritures justes :
    Should Be Equal    ${quantite}    ${5}
    Should Be Equal    ${quantite}    5    type=int
    Should Be Equal As Integers    ${quantite}    5
```
@@ Retiens cette phrase. Tout ce que tu écris directement dans un fichier Robot est un texte, même si cela ressemble à un nombre.
@@[3-5] Evaluate, lui, renvoie un vrai nombre. On compare donc un nombre avec un texte, et Robot a raison de refuser.
@@[8] Première solution, dollar, accolades, cinq. Cette écriture fabrique un vrai nombre.
@@[9] Deuxième solution, on garde le texte et on demande une conversion, avec type égal int.
@@[10] Troisième solution, un mot-clé qui convertit les deux côtés avant de comparer. Choisis-en une et garde-la dans tout le projet. Moi, je préfère la première, elle est courte et visible.

=== code | Créer une variable avec VAR
```robotframework
*** Test Cases ***
Déclarer Un Type
    VAR    ${age: int}=    42
    VAR    ${prix: Decimal}=    19.90
    VAR    ${fin: date}=    2026-12-31
    Should Be Equal    ${age}    ${42}
    Should Be Equal    ${prix * 2}    39.80    type=Decimal
    Should Be Equal As Integers    ${fin.year}    2026

Changer La Portée
    VAR    ${jeton}=    abc123    scope=TEST
    Le Jeton Est Visible
```
@@ Pour créer une variable pendant un test, on utilise l'instruction VAR, en majuscules. Elle existe depuis la version sept.
@@[3-5] Et depuis la version sept point trois, on peut écrire le type après deux points. Un âge entier, un prix décimal, une vraie date.
@@[7] Regarde le prix. Decimal calcule exactement, alors que les nombres à virgule habituels font parfois de minuscules erreurs. Pour de l'argent, utilise toujours Decimal.
@@[8] Et comme la date est une vraie date, on peut lui demander son année. Avec un simple texte, il aurait fallu le découper à la main.
@@[11-12] Enfin, le réglage scope donne la portée. Voyons ce que cela veut dire.

=== definition | Qui voit la variable ?
Portée (scope)
Zone du projet où une variable est visible. Par défaut, une variable créée dans un mot-clé n'existe que dans ce mot-clé.
Exemple : une variable calculée dans « Calculer » est invisible pour le test qui l'appelle.
@@ La portée, c'est la zone où une variable est visible. Pense à une conversation dans une pièce fermée. Ceux qui sont dedans entendent, les autres non.
@@ Par défaut, une variable créée dans un mot-clé reste dans la pièce. Le test qui a appelé le mot-clé ne la voit pas. Voilà l'explication de notre deuxième panne. Le reste était bien calculé, mais dans une autre pièce.

=== schema | Les portées, de la plus petite à la plus grande
```mermaid
flowchart LR
  L["LOCAL"] --> T["TEST"]
  T --> S["SUITE"]
  S --> U["SUITES"]
  U --> G["GLOBAL"]
```
@@[L] Il y a cinq portées. Locale, c'est la valeur par défaut, le mot-clé ou le test en cours.
@@[T] Test, c'est le test entier, avec sa préparation, son nettoyage et tous les mots-clés qu'il appelle.
@@[S,U] Suite, c'est le fichier en cours. Suites, au pluriel, ajoute les dossiers et fichiers situés en dessous.
@@[G] Et globale, c'est toute l'exécution. Plus tu vas vers la droite, plus la variable crée des liens invisibles entre les tests. Un test la modifie, un autre échoue, et personne ne comprend pourquoi. Garde toujours la portée la plus petite.

=== code | Réparer la variable perdue
```robotframework
*** Test Cases ***
Le Solde Baisse Après Un Retrait
    ${reste}=    Retirer    1000    200
    Should Be Equal    ${reste}    ${800}

*** Keywords ***
Retirer
    [Arguments]    ${solde: int}    ${montant: int}
    ${reste}=    Evaluate    $solde - $montant
    RETURN    ${reste}
```
@@ Comment réparer proprement ? Pas en agrandissant la portée. On fait sortir la valeur par la porte.
@@[10] Le mot-clé se termine par RETURN. Il rend le résultat à celui qui l'a appelé.
@@[3-4] Et le test récupère cette valeur dans sa propre variable, puis il la vérifie. Tout est visible sur la ligne. On sait d'où vient la valeur, sans chercher dans un autre fichier.
@@[9] Dans Evaluate, remarque le dollar sans accolades. Il donne à Python l'objet lui-même, avec son type. C'est l'écriture à préférer dans une expression.

=== schema | Qui gagne en cas de doublon ?
```mermaid
flowchart TD
  A["Option --variable"] --> B["Fichier --variablefile"]
  B --> C["Section Variables du test"]
  C --> D["Ressources importées"]
```
@@ Une même variable peut être définie à plusieurs endroits. Robot suit un ordre fixe, du plus fort au plus faible.
@@[A] La ligne de commande gagne toujours. C'est voulu, elle permet de tout régler sans modifier un fichier.
@@[B] Ensuite vient un fichier de variables, donné lui aussi à la commande. Utile pour regrouper les réglages d'un environnement.
@@[C,D] Puis la section Variables du fichier de test, et en dernier, les ressources importées. En pratique, tu mets des valeurs par défaut dans les fichiers, et la machine d'intégration continue les remplace.

=== terminal | Changer une valeur sans toucher au fichier
```console
PS> .venv\Scripts\python -m robot -d resultats exemples\04_priorite.robot
Afficher La Langue
Langue utilisée : fr
| PASS |

PS> .venv\Scripts\python -m robot -v LANGUE:en exemples\04_priorite.robot
Afficher La Langue
Langue utilisée : en
| PASS |
```
@@[1-4] La preuve par l'exemple. Le fichier contient la langue française, et le test affiche f r.
@@[6-9] Avec l'option tiret v, je donne une autre valeur. Le fichier n'a pas changé, et pourtant le test affiche e n. Remarque les deux points entre le nom et la valeur, sans dollar ni accolades.
@@ C'est exactement comme cela que tu changeras de navigateur ou d'environnement. Un seul code, plusieurs situations.

=== exercice | Quelle valeur sera utilisée ?
- NAVIGATEUR vaut firefox dans une ressource, et chrome dans le fichier de test
- Cas 1 : robot tests
- Cas 2 : on ajoute un fichier de variables où il vaut edge
- Cas 3 : on ajoute encore -v NAVIGATEUR:safari
@@ À toi. La même variable a plusieurs définitions. Pour chacun des trois cas, donne la valeur finale, et dis quelle règle tu appliques.
@@ Mets en pause, et relis le schéma des priorités si besoin.

=== tableau | La correction
| Cas | Valeur | Qui gagne ? |
|---|---|---|
| 1 | chrome | le fichier de test |
| 2 | edge | le fichier de variables |
| 3 | safari | la ligne de commande |
@@[1] Dans le premier cas, chrome. La section Variables du fichier de test passe avant une ressource importée.
@@[2] Dans le deuxième, edge. Le fichier donné à la commande passe avant le fichier de test.
@@[3] Dans le troisième, safari. L'option tiret v bat tout le monde. Si un jour une valeur te surprend, cherche d'abord dans la commande qui a lancé les tests.

=== terminal | Cacher un secret
```console
# Dans le test :
#   VAR    ${jeton: Secret}=    %{JETON_API=valeur-de-test}
#   Log To Console    \nJeton : ${jeton}

PS> .venv\Scripts\python -m robot -d resultats exemples\04_secret.robot
Le Secret Est Masqué
Jeton : <secret>
| PASS |
```
@@ Dernier point, important en entreprise. Un mot de passe ne doit jamais finir dans un rapport.
@@[2] Depuis la version sept point quatre, on peut déclarer une variable de type Secret. La valeur vient de l'environnement, pas du fichier.
@@[7] Quand on l'affiche, Robot écrit le mot secret, à la place de la valeur.
@@ Attention, masqué ne veut pas dire chiffré. Si tu demandes explicitement la valeur contenue dans l'objet, elle peut apparaître. Un secret se protège d'abord en le gardant hors du code et hors de Git.

=== quiz | Le test qui dépend d'un autre
Le test A crée une commande et garde son numéro en portée SUITE. Le test B lit ce numéro. Que se passe-t-il si tu lances B tout seul ?
A. B passe, Robot lance A d'abord
B. B échoue, la variable n'existe pas
C. B utilise le numéro de la veille
Réponse : B
@@ Question. Le test A crée une commande et garde son numéro pour toute la suite. Le test B lit ce numéro. Que se passe-t-il si tu lances B tout seul ? Réponse A, B passe, car Robot lance A d'abord. Réponse B, il échoue, la variable n'existe pas. Réponse C, il utilise le numéro de la veille.
@@ Imagine l'exécution, ligne après ligne, et choisis.
@@ C'est la réponse B, variable introuvable. Robot ne devine pas les dépendances entre les tests, donc A n'est pas lancé. Et rien n'est gardé d'une exécution à l'autre. La vraie correction, c'est que chaque test crée sa propre commande, avec un mot-clé qui renvoie le numéro.

=== points | À retenir
- Une valeur écrite dans un fichier est un texte
- La portée la plus petite est la meilleure
- Un mot-clé rend sa valeur avec RETURN
- La ligne de commande gagne toujours
@@ On résume.
@@ Un nombre écrit tel quel est un texte. Pour un vrai nombre, dollar et accolades, ou un type.
@@ Garde les variables dans la plus petite zone possible.
@@ Fais sortir les résultats avec RETURN, et non par une variable globale.
@@ Et souviens-toi que la ligne de commande passe avant tout le reste. Dans le prochain module, on écrit nos propres mots-clés et on les partage dans une ressource. C'est là que ton projet commence à ressembler à un vrai projet. À tout de suite.
