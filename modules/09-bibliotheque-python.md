# 9. Écrire une bibliothèque Python
> Transformer une fonction Python en mot-clé, convertir les types, produire des erreurs claires et tester sa bibliothèque.

=== titre | Écrire une bibliothèque Python
Quand le mot-clé a besoin de logique
@@ Ici Idriss Kriouile, Tech Lead Automation et QA. Robot est fait pour raconter des histoires, Python est fait pour réfléchir. Quand un calcul devient compliqué, on passe de l'un à l'autre. Et tu vas voir qu'une fonction de trois lignes suffit pour créer un mot-clé. Si tu n'as jamais écrit de Python, reste, on explique chaque ligne.

=== schema | Robot ou Python ?
```mermaid
flowchart TD
  A(["C'est une suite d'actions ?"]) -->|oui| B["Mot-clé Robot"]
  A -->|non| C(["Un calcul, un tri, un fichier ?"])
  C -->|oui| D["Fonction Python"]
  C -->|non| E(["Une bibliothèque existe ?"])
  E -->|oui| F["L'installer"]
  E -->|non| D
```
@@ Quand faut-il écrire du Python ? Voici comment je décide.
@@[A,B] Si c'est une suite d'actions, reste dans Robot. Ouvrir, remplir, cliquer, vérifier. Ton équipe entière pourra lire et corriger.
@@[C,D] S'il y a un calcul, un tri, un format de fichier, ou deux boucles l'une dans l'autre, écris une fonction Python. Elle sera plus courte, plus rapide, et tu pourras la tester seule.
@@[E,F] Et avant d'écrire quoi que ce soit, cherche. Il existe des bibliothèques pour les bases de données, les fichiers, les connexions à distance. Le meilleur code est celui que tu n'as pas à maintenir.

=== code | Deux fonctions, deux mots-clés
```python
"""Des fonctions simples deviennent des mots-clés."""


def compter_les_mots(texte: str) -> int:
    """Renvoie le nombre de mots d'un texte."""
    return len(texte.split())


def le_texte_doit_finir_par(texte: str, fin: str):
    """Échoue si le texte ne finit pas par la valeur attendue."""
    if not texte.endswith(fin):
        raise AssertionError(f"« {texte} » ne finit pas par « {fin} »")
```
@@ Voici un fichier Python complet. Il contient deux fonctions, et Robot y verra deux mots-clés.
@@[4] Une fonction commence par def, puis son nom. Les mots sont séparés par des tirets bas. Pour Robot, ces tirets deviennent des espaces. Le mot-clé s'appellera Compter Les Mots.
@@[5] Le texte entre trois guillemets est la documentation. Elle apparaîtra dans le journal.
@@[6] Le calcul tient en une ligne. On découpe le texte aux espaces, on compte les morceaux, et on renvoie le résultat.
@@[9-12] La deuxième fonction est une vérification. Si la condition n'est pas respectée, elle lève une erreur. C'est tout le secret. En Python, une erreur levée fait échouer le mot-clé, et son texte devient le message du test.

=== code | Les appeler depuis un test
```robotframework
*** Settings ***
Library             lib/texte_outils.py

*** Test Cases ***
Fonctions Simples
    ${nombre}=    Compter Les Mots    Robot appelle Python
    Should Be Equal    ${nombre}    ${3}
    Le Texte Doit Finir Par    rapport.html    .html
```
@@[2] Une seule ligne suffit pour importer le fichier. On donne son chemin, à partir du fichier de test.
@@[6] On appelle le premier mot-clé, et on récupère le résultat.
@@[7] La fonction renvoie un vrai nombre, donc on compare avec trois entre accolades. Les types traversent la frontière entre Robot et Python.
@@[8] Le deuxième mot-clé ne renvoie rien. S'il ne se plaint pas, c'est que tout va bien.

=== definition | Les étiquettes de Python
Décorateur
Marque placée au-dessus d'une fonction ou d'une classe, qui commence par une arobase et change son comportement.
Exemple : @keyword publie une méthode comme mot-clé Robot.
@@ Pour une bibliothèque plus sérieuse, on utilise une classe, donc un objet qui garde des informations entre deux appels. Et on y colle deux étiquettes, qu'on appelle des décorateurs.
@@ Library, au-dessus de la classe, et keyword, au-dessus de chaque méthode à publier. Tout ce qui n'a pas l'étiquette keyword reste privé. Tes petites fonctions internes ne polluent donc pas la liste des mots-clés.

