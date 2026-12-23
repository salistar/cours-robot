# 7. Tester une API
> Appeler un service sans navigateur, vérifier le code, le contenu et l'effet, puis simuler une panne du serveur.

=== titre | Tester une API
Plus rapide, plus précis, sans navigateur
@@ Ici Idriss Kriouile, Tech Lead Automation et QA. Derrière chaque page web, il y a un serveur qui répond à des questions. Dans ce module, on lui parle directement. Les tests deviennent plus rapides, et quand ils échouent, on sait tout de suite de quel côté chercher. On terminera par une astuce, tester une panne du serveur sans le casser.

=== definition | De quoi parle-t-on ?
API
Adresse à laquelle un programme peut demander des données ou une action, selon des règles fixées à l'avance.
Exemple : la page Produits demande sa liste à l'adresse /api/produits.
@@ API veut dire interface de programmation. C'est le guichet d'une application. Un programme se présente, pose une question dans un format précis, et reçoit une réponse.
@@ Quand tu ouvres la page des produits, ton navigateur va à ce guichet et demande la liste. Nous allons faire la même demande, sans ouvrir de page. Les données échangées sont écrites en JSON, un format texte avec des paires, un nom et une valeur.

=== schema | Deux chemins vers le même serveur
```mermaid
flowchart LR
  A["Test web"] --> B["Navigateur"]
  B --> C["Page"]
  C --> D["API"]
  E["Test API"] --> D
  D --> F["Données"]
```
@@[A,B,C] Regarde les deux chemins. Le test web traverse le navigateur, puis la page, puis l'API. Beaucoup d'étapes, donc beaucoup de raisons d'échouer.
@@[E,D] Le test d'API va droit au but. S'il échoue, la page n'y est pour rien, c'est le service.
@@[F] Alors, faut-il abandonner les tests web ? Non. On vérifie les règles avec l'API, tous les cas, toutes les limites. Et on garde quelques tests web pour ce que voit vraiment l'utilisateur. Les deux se complètent.

=== tableau | Les codes que nous allons rencontrer
| Code | Sens | Exemple |
|---|---|---|
| 200 | demande acceptée | liste des produits |
| 400 | demande mal formée | le texte n'est pas du JSON |
| 401 | identité refusée | mauvais mot de passe |
| 404 | adresse inconnue | faute dans le chemin |
| 500 | erreur du serveur | panne interne |
@@ Chaque réponse commence par un nombre, le code HTTP. HTTP, c'est le langage commun entre un navigateur et un serveur.
@@[1] Les codes en deux cents disent que tout s'est bien passé.
@@[2,3,4] Les codes en quatre cents disent que la demande pose problème. Mal écrite, refusée, ou envoyée à la mauvaise adresse. C'est le client qui doit changer quelque chose.
@@[5] Les codes en cinq cents disent que le serveur a un problème. Un testeur qui voit un cinq cents ouvre une anomalie, car un serveur ne devrait jamais répondre cela, même à une demande absurde.

=== code | Le premier appel
```robotframework
*** Settings ***
Library             Collections
Library             RequestsLibrary
Suite Setup         Create Session    boutique    ${URL}
Suite Teardown      Delete All Sessions

*** Test Cases ***
La Liste Des Produits Est Correcte
    ${reponse}=    GET On Session    boutique    /api/produits
    ...    expected_status=200
    VAR    ${produits}=    ${reponse.json()}
    Length Should Be    ${produits}    4
    Dictionary Should Contain Item    ${produits}[0]    nom    Clavier
    Should Be Equal As Numbers    ${produits}[0][prix]    49.9
```
@@[3] La bibliothèque s'appelle RequestsLibrary. Elle fait déjà partie de notre installation.
@@[4-5] Avant les tests, on crée une session, c'est-à-dire un raccourci nommé boutique, qui garde l'adresse du serveur. À la fin, on la ferme.
@@[9-10] GET est la demande de lecture. On donne la session, le chemin, et le code attendu, deux cents. Si le serveur répond autre chose, le test échoue ici.
@@[11] La méthode json transforme le texte reçu en une vraie liste, que Robot sait parcourir.
@@[12-14] Ensuite on vérifie le contenu. Quatre produits, le premier s'appelle Clavier, et son prix est de quarante-neuf virgule neuf. Un code deux cents avec une liste vide serait un défaut, et ce test le verrait.

