# 12. Tags, exécution parallèle et CI
> Choisir les tests avec des tags, diviser le temps d'attente, et lancer le tout à chaque changement de code.

=== titre | Tags, exécution parallèle et CI
Le bon test, au bon moment, sans personne pour le lancer
@@ Ici Idriss Kriouile, Tech Lead Automation et QA. Nous avons vingt-trois tests fiables. Mais un test qui reste sur ta machine ne protège que toi. Dans ce dernier module, on choisit quels tests lancer, on les accélère, puis on les confie à une machine qui les exécute à chaque changement de code.

=== definition | Trier les tests
Tag
Étiquette posée sur un test pour le choisir, l'exclure ou le compter.
Exemple : fumee, web, api, negatif.
@@ Un tag, c'est une étiquette. Un test peut en porter plusieurs. Quand ton projet aura trois cents tests, tu ne voudras pas toujours tout lancer.
@@ Le tag le plus précieux s'appelle fumée, smoke en anglais. L'image vient de l'électronique. On branche l'appareil, et on regarde s'il fume. Ce sont quelques tests rapides, qui disent si l'application est vivante. S'ils échouent, inutile de lancer le reste.

=== code | Poser des tags
```robotframework
*** Settings ***
Test Tags           web    connexion

*** Test Cases ***
Connexion Réussie
    [Tags]    fumee
    Se Connecter    ${EMAIL}    ${MOT_DE_PASSE}
    La Connexion Doit Réussir

Mot De Passe Incorrect
    [Tags]    negatif
    Se Connecter    ${EMAIL}    mauvais
    La Connexion Doit Être Refusée
```
@@[2] Dans les réglages, Test Tags s'applique à tout le fichier. Tous ces tests sont des tests web, et concernent la connexion.
@@[6] Dans un test, on ajoute les siens. Le premier appartient à la série de fumée.
@@[11] Le deuxième est un cas négatif.
@@ Garde peu de familles. Le niveau, le domaine, la technique, et c'est à peu près tout. Un tag avec le nom d'un collègue, ou un tag urgent deux, ne sert à personne. Voici ma règle. Un tag sans commande qui l'utilise doit disparaître.

=== tableau | Choisir avec la ligne de commande
| Option | Ce qui est lancé |
|---|---|
| `--include fumee` | la série de fumée |
| `--include negatifANDweb` | les deux tags à la fois |
| `--include apiORpanier` | l'un ou l'autre |
| `--include negatif --exclude web` | les cas négatifs, sans navigateur |
| `--test "Panier Vidé"` | un seul test |
@@ Côté commande, deux options suffisent, include et exclude.
@@[1] Un seul tag, la série de fumée. Dans notre projet, elle contient cinq tests, un par grande fonction.
@@[2,3] On combine avec and et or, en majuscules, sans espace. And demande les deux tags, or se contente d'un seul.
@@[4] Exclude retire des tests, et il l'emporte toujours. Ici, il reste les trois cas d'erreur de l'API.
@@[5] Et pour un seul test, donne son nom entre guillemets. L'étoile est permise, pour prendre tous ceux qui commencent de la même façon.

=== code | Ranger les options dans un fichier
```text
# Options de la série de fumée
--include fumee
--outputdir resultats-fumee
--name Fumée

# Utilisation, dans PowerShell :
# robot --argumentfile fumee.args tests
```
@@ Les commandes deviennent vite longues. Range les options dans un petit fichier, et tu ne taperas plus qu'un seul nom.
@@[2-4] Une option par ligne. Le tag choisi, le dossier des résultats, et le nom affiché dans le rapport.
@@[7] L'option argument file lit ce fichier. L'avantage est double. Tu ne te trompes plus, et toute l'équipe lance exactement la même série, sur chaque machine. Ce fichier va dans Git, comme le reste.

=== terminal | Le piège du tag mal écrit
```console
PS> .venv\Scripts\python -m robot --include inconnu tests; $LASTEXITCODE
[ ERROR ] Suite 'Tests' contains no tests matching tag 'inconnu'.

Try --help for usage information.
252

PS> .venv\Scripts\python -m robot demos\demo_echec.robot; $LASTEXITCODE
[...]
2 tests, 1 passed, 1 failed
1
```
@@ La variable last exit code affiche le code de retour. C'est lui que lira la machine d'intégration continue.
@@[1-5] Premier cas, un tag qui n'existe pas. Aucun test n'est lancé, et le code est deux cent cinquante-deux. Ce n'est pas un test raté, c'est une mauvaise commande. Heureusement que Robot se plaint. Un résultat vert avec zéro test serait bien plus dangereux.
@@[7-10] Deuxième cas, un vrai échec. Le code vaut un, car un test a échoué.

