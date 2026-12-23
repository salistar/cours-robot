# 11. Rapports et débogage
> Lire un échec dans le bon ordre, trouver la vraie cause, et traiter les tests instables sans se mentir.

=== titre | Rapports et débogage
D'un test rouge à la vraie cause
@@ Ici Idriss Kriouile, Tech Lead Automation et QA. Écrire des tests, c'est la moitié du métier. L'autre moitié commence quand l'un d'eux passe au rouge. Certains cherchent pendant deux heures, d'autres trouvent en cinq minutes. La différence n'est pas le talent, c'est la méthode. Je te donne la mienne, sur des échecs réels.

=== tableau | Les fichiers produits
| Fichier | Pour qui ? | Il répond à |
|---|---|---|
| report.html | l'équipe | combien ? |
| log.html | celui qui cherche | où, et pourquoi ? |
| output.xml | les outils | toutes les données |
| capture d'écran | tout le monde | que montrait la page ? |
@@ Après chaque exécution, Robot laisse des preuves. Chacune a son public.
@@[1] Le rapport, pour l'équipe. Combien de tests, combien d'échecs, combien de temps.
@@[2] Le journal, pour toi. Il contient chaque mot-clé, chaque valeur, chaque durée. C'est ton principal outil de travail.
@@[3] Le fichier output, pour les machines. Il permet de reconstruire les deux autres, et de relancer seulement les échecs.
@@[4] Et la capture d'écran, prise automatiquement par SeleniumLibrary au moment exact de l'échec. Une image évite souvent dix questions.

=== terminal | Un échec volontaire
```console
PS> .venv\Scripts\python -m robot -d resultats demos\demo_echec.robot
==============================================================================
Demo Echec :: ÉCHEC VOLONTAIRE : le total attendu est faux. À lire puis à c...
==============================================================================
Total De Deux Claviers                                                | FAIL |
The text of element 'css:[data-testid="total"]' should have been '99,90 €'
but it was '99,80 €'.
------------------------------------------------------------------------------
Panier Vide                                                           | PASS |
------------------------------------------------------------------------------
2 tests, 1 passed, 1 failed
```
@@ Voici un échec que j'ai préparé. On va l'étudier du début à la fin.
@@[5-7] Le message dit deux choses. Should have been, le texte aurait dû être quatre-vingt-dix-neuf euros quatre-vingt-dix. But it was, mais il était quatre-vingt-dix-neuf euros quatre-vingts. Dix centimes d'écart.
@@[9] L'autre test passe. Cette information compte. Le site répond, le navigateur s'ouvre, l'installation est bonne. Si les deux avaient échoué, j'aurais d'abord soupçonné l'environnement.
@@ Avant de toucher au code, pose-toi la question. Qui a tort, le site ou le test ? Pour l'instant, on ne sait pas.

=== image | Le rapport devient rouge
captures/rapport-rouge.png
Un seul échec, et toute la page change de couleur
@@ Le rapport ne laisse aucun doute, le fond est rouge.
@@[2,26,84,27] En haut, le résumé, un test en échec, avec la durée et un lien vers le journal.
@@[2,65,84,32] En bas, les barres montrent la moitié en vert, la moitié en rouge. Clique sur le nom de la suite, et tu arrives directement dans le journal, à l'endroit de l'échec. C'est là que l'enquête commence.

=== image | Le journal ouvre l'étape en échec
captures/journal-echec.png
log.html : les étapes en échec sont déjà dépliées
@@ Dans le journal, tu n'as presque rien à faire. Robot a déjà déplié le chemin qui mène à l'erreur.
@@[6,15,70,5] Le message est répété en haut du test.
@@[7,19,86,19] Les étapes vertes, juste avant, racontent le contexte. La page a été ouverte, deux claviers ont été ajoutés, le panier est affiché. Tout s'est bien passé.
@@[7,38,86,12] Et voici l'étape rouge, le total doit être. Juste en dessous, le mot-clé technique qui a échoué. Du métier vers la technique, le problème est localisé en trois secondes.

