# 3. Ton premier test
> Écrire un premier test, le lancer, le voir échouer pour de bonnes raisons, puis ouvrir un vrai navigateur.

=== titre | Ton premier test
Le voir passer, puis le voir échouer
@@ Ici Idriss Kriouile, Tech Lead Automation et QA. L'installation est prête, on écrit maintenant un premier test. Il va passer du premier coup, et cela ne prouvera rien. C'est pour cela que nous allons aussi le faire échouer, exprès. À la fin du module, tu lanceras un test dans un vrai navigateur.

=== code | Un test sans navigateur
```robotframework
*** Settings ***
Documentation       Il prouve que Robot Framework marche.


*** Test Cases ***
Le Calcul Fonctionne
    ${total}=    Evaluate    49.9 * 2 + 19.9
    Should Be Equal As Numbers    ${total}    119.7

Le Texte Est Lu Avec Ses Accents
    Should Contain    Écran, souris, clavier    Écran
```
@@ Voici le fichier zéro zéro, sans navigateur. J'aime commencer par lui, car il ne dépend ni de Chrome, ni du site. S'il échoue, le problème vient de l'installation, et de rien d'autre.
@@[1-2] Une section commence toujours par trois étoiles. Ici Settings, les réglages, avec une phrase de documentation.
@@[5-6] La section Test Cases contient les tests. Le nom du test commence tout au bord de la ligne. C'est une vraie phrase, avec des espaces et des accents.
@@[7] Ses étapes sont décalées vers la droite. Evaluate confie un calcul à Python, deux claviers et une souris, et range le résultat dans une variable nommée total.
@@[8] Et cette ligne fait toute la valeur du test. Elle compare le résultat avec ce que j'attends. Sans elle, le test passerait toujours, même avec un calcul faux.
@@[10-11] Le deuxième test vérifie que les accents sont bien lus. S'il échoue, ton fichier n'est pas enregistré au format UTF huit.

=== tableau | Les sections d'un fichier
| Section | Ce qu'on y met |
|---|---|
| Settings | bibliothèques, préparation, tags |
| Variables | valeurs utilisées dans le fichier |
| Test Cases | les tests |
| Keywords | tes propres mots-clés |
@@ Un fichier Robot peut contenir quatre sections principales, et tu n'as pas besoin de toutes.
@@[1] Settings pour ce que le fichier utilise, les bibliothèques, les ressources, et ce qu'il faut préparer ou nettoyer.
@@[2] Variables pour les valeurs que tu veux nommer, comme une adresse ou un navigateur.
@@[3,4] Test Cases pour les tests, et Keywords pour tes propres mots-clés. Un fichier sans la section Test Cases n'est pas un test, c'est une ressource à partager. On en écrira plusieurs.

=== terminal | Lancer le fichier
```console
PS> .venv\Scripts\python -m robot -d resultats tests\00_sans_navigateur.robot
==============================================================================
00 Sans Navigateur :: Premier fichier : il prouve que Robot Framework march...
==============================================================================
Le Calcul Fonctionne                                                  | PASS |
------------------------------------------------------------------------------
Le Texte Est Lu Avec Ses Accents                                      | PASS |
------------------------------------------------------------------------------
00 Sans Navigateur :: Premier fichier : il prouve que Robot Framew... | PASS |
2 tests, 2 passed, 0 failed
==============================================================================
Output:  R:\tp-robot\resultats\output.xml
Log:     R:\tp-robot\resultats\log.html
Report:  R:\tp-robot\resultats\report.html
```
@@[1] On lance le fichier. L'option tiret d range les rapports dans le dossier résultats. Sans elle, ils s'éparpillent dans ton projet.
@@[3-8] Chaque test a sa ligne, et la réponse est à droite. Deux fois PASS, les deux tests ont réussi.
@@[9-10] Ensuite le bilan. Deux tests, deux réussis, zéro échec. Regarde toujours le nombre total. Zéro échec sur zéro test, cela arrive aussi, et ce n'est pas une bonne nouvelle.
@@[12-14] Et trois fichiers sont créés. Un pour les outils, et deux pages à ouvrir dans ton navigateur, le journal et le rapport.

