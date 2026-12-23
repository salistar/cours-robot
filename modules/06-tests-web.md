# 6. Tester une page web
> Trouver les bons éléments, attendre au bon moment, et tester la connexion et le panier dans un vrai navigateur.

=== titre | Tester une page web
Trouver, agir, attendre, vérifier
@@ Ici Idriss Kriouile, Tech Lead Automation et QA. Nous avons un site, des mots-clés et des ressources. On assemble tout, dans un vrai navigateur. Ce module répond à deux questions qui décident de la solidité de tes tests web. Comment désigner un élément de la page ? Et combien de temps l'attendre ?

=== schema | Le trajet d'un clic
```mermaid
sequenceDiagram
  participant T as Test
  participant S as SeleniumLibrary
  participant C as Chrome
  participant W as Site
  T->>S: Se Connecter
  S->>C: remplir et cliquer
  C->>W: envoyer le formulaire
  W-->>C: réponse, plus tard
  S-->>T: clic terminé
```
@@ Avant d'écrire, comprends bien ce qui se passe quand ton test clique sur un bouton.
@@ SeleniumLibrary demande à Chrome de cliquer. Chrome envoie le formulaire au site. Et le mot-clé rend la main tout de suite, dès que le clic est fait.
@@ Le site, lui, n'a pas encore répondu. Si ton test vérifie le résultat immédiatement, il regarde une page qui n'a pas changé. Beaucoup de tests web instables viennent de ce petit décalage. Garde cette image, elle va nous servir pendant tout le module.

=== tableau | Désigner un élément, du meilleur au pire
| Sélecteur | Exemple | Avis |
|---|---|---|
| Identifiant | `id:email` | stable et court |
| Attribut de test | `css:[data-testid="total"]` | fait pour cela |
| Rôle | `css:[role="alert"]` | bon signe d'accessibilité |
| Texte visible | `xpath://h2[.="Clavier"]` | lisible, dépend du texte |
| Position | `xpath://div[2]/button[1]` | casse au moindre changement |
@@ Première question, comment désigner un élément ? Avec un sélecteur, en anglais locator. Tous ne se valent pas.
@@[1] Un identifiant est unique dans la page. S'il existe et s'il est stable, c'est le meilleur choix.
@@[2] Sinon, demande aux développeurs d'ajouter un attribut réservé aux tests. Cela leur prend une minute, et cela t'en fait gagner des centaines.
@@[3,4] Le rôle et le texte visible sont proches de ce que perçoit l'utilisateur. Le texte a un défaut, il change avec la langue ou avec une nouvelle formulation.
@@[5] Et tout en bas, la position. Le deuxième bloc, le premier bouton. Quelqu'un ajoute une publicité en haut de la page, et tous tes tests tombent.

=== code | Ouvrir la boutique une fois par fichier
```robotframework
*** Settings ***
Library             SeleniumLibrary    timeout=5s

*** Keywords ***
Ouvrir La Boutique
    VAR    ${options}=    add_argument("--window-size=1280,900")
    IF    $NAVIGATEUR.startswith("headless")
        VAR    ${options}=    ${options};add_argument("--headless=new")
    END
    Open Browser    ${URL}    ${NAVIGATEUR.replace("headless", "")}
    ...    options=${options}

Repartir De Zéro
    Go To    ${URL}
    Execute Javascript    localStorage.clear()
    Reload Page
```
@@ Voici le cœur de la ressource commune.
@@[2] En important la bibliothèque, on fixe la patience maximale de toutes nos attentes, cinq secondes.
@@[5-6] On ouvre le navigateur avec une taille de fenêtre fixe. Sans elle, une page peut s'afficher autrement sur la machine d'un collègue, et un bouton peut disparaître dans un menu.
@@[7-11] Le reste gère le mode sans fenêtre, pour Chrome comme pour Edge.
@@[13-16] Et ce mot-clé est notre assurance qualité. Le site garde le panier dans la mémoire du navigateur. Avant chaque test, on vide cette mémoire et on recharge la page. Tous les tests partent du même point.

=== code | Trois tests de connexion
```robotframework
*** Test Cases ***
Connexion Réussie
    [Tags]    fumee
    Se Connecter    ${EMAIL}    ${MOT_DE_PASSE}
    La Connexion Doit Réussir

Mot De Passe Incorrect
    [Tags]    negatif
    Se Connecter    ${EMAIL}    mauvais
    La Connexion Doit Être Refusée

Champs Vides
    [Tags]    negatif
    Se Connecter    ${EMPTY}    ${EMPTY}
    Le Champ Doit Être Signalé Comme Vide    email
    Le Champ Doit Être Signalé Comme Vide    mdp
```
@@[2-5] Le premier test vérifie que la bonne personne entre. C'est le cas le plus évident, et beaucoup d'équipes s'arrêtent là.
@@[7-10] Le deuxième vérifie que la mauvaise personne n'entre pas. Pour une page de connexion, c'est au moins aussi important.
@@[12-16] Le troisième envoie deux champs vides. Ici, ce n'est pas le serveur qui refuse, c'est le navigateur, car les champs sont obligatoires. On contrôle donc chaque champ séparément.

