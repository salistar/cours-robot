# 2. Installer Robot Framework
> Installer un environnement propre et isolé, démarrer le site d'entraînement et réparer les pannes courantes.

=== titre | Installer Robot Framework
Un environnement propre, et les pannes expliquées
@@ Ici Idriss Kriouile, Tech Lead Automation et QA. Dans ce module, on installe tout ce qu'il faut pour travailler, sous Windows, avec PowerShell. Tu vas voir chaque commande, et surtout ce qu'elle doit répondre. Et quand elle répond autre chose, on apprendra à lire le message.

=== points | Le plan du module
- Vérifier Python, Node et Chrome
- Créer un environnement isolé
- Installer les paquets aux bonnes versions
- Démarrer le site d'entraînement
- Réparer trois pannes réelles
@@ On va avancer en cinq étapes. Prends le temps de faire chacune avant de passer à la suivante.
@@ D'abord, on contrôle ce qui est déjà sur ta machine. Beaucoup de problèmes d'installation viennent d'un prérequis oublié.
@@ Ensuite, on crée un dossier Python réservé à ce projet. Il ne touchera à rien d'autre sur ton ordinateur.
@@ Puis on installe Robot Framework et ses bibliothèques, avec des versions fixées à l'avance.
@@ On démarre la petite boutique que nos tests vont visiter.
@@ Et on termine par le plus utile, trois pannes que j'ai provoquées exprès, avec leur vrai message et leur solution.

=== schema | Qui parle à qui ?
```mermaid
flowchart LR
  A["Tes fichiers"] --> B["Robot Framework"]
  B --> C["SeleniumLibrary"]
  B --> D["RequestsLibrary"]
  C --> E["ChromeDriver"]
  E --> F["Chrome"]
  F --> G["Boutique TP"]
  D --> G
```
@@[A,B] Avant de taper une commande, regarde l'ensemble. Tes fichiers de tests sont lus par Robot Framework, qui tourne dans Python.
@@[C,E,F] Pour piloter un navigateur, Robot passe par SeleniumLibrary. Elle parle à un petit programme, ChromeDriver, qui transmet les ordres à Chrome. Tu n'as pas à télécharger ce programme toi-même, Selenium s'en occupe au premier test.
@@[D,G] Pour appeler l'API, Robot passe par RequestsLibrary, sans aucun navigateur. Et les deux chemins arrivent au même endroit, la boutique, un petit serveur écrit avec Node.

=== tableau | Les versions du cours
| Élément | Version | Rôle |
|---|---|---|
| Python | 3.11.9 | exécute Robot Framework |
| Robot Framework | 7.5.1 | lit et lance les tests |
| SeleniumLibrary | 6.9.0 | pilote le navigateur |
| RequestsLibrary | 0.9.7 | appelle les API |
| Pabot | 5.3.0 | lance en parallèle |
| Robocop | 9.5.1 | contrôle le style |
| Node.js | 24.19.0 | fait tourner le site |
@@ Voici les versions exactes utilisées pour préparer ce cours. Tous les exemples ont été exécutés avec elles.
@@[1] Python en version trois point onze. Une version plus récente peut marcher, mais je ne l'ai pas vérifiée pour ce projet, donc commence avec celle-ci.
@@[2,3,4] Robot Framework en version sept point cinq, et ses deux bibliothèques, une pour le web, une pour les API.
@@[5,6] Pabot servira à lancer les tests en parallèle, et Robocop à contrôler le style de nos fichiers. On les installe maintenant, on les utilisera plus tard.
@@[7] Et Node, uniquement pour faire tourner le site. Une version vingt ou plus récente suffit. Il te faut aussi Google Chrome, dans sa version normale.

=== terminal | Vérifier les prérequis
```console
PS> py -0
 -V:3.14 *        Python 3.14.7
 -V:3.11          Python 3.11 (64-bit)

PS> py -3.11 --version
Python 3.11.9

PS> node --version
v24.19.0
```
@@ Ouvre PowerShell. Tu n'as pas besoin des droits d'administrateur.
@@[1-3] La première commande liste les versions de Python installées. L'étoile marque celle qui est utilisée par défaut. Ici, c'est la trois point quatorze. C'est un piège classique, car si on ne précise rien, on installe tout dans la mauvaise version.
@@[5-6] C'est pour cela que je demande explicitement la trois point onze. Elle répond, donc elle est bien là. Si elle manque, installe-la depuis le site officiel de Python, puis ferme et rouvre PowerShell.
@@[8-9] Même contrôle pour Node. Un numéro s'affiche, tout va bien. Si la commande est inconnue, installe la version recommandée, puis rouvre la fenêtre.

