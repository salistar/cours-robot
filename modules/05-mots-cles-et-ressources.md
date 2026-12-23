# 5. Tes mots-clés et tes ressources
> Écrire des mots-clés clairs, leur passer des valeurs, et les partager entre plusieurs fichiers.

=== titre | Tes mots-clés et tes ressources
Le vocabulaire de ton application, rangé au bon endroit
@@ Ici Idriss Kriouile, Tech Lead Automation et QA. Jusqu'ici, nous avons utilisé les mots-clés des autres. À partir de maintenant, tu crées les tiens. C'est le module le plus important du cours, car la qualité d'un projet Robot se joue ici, dans le choix des noms et dans le découpage.

=== points | Ce que tu vas apprendre
- Écrire un mot-clé avec des arguments
- Renvoyer un résultat
- Glisser des valeurs dans une phrase
- Partager le tout dans une ressource
- Lire les trois erreurs les plus fréquentes
@@ Voici le programme.
@@ On commence par un mot-clé simple, avec une valeur obligatoire et une valeur facultative.
@@ On lui fait rendre un résultat, que le test pourra vérifier.
@@ On découvre une écriture très lisible, où les valeurs sont au milieu de la phrase.
@@ On range tout cela dans un fichier partagé, qu'on appelle une ressource.
@@ Et comme d'habitude, on casse les choses exprès, pour savoir lire les messages le jour où cela arrive vraiment.

=== code | Un premier mot-clé
```robotframework
*** Keywords ***
Calculer Le Prix
    [Documentation]    Prix TTC avec 20 % de TVA.
    [Arguments]    ${ht: Decimal}    ${remise: Decimal}=0
    IF    not 0 <= $remise <= 100    Fail    Remise invalide : ${remise}
    ${ttc}=    Evaluate    $ht * (100 - $remise) / 100 * 120 / 100
    RETURN    ${ttc}
```
@@ Ce mot-clé calcule un prix toutes taxes comprises, avec une remise possible. Lisons-le ligne par ligne.
@@[1-2] Il est dans la section Keywords. Son nom est au bord, ses étapes sont décalées, exactement comme un test.
@@[3] La documentation dit ce que le nom ne dit pas, le taux de la taxe. Elle apparaîtra dans le journal et dans ton éditeur.
@@[4] La ligne Arguments déclare deux valeurs. Le prix hors taxe est obligatoire. La remise est facultative, car elle a une valeur par défaut, zéro.
@@[5] On refuse tout de suite une remise absurde. Une remise de cent vingt pour cent n'est pas un calcul, c'est une erreur de données.
@@[6-7] Enfin, on calcule et on renvoie le résultat. Le test décidera ce qu'il en fait.

=== code | L'utiliser dans un test
```robotframework
*** Test Cases ***
Prix Sans Remise
    ${ttc}=    Calculer Le Prix    100
    Should Be Equal As Numbers    ${ttc}    120

Prix Avec Remise
    ${ttc}=    Calculer Le Prix    100    remise=10
    Should Be Equal As Numbers    ${ttc}    108
```
@@[2-4] Premier test, un seul argument. La remise vaut zéro, le résultat attendu est cent vingt.
@@[6-8] Deuxième test, je donne la remise par son nom. Dix pour cent de remise sur cent, il reste quatre-vingt-dix, plus vingt pour cent de taxe, cela fait cent huit.
@@[7] Nommer un argument, c'est un cadeau pour celui qui relit. Le nombre dix, tout seul, pourrait être une quantité, un pourcentage ou un numéro de client. Avec son nom, le doute disparaît.

=== tableau | Toutes les formes d'arguments
| Écriture | Sens |
|---|---|
| `${nom}` | obligatoire |
| `${ville}=Meknès` | facultatif, avec une valeur par défaut |
| `@{etiquettes}` | zéro, une ou plusieurs valeurs |
| `&{options}` | tous les autres arguments nommés |
| `${montant: int}` | converti en nombre entier |
@@ Voici les formes que tu vas croiser dans les projets des autres.
@@[1,2] Obligatoire, ou facultatif. Ces deux-là suffisent dans la grande majorité des cas.
@@[3] L'arobase accepte autant de valeurs que l'on veut. Notre mot-clé Remplir le panier s'en servira, pour ajouter un, deux ou dix produits.
@@[4] L'esperluette ramasse tous les arguments nommés qui ne sont pas déclarés. C'est souple, mais une faute de frappe dans un nom passe inaperçue. À utiliser avec prudence.
@@[5] Et le type, après les deux points. Si la valeur ne se convertit pas, l'appel échoue avant la première action. Ton test n'a encore rien modifié dans l'application, et le message est précis.