=== terminal | Le résultat
```console
PS> .venv\Scripts\python -m robot -d resultats tests\10_connexion.robot
==============================================================================
10 Connexion :: Connexion : cas réussi, refus et champs vides.
==============================================================================
Connexion Réussie                                                     | PASS |
------------------------------------------------------------------------------
Mot De Passe Incorrect                                                | PASS |
------------------------------------------------------------------------------
Champs Vides                                                          | PASS |
------------------------------------------------------------------------------
10 Connexion :: Connexion : cas réussi, refus et champs vides.        | PASS |
3 tests, 3 passed, 0 failed
```
@@ On lance ce fichier, avec le site ouvert dans l'autre fenêtre.
@@[5-9] Trois comportements, trois lignes, trois noms que tout le monde comprend. Si demain la deuxième ligne passe au rouge, tu sais avant même d'ouvrir le journal que le refus de connexion ne fonctionne plus.
@@[12] Et n'oublie pas notre règle du troisième module. Fausse une fois le texte attendu du message de refus, et vérifie que le test s'en aperçoit.

=== image | Ce que voit l'utilisateur refusé
captures/site-refus.png
La page après un mot de passe incorrect
@@ Voilà l'écran du deuxième test.
@@[7,31,86,9] Un message rouge apparaît. Notre mot-clé attend cette alerte, compare son texte, puis vérifie que l'adresse de la page n'a pas changé.
@@ Regarde le message lui-même. Il ne dit pas si c'est l'e-mail ou le mot de passe qui est faux. C'est volontaire. Dire que l'e-mail existe aiderait un attaquant. Un bon testeur vérifie aussi ce que l'application ne doit pas dire.

=== definition | La bonne façon d'attendre
Attente explicite
Attendre un état précis de la page, avec une durée maximale. Le test continue dès que l'état est atteint.
Exemple : Wait Until Element Is Visible, avec un délai de cinq secondes.
@@ Deuxième grande question, combien de temps attendre ? La réponse est, juste ce qu'il faut. Ni plus, ni moins.
@@ Une attente explicite dit ce que l'on attend, et jusqu'à quand. Si l'élément arrive en deux dixièmes de seconde, le test repart aussitôt. S'il n'arrive jamais, le test échoue après le délai, avec un message clair.

=== schema | Ce que fait Wait Until
```mermaid
flowchart TD
  A["Regarder la page"] --> B(["État atteint ?"])
  B -->|oui| C["Continuer le test"]
  B -->|non| D(["Délai dépassé ?"])
  D -->|non| E["Pause très courte"]
  E --> A
  D -->|oui| F["Échec avec un message"]
```
@@ Regardons à l'intérieur d'un mot-clé d'attente. C'est une petite boucle.
@@[A,B,C] Il regarde la page. Si l'état est atteint, le test continue tout de suite, sans perdre une seule seconde.
@@[D,E] Sinon, il vérifie l'horloge, fait une pause très courte, et regarde à nouveau.
@@[F] Et si le délai est dépassé, il échoue en disant ce qu'il attendait. Le délai maximal n'est donc pas une durée d'attente. C'est une limite de patience. Tu peux la mettre à dix secondes sans ralentir tes tests verts.

=== points | Quatre attentes à connaître
- Wait Until Element Is Visible : l'élément apparaît
- Wait Until Element Is Not Visible : il disparaît
- Wait Until Element Contains : le texte arrive
- Wait Until Location Is : l'adresse change
@@ Il existe beaucoup de mots-clés d'attente. Ces quatre-là couvrent l'essentiel de tes besoins.
@@ Le premier attend qu'un élément soit visible, une alerte, une carte de produit, un menu.
@@ Le deuxième attend qu'il disparaisse. C'est ce qu'il faut pour une roue de chargement qui recouvre la page.
@@ Le troisième attend un texte dans un élément qui est déjà là. Le message change, l'élément reste.
@@ Le quatrième attend une nouvelle adresse. Nous l'utilisons après la connexion, car le site envoie le client vers la page des produits.

