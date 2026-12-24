# Cours Robot Framework

**Auteur : Idriss Kriouile, Tech Lead Automation et QA chez ALTEN, ingénieur QA senior.**
Il a utilisé Robot Framework sur l'ERP de Sylob, puis avec Python sur la plateforme de paiement PowerCARD chez HPS.

Un cours vidéo en français, en 12 modules, pour passer du premier mot-clé à une suite de tests web et API lancée en intégration continue. On part de zéro.


[![Couverture du cours](support/couverture.jpg)](https://salistar.com/formation/robot)

- **Suivre le cours en ligne** : https://salistar.com/formation/robot
- **Support écrit** : [PDF, 19 pages](support/cours-robot.pdf)
- **Travaux pratiques et corrigés** : [archive ZIP](support/tp-robot.zip) ou dossier [tp](tp)
- **Vidéos** : 12 modules, 2 h 01 au total, dans la [publication « videos »](../../releases/tag/videos), sous-titres dans [sous-titres](sous-titres)

## Programme

| N° | Module | Objectif |
|---|---|---|
| 1 | [Principes et mots-clés](modules/01-principes-et-mots-cles.md) | Comprendre ce que fait Robot Framework, ce qu'est un mot-clé, et quand choisir cet outil. |
| 2 | [Installer Robot Framework](modules/02-installation.md) | Installer un environnement propre et isolé, démarrer le site d'entraînement et réparer les pannes courantes. |
| 3 | [Ton premier test](modules/03-premier-test.md) | Écrire un premier test, le lancer, le voir échouer pour de bonnes raisons, puis ouvrir un vrai navigateur. |
| 4 | [Syntaxe, variables et types](modules/04-syntaxe-et-variables.md) | Utiliser les variables, comprendre pourquoi cinq n'est pas toujours cinq, et choisir la bonne portée. |
| 5 | [Tes mots-clés et tes ressources](modules/05-mots-cles-et-ressources.md) | Écrire des mots-clés clairs, leur passer des valeurs, et les partager entre plusieurs fichiers. |
| 6 | [Tester une page web](modules/06-tests-web.md) | Trouver les bons éléments, attendre au bon moment, et tester la connexion et le panier dans un vrai navigateur. |
| 7 | [Tester une API](modules/07-tests-api.md) | Appeler un service sans navigateur, vérifier le code, le contenu et l'effet, puis simuler une panne du serveur. |
| 8 | [Un test, beaucoup de données](modules/08-tests-pilotes-par-les-donnees.md) | Séparer le scénario et les valeurs, choisir les bonnes valeurs, et lire les cas dans un fichier. |
| 9 | [Écrire une bibliothèque Python](modules/09-bibliotheque-python.md) | Transformer une fonction Python en mot-clé, convertir les types, produire des erreurs claires et tester sa bibliothèque. |
| 10 | [Conditions, boucles et erreurs](modules/10-controle-et-erreurs.md) | Utiliser IF, FOR, WHILE et TRY à bon escient, et garantir le nettoyage même après un échec. |
| 11 | [Rapports et débogage](modules/11-rapports-et-debogage.md) | Lire un échec dans le bon ordre, trouver la vraie cause, et traiter les tests instables sans se mentir. |
| 12 | [Tags, exécution parallèle et CI](modules/12-tags-parallele-et-ci.md) | Choisir les tests avec des tags, diviser le temps d'attente, et lancer le tout à chaque changement de code. |

## Comment suivre le cours

1. Regarde les modules 1 à 5, puis fais le TP 1.
2. Regarde les modules 6 à 9, puis fais le TP 2.
3. Regarde les modules 10 à 12, puis fais le TP 3.
4. Garde `cours.md` sous la main : c'est le résumé écrit, avec un exercice corrigé par module.

Quand une vidéo propose un exercice, mets-la en pause et cherche avant d'écouter la correction.

## Travaux pratiques

| TP | Contenu |
|---|---|
| [TP 1](tp/tp-1-installer-et-premier-test.md) | installation, premier test, premiers mots-clés |
| [TP 2](tp/tp-2-tester-la-boutique.md) | pages web, données, API, panne simulée, 12 exercices corrigés |
| [TP 3](tp/tp-3-diagnostiquer-et-automatiser.md) | échecs, tests instables, parallèle, intégration continue |

Il faut Windows, Python 3.11, Node.js 20 ou plus et Chrome. Le site à tester est fourni et tourne sur ton PC.

## Structure des dossiers

```text
modules/             les 12 modules : diapos et narration
captures/            les captures d'écran utilisées dans les vidéos
tp/                  les 3 TP pas à pas, solutions comprises
tp/projet/depart/    le projet à copier au début du TP 1
tp/projet/solution/  le projet terminé, avec exercices, demos et exemples
cours.md             le support écrit
lexique.txt          la prononciation des mots anglais pour la voix de synthèse
infos.json           la fiche du cours
```

## Ce qui a été vérifié

Les tests, les exercices et les commandes Robot Framework des TP ont été exécutés sous Windows avec Python 3.11 et Robot Framework 7.5.1, toujours avec un navigateur sans fenêtre. Le fichier GitHub Actions et l'exemple GitLab CI sont des modèles : ils n'ont pas été exécutés sur ces plateformes.

Les fichiers des dossiers `demos` et les fichiers `*_pannes*` du dossier `exemples` échouent exprès, pour apprendre à lire les messages.

## Crédits

Cours conçu par Idriss Kriouile, Ingénieur QA Senior, Test Automation et Qualité en CI/CD, aujourd'hui Tech Lead Automation & QA chez ALTEN. Textes préparés avec l'aide d'outils d'IA. Narration en voix de synthèse Kokoro, entraînée sur la voix française SIWIS (CC BY 4.0). Sous-titres synchronisés avec Whisper.
