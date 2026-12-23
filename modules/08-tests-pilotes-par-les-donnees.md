# 8. Un test, beaucoup de données
> Séparer le scénario et les valeurs, choisir les bonnes valeurs, et lire les cas dans un fichier.

=== titre | Un test, beaucoup de données
Tester plus de cas, sans recopier une seule ligne
@@ Ici Idriss Kriouile, Tech Lead Automation et QA. Un formulaire, vingt valeurs à essayer. Vas-tu écrire vingt tests ? Non. Tu vas écrire un scénario, et une liste de valeurs. C'est ce qu'on appelle les tests pilotés par les données. Et tu verras que le plus difficile n'est pas la syntaxe. C'est de choisir les bonnes valeurs.

=== comparaison | Avant et après
## Quatre tests recopiés
- Mêmes étapes, quatre fois
- Une seule valeur change
- Une correction à faire quatre fois
## Un modèle et quatre lignes
- Les étapes sont écrites une fois
- Chaque ligne donne ses valeurs
- Un nouveau cas, une nouvelle ligne
@@ Partons d'un besoin réel. La connexion doit être refusée dans quatre situations. Mot de passe faux, mot de passe sans majuscule, compte inconnu, espace en trop.
@@[g] La première idée est de copier le test et de changer une valeur. Cela marche. Mais au premier changement de la page, tu corriges quatre fois, et à la quatrième fois, tu es fatigué et tu fais une erreur.
@@[d] La deuxième idée est de séparer. D'un côté, le scénario, ce que l'on fait. De l'autre, les valeurs, avec quoi on le fait. Un nouveau cas ne coûte plus qu'une ligne, et un testeur débutant peut l'ajouter.

=== schema | Un scénario, plusieurs jeux de valeurs
```mermaid
flowchart LR
  A["Mot de passe faux"] --> M["La Connexion Est Refusée Avec"]
  B["Sans majuscule"] --> M
  C["Compte inconnu"] --> M
  D["Espace en trop"] --> M
  M --> R["Résultat par ligne"]
```
@@[A,B,C,D] À gauche, les données. Chaque ligne porte un nom, et ce nom raconte pourquoi elle existe.
@@[M] Au centre, un seul mot-clé, qu'on appelle un modèle, en anglais template. Il reçoit les valeurs et déroule le scénario.
@@[R] À droite, un résultat pour chaque ligne. C'est essentiel. Si une seule donnée pose problème, on veut savoir laquelle, sans fouiller.

=== code | Test Template, un test par ligne
```robotframework
*** Settings ***
Resource            ../resources/connexion.resource
Test Setup          Repartir De Zéro
Test Template       La Connexion Est Refusée Avec

*** Test Cases ***              EMAIL                  MOT DE PASSE
Mot De Passe Faux               ${EMAIL}               faux
Mot De Passe Sans Majuscule     ${EMAIL}               secret123
Compte Inconnu                  inconnu@example.com    ${MOT_DE_PASSE}
Espace En Trop                  ${EMAIL}               ${MOT_DE_PASSE}${SPACE}

*** Keywords ***
La Connexion Est Refusée Avec
    [Arguments]    ${email}    ${mdp}
    Se Connecter    ${email}    ${mdp}
    La Connexion Doit Être Refusée
```
@@[4] Tout se joue dans cette ligne des réglages, Test Template. Elle dit à Robot, pour chaque test de ce fichier, appelle ce mot-clé.
@@[6-10] Les tests ne contiennent donc plus d'étapes, seulement des valeurs. On dirait un tableau. Le nom du cas à gauche, puis l'e-mail et le mot de passe. Les titres de colonnes sont là pour nous, Robot les ignore.
@@[10] Regarde le dernier cas, l'espace en trop. Sans la variable space, on ne verrait rien, et Robot supprimerait cet espace en fin de ligne.
@@[12-16] Et voici le modèle, un mot-clé tout à fait ordinaire, avec ses deux arguments.

=== terminal | Quatre lignes, quatre résultats
```console
PS> .venv\Scripts\python -m robot tests\11_connexion_donnees.robot
==============================================================================
11 Connexion Donnees :: Un seul scénario, plusieurs jeux de données : un te...
==============================================================================
Mot De Passe Faux                                                     | PASS |
------------------------------------------------------------------------------
Mot De Passe Sans Majuscule                                           | PASS |
------------------------------------------------------------------------------
Compte Inconnu                                                        | PASS |
------------------------------------------------------------------------------
Espace En Trop                                                        | PASS |
------------------------------------------------------------------------------
4 tests, 4 passed, 0 failed
```
@@ On lance le fichier, et on obtient quatre tests, pas un seul.
@@[5-11] Chaque ligne de données a son propre résultat, dans la console comme dans le rapport. Et le panier est vidé avant chacune, car la préparation s'applique à chaque test.
@@[13] Ces quatre refus sont tous attendus. Remarque que l'espace en trop est refusé par notre boutique. Est-ce que c'est bien ? Certaines applications suppriment cet espace pour aider le client. Encore une question à poser au métier.