=== terminal | Avec et sans attente
```console
PS> .venv\Scripts\python -m robot -d resultats demos\demo_instable.robot
==============================================================================
Demo Instable :: Un test sans attente, puis le même avec la bonne attente.
==============================================================================
Sans Attente                                                          | FAIL |
Page should have contained "4" element(s), but it did contain "0" element(s).
------------------------------------------------------------------------------
Avec Attente                                                          | PASS |
------------------------------------------------------------------------------
Demo Instable :: Un test sans attente, puis le même avec la bonne ... | FAIL |
2 tests, 1 passed, 1 failed
==============================================================================
```
@@ La démonstration est sans pitié. Deux tests identiques comptent les produits. Le premier regarde tout de suite, le second attend la première carte.
@@[5-6] Sans attente, zéro produit trouvé au lieu de quatre. La liste arrive environ quatre cents millisecondes après la page, et le test a été plus rapide qu'elle.
@@[8] Avec l'attente, tout va bien. Et sur une machine très lente, le premier test pourrait parfois passer. C'est exactement cela, un test instable. Il change d'avis sans que rien n'ait changé.

=== comparaison | Pause fixe ou attente d'un état ?
## Sleep
- Attend toujours la durée complète
- Trop long quand tout va bien
- Trop court quand la machine est chargée
## Wait Until
- Continue dès que c'est prêt
- S'arrête après un délai maximal
- Le message dit ce qui manquait
@@ Beaucoup de débutants règlent ce problème avec le mot-clé Sleep, une pause fixe.
@@[g] Fais le calcul. Deux secondes de pause dans deux cents tests, c'est presque sept minutes perdues, à chaque exécution. Et le jour où le serveur met trois secondes, le test échoue quand même. On perd du temps et de la fiabilité, les deux à la fois.
@@[d] Avec les mots-clés Wait Until, tu attends un fait, pas une durée. Dans un projet sérieux, on interdit Sleep dans les tests, et on peut même le faire vérifier automatiquement.

=== code | Rechercher et ajouter un produit
```robotframework
*** Keywords ***
Ouvrir La Page Produits
    Go To    ${URL}/produits
    Wait Until Element Is Visible    ${CARTE_PRODUIT}

Ajouter Au Panier
    [Arguments]    ${nom}
    Click Button    css:button[aria-label="Ajouter ${nom}"]
    Wait Until Element Contains    ${MESSAGE}    ${nom} ajouté au panier.

Le Produit Doit Être Épuisé
    [Arguments]    ${nom}
    VAR    ${bouton}=    css:button[aria-label="Ajouter ${nom}"]
    Element Should Be Disabled    ${bouton}
    Element Text Should Be    ${bouton}    Épuisé
```
@@[2-4] L'attente est rangée dans le mot-clé qui ouvre la page. Ainsi, aucun test ne peut l'oublier.
@@[6-9] Pour ajouter un produit, on clique sur le bouton qui porte le bon nom, puis on attend le message de confirmation. Chaque action se termine par une preuve qu'elle a marché.
@@[8] Le sélecteur utilise l'étiquette prévue pour les lecteurs d'écran. Elle contient le nom du produit, donc elle désigne le bon bouton, même si l'ordre des produits change.
@@[11-15] Et pour le casque épuisé, on contrôle deux choses, le bouton est désactivé, et son texte le dit.

=== code | Le total du panier
```robotframework
*** Test Cases ***
Total De Plusieurs Produits
    [Tags]    fumee
    # 2 claviers à 49,90 € et 1 souris à 19,90 € : 119,70 €.
    Remplir Le Panier    Clavier    Clavier    Souris
    La Ligne Doit Être Présente    Clavier    2
    La Ligne Doit Être Présente    Souris    1
    Le Total Doit Être    119,70 €
```
@@[5] On remplit le panier avec trois articles. Le mot-clé accepte autant de noms que l'on veut, grâce à l'arobase du module précédent.
@@[6-7] On vérifie les deux lignes et leurs quantités.
@@[8] Et le total. Il est écrit en dur dans le test, calculé à la main, et le calcul est noté en commentaire. C'est un choix. Si le test refaisait le même calcul que le site, il pourrait faire la même erreur, et ne rien voir.

=== image | Le panier vérifié par le test
captures/site-panier.png
Deux claviers et une souris : cent dix-neuf euros soixante-dix
@@ Et voici la page réelle que ce test vérifie.
@@[7,37,86,34] Deux lignes, avec les quantités.
@@[7,75,15,6] Et le total. Compare avec le commentaire du test, le compte est bon. Si un développeur change une règle d'arrondi, c'est ce test qui préviendra l'équipe en premier.

