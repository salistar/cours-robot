# 10. Conditions, boucles et erreurs
> Utiliser IF, FOR, WHILE et TRY à bon escient, et garantir le nettoyage même après un échec.

=== titre | Conditions, boucles et erreurs
Des tests qui réagissent, sans devenir des programmes
@@ Ici Idriss Kriouile, Tech Lead Automation et QA. Robot sait faire des conditions, des boucles, et il sait attraper des erreurs. Ce sont des outils puissants, et parfois dangereux. Un test avec trop de logique finit par avoir besoin de son propre test. On va donc apprendre à s'en servir, et surtout à s'arrêter à temps.

=== points | Le contenu du module
- IF : choisir un chemin
- FOR et WHILE : répéter
- TRY : gérer une erreur prévue
- Setup et teardown : toujours nettoyer
- Un test menteur, à démasquer
@@ Voici les outils que nous allons voir, un par un.
@@ La condition, pour choisir entre deux chemins.
@@ La boucle, pour répéter, soit sur une liste, soit jusqu'à ce qu'un état soit atteint.
@@ Le bloc try, pour une erreur que l'on connaît et que l'on accepte.
@@ Le nettoyage, qui doit s'exécuter dans tous les cas, même quand le test a échoué au milieu.
@@ Et pour finir, un cas très instructif, un test toujours vert qui cache une vraie panne.

=== code | IF, choisir un chemin
```robotframework
*** Keywords ***
Choisir La Remise
    [Arguments]    ${total}
    IF    $total > 1000
        VAR    ${remise: int}=    10
    ELSE IF    $total > 500
        VAR    ${remise: int}=    5
    ELSE
        VAR    ${remise: int}=    0
    END
    RETURN    ${remise}
```
@@ Première instruction, la condition. Le mot-clé choisit une remise selon le total.
@@[4-5] Si le total dépasse mille, dix pour cent.
@@[6-7] Sinon, s'il dépasse cinq cents, cinq pour cent.
@@[8-9] Et dans tous les autres cas, zéro. Pense toujours à cette dernière branche. Sans elle, la variable n'existerait pas, et l'erreur arriverait plus loin, à un endroit sans rapport.
@@[10] Le bloc se termine par END. L'oublier est l'erreur la plus courante, et Robot te le dira clairement.
@@[4] Regarde encore la condition. J'écris dollar total, sans accolades. Python reçoit la vraie valeur, avec son type, et je n'ai pas à me soucier des guillemets.

=== code | FOR, répéter sur une liste
```robotframework
*** Keywords ***
Calculer Le Total
    [Arguments]    @{lignes}
    VAR    ${total: int}=    0
    FOR    ${ligne}    IN    @{lignes}
        ${total}=    Evaluate    $total + $ligne["prix"] * $ligne["quantite"]
    END
    RETURN    ${total}
```
@@ Deuxième instruction, la boucle. On additionne les lignes d'un panier.
@@[4] On part de zéro. Si le panier est vide, la boucle ne tourne pas, et le résultat est zéro. Le cas vide est géré sans une ligne de plus.
@@[5-7] Pour chaque ligne, on ajoute le prix multiplié par la quantité. La boucle se termine elle aussi par END.
@@[6] Attention à un piège amusant. Si le prix est un texte, trois cents multiplié par deux ne donne pas six cents. Python répète le texte, et tu obtiens trois cent mille trois cents. Voilà pourquoi j'insiste autant sur les types.

=== tableau | Les autres formes de FOR
| Écriture | Ce que tu obtiens |
|---|---|
| `IN    @{liste}` | chaque élément |
| `IN RANGE    1    5` | 1, 2, 3 et 4 |
| `IN ENUMERATE    @{liste}` | le rang et l'élément |
| `IN ZIP    ${a}    ${b}    mode=STRICT` | deux listes en parallèle |
@@ La boucle a quatre formes, et tu connais déjà la première.
@@[2] In range compte. Attention, la fin est exclue. De un à cinq, tu obtiens quatre tours, pas cinq.
@@[3] In enumerate donne aussi le rang. C'est pratique pour vérifier que le compteur du panier affiche un, puis deux, puis trois, après chaque ajout.
@@[4] In zip avance dans deux listes en même temps. Ajoute toujours le mode strict. Sans lui, si une liste est plus longue, la fin est ignorée sans un mot, et ton test vérifie moins de choses que tu ne le crois.