=== definition | Le cœur d'un test
Assertion
Vérification qui compare ce qu'on obtient avec ce qu'on attend, et qui fait échouer le test si c'est différent.
Exemple : Should Be Equal As Numbers, avec la valeur obtenue puis la valeur attendue.
@@ Cette comparaison porte un nom, une assertion. C'est elle qui transforme une suite d'actions en un test. Les mots-clés d'assertion de Robot contiennent presque toujours le mot Should, qui veut dire devrait.
@@ Voici ma règle, et je te demande de l'adopter. Un test que tu n'as jamais vu échouer ne prouve rien. Peut-être qu'il ne vérifie pas ce que tu crois. Alors avant de faire confiance à un test vert, on le met au rouge, une fois, volontairement.

=== terminal | Le faire échouer exprès
```console
PS> .venv\Scripts\python -m robot -d resultats tests\00_sans_navigateur.robot
==============================================================================
00 Sans Navigateur :: Premier fichier : il prouve que Robot Framework march...
==============================================================================
Le Calcul Fonctionne                                                  | FAIL |
119.7 != 120.0
------------------------------------------------------------------------------
Le Texte Est Lu Avec Ses Accents                                      | PASS |
------------------------------------------------------------------------------
00 Sans Navigateur :: Premier fichier : il prouve que Robot Framew... | FAIL |
2 tests, 1 passed, 1 failed
==============================================================================
```
@@ J'ai remplacé cent dix-neuf virgule sept par cent vingt, j'ai enregistré, et j'ai relancé.
@@[5-6] Le premier test échoue, et la raison est écrite juste en dessous. Le point d'exclamation suivi du signe égal veut dire différent de. À gauche, la valeur obtenue. À droite, la valeur attendue. Garde cet ordre en tête, tu vas le lire tous les jours.
@@[8] Le deuxième test passe quand même. Un échec n'arrête pas les autres, donc une seule exécution te donne la liste complète des problèmes.
@@ Si tout reste vert après ta modification, il y a une explication simple. Tu n'as pas enregistré le fichier. Remets maintenant la bonne valeur, et relance.

=== schema | Le cycle d'un test digne de confiance
```mermaid
flowchart LR
  A["Écrire le test"] --> B["Le voir passer"]
  B --> C["Fausser l'attendu"]
  C --> D["Le voir échouer"]
  D --> E["Remettre la valeur"]
  E --> F["Le partager"]
```
@@[A,B] Voici donc le cycle que je te propose. Tu écris le test, tu le vois passer.
@@[C,D] Tu fausses la valeur attendue, et tu vérifies qu'il échoue, avec un message que tu comprends. Si le message n'est pas clair pour toi aujourd'hui, il ne le sera pour personne dans six mois.
@@[E,F] Tu remets la bonne valeur, et tu peux partager ton test. Cela prend trente secondes, et cela élimine les tests qui ne vérifient rien.

=== terminal | L'erreur de tous les débutants
```console
PS> .venv\Scripts\python -m robot exemples\03_un_seul_espace.robot
==============================================================================
03 Un Seul Espace :: Module 3 : panne volontaire, un seul espace entre le m...
==============================================================================
Le Message Est Écrit                                                  | FAIL |
No keyword with name 'Log Bonjour' found. Did you try using keyword
'BuiltIn.Log' and forgot to use enough whitespace between keyword and
arguments?
------------------------------------------------------------------------------
1 test, 0 passed, 1 failed
==============================================================================
```
@@ Tout le monde rencontre cette erreur le premier jour. J'ai écrit Log, un seul espace, puis Bonjour. Je voulais écrire un message dans le journal.
@@[6-8] Robot répond qu'il ne trouve aucun mot-clé nommé Log Bonjour. Et il est gentil, il devine la cause, il demande si on a oublié des espaces entre le mot-clé et sa valeur.
@@ Pourquoi cette règle ? Parce que les noms ont le droit de contenir des espaces. Il faut donc un autre signe pour séparer le nom et les valeurs.