=== code | Une bibliothèque de paiement
```python
@library(scope="TEST")
class PaiementLibrary:
    def __init__(self, plafond: Decimal = Decimal("5000")):
        self.plafond = plafond
        self.codes = []

    @keyword
    def demander_autorisation(
        self, montant: Decimal, solde: Decimal, canal: Canal = Canal.GUICHET
    ) -> str:
        """00 accord, 51 solde insuffisant, 61 plafond dépassé."""
        if montant <= 0:
            raise ValueError(f"Montant positif attendu, reçu : {montant}")
        code = "51" if montant > solde else "00"
        code = "61" if montant > self.plafond else code
        self.codes.append(code)
        logger.info(f"Canal {canal.name} : réponse {code} pour {montant} MAD")
        return code
```
@@ Voici un cas d'école, un simulateur d'autorisation de paiement. Il répond comme un petit serveur de carte bancaire, sans aucun réseau.
@@[3-5] La méthode init reçoit les réglages au moment de l'import. Ici, un plafond, avec cinq mille par défaut.
@@[8-10] Le mot-clé reçoit un montant, un solde et un canal, tous avec leur type. Decimal, parce qu'on parle d'argent.
@@[12-13] Un montant négatif n'a pas de sens, on le refuse tout de suite, et le message contient la valeur reçue.
@@[14-15] Ensuite la règle, en deux temps. Cinquante et un si le solde ne suffit pas, sinon zéro zéro, c'est un accord. Puis, si le plafond est dépassé, la réponse devient soixante et un, quoi qu'il arrive.
@@[16-18] Enfin, on garde le code en mémoire, on écrit une ligne dans le journal, et on rend le code.

=== code | Le test se lit toujours comme une histoire
```robotframework
*** Settings ***
Library             lib/PaiementLibrary.py    plafond=3000

*** Test Cases ***
Paiement Accepté
    ${code}=    Demander Autorisation    200    1000    canal=INTERNET
    Should Be Equal    ${code}    00

Solde Insuffisant
    ${code}=    Demander Autorisation    1001    1000
    Should Be Equal    ${code}    51

Plafond Dépassé
    ${code}=    Demander Autorisation    3001    9000
    Should Be Equal    ${code}    61
```
@@[2] À l'import, on règle le plafond à trois mille. Le même code peut donc servir à plusieurs banques, avec des réglages différents.
@@[5-7] Deux cents demandés, mille sur le compte, paiement accepté.
@@[9-11] Mille un demandés, mille sur le compte, refusé. Tu reconnais la valeur limite du module précédent.
@@[13-15] Trois mille un, avec un compte bien rempli, refusé pour une autre raison, le plafond. Toute la logique est en Python, et pourtant n'importe qui peut lire ces trois tests.

=== schema | La conversion des types
```mermaid
sequenceDiagram
  participant T as Test
  participant R as Robot
  participant P as Python
  T->>R: texte 1001 et INTERNET
  R->>R: lire les types déclarés
  R->>P: Decimal 1001 et Canal INTERNET
  P-->>R: texte 51
  R-->>T: le code
```
@@ Comment le texte mille un est-il devenu un nombre décimal ? C'est Robot qui a fait le travail.
@@ Avant d'appeler la fonction, il lit les types que tu as déclarés, et il convertit chaque valeur. Même le mot internet devient un élément de la liste des canaux autorisés. Un canal qui n'existe pas serait refusé avant même d'entrer dans ton code.
@@ Déclare donc toujours les types. Sans eux, ta fonction reçoit des textes. Et comparer deux textes comme si c'étaient des nombres donne des résultats faux, sans aucune erreur visible.

=== terminal | Trois échecs, trois messages utiles
```console
PS> .venv\Scripts\python -m robot -d resultats exemples\09_pannes.robot
==============================================================================
Vérification Python En Échec                                          | FAIL |
« rapport.html » ne finit pas par « .xml »
------------------------------------------------------------------------------
Montant Écrit En Lettres                                              | FAIL |
ValueError: Argument 'montant' got value 'deux cents' that cannot be
converted to decimal.
------------------------------------------------------------------------------
Montant Négatif                                                       | FAIL |
ValueError: Montant positif attendu, reçu : -5
------------------------------------------------------------------------------
3 tests, 0 passed, 3 failed
```
@@[3-4] Regarde le premier message. C'est notre propre phrase, en français, avec les deux valeurs. Pas besoin d'ouvrir le journal pour comprendre.
@@[6-8] Le deuxième vient de Robot. Il refuse de convertir deux cents, écrit en lettres, et il cite le nom de l'argument.
@@[10-11] Le troisième vient de notre contrôle. Le début, ValueError, est ajouté parce que c'est une erreur de valeur, et non une vérification ratée. Un bon message contient toujours ce que l'on voulait et ce que l'on a reçu.