=== code | Sauter un tour, ou s'arrêter
```robotframework
*** Test Cases ***
Chercher Le Premier Produit En Stock
    VAR    ${trouve}=    ${EMPTY}
    FOR    ${produit}    IN    @{PRODUITS}
        IF    $produit["stock"] == 0    CONTINUE
        VAR    ${trouve}=    ${produit}[nom]
        BREAK
    END
    Should Be Equal    ${trouve}    Souris
```
@@ Deux mots contrôlent le déroulement d'une boucle. Ici, on cherche le premier produit disponible.
@@[5] Continue passe directement au tour suivant. Le stock est à zéro, ce produit ne nous intéresse pas.
@@[6-7] Sinon, on garde le nom, et break arrête la boucle. Inutile de regarder les autres.
@@[3,9] Remarque la première ligne. La variable existe avant la boucle, vide. Si aucun produit n'est disponible, la vérification finale échoue proprement, au lieu de se plaindre d'une variable inconnue.

=== code | WHILE, attendre une fin de traitement
```robotframework
*** Test Cases ***
Attendre La Fin D'un Traitement
    VAR    ${statut}=    INCONNU
    WHILE    $statut != "TERMINE"    limit=5s
        ${statut}=    Lire Le Statut
        IF    $statut == "ERREUR"    Fail    Le traitement a échoué
        IF    $statut != "TERMINE"    Sleep    200ms
    END
```
@@ Troisième instruction, la boucle while, tant que. Imagine un traitement qui dure quelques secondes sur le serveur.
@@[4] On tourne tant que le statut n'est pas terminé, avec une limite de cinq secondes. Ne supprime jamais cette limite.
@@[5-6] À chaque tour, on lit le statut. S'il vaut erreur, on échoue immédiatement, avec un message précis. Inutile d'attendre la fin du délai.
@@[7] Sinon, on fait une pause très courte. Ici, Sleep est acceptable, car il espace deux questions. Il ne remplace pas une attente.

=== code | La même attente, en une ligne
```robotframework
*** Test Cases ***
Attendre En Une Ligne
    Wait Until Keyword Succeeds    5s    200ms
    ...    Le Statut Doit Être    TERMINE

*** Keywords ***
Le Statut Doit Être
    [Arguments]    ${attendu}
    ${statut}=    Lire Le Statut
    Should Be Equal    ${statut}    ${attendu}
```
@@ Dans beaucoup de cas, il existe plus simple. Ce mot-clé réessaie un autre mot-clé jusqu'à ce qu'il réussisse.
@@[3-4] Pendant cinq secondes au plus, toutes les deux cents millisecondes, vérifie que le statut est terminé.
@@[6-10] La vérification reste un mot-clé ordinaire, réutilisable ailleurs.
@@ Laquelle choisir ? La version courte suffit le plus souvent. La boucle while est meilleure quand il faut s'arrêter tout de suite sur une erreur. C'est la seule vraie différence, et elle peut te faire gagner beaucoup de temps.

=== schema | Le chemin dans un bloc TRY
```mermaid
flowchart LR
  A["TRY"] -->|erreur prévue| B["EXCEPT"]
  A -->|aucune erreur| C["ELSE"]
  A -->|autre erreur| D["Échec du test"]
  B --> E["FINALLY"]
  C --> E
  D --> E
```
@@[A] Quatrième instruction, try, essayer. On place dans ce bloc une action qui a le droit d'échouer.
@@[B] Si l'erreur prévue arrive, on passe dans except, et le test continue normalement.
@@[C] S'il n'y a aucune erreur, on passe dans else, si on l'a écrit.
@@[D] Mais si une autre erreur arrive, une que tu n'as pas nommée, le test échoue. C'est exactement ce qu'il faut.
@@[E] Et finally s'exécute dans tous les cas, avant de sortir.

=== code | Une erreur tolérée, une erreur attendue
```robotframework
*** Test Cases ***
Une Erreur Tolérée
    TRY
        Fermer Le Bandeau
    EXCEPT    Bandeau absent
        Log    Pas de bandeau : la suite est normale
    END

Une Erreur Attendue
    ${message}=    Run Keyword And Expect Error    Stock insuffisant*
    ...    Retirer Du Stock    5    2
    Should Contain    ${message}    demandé 5
```
@@ Deux situations à ne pas confondre.
@@[2-7] Une erreur tolérée. Un bandeau de publicité s'affiche une fois sur deux. S'il est absent, ce n'est pas grave, et on nomme précisément cette erreur. Rien d'autre n'est accepté.
@@[9-12] Une erreur attendue. Ici, l'erreur est le but du test. On retire cinq articles d'un stock de deux, et le système doit refuser. Si aucune erreur n'arrive, le test échoue. L'étoile, à la fin du motif, accepte n'importe quelle suite de texte.