=== definition | L'environnement virtuel
Environnement virtuel
Dossier qui contient un Python léger et ses propres paquets, réservé à un seul projet.
Exemple : le dossier .venv ; le supprimer suffit pour tout désinstaller.
@@ Avant d'installer, un mot sur l'environnement virtuel. C'est un dossier, dans ton projet, qui contient son propre Python et ses propres paquets.
@@ Pourquoi s'embêter ? Imagine deux projets. L'un veut Robot Framework en version six, l'autre en version sept. Sans isolation, le second casse le premier. Avec un environnement par projet, ils s'ignorent. Et pour tout désinstaller, tu supprimes un dossier, c'est fini.

=== terminal | Créer l'environnement et installer
```console
PS> Set-Location C:\tp-qa\tp-robot
PS> py -3.11 -m venv .venv
PS> Get-Content requirements.txt
robotframework==7.5.1
robotframework-seleniumlibrary==6.9.0
robotframework-requests==0.9.7
robotframework-pabot==5.3.0
robotframework-robocop==9.5.1
PS> .venv\Scripts\python -m pip install -r requirements.txt
Collecting robotframework==7.5.1 (from -r requirements.txt (line 1))
  Downloading robotframework-7.5.1-py3-none-any.whl.metadata (7.7 kB)
...
Successfully installed [...] robotframework-7.5.1 robotframework-pabot-5.3.0
robotframework-requests-0.9.7 robotframework-robocop-9.5.1
robotframework-seleniumlibrary-6.9.0 selenium-4.55.0 [...]
```
@@[1-2] Place-toi dans le dossier du projet, puis crée l'environnement. La deuxième commande n'affiche rien, et c'est normal. Elle prend quelques secondes et elle rend la main.
@@[3-8] Le fichier requirements point t x t donne la liste des paquets, avec leur version exacte après deux signes égal. C'est grâce à lui que ton collègue et la machine d'intégration continue auront exactement la même installation que toi.
@@[9] On installe avec le Python du dossier virtuel. Regarde bien le début de la ligne, point venv, Scripts, python. Tout au long du cours, c'est ce Python là qu'on appelle.
@@[10-15] La sortie est longue, je l'ai raccourcie. Ce qui compte, c'est la dernière ligne, Successfully installed. Tu y trouveras nos cinq paquets, et d'autres que tu n'as pas demandés, comme Selenium. Ce sont des dépendances, pip les ajoute tout seul.

=== terminal | Vérifier l'installation
```console
PS> .venv\Scripts\python -m robot --version
Robot Framework 7.5.1 (Python 3.11.9 on win32)

PS> .venv\Scripts\python -m pip check
No broken requirements found.

PS> .venv\Scripts\python -m robot.libdoc SeleniumLibrary version
6.9.0
```
@@ On ne croit jamais une installation sur parole, on la vérifie. Trois commandes suffisent.
@@[1-2] La première demande sa version à Robot. La réponse contient deux informations, la version de Robot et celle du Python utilisé. Les deux doivent correspondre au tableau.
@@[4-5] La deuxième contrôle que les paquets sont compatibles entre eux. La phrase dit qu'aucune dépendance n'est cassée.
@@[7-8] La troisième est la plus intéressante. Elle demande à Robot de charger SeleniumLibrary et de donner sa version. Voir un paquet dans une liste, c'est bien. Réussir à le charger, c'est une vraie preuve.

=== terminal | Démarrer le site d'entraînement
```console
PS> node site\server.mjs
Boutique TP : http://localhost:4300
```
@@ Ouvre une deuxième fenêtre PowerShell, dans le même dossier, et lance le site. Il affiche son adresse, sur le port quatre mille trois cents.
@@ La commande ne rend pas la main. Ce n'est pas un blocage, c'est un serveur, il attend des visiteurs. Laisse cette fenêtre ouverte pendant tout le travail. Pour arrêter le site, tu feras Contrôle C. Et si tes tests échouent tous d'un coup, la première question sera toujours, est-ce que cette fenêtre est encore ouverte ?