=== tableau | Lire le code de retour
| Code | Sens |
|---|---|
| 0 | tout est vert |
| 1 à 249 | nombre de tests en échec |
| 250 | 250 échecs ou plus |
| 252 | commande ou données invalides |
| 253 | exécution interrompue |
| 255 | erreur interne |
@@[1] Zéro, tout va bien, la livraison peut continuer.
@@[2,3] De un à deux cent quarante-neuf, c'est le nombre d'échecs. Au-delà, le code reste bloqué à deux cent cinquante.
@@[4,5,6] Au-dessus, le problème ne vient pas des tests. La commande est fausse, quelqu'un a arrêté l'exécution, ou l'outil lui-même a eu un souci. Inutile de relancer les tests, il faut lire le message.

=== schema | En série ou en parallèle ?
```mermaid
flowchart LR
  P["Pabot"] --> A["Processus 1"]
  P --> B["Processus 2"]
  P --> C["Processus 3"]
  A --> R["Rapport unique"]
  B --> R
  C --> R
```
@@[P] Passons à la vitesse. Par défaut, Robot lance les tests l'un après l'autre. L'outil pabot lance plusieurs Robot en même temps.
@@[A,B,C] Il distribue les fichiers de tests. Chaque processus prend un fichier, avec son propre navigateur, puis il en prend un autre dès qu'il a fini.
@@[R] À la fin, pabot rassemble tout dans un seul rapport, comme si rien n'avait été séparé.

=== terminal | Mesurer le gain
```console
PS> Measure-Command { .venv\Scripts\python -m robot -d resultats tests } |
>>   Select-Object TotalSeconds
TotalSeconds
------------
  29.6913274

PS> .venv\Scripts\pabot --command .venv\Scripts\robot.exe --end-command `
>>   --processes 3 -d resultats-pabot tests
[...] PASSED Tests.40 Api in 3.7 seconds
[...] PASSED Tests.30 Panier in 6.4 seconds
[...] PASSED Tests.50 Erreur Serveur in 4.6 seconds
23 tests, 23 passed, 0 failed, 0 skipped.
Total testing: 40.19 seconds
Elapsed time:  17.19 seconds
```
@@[1-5] Une vraie mesure, sur nos vingt-trois tests. En série, presque trente secondes.
@@[7-8] La même suite, avec trois processus. Le réglage command indique à pabot où se trouve Robot. Sans lui, comme notre environnement n'est pas activé, il ne trouve pas le programme.
@@[13-14] Deux durées s'affichent. Le total du travail, quarante secondes, et le temps réellement attendu, dix-sept secondes. C'est la deuxième qui compte pour toi.
@@ Remarque que trois processus ne divisent pas le temps par trois. Il faut ouvrir trois navigateurs, et le fichier le plus long impose son rythme.

=== comparaison | Prêt pour le parallèle ?
## Cela va casser
- Un compte partagé par tous les tests
- Un test qui en prépare un autre
- Un fichier au nom fixe
## Cela va tenir
- Une donnée créée par chaque test
- Des tests qui passent dans n'importe quel ordre
- Des noms de fichiers uniques
@@ Le parallèle ne crée pas de problèmes, il révèle ceux qui étaient déjà là.
@@[g] Soixante tests retirent de l'argent sur le même compte. En série, tout passe. En parallèle, chacun modifie le solde de l'autre, et tu vois cinq échecs, jamais les mêmes.
@@[d] La solution n'est pas de ralentir, c'est d'isoler. Chaque test crée son client, son panier, son fichier. Avant d'installer pabot, lance donc ta suite dans un ordre aléatoire. Si elle reste verte, tu es prêt.

=== points | Avant de lancer en parallèle
- Lancer dans un ordre aléatoire : --randomize all
- Noter la graine affichée, pour rejouer le même ordre
- Commencer avec deux ou trois processus
- Comparer le temps attendu, pas le total
@@ Voici comment je procède, étape par étape.
@@ D'abord, l'option randomize, qui mélange les suites et les tests. Si un test dépend d'un autre, il finira par tomber.
@@ Robot écrit dans le rapport la graine utilisée, un simple nombre. Donne-lui ce nombre, et il rejoue le même ordre. Sans cela, l'échec serait impossible à reproduire.
@@ Ensuite, peu de processus. Trop de navigateurs saturent la machine, et des tests solides deviennent instables.
@@ Et compare le temps attendu, avant et après. S'il ne baisse plus, inutile d'ajouter un processus.

=== definition | Confier les tests à une machine
Intégration continue (CI)
Machine qui récupère le code à chaque changement, l'installe, lance les contrôles et annonce le résultat.
Exemples : GitHub Actions, GitLab CI, Jenkins.
@@ Dernière étape, l'intégration continue, la CI. À chaque envoi de code, une machine neuve fait tout le travail, et dit oui ou non.
@@ Jenkins, GitLab CI, GitHub Actions, les écrans changent, mais l'idée reste la même. Brancher les tests dans cette chaîne, c'est ce qui bloque une régression avant la production. Une régression, c'est une fonction qui marchait hier et qui ne marche plus aujourd'hui.

=== schema | Du plus rapide au plus lent
```mermaid
flowchart LR
  A["Style"] --> B["Dry run"]
  B --> C["Démarrer le site"]
  C --> D["Tests"]
  D --> E["Garder les rapports"]