=== code | Envoyer des données
```robotframework
*** Test Cases ***
Connexion Acceptée
    VAR    &{corps}=    email=testeur@example.com    mdp=Secret123
    ${reponse}=    POST On Session    boutique    /api/connexion
    ...    json=${corps}    expected_status=200
    Should Be True    ${reponse.json()}[ok]

Connexion Refusée
    [Tags]    negatif
    VAR    &{corps}=    email=testeur@example.com    mdp=faux
    ${reponse}=    POST On Session    boutique    /api/connexion
    ...    json=${corps}    expected_status=401
    Should Be Equal    ${reponse.json()}[erreur]    Identifiants incorrects
```
@@ Pour envoyer des données, on utilise POST.
@@[3] On prépare d'abord le corps de la demande, un dictionnaire avec l'e-mail et le mot de passe.
@@[4-6] On l'envoie, avec l'argument json, qui s'occupe de la mise en forme. Le serveur accepte, et le champ ok vaut vrai.
@@[10-13] Le deuxième test envoie un mauvais mot de passe. Et regarde bien le code attendu, quatre cent un. Ici, le refus est la bonne réponse. Un test négatif ne cherche pas à casser l'application, il vérifie qu'elle dit non quand il le faut.

=== code | Deux erreurs de forme
```robotframework
*** Test Cases ***
JSON Invalide
    [Tags]    negatif
    ${reponse}=    POST On Session    boutique    /api/connexion
    ...    data=pas du json    expected_status=400
    Should Be Equal    ${reponse.json()}[erreur]    JSON invalide

Adresse Inconnue
    [Tags]    negatif
    GET On Session    boutique    /api/inconnu    expected_status=404
```
@@[2-6] Que se passe-t-il si quelqu'un envoie n'importe quoi ? L'argument data envoie le texte tel quel, sans le transformer. Le serveur doit répondre quatre cents, avec un message clair.
@@[8-10] Et une adresse qui n'existe pas doit répondre quatre cent quatre. Ces deux tests prennent quelques millisecondes. Ils protègent contre un défaut fréquent, un serveur qui s'effondre dès que la demande n'est pas parfaite.

=== terminal | Cinq tests en un instant
```console
PS> .venv\Scripts\python -m robot -d resultats `
>>   --xunit xunit.xml tests\40_api.robot
PS> Get-Content resultats\xunit.xml -Encoding UTF8
<testsuite name="40 Api" tests="5" errors="0" failures="0" ...>
<testcase classname="40 Api" name="La Liste Des Produits..." time="2.481">
<testcase classname="40 Api" name="Connexion Acceptée" time="0.003">
<testcase classname="40 Api" name="Connexion Refusée" time="0.003">
<testcase classname="40 Api" name="JSON Invalide" time="0.004">
<testcase classname="40 Api" name="Adresse Inconnue" time="0.003">
```
@@[1-3] Voici une exécution réelle, avec les durées, que j'ai légèrement raccourcie à l'affichage.
@@[6-9] Quatre tests répondent en trois ou quatre millièmes de seconde. Un test dans un navigateur se compte en secondes. Avec le même temps, tu peux donc vérifier beaucoup plus de cas.
@@[5] Le premier test est plus lent, plus de deux secondes. Il ouvre la première connexion, et la liste des produits a un retard volontaire. Un chiffre surprenant mérite toujours une explication, pas un haussement d'épaules.

=== terminal | Deux erreurs classiques
```console
PS> .venv\Scripts\python -m robot -d resultats exemples\07_pannes_api.robot
==============================================================================
07 Pannes Api :: Module 7 : deux pannes volontaires avec une API.
==============================================================================
Code Non Prévu                                                        | FAIL |
HTTPError: 401 Client Error: Unauthorized for url:
http://localhost:4300/api/connexion
------------------------------------------------------------------------------
Prix Comparé Comme Un Texte                                           | FAIL |
49.9 (float) != 49.9 (string)
------------------------------------------------------------------------------
2 tests, 0 passed, 2 failed
```
@@[5-7] Première erreur, on envoie un mauvais mot de passe sans préciser le code attendu. Par défaut, RequestsLibrary considère qu'un code en quatre cents est un échec. Si ce refus est la bonne réponse, il faut le dire, avec expected status.
@@[9-10] Deuxième erreur, tu la reconnais. Le prix est un nombre à virgule, float en anglais, et on le compare avec un texte. C'est la même énigme que cinq et cinq. On la règle avec la comparaison de nombres.

=== schema | Que vérifier dans une réponse ?
```mermaid
flowchart LR
  A["Code"] --> B["Forme"]
  B --> C["Valeurs"]
  C --> D["Effet"]