=== image | La capture tranche
captures/capture-auto.png
La page, au moment exact de l'échec
@@ La capture prise automatiquement va nous départager.
@@[16,44,69,20] Deux claviers. Un clavier coûte quarante-neuf euros quatre-vingt-dix. Deux fois ce prix, cela fait quatre-vingt-dix-neuf euros quatre-vingts.
@@[15,67,12,9] Et la page affiche exactement cela. Le site a raison, le test a tort. J'avais écrit une mauvaise valeur attendue. On corrige le test, on relance, et on vérifie qu'il passe.

=== schema | Qui a tort ?
```mermaid
flowchart TD
  A(["La page respecte la règle ?"]) -->|non| B["Défaut : ouvrir une anomalie"]
  A -->|oui| C(["L'attendu est juste ?"])
  C -->|non| D["Corriger le test"]
  C -->|oui| E["Attente, donnée ou environnement"]
```
@@ Tous les échecs se rangent dans ce petit schéma.
@@[A,B] Première question, la page respecte-t-elle la règle métier ? Si non, bravo, ton test a trouvé un défaut. Ouvre une anomalie, avec le message et la capture.
@@[C,D] Si la page est juste, regarde la valeur attendue. Si elle est fausse, corrige le test, comme ici.
@@[E] Et si les deux sont justes, le problème est ailleurs. Une attente oubliée, une donnée modifiée par un autre test, une machine différente.
@@ Un avertissement. Changer la valeur attendue fait toujours passer le test. Ne le fais que si la règle métier te donne raison. Sinon, tu viens d'effacer un défaut.

=== points | Ma méthode en cinq étapes
- Lire le premier message, en haut de la console
- Trouver l'étape rouge dans le journal
- Regarder la capture d'écran
- Remonter aux étapes juste avant
- Seulement ensuite, ouvrir le code
@@ Voici l'ordre que je te demande de suivre, toujours le même.
@@ Le premier message d'abord. Les suivants sont souvent des conséquences.
@@ Ensuite le journal, pour savoir à quelle étape on se trouve.
@@ La capture, pour voir ce que voyait le navigateur.
@@ Puis les étapes précédentes. Une page vide au moment du contrôle, c'est peut-être un ajout au panier qui n'a rien ajouté.
@@ Et le code en dernier. Beaucoup de débutants commencent par là. Ils changent trois lignes au hasard, et ils ajoutent un deuxième problème au premier.

=== image | Aller plus loin : le niveau TRACE
captures/journal-trace.png
Le même échec, avec tous les échanges techniques
@@ Parfois, le journal ordinaire ne suffit pas. On relance alors ce seul test, avec l'option log level et la valeur trace.
@@[84,5,16,6] Une liste apparaît en haut à droite, pour choisir le niveau de détail.
@@[8,80,86,8] On voit désormais tous les échanges avec le navigateur. Ici, la réponse brute contient quatre-vingt-dix-neuf euros quatre-vingts. Aucun doute possible, c'est bien ce que la page a renvoyé.
@@ Attention, à ce niveau, les valeurs des arguments sont écrites, mots de passe compris. N'envoie jamais un tel journal sans l'avoir relu.

=== points | Des aides pendant la recherche
- Log To Console : voir une valeur tout de suite
- Capture Page Screenshot : photographier une étape
- Navigateur visible : regarder la page agir
- Option --test : isoler un seul test
@@ Quand la cause résiste, ajoute des indices. Voici mes préférés.
@@ Écrire une valeur dans la console, au milieu du test. C'est rapide, et cela répond à la question, est-ce que ma variable contient ce que je crois ?
@@ Prendre une photo de la page à une étape choisie, sans attendre l'échec.
@@ Lancer le navigateur avec sa fenêtre, en changeant la variable navigateur. On voit parfois un menu recouvrir un bouton, et tout s'explique.
@@ Et travailler sur un seul test à la fois. Quand tu as trouvé, retire toutes ces aides. Elles n'ont rien à faire dans le code que tu partages.