=== terminal | La bibliothèque introuvable
```console
PS> .venv\Scripts\python -m robot -d resultats exemples\09_import.robot
[ ERROR ] Error in file '...\exemples\09_import.robot' on line 3:
Library 'lib\texte_outil.py' does not exist.
==============================================================================
Compter                                                               | FAIL |
No keyword with name 'Compter Les Mots' found.
------------------------------------------------------------------------------
1 test, 0 passed, 1 failed
```
@@ Une panne très fréquente, et très mal lue. L'œil va tout de suite vers le bas, aucun mot-clé avec ce nom. On vérifie l'orthographe, elle est bonne, et on perd vingt minutes.
@@[2-3] Lis plutôt la première erreur, tout en haut. La bibliothèque n'existe pas. J'ai oublié un s dans le nom du fichier.
@@[6] Le mot-clé introuvable n'est qu'une conséquence. Dans une exécution, la première erreur explique souvent toutes les autres. Commence toujours par le haut.

=== tableau | Combien de temps vit l'objet ?
| Portée | Un objet neuf pour | À utiliser pour |
|---|---|---|
| TEST | chaque test | le choix par défaut |
| SUITE | chaque fichier | une ressource partagée |
| GLOBAL | toute l'exécution | une connexion coûteuse |
@@ Notre classe garde une liste des codes. Combien de temps ? Cela dépend de sa portée, le réglage scope.
@@[1] Avec test, chaque test reçoit un objet neuf, donc une liste vide. C'est le réglage le plus sûr.
@@[2] Avec suite, tous les tests du fichier partagent le même objet.
@@[3] Avec global, il n'y a qu'un seul objet du début à la fin. Le danger, c'est qu'un test voit les restes du précédent. Un test qui passe seul, et échoue dans la suite complète, vient souvent de là.

=== code | Lire un fichier CSV en trois lignes
```python
import csv

    @keyword
    def lire_cas_csv(self, chemin: str) -> list:
        """Une ligne du fichier devient un dictionnaire."""
        with open(chemin, encoding="utf-8", newline="") as fichier:
            return list(csv.DictReader(fichier, delimiter=";"))
```
@@ Je t'avais promis le mot-clé qui lit les données du module précédent. Le voici.
@@[1] Python est livré avec un module csv. Il gère les guillemets, les séparateurs et les cases vides, tous ces détails où l'on se trompe quand on découpe le texte soi-même.
@@[6] On ouvre le fichier en précisant l'encodage, sinon les accents deviennent illisibles sur certaines machines Windows.
@@[7] Et chaque ligne devient une fiche, dont les clés sont les titres des colonnes. Robot reçoit une liste de dictionnaires, qu'il sait parcourir.

=== code | Utiliser le navigateur depuis Python
```python
from robot.libraries.BuiltIn import BuiltIn

    @keyword
    def convertir_prix(self, texte: str) -> Decimal:
        """Transforme « 119,70 € » en nombre décimal exact 119.70."""
        return Decimal(texte.replace("€", "").replace(",", ".").strip())

    def _navigateur(self):
        # Le navigateur déjà ouvert par SeleniumLibrary.
        return BuiltIn().get_library_instance("SeleniumLibrary").driver
```
@@ Deux extraits de la bibliothèque du projet, celle de la boutique.
@@[3-6] Convertir un prix affiché, avec sa virgule et son symbole, en un nombre exact. On enlève le symbole, on remplace la virgule par un point, on retire les espaces. En Robot, cela ferait quatre lignes peu lisibles.
@@[8-10] Et cette méthode récupère le navigateur ouvert par SeleniumLibrary. C'est grâce à elle que nous avons pu simuler la panne du serveur. Son nom commence par un tiret bas, et elle n'a pas l'étiquette keyword. Elle reste donc invisible pour les tests.

=== terminal | Voir ta bibliothèque avec les yeux de Robot
```console
PS> .venv\Scripts\python -m robot.libdoc libraries\BoutiqueOutils.py list
Convertir Prix
Lire Cas Csv
Rétablir Le Serveur
Simuler Une Erreur Serveur
```
@@ Avant d'écrire un test, demande à Robot ce qu'il voit dans ton fichier.
@@[2-5] Quatre fonctions étiquetées, quatre mots-clés. Notre fonction privée n'apparaît pas, tout est normal.
@@ Si un nom manque, tu as oublié une étiquette. Et si Python affiche une erreur, elle concerne ton fichier, pas ton test. Tu as séparé les deux problèmes en une seule commande.