=== terminal | Lire deux pannes web
```console
PS> .venv\Scripts\python -m robot -d resultats exemples\06_pannes_web.robot
==============================================================================
06 Pannes Web :: Module 6 : deux pannes volontaires dans une page web.
==============================================================================
Sélecteur Faux                                                        | FAIL |
Button with locator 'css:button[aria-label="Acheter Souris"]' not found.
------------------------------------------------------------------------------
Élément Jamais Affiché                                                | FAIL |
Element 'css:[role="alert"]' not visible after 2 seconds.
------------------------------------------------------------------------------
2 tests, 0 passed, 2 failed
```
@@[5-6] Deux messages à savoir distinguer. Ici, not found, introuvable. L'élément n'existe pas dans la page à cet instant. Soit le sélecteur est faux, soit on est sur la mauvaise page, soit il est trop tôt.
@@[8-9] Et là, not visible after two seconds. On a attendu, mais l'élément n'est jamais apparu. Augmenter le délai ne sert à rien tant que tu n'as pas regardé la capture d'écran. La page affiche peut-être une erreur, et le test a raison de se plaindre.

=== tableau | SeleniumLibrary ou Browser Library ?
| Critère | SeleniumLibrary | Browser |
|---|---|---|
| Moteur | Selenium | Playwright |
| Attente avant un clic | à écrire | automatique |
| Installation | pip suffit | pip, puis une étape de plus |
| Bon choix si | suite existante | projet neuf |
@@ Une question d'entretien classique. Il existe une autre bibliothèque web, Browser, construite sur Playwright.
@@[2] Son grand avantage, c'est l'attente automatique avant chaque action. Tu écris moins d'attentes toi-même.
@@[3] En échange, l'installation demande une étape de plus. C'est pour cela que ce cours utilise SeleniumLibrary, plus simple à installer partout.
@@[4] Pour un projet neuf, étudie Browser sérieusement. Pour une grande suite qui fonctionne déjà avec Selenium, ne migre pas par effet de mode. Les principes de ce module restent valables dans les deux cas.

=== exercice | Le panier survit-il au rechargement ?
- Ajoute un écran au panier, à 189,00 €
- Ouvre la page du panier, puis recharge-la
- Vérifie que la ligne et le total sont toujours là
@@ À toi. Un client recharge la page, son panier doit rester intact. Écris ce test avec les mots-clés que nous avons déjà. Tu n'as besoin que d'un seul mot-clé nouveau, Reload Page.
@@ Mets la vidéo en pause, et écris tes cinq ou six lignes.

=== code | La correction
```robotframework
*** Test Cases ***
Le Panier Survit Au Rechargement
    Ouvrir La Page Produits
    Ajouter Au Panier    Écran
    Ouvrir La Page Panier
    Reload Page
    La Ligne Doit Être Présente    Écran    1
    Le Total Doit Être    189,00 €
```
@@[3-6] On prépare, on ajoute, on ouvre le panier, on recharge.
@@[7-8] Puis on vérifie la ligne et le total. L'erreur fréquente, c'est de regarder seulement le petit compteur en haut de page. Il peut être juste alors que le panier est vide.

=== quiz | Le test échoue une fois sur vingt
Un collègue a mis Sleep 1s avant de compter les produits. Le test échoue une fois sur vingt. Que proposes-tu ?
A. Passer à Sleep 5s
B. Relancer le test jusqu'au vert
C. Attendre la première carte produit
Réponse : C
@@ Question. Un collègue attend une seconde avant de compter les produits, et le test échoue une fois sur vingt. Que proposes-tu ? Réponse A, attendre cinq secondes. Réponse B, relancer jusqu'au vert. Réponse C, attendre la première carte de produit.
@@ Repense au trajet d'un clic, et décide.
@@ C'est la réponse C. On attend le fait qui nous intéresse, avec une limite. Cinq secondes de pause ralentissent tout, sans rien garantir. Et relancer jusqu'au vert, c'est couvrir l'alarme avec un coussin.

=== points | À retenir
- Le sélecteur le plus stable d'abord
- Attendre un état, jamais une durée
- Chaque test part d'un état propre
- Prochain module : tester l'API, sans navigateur
@@ On résume.
@@ Choisis le sélecteur le plus stable, et demande des attributs de test aux développeurs.
@@ N'attends jamais une durée fixe, attends un état.
@@ Et fais repartir chaque test de zéro, pour qu'il ne dépende de personne.
@@ Le deuxième TP du cours te fait construire ces fichiers un par un, avec douze exercices corrigés. Fais dès maintenant la connexion, les produits et le panier, c'est là que tout se met en place. Garde la partie sur l'API pour la suite. Dans le prochain module, on enlève le navigateur et on parle directement au serveur. C'est plus rapide, et plus précis. À tout de suite.