=== definition | Choisir les bonnes valeurs
Valeur limite
Valeur située juste au bord d'une règle : la dernière acceptée, la première refusée, et l'inverse.
Exemple : pour un âge de 18 à 65 ans, on teste 17, 18, 65 et 66.
@@ Maintenant, le vrai sujet. Quelles valeurs mettre dans le tableau ? On ne peut pas tout essayer.
@@ Imagine une inscription ouverte de dix-huit à soixante-cinq ans. Tester trente, trente et un et trente-deux n'apporte rien, ces âges suivent la même règle. En revanche, les erreurs se cachent au bord. Un développeur écrit supérieur au lieu de supérieur ou égal, et tous ceux qui ont exactement dix-huit ans sont refusés.

=== schema | Trois zones, quatre valeurs utiles
```mermaid
flowchart LR
  A["Refusé : 17 et moins"] --> B["Accepté : 18 à 65"]
  B --> C["Refusé : 66 et plus"]
```
@@ Dessine toujours les zones avant d'écrire les cas.
@@[A] Une zone refusée, en dessous. On teste dix-sept, la valeur la plus proche du bord.
@@[B] Une zone acceptée. On teste ses deux extrémités, dix-huit et soixante-cinq.
@@[C] Et une deuxième zone refusée, à partir de soixante-six.
@@ Quatre valeurs bien choisies valent mieux que quarante au hasard. Tu peux ajouter quelques valeurs étranges, comme zéro, un nombre négatif ou un texte vide, si l'application permet de les saisir.

=== code | Les limites dans un tableau
```robotframework
*** Settings ***
Test Template       L'Âge Doit Donner

*** Test Cases ***              AGE     STATUT
Juste Sous Le Minimum           17      refusé
Âge Minimum                     18      accepté
Âge Maximum                     65      accepté
Juste Au Dessus Du Maximum      66      refusé

*** Keywords ***
L'Âge Doit Donner
    [Arguments]    ${age: int}    ${attendu}
    # Simulation : dans un vrai projet, on appelle ici l'application.
    ${obtenu}=    Set Variable If    18 <= $age <= 65    accepté    refusé
    Should Be Equal    ${obtenu}    ${attendu}
```
@@[4-8] Les quatre cas tiennent en quatre lignes. Et leurs noms expliquent le choix. Juste sous le minimum, âge minimum. Celui qui relit comprend la règle sans ouvrir la spécification.
@@[12] L'âge est converti en nombre entier à l'arrivée. Si quelqu'un écrit un texte dans la colonne, l'erreur est immédiate.
@@[13-15] Attention, ici le mot-clé simule la règle, pour que l'exemple tourne seul sur ta machine. Dans ton projet, remplace cette ligne par un appel à l'API. Un test qui recopie la règle de l'application recopie aussi ses défauts.

=== comparaison | Test Template ou [Template] ?
## Test Template, dans les réglages
- S'applique à tout le fichier
- Une ligne donne un test
- Un nom pour chaque cas
## [Template], dans un test
- S'applique à ce test seulement
- Toutes les lignes donnent un seul test
- Pratique pour de petites vérifications
@@ Il existe deux façons de brancher un modèle.
@@[g] Dans les réglages du fichier, chaque ligne devient un test, avec son nom, ses tags et son résultat. C'est ma préférence quand les cas comptent vraiment.
@@[d] Dans un test, entre crochets, toutes les lignes forment un seul test. Il échoue si une ligne échoue, mais les autres lignes s'exécutent quand même. C'est bien pour de petites variations, par exemple quatre recherches dans la même page.

=== code | Plusieurs recherches dans un seul test
```robotframework
*** Test Cases ***
Recherche Partielle Puis Effacée
    [Template]    Chercher Doit Donner
    CLA           1
    s             2
    écran         1
    ${EMPTY}      4

*** Keywords ***
Chercher Doit Donner
    [Arguments]    ${texte}    ${nombre}
    Ouvrir La Page Produits
    Rechercher    ${texte}
    Le Nombre De Produits Doit Être    ${nombre}
```
@@ Voici un bon usage de cette deuxième forme, la recherche dans la boutique.
@@[4] En majuscules, les trois premières lettres de clavier. La recherche doit ignorer la casse.
@@[5] La lettre s donne deux produits, la souris et le casque. Tu l'avais vu ? C'est en préparant ses données que l'on découvre ce que fait vraiment l'application.
@@[6-7] Un mot avec un accent, puis un champ vide, qui doit montrer les quatre produits. Des valeurs différentes, et chacune a une raison d'être là.