=== terminal | Trois comportements à connaître
```console
PS> .venv\Scripts\python -m robot -d resultats exemples\10_pannes.robot
==============================================================================
Boucle Sans Fin                                                       | FAIL |
WHILE loop was aborted because it did not finish within the limit of 5
iterations. Use the 'limit' argument to increase or remove the limit [...]
------------------------------------------------------------------------------
Test Menteur                                                          | PASS |
------------------------------------------------------------------------------
Trois Contrôles Indépendants                                          | FAIL |
Several failures occurred:

1) Le nom est faux: Sara != Sarah

2) Le statut est faux: actif != inactif
------------------------------------------------------------------------------
3 tests, 1 passed, 2 failed
```
@@[3-5] Première exécution, une boucle dont la condition ne devient jamais fausse. La limite l'arrête après cinq tours. Le message propose d'augmenter la limite. Avant de le faire, demande-toi pourquoi l'état n'arrive jamais.
@@[7] Le deuxième test s'appelle Test Menteur, et il est vert. On l'ouvre juste après.
@@[9-14] Le troisième porte un tag spécial, qui demande à Robot de continuer après un échec. On voit donc les deux erreurs en une fois, le nom et le statut. Utilise-le pour des contrôles indépendants, comme les champs d'une fiche, jamais pour un parcours où chaque étape dépend de la précédente.

=== code | Le test menteur
```robotframework
*** Test Cases ***
Test Menteur
    TRY
        Fail    Le paiement a échoué
    EXCEPT
        Log    Problème ignoré
    END
```
@@ Le voici. Regarde bien, le paiement échoue à chaque exécution. Et le test est vert.
@@[5] Le coupable est ici, un except sans rien derrière. Il attrape toutes les erreurs, la panne du serveur, la faute de frappe, le vrai défaut, et il les cache.
@@[6] Le message part dans un journal que personne n'ouvre, puisque tout est vert.
@@ Ce test est pire que pas de test du tout. Il donne confiance. Si tu trouves un except vide dans un projet, arrête-toi et regarde ce qu'il cache.

=== exercice | Répare ce test
- Un mot-clé Payer contient trois étapes dans un TRY : fermer le bandeau, payer, vérifier que la commande est payée
- Le EXCEPT est vide
- Le bandeau n'apparaît qu'une fois sur deux, et c'est normal
- Quelles étapes doivent rester dans le TRY ?
@@ À toi de réparer une version plus réaliste. Quelqu'un a mis tout le parcours dans le bloc try, à cause d'un simple bandeau.
@@ Mets la vidéo en pause, réécris le mot-clé, et compare.

=== code | La correction
```robotframework
*** Keywords ***
Payer
    TRY
        Fermer Le Bandeau
    EXCEPT    Bandeau absent
        Log    Pas de bandeau : la suite est normale
    END
    Payer La Commande
    La Commande Est Payée
```
@@[3-7] Une seule étape a le droit d'échouer, fermer le bandeau. Elle seule reste dans le bloc, et l'erreur acceptée est nommée.
@@[8-9] Le paiement et la vérification sont dehors. S'ils échouent, le test échoue, et tu seras prévenu.
@@ Il y a même une meilleure solution. Empêcher le bandeau de s'afficher pendant les tests, par exemple avec un réglage de l'application. Le test suit alors toujours le même chemin, et on n'a plus besoin de condition du tout.

=== comparaison | Un test à embranchements, ou deux tests ?
## Un test avec des IF
- Si le client est connecté, payer
- Sinon, vérifier le refus
- On ne sait pas quel chemin a été suivi
## Deux tests séparés
- Un Client Connecté Paie
- Un Visiteur Ne Peut Pas Payer
- Chaque règle a son résultat
@@ Avant de parler du nettoyage, un conseil de relecture. Méfie-toi d'une condition placée dans un test, et non dans un mot-clé.
@@[g] À gauche, le test s'adapte à la situation qu'il trouve. Il est vert, mais qu'a-t-il vérifié aujourd'hui ? Le paiement, ou le refus ? Personne ne le sait. Peut-être qu'un des deux chemins n'est plus jamais suivi.
@@[d] À droite, chaque test prépare lui-même sa situation, et vérifie une seule règle. Il n'y a plus de condition, et le rapport dit exactement ce qui marche.