=== image | Voici la page de connexion
captures/site-connexion.png
La première page de la boutique, vue dans un navigateur
@@ Ouvre l'adresse dans ton navigateur, et tu dois voir cette page.
@@[7,35,31,39] Deux champs et un bouton. Ce sont eux que nos tests vont remplir et cliquer.
@@[7,91,42,7] Un compte d'essai est écrit en bas. Il est fictif et ne sert qu'ici. Dans un vrai projet, un mot de passe ne s'affiche jamais, et on ne l'écrit jamais dans le code.

=== code | Le contenu du projet
```text
tp-robot/
  site/server.mjs        la boutique à tester
  tests/                 les tests
  resources/             les mots-clés partagés
  libraries/             les mots-clés écrits en Python
  donnees/               les fichiers de données, au format CSV
  requirements.txt       les paquets et leurs versions
  pyproject.toml         les réglages du contrôle de style
  .venv/                 l'environnement, jamais dans Git
```
@@ Profitons-en pour visiter le projet. Tu retrouveras cette organisation dans beaucoup d'équipes.
@@[3-5] Les trois dossiers importants suivent les couches du premier module. Les tests d'un côté, les mots-clés partagés dans resources, et le code Python dans libraries.
@@[2,6] Le site et les données ont chacun leur dossier. Un testeur peut ajouter un cas dans un fichier de données sans ouvrir un seul test.
@@[9] Et le dossier point venv reste sur ta machine. On ne l'envoie jamais dans Git, car il est lourd et il se reconstruit avec une seule commande.

=== points | Ton éditeur : VS Code et RobotCode
- L'extension RobotCode ajoute couleurs et complétion
- Elle souligne un mot-clé inconnu avant l'exécution
- Il faut lui indiquer le Python du dossier .venv
@@ Tu peux écrire tes tests dans n'importe quel éditeur de texte. Je te conseille VS Code, gratuit, avec l'extension RobotCode.
@@ Elle colore les sections et complète les noms de mots-clés pendant que tu tapes.
@@ Elle souligne aussi les erreurs avant même de lancer le test, par exemple un mot-clé mal orthographié.
@@ Un seul réglage est nécessaire. Dans la palette de commandes, choisis l'interpréteur Python du dossier point venv. Sinon, l'éditeur soulignera tout en rouge, alors que tes tests sont justes.

=== terminal | Panne 1 : le mauvais Python
```console
PS> py -3.11 -m robot --version
C:\Users\<toi>\AppData\Local\Programs\Python\Python311\python.exe:
No module named robot
```
@@ Passons aux pannes. Voici la plus fréquente. Tu viens d'installer Robot, et on te répond qu'aucun module nommé robot n'existe. On a envie de tout réinstaller.
@@[2] Ne réinstalle rien, et lis le chemin au début du message. C'est le Python général de Windows qui répond, pas celui de ton dossier point venv. Robot est bien installé, mais dans une autre maison.
@@[1] La solution, c'est de commencer la commande par point venv, Scripts, python. Un seul réflexe, et cette panne disparaît pour toujours.

=== terminal | Panne 2 : activation refusée
```console
PS> .venv\Scripts\Activate.ps1
.venv\Scripts\Activate.ps1 : Impossible de charger le fichier
R:\tp-robot\.venv\Scripts\Activate.ps1, car l'exécution de scripts
est désactivée sur ce système.
    + CategoryInfo          : Erreur de sécurité : (:) []
    + FullyQualifiedErrorId : UnauthorizedAccess
```
@@ Beaucoup de tutoriels demandent d'activer l'environnement. Sur un Windows normal, voici ce qui arrive. PowerShell refuse, car l'exécution de scripts est désactivée.
@@ Sur Internet, on te conseillera de baisser la sécurité de Windows. Ce n'est pas nécessaire. L'activation est un simple confort, elle évite de taper le chemin complet. Si tu appelles directement le Python du dossier virtuel, comme dans ce cours, tu n'as jamais besoin d'activer quoi que ce soit.