=== terminal | Vérifier sans exécuter
```console
PS> .venv\Scripts\python -m robot --dryrun exemples\05_pannes.robot
==============================================================================
Argument Oublié                                                       | FAIL |
Keyword '05_prix.Calculer Le Prix' expected 1 to 2 arguments, got 0.
------------------------------------------------------------------------------
Remise Impossible                                                     | PASS |
------------------------------------------------------------------------------
Phrase Inconnue                                                       | FAIL |
No keyword with name 'le client Sara achète beaucoup de licornes' found.
------------------------------------------------------------------------------
3 tests, 1 passed, 2 failed
```
@@ Un outil trop peu utilisé, l'option dry run, l'exécution à blanc. Robot lit tout, contrôle les noms et les arguments, mais n'exécute rien.
@@[3-4,8-9] Sur notre fichier de pannes, il trouve l'argument oublié et la phrase inconnue, sans navigateur et sans serveur.
@@[6] En revanche, la remise impossible est verte. Normal, il faut exécuter le calcul pour voir le problème. Un dry run entièrement vert ne prouve donc rien sur l'application. Il prouve seulement que tes fichiers sont bien écrits. C'est déjà beaucoup, en quelques secondes.

=== definition | L'ennemi de la confiance
Test instable (flaky)
Test qui passe ou qui échoue sans que le code ait changé.
Exemple : un test sans attente, vert sur une machine lente, rouge sur une machine rapide.
@@ Parlons du problème le plus usant du métier, le test instable, flaky en anglais. Il est vert le matin, rouge l'après-midi, et vert le soir.
@@ Son vrai danger est humain. L'équipe s'habitue. Quand le rouge apparaît, quelqu'un dit, relance, c'est encore lui. Et le jour où le défaut est réel, on relance aussi.

=== tableau | Reconnaître la cause
| Signe | Cause probable | Remède |
|---|---|---|
| échoue surtout sur machine chargée | attente absente | attendre un état |
| échoue seul, passe avec les autres | tests liés | préparer chaque test |
| échoue en parallèle | données partagées | une donnée par test |
| échoue certains jours | date ou hasard | fixer la valeur |
@@ Un test instable n'est pas magique. Il a une cause, et son comportement te met sur la piste.
@@[1] S'il échoue quand la machine travaille beaucoup, cherche une attente oubliée ou une pause fixe.
@@[2] S'il échoue tout seul et passe avec les autres, il dépend d'un test précédent. Lance la suite dans un ordre aléatoire, et tu le verras tout de suite.
@@[3] S'il échoue seulement en parallèle, deux tests utilisent la même donnée au même moment.
@@[4] Et s'il échoue certains jours, regarde les dates. Un test qui compare avec aujourd'hui peut échouer pendant une heure chaque nuit, à cause du fuseau horaire.

=== terminal | Relancer les seuls échecs
```console
PS> robot -d resultats demos\demo_hasard.robot
Réussit Au Deuxième Passage                                           | FAIL |
Premier passage : échec voulu.
Réussit Toujours                                                      | PASS |
2 tests, 1 passed, 1 failed

PS> robot -d resultats --rerunfailed resultats\output.xml `
>>   --output relance.xml --log relance.html demos\demo_hasard.robot
Réussit Au Deuxième Passage                                           | PASS |
1 test, 1 passed, 0 failed

PS> rebot -d resultats --merge resultats\output.xml resultats\relance.xml
```
@@ Robot sait relancer seulement les tests en échec. Pour la place, j'écris ici robot tout court, à la place du chemin complet.
@@[1-5] Premier passage, un test échoue. Je l'ai fabriqué pour cela.
@@[7-10] Deuxième commande, rerun failed. Robot lit le premier résultat, et ne rejoue que le test rouge. On écrit dans d'autres fichiers, pour ne pas effacer la première preuve.
@@[12] Troisième commande, rebot, avec un e. Il n'exécute aucun test. Il fusionne les deux résultats dans un seul rapport.

=== schema | Une relance honnête
```mermaid
flowchart LR
  A["Exécution 1"] --> B(["Des échecs ?"])
  B -->|non| F["Rapport"]
  B -->|oui| C["Relance des échecs"]
  C --> D["Fusion"]
  D --> F
  D --> E["Liste des instables"]