=== points | Une limite de temps à chaque niveau
- Sur chaque appel : quelques secondes
- Sur chaque boucle : le réglage limit
- Sur chaque test : Test Timeout
@@ Un dernier outil contre les tests bloqués, la limite de temps.
@@ La plus utile est la plus proche de l'action, sur l'appel au serveur ou sur l'attente d'un élément. Quand elle est dépassée, tu sais exactement où.
@@ Ensuite, celle de la boucle, que nous avons vue.
@@ Et enfin, un filet de sécurité pour le test entier, avec le réglage Test Timeout, par exemple trois minutes. Seul, il dirait trop long, sans préciser l'endroit. Il ne remplace donc pas les deux autres, il les complète.

=== schema | Préparer et nettoyer, dans quel ordre ?
```mermaid
flowchart LR
  A["Suite Setup"] --> B["Test Setup"]
  B --> C["Étapes du test"]
  C --> D["Test Teardown"]
  D -->|test suivant| B
  D -->|dernier| E["Suite Teardown"]
```
@@[A,B] Dernier sujet, le nettoyage. Avant tout, on prépare la suite, une seule fois. Puis on prépare chaque test.
@@[C,D] Les étapes s'exécutent. Et le nettoyage du test arrive ensuite, que le test ait réussi ou échoué. C'est sa grande force.
@@[E] Après le dernier test, on nettoie la suite.
@@ Voilà pourquoi on ne nettoie jamais à la dernière étape d'un test. Si une étape échoue avant, cette ligne n'est jamais atteinte, et le test suivant hérite du désordre.

=== terminal | La preuve
```console
PS> .venv\Scripts\python -m robot -d resultats exemples\10_nettoyage.robot
==============================================================================
Un Test Qui Échoue
Fichier supprimé
| FAIL |
contenu != autre chose
------------------------------------------------------------------------------
Le Suivant Repart Proprement
Fichier supprimé
| PASS |
------------------------------------------------------------------------------
2 tests, 1 passed, 1 failed
```
@@ Dans cet exemple, chaque test crée un fichier, le lit, et le nettoyage le supprime.
@@[3-6] Le premier test échoue exprès. Et pourtant, la ligne fichier supprimé est bien là. Le nettoyage a fait son travail.
@@[8-10] Le deuxième test repart d'une situation propre, et il passe. L'échec du premier ne l'a pas contaminé. Un seul test rouge, une seule cause à chercher.

=== quiz | TRY ou pas TRY ?
Un message de confirmation s'affiche parfois en retard. Le test échoue de temps en temps. Que fais-tu ?
A. Je mets la vérification dans un TRY avec un EXCEPT vide
B. J'attends le message avec une limite de temps
C. J'ajoute une condition IF pour ignorer le cas
Réponse : B
@@ Question. Un message de confirmation s'affiche parfois en retard, et le test échoue de temps en temps. Que fais-tu ? Réponse A, je mets la vérification dans un try, avec un except vide. Réponse B, j'attends le message avec une limite. Réponse C, j'ajoute une condition pour ignorer le cas.
@@ Demande-toi quelle solution continue à détecter un message qui n'arrive jamais.
@@ C'est la réponse B. L'attente accepte un retard raisonnable, et elle échoue si le message n'arrive pas. Les deux autres réponses fabriquent un test menteur. Il sera vert, même le jour où la confirmation aura disparu.

=== points | À retenir
- Peu de logique dans les tests
- Une boucle a toujours une limite
- Une erreur acceptée est une erreur nommée
- Le nettoyage va dans le teardown
@@ On résume.
@@ Si ton test contient plusieurs conditions, coupe-le en deux, ou passe la logique en Python.
@@ Donne une limite à chaque boucle.
@@ N'accepte une erreur que si tu peux la nommer.
@@ Et confie le nettoyage au teardown. Dans le prochain module, on apprend à lire un échec, à fouiller dans le journal, et à trouver la vraie cause en quelques minutes. À tout de suite.