```
@@[A,B] L'ordre des étapes est important. D'abord, les contrôles qui durent quelques secondes, le style avec Robocop, puis l'exécution à blanc. Pourquoi attendre dix minutes pour découvrir une faute de frappe ?
@@[C,D] Ensuite, on démarre l'application, on attend qu'elle réponde, et on lance les tests.
@@[E] Et enfin, on garde les rapports, dans tous les cas. Surtout quand cela échoue, car la machine sera effacée juste après.

=== code | Le fichier GitHub Actions
```yaml
on: [push, pull_request]
jobs:
  tests:
    runs-on: ubuntu-latest
    timeout-minutes: 15
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with: { python-version: "3.11", cache: pip }
      - run: python -m pip install -r requirements.txt
      - run: robocop check tests resources && robot --dryrun tests
      - run: |
          node site/server.mjs &
          curl --retry 10 --retry-connrefused -fsS http://localhost:4300/
      - run: robot --outputdir resultats --xunit xunit.xml tests
      - uses: actions/upload-artifact@v4
        if: always()
        with: { name: rapports-robot, path: resultats/ }
```
@@ Voici le fichier du projet, un peu raccourci. Je préfère être clair, je ne l'ai pas exécuté sur GitHub pour ce cours. Lis le journal lors de ton premier essai.
@@[1] Quand ? À chaque envoi de code, et à chaque demande de fusion.
@@[4-5] Où ? Sur une machine Linux neuve, avec une limite de quinze minutes.
@@[7-10] On récupère le code, on installe Python, puis les paquets, aux mêmes versions que chez toi, grâce au fichier requirements.
@@[11] Les deux contrôles rapides, le style puis l'exécution à blanc. Si l'un des deux échoue, tout s'arrête ici.
@@[12-14] On démarre le site en arrière-plan, et on insiste jusqu'à ce qu'il réponde.
@@[15-18] On lance les tests, et on garde les rapports. La condition always est la ligne la plus oubliée. Sans elle, tu perds les preuves exactement le jour où tu en as besoin.

=== code | La même idée avec GitLab CI
```yaml
robot:
  image: python:3.13
  parallel: 3
  script:
    - pip install -r requirements.txt
    - pabot --shard $CI_NODE_INDEX/$CI_NODE_TOTAL --processes 2
      --xunit xunit.xml --outputdir resultats tests
  artifacts:
    when: always
    paths: [resultats]
    reports: { junit: resultats/xunit.xml }