=== code | Des données dans un fichier CSV
```text
cas;email;mdp;attendu
compte valide;testeur@example.com;Secret123;200
mot de passe faux;testeur@example.com;faux;401
compte inconnu;inconnu@example.com;Secret123;401
mot de passe vide;testeur@example.com;;401
```
@@ Quand les cas deviennent nombreux, ou quand quelqu'un d'autre les prépare, on les sort du code. Un fichier CSV est un tableau en format texte, avec un séparateur, ici le point-virgule. Excel sait l'ouvrir.
@@[1] La première ligne donne le nom des colonnes.
@@[2-5] Ensuite, un cas par ligne. La première colonne décrit le cas avec des mots. Ne la supprime jamais, car c'est elle qui rendra le message d'erreur compréhensible.
@@[5] Le dernier cas a une colonne vide, entre deux points-virgules. C'est le mot de passe vide.

=== code | Lire le fichier et nourrir le modèle
```robotframework
*** Test Cases ***
Tous Les Cas Du Fichier
    [Template]    Le Cas Répond
    FOR    ${ligne}    IN    @{CAS}
        ${ligne}[cas]    ${ligne}[email]    ${ligne}[mdp]    ${ligne}[attendu]
    END

*** Keywords ***
Le Cas Répond
    [Arguments]    ${cas}    ${email}    ${mdp}    ${attendu}
    VAR    &{corps}=    email=${email}    mdp=${mdp}
    POST On Session    boutique    /api/connexion    json=${corps}
    ...    expected_status=${attendu}    msg=Cas ${cas}
```
@@ La lecture du fichier est faite par un petit mot-clé Python, que nous écrirons au prochain module. Il rend une liste, une fiche par ligne.
@@[3-6] Dans le test, on combine le modèle et une boucle. À chaque tour, les valeurs d'une ligne partent vers le modèle.
@@[9-13] Le modèle envoie la demande et contrôle le code. Regarde le dernier argument, m s g, pour message. On y met la description du cas. Tu vas voir pourquoi c'est précieux.

=== terminal | Quand le fichier contient des erreurs
```console
PS> .venv\Scripts\python -m robot -d resultats exemples\08_modele_echec.robot
==============================================================================
Tous Les Cas Du Fichier                                               | FAIL |
Several failures occurred:

1) Cas mot de passe faux Url: http://localhost:4300/api/connexion
   Expected status: 401 != 200

2) Cas mot de passe vide Url: http://localhost:4300/api/connexion
   Expected status: 401 != 400
------------------------------------------------------------------------------
1 test, 0 passed, 1 failed
```
@@ J'ai préparé un second fichier, avec deux valeurs attendues fausses.
@@[4] Plusieurs échecs sont arrivés, dit Robot. Il n'a pas abandonné au premier. C'est le modèle qui permet cela. Une boucle ordinaire s'arrêterait à la première erreur, et tu découvrirais les défauts un par un.
@@[6-7] Le premier message nomme le cas, mot de passe faux. Le serveur a répondu quatre cent un, on attendait deux cents. Attention à l'ordre, le code reçu vient d'abord.
@@[9-10] Le second nomme l'autre cas. Sans la description, tu aurais deux nombres, et aucun moyen de savoir de quelle ligne ils viennent.

=== schema | Où ranger les données ?
```mermaid
flowchart TD
  A(["Moins de dix cas ?"]) -->|oui| B["Dans le fichier de test"]
  A -->|non| C(["Préparées par le métier ?"])
  C -->|oui| D["Fichier CSV"]
  C -->|non| E["CSV ou Python"]
```
@@[A,B] Faut-il toujours un fichier séparé ? Non. Pour quelques cas, garde-les dans le test. On lit tout au même endroit, c'est plus confortable.
@@[C,D] Si une personne du métier prépare les cas, donne-lui un fichier CSV. Elle travaille dans son tableur, et elle n'a pas besoin de connaître Robot.
@@[E] Et si les cas sont calculés, par exemple toutes les dates d'un mois, une petite fonction Python les fabrique mieux qu'un fichier de trente lignes.