```
@@[A,B,F] Voici le circuit complet. Si la première exécution est verte, le rapport part directement.
@@[C,D] S'il y a des échecs, on relance seulement ceux-là, puis on fusionne.
@@[E] Et surtout, on remplit la liste des tests instables. Beaucoup d'équipes oublient cette dernière flèche, et c'est pourtant la plus importante.

=== image | La fusion garde la mémoire
captures/journal-fusion.png
Nouveau statut, ancien statut, ancien message
@@ Et regarde ce que fait la fusion.
@@[22,51,75,20] Le nouveau statut est vert. Mais l'ancien statut et l'ancien message sont toujours là. L'échec n'est pas effacé, il est documenté.
@@ C'est la bonne attitude. Relancer donne une information, pas une solution. Chaque test sauvé par une relance va dans une liste, avec une personne responsable et une date. Sinon, tu caches la poussière sous le tapis.

=== code | Un listener pour repérer les tests lents
```python
class Chronometre(ListenerV3):
    def __init__(self, seuil: float = 2.0):
        self.seuil = float(seuil)
        self.lents = []

    def end_test(self, data, result):
        duree = result.elapsed_time.total_seconds()
        if duree > self.seuil:
            self.lents.append(f"{result.name} : {duree:.1f} s")
            result.tags.add("lent")

    def close(self):
        for ligne in self.lents:
            print("LENT", ligne)
```
@@ Pour finir, un outil avancé, le listener, celui qui écoute. C'est une classe Python que Robot prévient à chaque événement.
@@[6-10] Ici, à la fin de chaque test, on mesure la durée. Si elle dépasse un seuil, on garde le nom, et on ajoute même un tag dans le rapport.
@@[12-14] À la fermeture, on affiche la liste. Sur ma machine, avec un seuil de huit dixièmes de seconde, il a signalé le test Panier Vidé.
@@ Utilise un listener pour mesurer ou pour publier des résultats. Jamais pour décider si un test est bon, car cette règle serait cachée de tous.

=== exercice | Trois diagnostics rapides
- Cas 1 : « Element with locator ... total not found »
- Cas 2 : « Variable '${reponse}' not found », alors que l'appel a réussi dans un autre mot-clé
- Cas 3 : les 23 tests échouent en deux secondes
- Pour chacun, donne ton premier contrôle
@@ Trois messages, trois situations. Je ne te demande pas la solution complète, seulement la première chose que tu regardes. C'est ce choix qui fait gagner du temps.
@@ Mets la vidéo en pause, et réponds avant d'écouter la suite.

=== points | La correction
- Cas 1 : la capture d'écran
- Cas 2 : la portée, donc le RETURN du mot-clé
- Cas 3 : l'environnement, pas les tests
@@ Pour le premier, la capture. Le panier est peut-être vide, ou on est sur une autre page, ou le sélecteur a changé. L'image fait le tri immédiatement. Augmenter l'attente sans regarder serait une erreur.
@@ Pour le deuxième, la variable est restée enfermée dans l'autre mot-clé. Il doit la renvoyer.
@@ Pour le troisième, vingt-trois tests ne deviennent pas mauvais en même temps. Le site est arrêté, l'adresse est fausse, ou le programme robot est introuvable.

=== quiz | Le vert après relance
Un test échoue, tu le relances, il passe. Le rapport final est vert. Que fais-tu ?
A. Rien, il est vert
B. Je le note et je cherche la cause
C. Je supprime le test
Réponse : B
@@ Question. Un test échoue, tu le relances, il passe, et le rapport final est vert. Que fais-tu ? Réponse A, rien, il est vert. Réponse B, je le note et je cherche la cause. Réponse C, je supprime le test.
@@ Pense à ce que ce test essaie peut-être de te dire.
@@ C'est la réponse B. Un résultat qui change tout seul est une information. Il peut révéler une attente oubliée, mais aussi un vrai défaut du site, qui ne touche que certains clients. Ne rien faire, c'est ignorer l'alarme. Et supprimer le test, c'est l'arracher du mur.

=== points | À retenir
- Message, étape, capture, contexte, puis code
- Qui a tort : la page, le test, ou l'environnement ?
- Un test instable a toujours une cause
- Prochain module : tout automatiser
@@ On résume.
@@ Suis toujours le même ordre, et n'ouvre le code qu'à la fin.
@@ Demande-toi qui a tort avant de corriger quoi que ce soit.
@@ Ne laisse aucun test instable sans nom ni responsable.
@@ Dans le dernier module, on trie les tests avec des tags, on les lance en parallèle, et on confie tout cela à une machine. À tout de suite.