=== terminal | Panne 3 : le port est occupé
```console
PS> node site\server.mjs
Error: listen EADDRINUSE: address already in use 127.0.0.1:4300
  code: 'EADDRINUSE',
  port: 4300

PS> $env:PORT = "4305"; node site\server.mjs
Boutique TP : http://localhost:4305

PS> $env:BOUTIQUE_URL = "http://localhost:4305"
```
@@[1-4] Troisième panne, le site refuse de démarrer. Le message dit que l'adresse est déjà utilisée. Le plus souvent, le site tourne déjà dans une autre fenêtre. Garde celle-là, et tout va bien.
@@[6-7] Si c'est un autre programme qui occupe le port, choisis un autre numéro avec la variable PORT, pour cette fenêtre seulement.
@@[9] Mais attention, tes tests, eux, cherchent toujours l'ancienne adresse. Dans la fenêtre des tests, donne-leur la nouvelle avec la variable BOUTIQUE URL. Oublier cette ligne, c'est voir tous les tests web échouer sur un refus de connexion.

=== schema | Diagnostiquer dans l'ordre
```mermaid
flowchart TD
  A(["Robot donne sa version ?"]) -->|non| B["Mauvais Python"]
  A -->|oui| C(["Un test simple passe ?"])
  C -->|non| D["Fichier ou paquets"]
  C -->|oui| E(["Le site répond ?"])
  E -->|non| F["Site arrêté ou port"]
  E -->|oui| G["Lire le journal du test"]
```
@@ Un collègue t'appelle et dit, mon test ne marche pas. Ne regarde pas son test tout de suite. Va du plus simple au plus précis.
@@[A,B] Première question, est-ce que Robot donne sa version ? Si non, c'est un problème de Python, et le test n'y est pour rien.
@@[C,D] Deuxième question, est-ce qu'un test sans navigateur passe ? Si non, regarde les paquets ou l'écriture du fichier.
@@[E,F] Troisième question, est-ce que le site répond ? Une fenêtre fermée ou un mauvais port, et tout s'arrête là.
@@[G] Seulement après ces trois contrôles, on ouvre le journal du test. Chaque étape élimine une cause, et tu évites une heure de recherche au mauvais endroit.

=== quiz | Où est le problème ?
La commande py -3.11 -m robot répond « No module named robot », juste après une installation réussie. Que fais-tu ?
A. Réinstaller tous les paquets
B. Désinstaller Python 3.14
C. Appeler le Python du dossier .venv
Réponse : C
@@ Question. Après une installation réussie, la commande répond qu'aucun module robot n'existe. Que fais-tu ? Réponse A, réinstaller tous les paquets. Réponse B, désinstaller l'autre version de Python. Réponse C, appeler le Python du dossier virtuel.
@@ Pense à la première panne du module, et prends quelques secondes.
@@ C'est la réponse C. Les paquets sont dans le dossier virtuel, il faut donc appeler son Python. Réinstaller ne changerait rien, tu recommencerais avec le même oubli. Et l'autre version de Python ne gêne personne, elle peut rester.

=== exercice | À toi de jouer
- Installe l'environnement en suivant le TP 1
- Vérifie la version de Robot et la compatibilité des paquets
- Démarre le site, puis démarre-le une deuxième fois
- Note le message, et explique-le avec tes mots
@@ C'est ton tour. Suis le premier TP fourni avec le cours, il reprend chaque commande avec son explication. Ensuite, provoque toi-même la panne du port occupé. Une panne qu'on a déjà créée ne fait plus jamais peur.
@@ Mets la vidéo en pause, fais l'installation complète, et reviens quand Robot t'a donné sa version.

=== points | À retenir
- Un projet, un environnement virtuel, des versions fixées
- Toujours appeler le Python du dossier .venv
- Une installation se vérifie par une commande
- Prochain module : ton premier test
@@ Récapitulons. Chaque projet a son environnement, et le fichier requirements fixe les versions pour toute l'équipe.
@@ On appelle toujours le Python du dossier virtuel. C'est la réponse à la panne la plus courante.
@@ On vérifie chaque étape avec une commande qui répond quelque chose de précis.
@@ Dans le prochain module, on écrit un premier test, on le voit passer, et surtout, on apprend à le voir échouer. À tout de suite.