=== definition | Une phrase avec des valeurs dedans
Argument intégré
Valeur placée à l'intérieur du nom du mot-clé, pour que l'appel se lise comme une phrase.
Exemple : « le client Sara achète 2 clavier ».
@@ Parfois, on veut une vraie phrase. Le client Sara achète deux claviers. Robot permet de placer les valeurs au milieu du nom. On appelle cela un argument intégré.
@@ C'est agréable à lire, surtout avec des personnes du métier. Mais il y a un risque. Sans précaution, la phrase accepte n'importe quoi à la place des valeurs, même du texte absurde.

=== code | Une phrase stricte
```robotframework
*** Test Cases ***
Une Phrase Avec Des Valeurs
    le client Sara achète 2 clavier

*** Keywords ***
le client ${nom:\S+} achète ${quantite: int:\d+} ${produit:clavier|souris}
    Should Be True    ${quantite} > 0
    Log    ${nom} prend ${quantite} ${produit}
```
@@[3] Le test contient seulement la phrase. Pas de séparation, pas d'espaces doubles, tout est dans le nom.
@@[6] Dans la définition, chaque valeur a une règle, qu'on appelle un motif. Le nom est un mot sans espace. La quantité est faite de chiffres, puis convertie en entier. Et le produit est soit clavier, soit souris, rien d'autre.
@@[7-8] Le reste est un mot-clé normal. Avec ces règles, une phrase mal écrite n'est pas acceptée en silence. Robot répond que ce mot-clé n'existe pas, et tu vois la faute immédiatement.

=== terminal | Trois erreurs, trois messages
```console
PS> .venv\Scripts\python -m robot -d resultats exemples\05_pannes.robot
==============================================================================
05 Pannes :: Module 5 : trois pannes volontaires sur les mots-clés.
==============================================================================
Argument Oublié                                                       | FAIL |
Keyword '05_prix.Calculer Le Prix' expected 1 to 2 arguments, got 0.
------------------------------------------------------------------------------
Remise Impossible                                                     | FAIL |
Remise invalide : 120
------------------------------------------------------------------------------
Phrase Inconnue                                                       | FAIL |
No keyword with name 'le client Sara achète beaucoup de licornes' found.
------------------------------------------------------------------------------
3 tests, 0 passed, 3 failed
```
@@[5-6] Première erreur, j'ai oublié le prix. Robot attendait un ou deux arguments, il en a reçu zéro. Compte tes séparations, il manque souvent deux espaces quelque part.
@@[8-9] Deuxième erreur, une remise de cent vingt. C'est notre propre message qui s'affiche. Compare avec une erreur technique, et tu comprends pourquoi il faut écrire ses messages soi-même.
@@[11-12] Troisième erreur, beaucoup de licornes. La phrase ne respecte pas nos motifs, donc aucun mot-clé ne correspond. C'est exactement ce que nous voulions.

=== definition | Le fichier partagé
Ressource
Fichier d'extension .resource qui contient des mots-clés, des variables et des imports, mais aucun test.
Exemple : connexion.resource regroupe tout ce qui concerne la page de connexion.
@@ Tes mots-clés vont servir dans plusieurs fichiers de tests. On les range donc dans une ressource. C'est un fichier Robot presque normal, avec des réglages, des variables et des mots-clés, mais sans aucun test.
@@ Chaque test qui en a besoin l'importe avec une ligne dans ses réglages. Le mot-clé est écrit une fois, et utilisé partout.

=== code | La ressource de la page de connexion
```robotframework
*** Settings ***
Resource            commun.resource

*** Variables ***
${CHAMP_EMAIL}          id:email
${CHAMP_MDP}            id:mdp
${BOUTON_CONNEXION}     xpath://button[normalize-space()="Se connecter"]

*** Keywords ***
Se Connecter
    [Arguments]    ${email}    ${mdp}
    Input Text    ${CHAMP_EMAIL}    ${email}
    Input Password    ${CHAMP_MDP}    ${mdp}
    Click Button    ${BOUTON_CONNEXION}
```
@@ Voici une vraie ressource du projet. Une page de l'application, un fichier. Cette organisation porte un nom que tu entendras en entretien, le Page Object.
@@[2] Elle importe à son tour une ressource commune, qui contient l'ouverture du navigateur et l'adresse du site.
@@[4-7] Les sélecteurs, donc la façon de trouver chaque élément, sont ici et nulle part ailleurs. Le jour où un identifiant change, tu corriges cette ligne, et c'est terminé.
@@[9-14] Et l'action métier, se connecter, les utilise. Celui qui écrit un test n'a pas besoin de savoir qu'il existe un champ nommé m d p.