```
@@ Un test d'API complet pose quatre questions, dans cet ordre.
@@[A] Est-ce que le code est le bon ? C'est le minimum, et ce n'est pas suffisant.
@@[B] Est-ce que la forme est correcte ? Les champs sont présents, et chacun a le bon type.
@@[C] Est-ce que les valeurs respectent la règle métier ? Un prix négatif a une forme parfaite, et il est pourtant faux.
@@[D] Et est-ce que l'effet est réel ? Si le serveur dit que la commande est créée, relis-la avec une deuxième demande. Un serveur peut répondre oui et n'avoir rien enregistré.

=== code | Contrôler la forme de chaque produit
```robotframework
*** Test Cases ***
Chaque Produit A Une Forme Correcte
    ${reponse}=    GET On Session    boutique    /api/produits
    FOR    ${produit}    IN    @{reponse.json()}
        Dictionary Should Contain Key    ${produit}    id
        Should Not Be Empty    ${produit}[nom]
        Should Be True    ${produit}[prix] > 0
        Should Be True    ${produit}[stock] >= 0
    END
```
@@ Voici un test qui contrôle tous les produits, et pas seulement le premier.
@@[4] La boucle passe sur chaque élément de la liste.
@@[5-8] Pour chacun, l'identifiant existe, le nom n'est pas vide, le prix est positif et le stock n'est pas négatif. Zéro est autorisé pour le stock, c'est notre casque épuisé.
@@ Ce test ne connaît aucun produit par son nom. Le jour où le catalogue change, il reste valable. Il vérifie une règle, pas une photo des données.

=== code | L'API et la page disent-elles la même chose ?
```robotframework
*** Test Cases ***
La Page Affiche Les Noms De L'API
    ${reponse}=    GET On Session    boutique    /api/produits
    ${attendus}=    Evaluate    [p["nom"] for p in $reponse.json()]
    Ouvrir La Boutique
    Ouvrir La Page Produits
    ${titres}=    Get WebElements    css:[data-testid="produit"] h2
    ${affiches}=    Evaluate    [t.text for t in $titres]
    Lists Should Be Equal    ${affiches}    ${attendus}
```
@@ C'est ici que Robot montre sa force, mélanger deux techniques dans un seul test.
@@[3-4] On demande la liste à l'API, et on garde seulement les noms.
@@[5-8] On ouvre la page, et on lit les titres affichés.
@@[9] Puis on compare les deux listes, contenu et ordre. Si la page oublie un produit, ou si elle les mélange, on le voit. Garde peu de tests de ce genre, un ou deux suffisent pour surveiller le lien entre les deux.

=== points | Les réglages d'un vrai projet
- timeout : ne jamais attendre une réponse sans limite
- verify : contrôler le certificat du serveur
- headers : ajouter un jeton d'identité
- Une donnée unique pour chaque test
@@ Notre boutique est simple. Dans une entreprise, quatre réglages reviennent toujours au moment de créer la session.
@@ Le délai maximal, timeout. Sans lui, un serveur muet bloque ta série de tests toute la nuit.
@@ Le contrôle du certificat, verify. RequestsLibrary ne le fait pas par défaut à la création de la session, alors active-le.
@@ Les en-têtes, headers. C'est là que l'on place le jeton, donc la preuve d'identité. Il vient d'une variable de type Secret, jamais du fichier de test.
@@ Et des données uniques. Si deux tests créent un client avec le même e-mail, le second échouera, et il accusera l'application à tort. Ajoute l'heure ou un nombre au hasard dans la valeur.

=== schema | Simuler une panne sans casser le serveur
```mermaid
sequenceDiagram
  participant P as Page Produits
  participant F as Fausse réponse
  participant S as Serveur
  P->>F: demander les produits
  F-->>P: erreur 500
  Note over F,S: le serveur ne reçoit rien
  P->>P: afficher un message