=== code | Une autre écriture : le style Gherkin
```robotframework
*** Test Cases ***
Le Panier En Gherkin
    Étant Donné Un Panier Qui Contient "Clavier"
    Quand J'ajoute Encore "Clavier"
    Alors Le Total Affiché Est "99,80 €"

*** Keywords ***
Étant Donné Un Panier Qui Contient "${nom}"
    Ouvrir La Page Produits
    Ajouter Au Panier    ${nom}
```
@@ Parfois, les données se lisent mieux dans une phrase que dans un tableau. C'est le style Gherkin, étant donné, quand, alors.
@@[3-5] Une situation de départ, une action, un résultat. Les valeurs sont entre guillemets, au milieu de la phrase.
@@[8-10] Derrière chaque phrase, il y a un mot-clé avec un argument intégré, comme au cinquième module.
@@ Utilise ce style si des personnes du métier lisent vraiment tes tests. Sinon, il ajoute une couche à maintenir, sans rien apporter de plus.

=== points | Les pièges des données
- Trop de lignes qui testent la même chose
- Des données partagées entre plusieurs tests
- Un fichier que personne ne relit
- Des données réelles de vrais clients
@@ Les données ont leurs propres pièges. J'en retiens quatre.
@@ La quantité. Deux cents lignes ne sont pas une preuve de qualité. Si trente lignes suivent la même règle, garde-en une ou deux.
@@ Le partage. Deux tests qui modifient le même compte finiront par se gêner, surtout quand on les lancera en parallèle.
@@ L'abandon. Un fichier de données fait partie du code. Il va dans Git, et il est relu comme le reste.
@@ Et le plus grave, copier des données de production. Un nom, une adresse, un numéro de carte n'ont rien à faire dans un projet de tests. Invente tes données, toujours.

=== exercice | Les frais de livraison
- Moins de 50 € d'achat : la livraison coûte 5 €
- À partir de 50 € et jusqu'à 200 € inclus : elle est gratuite
- Au-delà de 200 € : un cadeau est ajouté
- Dessine les zones, puis écris les lignes du tableau
@@ À toi, avec une règle inventée pour l'exercice. Cherche les bords de chaque zone. Attention, on parle d'argent, donc la valeur juste en dessous de cinquante euros n'est pas quarante-neuf.
@@ Mets la vidéo en pause, dessine tes zones, et donne un nom à chaque ligne.

=== tableau | La correction
| Cas | Montant | Résultat |
|---|---|---|
| Juste sous la gratuité | 49,99 | 5 € |
| Première gratuité | 50,00 | gratuit |
| Dernière sans cadeau | 200,00 | gratuit |
| Premier cadeau | 200,01 | gratuit et cadeau |
@@ Trois zones, donc deux frontières, et deux valeurs autour de chacune.
@@[1,2] Autour de cinquante euros, un centime de moins et la valeur exacte. Le plus petit pas possible est le centime, pas l'euro.
@@[3,4] Autour de deux cents euros, la valeur exacte et un centime de plus. Le mot inclus, dans la règle, est la clé de l'exercice. S'il avait manqué, il aurait fallu poser la question avant d'écrire le test.

=== quiz | Voir tous les échecs
Un fichier contient dix cas. Tu veux voir tous les cas en échec dès la première exécution. Quelle solution choisis-tu ?
A. Une boucle FOR ordinaire dans le test
B. Un modèle qui reçoit chaque ligne
C. Dix exécutions, une par ligne
Réponse : B
@@ Question. Un fichier contient dix cas, et tu veux voir tous les échecs dès la première exécution. Quelle solution choisis-tu ? Réponse A, une boucle ordinaire. Réponse B, un modèle qui reçoit chaque ligne. Réponse C, dix exécutions, une par ligne.
@@ Souviens-toi de la sortie avec les deux échecs numérotés.
@@ C'est la réponse B. Avec un modèle, les lignes suivantes continuent après un échec. La boucle ordinaire s'arrête au premier. Et dix exécutions donneraient dix rapports, donc beaucoup de travail pour la même information.

=== points | À retenir
- Un scénario d'un côté, les valeurs de l'autre
- Les défauts se cachent au bord des zones
- Un nom pour chaque ligne de données
- Prochain module : tes mots-clés en Python
@@ On résume.
@@ Sépare le scénario et les valeurs, et ajouter un cas devient presque gratuit.
@@ Choisis tes valeurs avec un dessin des zones, pas au hasard.
@@ Et donne toujours un nom à chaque ligne, pour toi et pour celui qui lira l'échec.
@@ Dans le prochain module, on ouvre enfin le capot. On écrit nos propres mots-clés en Python, et tu verras que c'est plus simple que tu ne le crois. À tout de suite.