=== schema | L'organisation du projet
```mermaid
flowchart LR
  A["10_connexion.robot"] --> P["connexion.resource"]
  B["30_panier.robot"] --> Q["produits.resource"]
  B --> R["panier.resource"]
  P --> C["commun.resource"]
  Q --> C
  R --> C
  C --> D["SeleniumLibrary"]
```
@@[A,B] Prenons un peu de hauteur. À gauche, deux fichiers de tests. Celui du panier a besoin de deux pages, les produits et le panier.
@@[P,Q,R] Au milieu, une ressource par page. Elles ne se connaissent pas entre elles, et c'est très bien ainsi.
@@[C,D] Toutes s'appuient sur la ressource commune, qui est la seule à parler de SeleniumLibrary.
@@ Regarde le sens des flèches. Elles vont toujours de gauche à droite. Si une ressource commune se met à dépendre d'un test, ton projet fait un nœud, et tout devient difficile à modifier.

=== code | Préparer et nettoyer automatiquement
```robotframework
*** Settings ***
Resource            ../resources/connexion.resource
Suite Setup         Ouvrir La Boutique
Suite Teardown      Fermer La Boutique
Test Setup          Repartir De Zéro

*** Test Cases ***
Connexion Réussie
    Se Connecter    ${EMAIL}    ${MOT_DE_PASSE}
    La Connexion Doit Réussir
```
@@ Côté test, le fichier devient très court. Et quatre lignes de réglages font un gros travail.
@@[2] On importe la ressource. Le chemin part du fichier de test, et les deux points au début remontent d'un dossier.
@@[3-4] Suite Setup s'exécute une fois, avant tous les tests du fichier. On y ouvre le navigateur. Suite Teardown s'exécute une fois à la fin, et le referme.
@@[5] Test Setup, lui, s'exécute avant chaque test. Ici, il vide le panier et revient à la page de départ. Grâce à cette seule ligne, aucun test ne dépend de ce que le précédent a laissé derrière lui.

=== terminal | La documentation de tes propres fichiers
```console
PS> .venv\Scripts\python -m robot.libdoc resources\connexion.resource list
La Connexion Doit Réussir
La Connexion Doit Être Refusée
Le Champ Doit Être Signalé Comme Vide
Ouvrir La Page De Connexion
Se Connecter
```
@@ Libdoc marche aussi avec tes ressources. En une commande, un nouveau collègue découvre le vocabulaire disponible pour la page de connexion.
@@ Lis cette liste comme un dictionnaire. Deux actions, trois vérifications. S'il ne comprend pas un nom, ce n'est pas à lui de faire un effort, c'est au nom de changer.

=== terminal | Deux mots-clés du même nom
```console
PS> .venv\Scripts\python -m robot -d resultats exemples\05_ambigu.robot
==============================================================================
Nom Ambigu                                                            | FAIL |
Multiple keywords with name 'Calculer Le Prix' found. Give the full name of
the keyword you want to use:
    05_prix.Calculer Le Prix
    05_prix_export.Calculer Le Prix
------------------------------------------------------------------------------
Nom Complet                                                           | PASS |
------------------------------------------------------------------------------
2 tests, 1 passed, 1 failed
```
@@ Quand le projet grandit, deux ressources finissent par avoir un mot-clé du même nom. Ici, calculer le prix existe pour la France et pour l'export.
@@[3-7] Robot refuse de choisir à ta place, et il liste les candidats. C'est sage. Un outil qui choisirait au hasard te donnerait des résultats faux en silence.
@@[9] Le deuxième test passe, car il donne le nom complet, le nom du fichier, un point, puis le nom du mot-clé. Cela dépanne. Mais la meilleure solution reste de renommer, pour que chaque nom dise clairement ce qu'il fait.