=== terminal | Tester la bibliothèque elle-même
```console
PS> .venv\Scripts\python -m unittest discover -v -s exemples\tests_unitaires
test_autour_du_solde (test_paiement.CodesDeReponse...) ... ok
test_carte_invalide (test_paiement.CodesDeReponse...) ... ok

----------------------------------------------------------------------
Ran 2 tests in 0.000s

OK
```
@@ Ta bibliothèque est du code. Si elle se trompe, tous tes tests se trompent avec elle, et en silence. Alors, elle a ses propres tests.
@@[1] On utilise unittest, livré avec Python. Il n'y a rien à installer, et Robot n'est même pas lancé.
@@[2-3] Le premier test essaie neuf cent quatre-vingt-dix-neuf, mille, et mille un, autour du solde. Le second envoie des numéros de carte invalides et vérifie qu'ils sont refusés.
@@[6] La durée affichée est de zéro seconde, arrondie. À cette vitesse, il n'y a aucune excuse pour ne pas les lancer à chaque modification.

=== exercice | Masquer un numéro de carte
- Le mot-clé Masquer Carte reçoit un numéro, avec ou sans espaces
- Il garde les 6 premiers et les 4 derniers chiffres, et met des étoiles au milieu
- Il refuse un texte vide, des lettres, ou un numéro trop court
- Question : pourquoi ce masquage ne suffit-il pas ?
@@ À toi d'écrire. Commence par les espaces, puis les contrôles, puis le résultat. Écris d'abord les valeurs que tu vas essayer, avant la première ligne de code.
@@ Mets la vidéo en pause, et n'oublie pas la question.

=== code | La correction
```python
    @keyword
    def masquer_carte(self, numero: str) -> str:
        """Garde les 6 premiers et les 4 derniers chiffres."""
        chiffres = numero.replace(" ", "")
        if not chiffres.isdigit() or not 13 <= len(chiffres) <= 19:
            raise ValueError("Numéro de carte invalide")
        return chiffres[:6] + "*" * (len(chiffres) - 10) + chiffres[-4:]
```
@@[4] On enlève les espaces.
@@[5-6] On refuse tout ce qui n'est pas composé uniquement de chiffres, ou dont la longueur est impossible. Remarque le message. Il ne répète pas le numéro reçu, et c'est voulu.
@@[7] On assemble le début, les étoiles et la fin.
@@ Et la question ? Le masquage arrive trop tard. Le numéro complet a été donné en argument, il est donc déjà dans le journal. La seule vraie protection est de ne jamais utiliser une vraie carte dans un test.

=== quiz | Quelle est la vraie cause ?
Deux erreurs s'affichent : « Library ... does not exist », puis « No keyword with name ... found ». Que corriges-tu d'abord ?
A. Le nom du mot-clé dans le test
B. Le chemin de la bibliothèque
C. La portée de la classe
Réponse : B
@@ Question. Deux erreurs s'affichent. D'abord, la bibliothèque n'existe pas. Ensuite, aucun mot-clé avec ce nom. Que corriges-tu d'abord ? Réponse A, le nom du mot-clé. Réponse B, le chemin de la bibliothèque. Réponse C, la portée de la classe.
@@ Laquelle des deux erreurs est la cause de l'autre ? Réfléchis.
@@ C'est la réponse B. Sans la bibliothèque, aucun de ses mots-clés n'existe. Changer le nom dans le test ne servirait à rien. Et la portée décide de la durée de vie de l'objet, elle n'empêche pas de le trouver.

=== points | À retenir
- L'histoire en Robot, la logique en Python
- Des types déclarés, des messages clairs
- La bibliothèque a ses propres tests
- Prochain module : conditions, boucles et erreurs
@@ On résume.
@@ Garde l'histoire dans Robot, et confie les calculs à Python.
@@ Déclare les types, et écris des messages qui donnent les deux valeurs.
@@ Teste ta bibliothèque, car tous tes tests lui font confiance. Et garde-la petite. Une bibliothèque de deux mille lignes que toi seul comprends n'aide personne, même si elle est brillante. Range un sujet par fichier, comme nous l'avons fait pour les pages.
@@ Dans le prochain module, on revient dans Robot pour les conditions, les boucles et les erreurs prévues. Et on démasquera un test qui ment. À tout de suite.
