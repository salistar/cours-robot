# 1. Principes et mots-clés
> Comprendre ce que fait Robot Framework, ce qu'est un mot-clé, et quand choisir cet outil.

=== titre | Robot Framework : principes et mots-clés
Des tests que toute l'équipe peut lire
@@ Bienvenue dans ce cours sur Robot Framework. En douze modules, on va partir de zéro et arriver à un vrai projet de tests, avec un site web, une API, du Python et une exécution automatique. Dans ce premier module, on pose les idées. Pas encore d'installation, juste la bonne façon de penser.

=== auteur | Ton formateur
@@ Je suis Idriss Kriouile, ingénieur QA senior, spécialisé en automatisation des tests et en qualité dans la CI/CD. Je suis aujourd'hui Tech Lead Automation et QA chez ALTEN.
@@ J'ai plus de huit ans d'expérience, dans la banque, la monétique, l'ERP industriel et le retail. J'ai utilisé Robot Framework avec Python chez HPS, sur la plateforme de paiement PowerCARD, puis sur l'ERP de Sylob.

=== points | Ce que tu sauras faire à la fin du module
- Expliquer Robot Framework en une minute
- Lire un test sans connaître le code
- Placer chaque chose dans la bonne couche
- Dire quand un autre outil est meilleur
@@ Voici ce que je te promets pour ces dix minutes.
@@ D'abord, tu sauras présenter l'outil simplement, à un collègue ou à un recruteur, sans réciter une définition.
@@ Ensuite, tu sauras lire un test écrit par quelqu'un d'autre et dire ce qu'il vérifie. C'est la première compétence d'un ingénieur QA, avant même d'écrire.
@@ Tu sauras aussi où ranger chaque morceau, le test, le mot-clé, la technique. C'est ce qui sépare un projet propre d'un projet que tout le monde fuit.
@@ Enfin, tu sauras dire non. Robot Framework n'est pas la réponse à tout, et un bon professionnel connaît les limites de ses outils.

=== definition | L'outil en une phrase
Robot Framework
Outil libre d'automatisation, écrit en Python, qui exécute des tests faits de mots-clés lisibles et produit un rapport détaillé.
Exemple : une ligne « Se Connecter », une ligne « La Connexion Doit Réussir ».
@@ Robot Framework est un outil libre et gratuit. Il lit des fichiers texte, il exécute ce qui est écrit dedans, puis il fabrique un rapport.
@@ Sa particularité, c'est la forme des tests. Tu n'écris pas des fonctions avec des parenthèses et des points-virgules. Tu écris des lignes qui ressemblent à des phrases. Un testeur manuel, un responsable métier ou un développeur peuvent tous comprendre la même page.

=== code | Un test, lu à voix haute
```robotframework
*** Test Cases ***
Connexion Réussie
    Se Connecter    ${EMAIL}    ${MOT_DE_PASSE}
    La Connexion Doit Réussir

Mot De Passe Incorrect
    Se Connecter    ${EMAIL}    mauvais
    La Connexion Doit Être Refusée
```
@@ Regarde ce fichier. Il vient du projet que nous allons construire ensemble. Prends trois secondes pour le lire, même si tu n'as jamais vu cet outil.
@@[2-4] Le premier test s'appelle Connexion Réussie. Il se connecte avec une adresse et un mot de passe, puis il vérifie que la connexion a réussi. Tu as compris sans aucune explication technique.
@@[6-8] Le deuxième test utilise le même mot-clé, avec un mauvais mot de passe, et il attend un refus. Une seule valeur change, et l'attente change avec elle.
@@[3,7] Remarque ce qui n'est pas là. Aucun bouton, aucun identifiant de champ, aucune attente. Ces détails existent, mais ils sont rangés ailleurs. Le test raconte seulement l'histoire.

=== definition | L'idée centrale
Mot-clé (keyword)
Action ou vérification qui porte un nom. Il peut recevoir des valeurs, et il peut appeler d'autres mots-clés.
Exemple : « Ajouter Au Panier » avec la valeur « Souris ».
@@ Tout repose sur une idée, le mot-clé, en anglais keyword. Un mot-clé, c'est une action qui porte un nom. Ajouter au panier, vérifier un total, appeler un service.
@@ Il peut recevoir des valeurs, qu'on appelle des arguments. Ajouter au panier a besoin de savoir quoi ajouter. Et surtout, un mot-clé peut en appeler d'autres. C'est comme une recette de cuisine qui dit, prépare la pâte. La pâte a elle aussi sa recette.