=== comparaison | Un bon nom, un mauvais nom
## À éviter
- Cliquer Sur Le Bouton Bleu
- Test1
- Faire Paiement Et Vérifier Et Fermer
- Vérif OK
## À préférer
- Payer La Commande
- Un Client Paie Sa Commande
- La Commande Est Payée
- Le Panier Doit Être Vide
@@ Puisqu'on parle de noms, voici mes repères.
@@[g] À gauche, des noms qui décrivent la technique, ou qui ne décrivent rien. Le bouton bleu sera vert au prochain changement de charte. Et un nom avec trois fois le mot et annonce un mot-clé qui fait trop de choses.
@@[d] À droite, des intentions. Les actions commencent par un verbe. Les vérifications disent ce qui doit être vrai. Lis tes tests à voix haute. Si la phrase est claire pour un collègue du métier, tu as gagné.

=== schema | Quand créer un mot-clé ?
```mermaid
flowchart TD
  A(["Les étapes se répètent ?"]) -->|oui| B["Créer un mot-clé"]
  A -->|non| C(["Le test montre de la technique ?"])
  C -->|oui| B
  C -->|non| D["Laisser dans le test"]
  B --> E(["Plus de dix étapes ?"])
  E -->|oui| F["Le découper"]
```
@@ Faut-il tout transformer en mot-clé ? Non. Pose-toi deux questions.
@@[A,B] Est-ce que ces étapes se répètent ailleurs ? Si oui, crée un mot-clé.
@@[C,D] Est-ce que le test montre de la technique, un sélecteur, une attente ? Si oui, cache-la aussi. Sinon, laisse la ligne dans le test, elle est à sa place.
@@[E,F] Et surveille la taille. Au-delà d'une dizaine d'étapes, un mot-clé cache sûrement deux ou trois actions différentes. Découpe-le.

=== exercice | Neuf arguments, c'est trop
- Créer Un Client reçoit : nom, prénom, ville, téléphone, canal, langue, actif, vip, note
- Tous sont obligatoires et sans nom à l'appel
- Propose une forme plus lisible
- Écris un appel d'exemple
@@ Un cas que l'on voit souvent en revue de code. Ce mot-clé a neuf arguments. À l'appel, on lit une rangée de valeurs, et plus personne ne sait à quoi correspond la sixième.
@@ Comment le rendre lisible ? Mets en pause, écris la ligne des arguments et un appel.

=== code | Une correction possible
```robotframework
*** Keywords ***
Créer Un Client
    [Arguments]    ${nom}    ${prenom}    ${ville}=Rabat    &{options}
    VAR    &{fiche}=    nom=${nom}    prenom=${prenom}    ville=${ville}
    ...    &{options}
    RETURN    ${fiche}

*** Test Cases ***
Un Client Important
    ${fiche}=    Créer Un Client    Alami    Sara    canal=web    vip=${True}
    Should Be Equal    ${fiche}[canal]    web
```
@@[3] Seuls le nom et le prénom restent obligatoires. La ville a une valeur par défaut, et tout le reste passe par des options nommées.
@@[10] L'appel devient clair. Alami, Sara, canal web, client important. Tu lis la ligne sans ouvrir la définition.
@@[4-5] Il y a une limite, tu la connais déjà. Une faute dans le nom d'une option ne sera pas signalée. Si la liste des options est fermée, déclare plutôt chaque argument avec sa valeur par défaut.

=== quiz | Choisir la bonne réparation
Dix tests contiennent les cinq mêmes étapes pour vider le panier. Que fais-tu ?
A. Je recopie, c'est plus rapide
B. Je crée un mot-clé dans panier.resource
C. Je fusionne les dix tests en un seul
Réponse : B
@@ Question. Dix tests contiennent les cinq mêmes étapes pour vider le panier. Que fais-tu ? Réponse A, je recopie, c'est plus rapide. Réponse B, je crée un mot-clé dans la ressource du panier. Réponse C, je fusionne les dix tests en un seul.
@@ Pense au jour où la page du panier changera, et choisis.
@@ C'est la réponse B. Un seul endroit à corriger, et des tests plus courts. Recopier va vite aujourd'hui et coûte cher demain. Et fusionner dix tests en un seul est pire encore, car le premier échec cacherait les neuf suivants.

=== points | À retenir
- Un mot-clé, une intention, un nom clair
- Des arguments nommés, typés quand c'est utile
- Une page, une ressource
- Prochain module : piloter un vrai navigateur
@@ On récapitule.
@@ Un mot-clé porte une seule intention, et son nom la dit clairement.
@@ Nomme tes arguments à l'appel, et donne-leur un type quand une mauvaise valeur peut faire des dégâts.
@@ Range chaque page dans sa ressource, avec ses sélecteurs.
@@ Dans le prochain module, on utilise tout cela sur la boutique. Connexion, recherche, panier, et surtout, l'art d'attendre au bon moment. À tout de suite.