```
@@ Dernière question du module. Que voit le client quand le serveur est en panne ? C'est une vraie question de qualité, et on ne peut pas attendre une panne réelle pour y répondre.
@@ L'astuce consiste à remplacer la réponse dans le navigateur. La page demande ses produits, et reçoit une erreur cinq cents, fabriquée par le test. Le serveur, lui, ne sait même pas qu'on lui a parlé, donc les autres tests ne sont pas dérangés.

=== code | Le test de la panne
```robotframework
*** Settings ***
Resource            ../resources/produits.resource
Test Teardown       Rétablir Le Serveur

*** Test Cases ***
Message Clair Si Le Serveur Répond 500
    Simuler Une Erreur Serveur    /api/produits    500
    Go To    ${URL}/produits
    Wait Until Element Is Visible    css:[role="alert"]
    Element Text Should Be    css:[role="alert"]    Produits indisponibles.
```
@@[7] La panne est posée avant d'ouvrir la page. Après, il serait trop tard, la vraie réponse serait déjà arrivée.
@@[8-10] On ouvre la page, on attend l'alerte, et on vérifie son texte.
@@[3] Et on retire la panne dans le nettoyage, même si le test échoue. Le mot-clé qui simule la panne est écrit en Python. On ouvrira ce capot dans deux modules.

=== image | La page pendant la fausse panne
captures/site-panne.png
Un message clair, au lieu d'une page vide
@@ Et voici le résultat à l'écran.
@@[15,77,70,16] Le client lit un message compréhensible, produits indisponibles, au lieu d'une page blanche ou d'une liste qui charge sans fin. Ce test juge la page, pas le serveur. Il répond à une question simple. Quand ça va mal, est-ce qu'on le dit correctement ?

=== exercice | Quels cas pour créer un client ?
- L'adresse POST /clients demande un nom, et accepte une ville
- Liste au moins six cas à tester
- Pour chacun, donne le code attendu
- Dis comment tu prouves que le client est vraiment créé
@@ Un exercice de conception, sur une API imaginaire. Pas besoin de code, une feuille suffit. Pense au cas normal, aux oublis, aux valeurs étranges et aux répétitions.
@@ Mets en pause, écris ta liste, puis compare.

=== points | Une bonne réponse
- Nom et ville, puis nom seul : accepté
- Nom absent, puis nom vide : refusé
- Corps qui n'est pas du JSON : refusé
- Deux envois identiques : à clarifier avec le métier
- Relire le client avec une demande GET
@@ Voici mes cas.
@@ Deux cas acceptés, avec et sans la valeur facultative.
@@ Deux cas refusés, le nom absent et le nom vide. Ce ne sont pas les mêmes, et beaucoup d'applications n'en gèrent qu'un seul.
@@ Un corps illisible, comme nous l'avons fait pour la connexion.
@@ Un double envoi. Faut-il créer deux clients, ou refuser le second ? Le testeur ne décide pas, il pose la question au métier. C'est souvent là qu'il apporte le plus.
@@ Et la preuve, on relit le client créé. Le code seul ne suffit pas.

=== quiz | Le refus qui fait échouer le test
Ton test envoie un mauvais mot de passe. Il échoue avec « 401 Client Error ». Que fais-tu ?
A. J'ouvre une anomalie, le serveur a échoué
B. J'ajoute expected_status=401
C. Je mets le bon mot de passe
Réponse : B
@@ Question. Ton test envoie un mauvais mot de passe, et il échoue avec une erreur quatre cent un. Que fais-tu ? Réponse A, j'ouvre une anomalie. Réponse B, je déclare que quatre cent un est le code attendu. Réponse C, je mets le bon mot de passe.
@@ Demande-toi quelle est la bonne réponse du serveur dans ce cas.
@@ C'est la réponse B. Le serveur a bien fait son travail, il a refusé. C'est le test qui ne l'avait pas prévu. Ouvrir une anomalie ferait perdre du temps à l'équipe. Et mettre le bon mot de passe ferait disparaître le test négatif.

=== points | À retenir
- L'API pour les règles, la page pour l'expérience
- Vérifier le code, la forme, les valeurs, l'effet
- Un refus attendu est un succès
- Prochain module : un test, beaucoup de données
@@ On résume.
@@ Vérifie les règles avec l'API, et garde la page pour ce que voit le client.
@@ Ne t'arrête jamais au code de réponse, regarde aussi ce qui a vraiment changé.
@@ Et n'oublie pas les refus, ils protègent ton application.
@@ Dans le prochain module, on multiplie les cas sans multiplier les tests, grâce aux données. À tout de suite.