=== schema | Un mot-clé en cache d'autres
```mermaid
flowchart TD
  T["Test : Total du panier"] --> A["Remplir Le Panier"]
  T --> B["Le Total Doit Être"]
  A --> C["Ouvrir La Page Produits"]
  A --> D["Ajouter Au Panier"]
  D --> E["Click Button"]
  D --> F["Wait Until Element Contains"]
  B --> G["Element Text Should Be"]
```
@@[T] Voyons cet emboîtement sur un cas réel, le total d'un panier. Tout en haut, il y a le test. Il dit ce que l'on veut prouver.
@@[A,B] Juste en dessous, deux mots-clés du métier. Remplir le panier, puis vérifier le total. Quelqu'un qui connaît le magasin comprend ces deux phrases.
@@[C,D] Remplir le panier s'appuie sur deux actions plus petites, ouvrir la page des produits et ajouter un article.
@@[E,F,G] Et tout en bas, on trouve les gestes techniques, cliquer sur un bouton, attendre un message, comparer un texte. Ceux-là viennent d'une bibliothèque, et leurs noms sont en anglais. Plus on descend, plus c'est technique. Plus on monte, plus c'est lisible.

=== points | D'où viennent les mots-clés ?
- Les bibliothèques fournies avec l'outil
- Les bibliothèques externes : web, API, base de données
- Tes propres mots-clés, écrits avec d'autres mots-clés
- Tes propres mots-clés, écrits en Python
@@ Une question revient toujours chez les débutants. Qui a écrit ces mots-clés ? Il y a quatre sources.
@@ La première est livrée avec l'outil. Comparer deux valeurs, écrire dans le journal, manipuler une liste, une date ou un fichier. Tu n'installes rien de plus.
@@ La deuxième, ce sont des bibliothèques à ajouter. SeleniumLibrary pilote un navigateur. RequestsLibrary appelle une API, c'est-à-dire la porte d'entrée par laquelle deux programmes se parlent.
@@ La troisième, c'est toi. Tu assembles des mots-clés existants pour en créer un nouveau, avec le vocabulaire de ton produit. C'est là que tu passeras le plus de temps.
@@ La quatrième, c'est encore toi, mais en Python, quand il y a un calcul ou une logique un peu compliquée. Une fonction Python devient un mot-clé. On y consacrera un module entier.

=== schema | Les couches d'un projet
```mermaid
flowchart LR
  A["Tests"] --> B["Mots-clés métier"]
  B --> C["Bibliothèques"]
  C --> D["Application testée"]
```
@@[A] Mettons ces sources dans l'ordre. À gauche, les tests. Ils répondent à la question quoi. Quelle règle est-ce que je vérifie ?
@@[B] Ensuite, les mots-clés métier. Ils répondent à la question comment, mais avec les mots de ton application. Si l'identifiant d'un champ change, c'est ici qu'on corrige, une seule fois.
@@[C] Puis les bibliothèques. Elles connaissent la technique, le navigateur, le réseau, la base de données. Tu ne les modifies presque jamais.
@@[D] Et enfin l'application. Robot Framework, lui, ne sait rien du web ni des bases de données. Il organise, il appelle, il compte et il rapporte. C'est pour cela qu'un seul outil peut tester un écran, une API et un fichier dans le même scénario.

=== schema | Ce qui se passe quand tu lances un test
```mermaid
sequenceDiagram
  participant T as Toi ou la CI
  participant R as Robot
  participant B as Bibliothèque
  T->>R: lancer le dossier tests
  R->>R: lire les fichiers
  R->>B: appeler un mot-clé
  B-->>R: valeur ou erreur
  R->>R: écrire les rapports
  R-->>T: code de retour
```
@@ Que se passe-t-il quand tu lances la commande ? Robot lit d'abord tous les fichiers et construit la liste des tests. Si une ligne est mal écrite, il le sait dès cette étape.
@@ Puis il exécute les tests un par un. Pour chaque ligne, il cherche le mot-clé, lui passe les valeurs, et attend la réponse. Si la bibliothèque renvoie une erreur, le mot-clé échoue, le test s'arrête, et Robot passe au test suivant.
@@ À la fin, il écrit ses rapports et rend un nombre, le code de retour. Zéro veut dire que tout est vert. C'est ce nombre que lit la CI, l'intégration continue, donc la machine qui lance les tests à chaque changement de code.

=== comparaison | Test brut ou test métier ?
## Tout dans le test
- Ouvrir l'adresse du site
- Écrire dans le champ email
- Cliquer sur le troisième bouton
- Comparer le texte de l'alerte
## Avec des mots-clés métier
- Se Connecter
- La Connexion Doit Être Refusée
@@ Comparons deux façons d'écrire le même contrôle. Les deux fonctionnent le premier jour.
@@[g] À gauche, tout est dans le test. On voit les champs, les boutons, les positions. Imagine maintenant vingt tests qui commencent par ces quatre lignes. Le jour où la page de connexion change, tu corriges vingt fichiers, et tu en oublies deux.
@@[d] À droite, deux lignes. Les détails sont dans un fichier partagé. La page change, tu corriges un seul endroit, et les vingt tests repassent au vert. Retiens cette image. L'outil ne rend pas les tests lisibles à lui seul. Ce sont tes noms et ton découpage qui le font.