=== code | Deux espaces, ou plus
```robotframework
*** Test Cases ***
Le Message Est Écrit
    # Faux : un seul espace, Robot voit un seul nom.
    # Log Bonjour

    # Juste : quatre espaces séparent le nom et la valeur.
    Log    Bonjour

    # Une ligne trop longue continue avec trois points.
    Should Be Equal    Bonjour    Bonjour
    ...    Les deux messages devraient être identiques.
```
@@ La règle est courte. Au moins deux espaces séparent chaque morceau de la ligne. L'usage, c'est quatre, et je te conseille de garder quatre partout.
@@[3-7] Le signe dièse commence un commentaire. Tu vois la version fausse en commentaire, et la version juste en dessous. À l'écran, la différence est minuscule. Pour Robot, elle change tout.
@@[9-11] Et quand une ligne devient trop longue, trois points au début de la ligne suivante la prolongent. Ici, le dernier morceau est un message personnel, affiché seulement en cas d'échec.

=== code | Le même outil, dans un navigateur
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
@@ Passons au vrai navigateur. Le site doit tourner dans ta deuxième fenêtre.
@@[3] Une ligne nouvelle dans les réglages, on importe SeleniumLibrary. C'est elle qui apporte les mots-clés du navigateur.
@@[6-7] Deux variables. L'adresse du site, lue dans l'environnement, avec une valeur par défaut. Et le navigateur, headless chrome. Headless veut dire sans fenêtre. Chrome travaille, mais tu ne le vois pas.
@@[12] D'abord on agit, on ouvre la page.
@@[13-14] Ensuite on vérifie deux choses, le titre de l'onglet et la présence du champ e-mail. Ouvrir une page ne suffit pas, une page d'erreur s'ouvre très bien aussi.
@@[15] Et on nettoie. Teardown veut dire démontage. Cette ligne s'exécute même si une vérification échoue, donc aucun navigateur ne reste ouvert dans l'ombre.

=== terminal | Vert dans Chrome, rouge sans le site
```console
PS> .venv\Scripts\python -m robot -d resultats tests\01_premiere_page.robot
La Page De Connexion S'ouvre                                          | PASS |
1 test, 1 passed, 0 failed

# Même commande, avec une adresse où aucun site ne répond :
PS> $env:BOUTIQUE_URL = 'http://localhost:4399'
PS> .venv\Scripts\python -m robot -d resultats tests\01_premiere_page.robot
La Page De Connexion S'ouvre                                          | FAIL |
WebDriverException: Message: unknown error: net::ERR_CONNECTION_REFUSED
  (Session info: chrome=159.0.8154.108)
1 test, 0 passed, 1 failed
```
@@[1-3] La première exécution passe. La toute première fois, compte quelques secondes de plus, car Selenium télécharge le pilote de Chrome.
@@[5-11] Ensuite, j'ai donné une adresse où personne ne répond. Le message contient les mots connection refused, connexion refusée. Ici, ni le test ni le produit ne sont en cause. La maison est fermée, tout simplement.
@@ J'ai raccourci la sortie. En vrai, tu verras une longue suite de lignes incompréhensibles après ce message. Ne les lis pas. Dans une erreur, la première phrase est presque toujours la plus utile.

=== image | Le rapport, pour toute l'équipe
captures/rapport-vert.png
report.html : le bilan de l'exécution
@@ Ouvre maintenant le fichier report point html, dans le dossier résultats. Le fond est vert, donc tout a réussi. Un seul échec suffit à le rendre rouge.
@@[2,65,84,35] En bas, les statistiques, au total, puis par tag, puis par fichier. Tu peux envoyer cette page à quelqu'un qui n'a jamais vu Robot, il comprendra.

=== image | Le journal, pour chercher la cause
captures/journal-premier.png
log.html : le détail, étape par étape
@@ Et voici log point html, le journal. Il contient la même exécution, mais en détail.
@@[2,64,97,34] Chaque suite et chaque test se déplient avec le petit signe plus. À l'intérieur, tu retrouves tous les mots-clés, leurs valeurs et leur durée. Le rapport dit combien, le journal dit où et pourquoi. On lui consacrera un module complet.

=== schema | La forme d'un bon test
```mermaid
flowchart LR
  A["Préparer"] --> B["Agir"]
  B --> C["Vérifier"]
  C --> D["Nettoyer"]
```
@@ Tous les tests de ce cours suivront la même forme, en quatre temps. Tu viens de l'utiliser sans le savoir.
@@[A,B] Préparer un état connu, puis faire une action. Une seule action importante par test, sinon tu ne sauras pas laquelle a cassé.
@@[C,D] Vérifier le résultat, et nettoyer derrière soi, pour que le test suivant démarre dans de bonnes conditions.