```
@@ Le même principe, avec GitLab. Cet exemple est un modèle à adapter, lui non plus n'a pas été exécuté ici.
@@[3] Une nouveauté, trois machines travaillent en même temps.
@@[6-7] L'option shard, une part en français, donne à chacune son tiers de la suite. Avec pabot, on accélère donc à deux niveaux, dans la machine, et entre les machines.
@@[8-11] Et on garde les résultats, toujours. Le format xUnit permet à GitLab d'afficher les échecs directement dans la demande de fusion.

=== tableau | Quand lancer quoi ? Un exemple
| Moment | Contenu | Durée visée |
|---|---|---|
| Chaque envoi | style et dry run | 1 minute |
| Chaque fusion | fumée et API | moins de 15 minutes |
| Chaque nuit | toute la suite | selon la taille |
@@ Tout lancer à chaque fois n'est pas une bonne idée. Voici un découpage possible, avec des durées données comme exemple.
@@[1] À chaque envoi, les contrôles rapides. Le développeur a sa réponse avant d'avoir changé de sujet.
@@[2] Avant chaque fusion, la série de fumée et les tests d'API. Au-delà d'un quart d'heure, les gens n'attendent plus, et ils fusionnent sans regarder.
@@[3] Et la nuit, la suite complète, dans plusieurs navigateurs si c'est utile. Le matin, l'équipe lit le résultat, et chaque échec reçoit un responsable.

=== exercice | Répare ce pipeline
- La commande est : robot tests || true
- Seul le fichier report.html est gardé
- La durée est de 70 minutes à chaque demande de fusion
- Trouve les trois problèmes, et propose une organisation
@@ Un dernier exercice, un cas d'école, mais très réaliste. La chaîne est toujours verte, et pourtant, des défauts arrivent en production. Un indice. Les deux barres suivies du mot true veulent dire, en cas d'échec, réponds quand même que tout va bien.
@@ Mets la vidéo en pause, et écris ta proposition, comme si tu devais la présenter à ton équipe.

=== points | La correction
- Retirer || true : un échec doit bloquer
- Garder tout le dossier de résultats
- Fumée et API à la fusion, le reste la nuit
- Traiter les tests instables avant de bloquer
@@ Quatre actions, dans cet ordre.
@@ On retire le mot true. Une alarme débranchée ne protège personne.
@@ On garde tout le dossier, avec le journal et les captures. Le rapport seul dit combien, pas pourquoi.
@@ On réduit ce qui tourne à chaque fusion, et on déplace le reste la nuit, sur plusieurs machines.
@@ Et avant de rendre la chaîne bloquante, on isole les tests instables. Sinon, l'équipe apprendra à la contourner, et tu auras perdu sa confiance.

=== quiz | Zéro test, zéro échec
La CI affiche le code 252 après un renommage des tags. Que s'est-il passé ?
A. 252 tests ont échoué
B. Aucun test ne correspond au filtre
C. Le serveur est en panne
Réponse : B
@@ Question. La chaîne affiche le code deux cent cinquante-deux, juste après un renommage des tags. Que s'est-il passé ? Réponse A, deux cent cinquante-deux tests ont échoué. Réponse B, aucun test ne correspond au filtre. Réponse C, le serveur est en panne.
@@ Repense au tableau des codes, et prends quelques secondes.
@@ C'est la réponse B. Le filtre utilise encore l'ancien tag, donc plus aucun test n'est trouvé. Un grand nombre d'échecs donnerait deux cent cinquante au maximum. Et un serveur en panne donnerait des tests rouges, donc un code égal au nombre d'échecs.

=== points | Le chemin parcouru, et la suite
- Tu sais écrire, lire et organiser des tests Robot
- Tu sais tester une page, une API et du Python
- Tu sais diagnostiquer et automatiser
- La suite : ton propre projet
@@ Voilà, le cours est terminé. Regarde le chemin parcouru.
@@ Tu es parti d'un calcul de deux lignes. Tu sais maintenant écrire des mots-clés clairs, et les ranger dans des ressources.
@@ Tu sais tester une page web, une API, et écrire tes propres outils en Python.
@@ Et tu sais trouver la cause d'un échec, puis confier tes tests à une machine.
@@ Pour la suite, termine les trois TP, puis choisis une application que tu connais, et écris dix tests utiles. Dix seulement, mais que tu peux expliquer un par un. C'est ce qui convaincra un recruteur, bien plus qu'une longue liste d'outils. C'était Idriss Kriouile. Merci de ta confiance, et bons tests.