=== tableau | Robot Framework ou un autre outil ?
| Situation | Bon choix |
|---|---|
| Équipe mixte, métier et technique | Robot Framework |
| Parcours web, API et base ensemble | Robot Framework |
| Équipe de développeurs TypeScript | Playwright Test |
| Fonction de calcul isolée | Tests unitaires |
| Des milliers d'utilisateurs simultanés | JMeter ou k6 |
@@ Parlons franchement du choix de l'outil. Un ingénieur qui propose la même solution partout n'est pas crédible.
@@[1,2] Robot est fort quand plusieurs profils travaillent ensemble, et quand un parcours traverse l'écran, l'API et la base de données. Le rapport est lisible sans rien ajouter.
@@[3] Si l'équipe est composée uniquement de développeurs TypeScript, Playwright Test leur parlera davantage. Ils garderont le même langage que l'application, donc ils maintiendront les tests.
@@[4] Pour quatre-vingts cas d'un calcul de taxe, écris des tests unitaires. Ils s'exécutent en quelques millisecondes, au plus près du code.
@@[5] Et pour simuler des milliers d'utilisateurs, il faut un outil de charge, comme JMeter. Robot Framework n'est pas fait pour cela.

=== image | L'application que nous allons tester
captures/site-produits.png
Boutique TP : un petit site local, fourni avec le cours
@@ Pendant tout le cours, on teste la même application, une petite boutique qui tourne sur ton ordinateur. Elle est fournie avec les travaux pratiques, et elle ne demande aucune connexion à Internet.
@@[7,39,86,58] Elle vend quatre produits, un clavier, une souris, un écran et un casque. La liste arrive avec un petit retard, exprès, pour t'apprendre à attendre correctement.
@@[82,87,10,9] Le casque est épuisé, et son bouton est gris. C'est un cas à tester comme les autres. Il y a aussi une page de connexion, un panier avec un total, et une API derrière tout cela.

=== exercice | À toi : quel outil, et pourquoi ?
- Un parcours de commande qui passe par l'écran, l'API et la base, relu par le métier
- Quatre-vingts cas d'une fonction qui calcule une taxe
- Deux mille utilisateurs en même temps
- Le même parcours de vingt-cinq étapes, copié dans huit tests
@@ Un premier exercice, sans clavier. Pour les trois premières situations, choisis un outil et donne une raison. Pour la quatrième, il n'y a pas d'outil à choisir. Dis plutôt quelle couche du projet il manque.
@@ Mets la vidéo en pause, écris tes quatre réponses avec une phrase de justification, puis reviens.

=== points | La correction
- Parcours mixte : Robot Framework
- Calcul de taxe : tests unitaires
- Deux mille utilisateurs : outil de charge
- Parcours copié : il manque un mot-clé métier
@@ Pour le parcours de commande, Robot Framework est un bon choix. Il mélange les techniques, et le métier peut relire le test.
@@ Pour la taxe, des tests unitaires. Tu peux garder un ou deux cas dans Robot, pour montrer la règle au métier, mais pas les quatre-vingts.
@@ Pour les deux mille utilisateurs, un outil de charge comme JMeter. Lancer deux mille navigateurs avec Robot mettrait surtout ta machine à genoux.
@@ Et pour les vingt-cinq étapes copiées huit fois, il manque la couche métier. On crée un mot-clé qui porte l'intention, par exemple passer une commande, et les huit tests l'appellent.

=== quiz | Vérifie que tu as compris
L'identifiant du champ e-mail change dans la page. Que corriges-tu dans un projet bien organisé ?
A. Chaque test qui se connecte
B. Le mot-clé métier, à un seul endroit
C. La bibliothèque SeleniumLibrary
Réponse : B
@@ Question. L'identifiant du champ e-mail change dans la page. Que corriges-tu dans un projet bien organisé ? Réponse A, chaque test qui se connecte. Réponse B, le mot-clé métier, à un seul endroit. Réponse C, la bibliothèque SeleniumLibrary.
@@ Réfléchis quelques secondes, en repensant aux couches du projet.
@@ C'est la réponse B. Le détail technique vit dans le mot-clé métier. La réponse A décrit un projet mal découpé, où la même information est recopiée partout. La réponse C est fausse, car la bibliothèque sait cliquer et écrire, mais elle ne connaît pas ta page.

=== points | À retenir
- Un test est une suite de mots-clés lisibles
- Robot organise et rapporte, les bibliothèques agissent
- Le détail technique reste hors du test
- Prochain module : l'installation, étape par étape
@@ Résumons. Un test Robot est une suite de mots-clés, et chaque mot-clé peut en cacher d'autres.
@@ Robot Framework organise et rapporte. Ce sont les bibliothèques qui touchent au navigateur, au réseau ou aux fichiers.
@@ Les détails techniques restent hors des tests, dans une couche métier que tu vas apprendre à écrire.
@@ Dans le prochain module, on passe à la pratique. On installe Python, Robot Framework et le site d'entraînement, et on apprend à réparer les pannes d'installation les plus courantes. À tout de suite.