=== terminal | Trouver le bon mot-clé
```console
PS> .venv\Scripts\libdoc SeleniumLibrary list "*Title*"
Get Title
Get Window Titles
Log Title
Title Should Be

PS> .venv\Scripts\libdoc SeleniumLibrary show "Title Should Be"
### Title Should Be

#### Arguments

* `title` (type: `str`)
* `message` (type: `str | None`, default: `None`)
```
@@ Comment ai-je su que le mot-clé Title Should Be existait ? Je ne l'ai pas appris par cœur. J'ai demandé à libdoc, l'outil de documentation fourni avec Robot.
@@[1-5] La commande list cherche dans les noms. Les étoiles remplacent n'importe quel texte. Quatre mots-clés parlent de titres, et le dernier est celui que nous voulons.
@@[7-13] La commande show donne les détails, le nom des arguments et leur type. Ici, le titre est obligatoire, et le message d'erreur personnel est facultatif. Tout cela fonctionne sans connexion à Internet, et donc sans copier un exemple périmé trouvé sur un forum.

=== exercice | Trouve les quatre défauts
- `${n} = Evaluate    2 + 3` : regarde les espaces
- `Should Be Equal    ${n}    5` : regarde la valeur
- `Log Le nombre est bon` : regarde les espaces
- `${ville} =    Set Variable    Rabat`, écrit tout au bord de la ligne
@@ Un petit jeu de relecture. Ces quatre lignes viennent d'un même fichier, et chacune contient un défaut. Pour chaque ligne, dis ce que Robot va comprendre, et corrige.
@@ Mets la vidéo en pause, et cherche avant d'écouter la correction.

=== code | La version corrigée
```robotframework
*** Test Cases ***
Vérifier Le Nombre
    ${n} =    Evaluate    2 + 3
    Should Be Equal    ${n}    ${5}
    Log    Le nombre est bon

Vérifier La Ville
    ${ville} =    Set Variable    Rabat
    Should Be Equal    ${ville}    Rabat
```
@@[3,5] Les lignes un et trois avaient un seul espace, avant Evaluate et après Log. Robot cherchait donc des mots-clés qui n'existent pas.
@@[4] La deuxième ligne comparait un nombre avec un texte. Entre dollar et accolades, cinq devient un vrai nombre. On en reparle dès le prochain module.
@@[8] Et la dernière ligne n'était pas décalée. Collée au bord, elle devient le nom d'un nouveau test. La mise en page fait partie de la syntaxe, ce n'est pas de la décoration.

=== quiz | Un test toujours vert
Un test ouvre la page, remplit deux champs et clique. Il est vert depuis six mois. Quel est le problème ?
A. Il n'a aucune vérification
B. Il lui manque des commentaires
C. Il devrait utiliser une fenêtre visible
Réponse : A
@@ Question. Un test ouvre la page, remplit deux champs et clique. Il est vert depuis six mois. Quel est le problème ? Réponse A, il n'a aucune vérification. Réponse B, il lui manque des commentaires. Réponse C, il devrait utiliser une fenêtre visible.
@@ Demande-toi ce qui pourrait le faire échouer, et réfléchis quelques secondes.
@@ C'est la réponse A. Il échouera seulement si un élément disparaît. Si la connexion est refusée à tort, il restera vert. Les commentaires n'y changeront rien, et la fenêtre visible non plus. Il lui manque une ligne qui contrôle le résultat.

=== points | À retenir
- Au moins deux espaces entre chaque morceau
- Un test sans vérification ne prouve rien
- On voit chaque test échouer une fois
- Prochain module : la syntaxe et les variables
@@ Résumons ce module.
@@ Deux espaces au minimum, quatre par habitude, entre un mot-clé et ses valeurs.
@@ Une assertion dans chaque test, sinon ce n'est qu'une démonstration.
@@ Et on fausse l'attendu une fois, pour vérifier que l'alarme sonne vraiment.
@@ Dans le prochain module, on s'attaque aux variables, et à une énigme qui fait perdre des heures. Pourquoi Robot affirme que cinq n'est pas égal à cinq. À tout de suite.
