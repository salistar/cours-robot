# TP 2. Tester la boutique : pages, données et API

**Auteur : Idriss Kriouile, Tech Lead Automation et QA.**

- **À faire après** : modules 6 à 9 du cours, et le TP 1.
- **Résultat** : 23 tests organisés par page, des tests d'API, une panne simulée, puis 12 exercices corrigés.
- **Départ** : le dossier `C:\tp-qa\tp-robot` du TP 1. L'état final est dans `tp/projet/solution`.

Le total de 23 tests ne compte pas ton fichier `02_mots_cles.robot` du TP 1. Déplace-le hors de `tests`, ou accepte un total plus grand.

## 1. Vérifier le point de départ

```powershell
# Demander la page d'accueil du site et n'afficher que le code de réponse
(Invoke-WebRequest http://localhost:4300 -UseBasicParsing).StatusCode
```

**Résultat** : `200`. Sinon, démarre le site dans une deuxième fenêtre avec `node site\server.mjs`.

Ce que fait la boutique :

| Page ou adresse | Comportement à connaître |
|---|---|
| `/` | connexion ; un seul compte valide ; message d'erreur si refus |
| `/produits` | liste chargée après environ 400 ms ; recherche ; casque épuisé |
| `/panier` | lignes, total, bouton Vider ; gardé dans le navigateur |
| `GET /api/produits` | quatre produits au format JSON |
| `POST /api/connexion` | 200, 401 ou 400 |

## 2. Organiser par page

```mermaid
flowchart TD
  T["tests"] --> R["Une ressource par page"]
  R --> C["commun.resource"]
  C --> S["SeleniumLibrary"]
  C --> P["BoutiqueOutils.py"]
```

Les tests racontent, les ressources savent où cliquer, Python calcule. Lis `resources\commun.resource`, déjà fourni : il ouvre un seul navigateur par fichier, et `Repartir De Zéro` vide le panier avant chaque test.

```powershell
# Lister les mots-clés que Robot Framework trouve dans la bibliothèque Python
.venv\Scripts\python -m robot.libdoc libraries\BoutiqueOutils.py list
```

**Résultat** : quatre noms, `Convertir Prix`, `Lire Cas Csv`, `Rétablir Le Serveur` et `Simuler Une Erreur Serveur`. Une erreur ici vient du fichier Python, pas d'un test.

## 3. La connexion

Crée `resources\connexion.resource` :

```robotframework
*** Settings ***
Documentation       Page « Connexion » : ses sélecteurs et ses actions.
Resource            commun.resource


*** Variables ***
# Les sélecteurs sont ici et nulle part ailleurs : un seul endroit à corriger.
${CHAMP_EMAIL}          id:email
${CHAMP_MDP}            id:mdp
${BOUTON_CONNEXION}     xpath://button[normalize-space()="Se connecter"]
${ALERTE}               css:[role="alert"]


*** Keywords ***
Ouvrir La Page De Connexion
    Go To    ${URL}/
    Wait Until Element Is Visible    ${CHAMP_EMAIL}

Se Connecter
    [Documentation]    Remplit les deux champs puis clique. Un champ vide reste vide.
    [Arguments]    ${email}    ${mdp}
    Input Text    ${CHAMP_EMAIL}    ${email}
    # Input Password n'écrit pas la valeur dans le journal au niveau INFO.
    Input Password    ${CHAMP_MDP}    ${mdp}
    Click Button    ${BOUTON_CONNEXION}

La Connexion Doit Réussir
    # On attend le changement d'adresse : la réponse du serveur n'est pas immédiate.
    Wait Until Location Is    ${URL}/produits

La Connexion Doit Être Refusée
    Wait Until Element Is Visible    ${ALERTE}
    Element Text Should Be    ${ALERTE}    E-mail ou mot de passe incorrect.
    Location Should Be    ${URL}/

Le Champ Doit Être Signalé Comme Vide
    [Documentation]    Le navigateur bloque l'envoi : on lit l'état de validation du champ.
    [Arguments]    ${id}
    # valueMissing vaut vrai quand un champ obligatoire (required) est vide.
    ${vide}=    Execute Javascript
    ...    return document.getElementById("${id}").validity.valueMissing
    Should Be True    ${vide}    Le champ ${id} devrait être signalé comme vide.
    Location Should Be    ${URL}/
    Page Should Not Contain Element    ${ALERTE}
```

Crée `tests\10_connexion.robot` :

```robotframework
*** Settings ***
Documentation       Connexion : cas réussi, refus et champs vides.
Resource            ../resources/connexion.resource
Suite Setup         Ouvrir La Boutique
Suite Teardown      Fermer La Boutique
Test Setup          Repartir De Zéro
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

Champs Vides
    [Tags]    negatif
    # ${EMPTY} est la variable fournie par Robot Framework pour un texte vide.
    Se Connecter    ${EMPTY}    ${EMPTY}
    Le Champ Doit Être Signalé Comme Vide    email
    Le Champ Doit Être Signalé Comme Vide    mdp
```

```powershell
# Lancer le fichier de connexion et ranger les rapports dans resultats
.venv\Scripts\python -m robot -d resultats tests\10_connexion.robot
```

**Résultat** : `3 tests, 3 passed, 0 failed`. Deux de ces tests vérifient un refus : un refus attendu est un succès.

Ajoute maintenant un seul scénario avec plusieurs données, dans `tests\11_connexion_donnees.robot` :

```robotframework
*** Settings ***
Documentation       Un seul scénario, plusieurs jeux de données : un test par ligne.
Resource            ../resources/connexion.resource
Suite Setup         Ouvrir La Boutique
Suite Teardown      Fermer La Boutique
Test Setup          Repartir De Zéro
# Chaque ligne de Test Cases donne ses valeurs à ce mot-clé.
Test Template       La Connexion Est Refusée Avec
Test Tags           web    connexion    negatif


*** Test Cases ***                  EMAIL                       MOT DE PASSE
Mot De Passe Faux                   ${EMAIL}                    faux
Mot De Passe Sans Majuscule         ${EMAIL}                    secret123
Compte Inconnu                      inconnu@example.com         ${MOT_DE_PASSE}
Espace En Trop                      ${EMAIL}                    ${MOT_DE_PASSE}${SPACE}


*** Keywords ***
La Connexion Est Refusée Avec
    [Arguments]    ${email}    ${mdp}
    Se Connecter    ${email}    ${mdp}
    La Connexion Doit Être Refusée
```

```powershell
# Lancer les quatre jeux de données : chaque ligne compte pour un test
.venv\Scripts\python -m robot -d resultats tests\11_connexion_donnees.robot
```

**Résultat** : quatre lignes `PASS` et `4 tests, 4 passed`. Si une seule ligne échoue, son nom te dit quelle donnée regarder.

## 4. Les produits et le panier

Crée `resources\produits.resource` :

```robotframework
*** Settings ***
Documentation       Page « Produits » : recherche et ajout au panier.
Resource            commun.resource


*** Variables ***
${CHAMP_RECHERCHE}      id:q
${CARTE_PRODUIT}        css:[data-testid="produit"]
${MESSAGE}              css:[role="status"]
${COMPTEUR}             css:[data-testid="compteur"]


*** Keywords ***
Ouvrir La Page Produits
    [Documentation]    La liste arrive après environ 400 ms : on attend la première carte.
    Go To    ${URL}/produits
    Wait Until Element Is Visible    ${CARTE_PRODUIT}

Rechercher
    [Arguments]    ${texte}
    Input Text    ${CHAMP_RECHERCHE}    ${texte}

Le Nombre De Produits Doit Être
    [Arguments]    ${attendu}
    # limit = nombre exact d'éléments attendus.
    Page Should Contain Element    ${CARTE_PRODUIT}    limit=${attendu}

Le Produit Doit Être Affiché
    [Arguments]    ${nom}
    Element Should Be Visible    xpath://article[h2="${nom}"]

Ajouter Au Panier
    [Arguments]    ${nom}
    # aria-label nomme le bouton pour les lecteurs d'écran : c'est un repère stable.
    Click Button    css:button[aria-label="Ajouter ${nom}"]
    Wait Until Element Contains    ${MESSAGE}    ${nom} ajouté au panier.

Le Produit Doit Être Épuisé
    [Arguments]    ${nom}
    VAR    ${bouton}=    css:button[aria-label="Ajouter ${nom}"]
    Element Should Be Disabled    ${bouton}
    Element Text Should Be    ${bouton}    Épuisé

Le Compteur Doit Afficher
    [Arguments]    ${attendu}
    Element Text Should Be    ${COMPTEUR}    ${attendu}
```

Crée `tests\20_produits.robot` :

```robotframework
*** Settings ***
Documentation       Recherche, ajout et produit épuisé.
Resource            ../resources/produits.resource
Suite Setup         Ouvrir La Boutique
Suite Teardown      Fermer La Boutique
Test Setup          Préparer La Page Produits
Test Tags           web    produits


*** Test Cases ***
Recherche Avec Résultat
    # Une partie du nom, en minuscules : la recherche doit suffire.
    Rechercher    clav
    Le Nombre De Produits Doit Être    1
    Le Produit Doit Être Affiché    Clavier

Recherche Sans Résultat
    [Tags]    negatif
    Rechercher    imprimante
    Le Nombre De Produits Doit Être    0
    Page Should Contain    Aucun produit trouvé.

Ajout Au Panier
    [Tags]    fumee
    Ajouter Au Panier    Souris
    Le Compteur Doit Afficher    1

Produit Épuisé
    [Tags]    negatif
    # Le casque a un stock de 0 dans les données du site.
    Le Produit Doit Être Épuisé    Casque
    Le Compteur Doit Afficher    0


*** Keywords ***
Préparer La Page Produits
    Repartir De Zéro
    Ouvrir La Page Produits
```

```powershell
# Lancer les tests de la page Produits
.venv\Scripts\python -m robot -d resultats tests\20_produits.robot
```

**Résultat** : `4 tests, 4 passed`. Si le premier échoue avec « 0 produit », l'attente de la première carte manque dans `Ouvrir La Page Produits`.

Crée `resources\panier.resource` :

```robotframework
*** Settings ***
Documentation       Page « Panier » : lignes, total et vidage.
Resource            commun.resource


*** Variables ***
${LIGNE}            css:[data-testid="ligne"]
${TOTAL}            css:[data-testid="total"]
${BOUTON_VIDER}     id:vider


*** Keywords ***
Ouvrir La Page Panier
    Go To    ${URL}/panier

La Ligne Doit Être Présente
    [Arguments]    ${nom}    ${quantite}
    # Le signe × est le caractère affiché par le site, pas la lettre x.
    Element Should Be Visible    xpath://article[h2="${nom} × ${quantite}"]

Le Total Doit Être
    [Arguments]    ${attendu}
    Element Text Should Be    ${TOTAL}    ${attendu}

Vider Le Panier
    Click Button    ${BOUTON_VIDER}

Le Panier Doit Être Vide
    Page Should Contain    Votre panier est vide.
    Page Should Not Contain Element    ${LIGNE}
```

Crée `tests\30_panier.robot` :

```robotframework
*** Settings ***
Documentation       Total, quantités et panier vidé.
Resource            ../resources/produits.resource
Resource            ../resources/panier.resource
Suite Setup         Ouvrir La Boutique
Suite Teardown      Fermer La Boutique
Test Setup          Repartir De Zéro
Test Tags           web    panier


*** Test Cases ***
Total De Plusieurs Produits
    [Tags]    fumee
    # 2 claviers à 49,90 € et 1 souris à 19,90 € : 119,70 €.
    Remplir Le Panier    Clavier    Clavier    Souris
    La Ligne Doit Être Présente    Clavier    2
    La Ligne Doit Être Présente    Souris    1
    Le Total Doit Être    119,70 €

Panier Vidé
    Remplir Le Panier    Écran
    Vider Le Panier
    Le Panier Doit Être Vide
    Le Compteur Doit Afficher    0

Panier Vide Au Départ
    Ouvrir La Page Panier
    Le Panier Doit Être Vide


*** Keywords ***
Remplir Le Panier
    [Documentation]    Ajoute chaque nom reçu, puis ouvre le panier.
    # @{noms} accepte autant de valeurs que l'on veut.
    [Arguments]    @{noms}
    Ouvrir La Page Produits
    FOR    ${nom}    IN    @{noms}
        Ajouter Au Panier    ${nom}
    END
    Ouvrir La Page Panier
```

```powershell
# Lancer les tests du panier : total, vidage, panier vide
.venv\Scripts\python -m robot -d resultats tests\30_panier.robot
```

**Résultat** : `3 tests, 3 passed`. Le calcul attendu est fait à la main dans le commentaire, 2 fois 49,90 plus 19,90, donc 119,70. Un attendu copié depuis la page ne prouverait rien.

![Le journal du test de panier](../captures/journal-panier.png)

## 5. L'API, sans navigateur

Crée `tests\40_api.robot` :

```robotframework
*** Settings ***
Documentation       L'API seule, sans navigateur : rapide et précis.
Library             Collections
Library             RequestsLibrary
# La session garde l'adresse de base sous le nom « boutique ».
Suite Setup         Create Session    boutique    ${URL}
Suite Teardown      Delete All Sessions
Test Tags           api


*** Variables ***
${URL}              %{BOUTIQUE_URL=http://localhost:4300}


*** Test Cases ***
La Liste Des Produits Est Correcte
    [Tags]    fumee
    ${reponse}=    GET On Session    boutique    /api/produits    expected_status=200
    # json() transforme le texte reçu en liste de dictionnaires.
    VAR    ${produits}=    ${reponse.json()}
    Length Should Be    ${produits}    4
    Dictionary Should Contain Item    ${produits}[0]    nom    Clavier
    Should Be Equal As Numbers    ${produits}[0][prix]    49.9

Connexion Acceptée
    VAR    &{corps}=    email=testeur@example.com    mdp=Secret123
    ${reponse}=    POST On Session    boutique    /api/connexion    json=${corps}
    ...    expected_status=200
    Should Be True    ${reponse.json()}[ok]

Connexion Refusée
    [Tags]    negatif
    VAR    &{corps}=    email=testeur@example.com    mdp=faux
    # Sans expected_status=401, le mot-clé échouerait : 401 est ici le bon résultat.
    ${reponse}=    POST On Session    boutique    /api/connexion    json=${corps}
    ...    expected_status=401
    Should Be Equal    ${reponse.json()}[erreur]    Identifiants incorrects

JSON Invalide
    [Tags]    negatif
    # data= envoie le texte tel quel, json= l'aurait converti en JSON valide.
    ${reponse}=    POST On Session    boutique    /api/connexion    data=pas du json
    ...    expected_status=400
    Should Be Equal    ${reponse.json()}[erreur]    JSON invalide

Adresse Inconnue
    [Tags]    negatif
    GET On Session    boutique    /api/inconnu    expected_status=404
```

```powershell
# Lancer les tests d'API : aucun navigateur n'est ouvert
.venv\Scripts\python -m robot -d resultats tests\40_api.robot
```

**Résultat** : `5 tests, 5 passed`. `HTTPError: 401` : tu as oublié `expected_status` dans un test de refus.

## 6. Une panne du serveur, sans toucher au serveur

Crée `tests\50_erreur_serveur.robot` :

```robotframework
*** Settings ***
Documentation       L'interface face à un serveur en panne, simulée dans le navigateur.
Resource            ../resources/produits.resource
Suite Setup         Ouvrir La Boutique
Suite Teardown      Fermer La Boutique
Test Setup          Repartir De Zéro
# La panne est retirée même si le test échoue.
Test Teardown       Rétablir Le Serveur
Test Tags           web    negatif


*** Test Cases ***
Message Clair Si Le Serveur Répond 500
    # La panne doit être posée AVANT d'ouvrir la page.
    Simuler Une Erreur Serveur    /api/produits    500
    Go To    ${URL}/produits
    Wait Until Element Is Visible    css:[role="alert"]
    Element Text Should Be    css:[role="alert"]    Produits indisponibles.
    Le Nombre De Produits Doit Être    0
```

```powershell
# Lancer le test de panne simulée
.venv\Scripts\python -m robot -d resultats tests\50_erreur_serveur.robot
```

**Résultat** : `1 test, 1 passed`. Le vrai serveur n'a rien reçu : le mot-clé Python remplace la réponse dans la page.

![La page pendant la panne simulée](../captures/site-panne.png)

## 7. Tout lancer et contrôler le style

```powershell
# Lancer tous les fichiers du dossier tests
.venv\Scripts\python -m robot -d resultats tests
```

**Résultat** : `23 tests, 23 passed, 0 failed` (plus les tiens). En cas d'échec, commence par le premier message, en haut.

```powershell
# Contrôler le style des fichiers, sans lancer aucun test
.venv\Scripts\python -m robocop check tests resources
```

**Résultat** : `No issues found.` Sinon, chaque remarque donne le fichier, la ligne et un code de règle.

## 8. Exercices

Écris-les dans un dossier `exercices`, en important les mêmes ressources.

1. Vérifie le titre de la page Panier.
2. Vérifie qu'il y a quatre produits, et un seul bouton désactivé.
3. Avec un modèle, vérifie quatre recherches : `CLA`, `s`, `écran` et le champ vide.
4. Vérifie que le compteur affiche 1, 2 puis 3 après trois ajouts.
5. Vérifie que le panier survit à un rechargement de la page.
6. Vérifie que le total est la somme des lignes, en décimal exact.
7. Vérifie la forme de chaque produit renvoyé par l'API.
8. Vérifie que la page affiche les mêmes noms que l'API, dans le même ordre.
9. Rejoue les connexions du fichier `donnees\connexions.csv` avec l'API.
10. Vérifie que la page fonctionne de nouveau après une panne simulée.
11. Écris un parcours complet : connexion, ajout, panier, total, vidage.
12. Réécris le test du panier en style Gherkin.

## 9. Solutions

### Exercices 1 à 3

```robotframework
*** Settings ***
Documentation       Corrigés 1 à 3 : lire une page, compter, chercher.
Resource            ../resources/produits.resource
Resource            ../resources/panier.resource
Suite Setup         Ouvrir La Boutique
Suite Teardown      Fermer La Boutique
Test Setup          Repartir De Zéro


*** Test Cases ***
Exercice 1 Titre De La Page Panier
    Ouvrir La Page Panier
    Title Should Be    Panier | Boutique TP

Exercice 2 Quatre Produits Dont Un Seul Bouton Désactivé
    Ouvrir La Page Produits
    Le Nombre De Produits Doit Être    4
    # :disabled ne garde que les boutons désactivés.
    ${desactives}=    Get Element Count    css:[data-testid="produit"] button:disabled
    Should Be Equal As Integers    ${desactives}    1

Exercice 3 Recherche Partielle Puis Effacée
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

La lettre `s` donne deux produits, Souris et Casque. On compte les boutons désactivés avec `:disabled`, et non avec leur texte : le texte peut changer, l'état non.

### Exercices 4 à 6

```robotframework
*** Settings ***
Documentation       Corrigés 4 à 6 : compteur, mémoire du panier, somme des lignes.
Resource            ../resources/produits.resource
Resource            ../resources/panier.resource
Suite Setup         Ouvrir La Boutique
Suite Teardown      Fermer La Boutique
Test Setup          Préparer La Page Produits


*** Test Cases ***
Exercice 4 Le Compteur Suit Chaque Ajout
    FOR    ${rang}    ${nom}    IN ENUMERATE    Clavier    Souris    Souris    start=1
        Ajouter Au Panier    ${nom}
        Le Compteur Doit Afficher    ${rang}
    END

Exercice 5 Le Panier Survit Au Rechargement
    Ajouter Au Panier    Écran
    Ouvrir La Page Panier
    Reload Page
    La Ligne Doit Être Présente    Écran    1
    Le Total Doit Être    189,00 €

Exercice 6 Le Total Est La Somme Des Lignes
    Ajouter Au Panier    Clavier
    Ajouter Au Panier    Écran
    Ouvrir La Page Panier
    ${somme}=    Additionner Les Lignes
    ${texte}=    Get Text    ${TOTAL}
    ${total}=    Convertir Prix    ${texte}
    Should Be Equal    ${total}    ${somme}


*** Keywords ***
Préparer La Page Produits
    Repartir De Zéro
    Ouvrir La Page Produits

Additionner Les Lignes
    [Documentation]    Renvoie la somme des montants affichés, en décimal exact.
    ${somme}=    Convertir Prix    0
    ${montants}=    Get WebElements    ${LIGNE} span
    FOR    ${montant}    IN    @{montants}
        ${valeur}=    Convertir Prix    ${montant.text}
        ${somme}=    Evaluate    $somme + $valeur
    END
    RETURN    ${somme}
```

L'exercice 6 compare des nombres décimaux exacts. Avec des nombres à virgule flottante, une somme de prix peut finir par `0.30000000000000004`.

### Exercices 7 à 9

```robotframework
*** Settings ***
Documentation       Corrigés 7 à 9 : contrôler chaque produit, comparer API et page, lire un CSV.
Library             Collections
Library             RequestsLibrary
Resource            ../resources/produits.resource
Suite Setup         Create Session    boutique    ${URL}
Suite Teardown      Run Keywords    Delete All Sessions    AND    Fermer La Boutique


*** Test Cases ***
Exercice 7 Chaque Produit A Une Forme Correcte
    ${reponse}=    GET On Session    boutique    /api/produits
    FOR    ${produit}    IN    @{reponse.json()}
        Dictionary Should Contain Key    ${produit}    id
        Should Not Be Empty    ${produit}[nom]
        Should Be True    ${produit}[prix] > 0
        Should Be True    ${produit}[stock] >= 0
    END

Exercice 8 La Page Affiche Les Noms De L'API
    ${reponse}=    GET On Session    boutique    /api/produits
    ${attendus}=    Evaluate    [p["nom"] for p in $reponse.json()]
    Ouvrir La Boutique
    Ouvrir La Page Produits
    ${titres}=    Get WebElements    css:[data-testid="produit"] h2
    ${affiches}=    Evaluate    [t.text for t in $titres]
    Lists Should Be Equal    ${affiches}    ${attendus}

Exercice 9 Connexions Lues Dans Un CSV
    ${cas}=    Lire Cas Csv    ${CURDIR}/../donnees/connexions.csv
    FOR    ${ligne}    IN    @{cas}
        VAR    &{corps}=    email=${ligne}[email]    mdp=${ligne}[mdp]
        POST On Session    boutique    /api/connexion    json=${corps}
        ...    expected_status=${ligne}[attendu]    msg=Cas « ${ligne}[cas] »
    END
```

Dans l'exercice 9, l'argument `msg` ajoute le nom du cas au message. Sans lui, tu ne saurais pas quelle ligne a échoué. La boucle s'arrête au premier échec ; un modèle, vu au module 8, montrerait tous les échecs.

### Exercices 10 à 12

```robotframework
*** Settings ***
Documentation       Corrigés 10 à 12 : retour à la normale, parcours complet, style Gherkin.
Resource            ../resources/connexion.resource
Resource            ../resources/produits.resource
Resource            ../resources/panier.resource
Suite Setup         Ouvrir La Boutique
Suite Teardown      Fermer La Boutique
Test Setup          Repartir De Zéro
Test Teardown       Rétablir Le Serveur


*** Test Cases ***
Exercice 10 La Page Remarche Après La Panne
    Simuler Une Erreur Serveur    /api/produits    503
    Go To    ${URL}/produits
    Wait Until Element Is Visible    css:[role="alert"]
    Rétablir Le Serveur
    Ouvrir La Page Produits
    Le Nombre De Produits Doit Être    4

Exercice 11 Parcours Complet
    Se Connecter    ${EMAIL}    ${MOT_DE_PASSE}
    La Connexion Doit Réussir
    Wait Until Element Is Visible    ${CARTE_PRODUIT}
    Ajouter Au Panier    Souris
    Click Link    partial link:Panier
    Le Total Doit Être    19,90 €
    Vider Le Panier
    Le Panier Doit Être Vide

Exercice 12 Le Panier En Gherkin
    Étant Donné Un Panier Qui Contient "Clavier"
    Quand J'ajoute Encore "Clavier"
    Alors Le Total Affiché Est "99,80 €"


*** Keywords ***
Étant Donné Un Panier Qui Contient "${nom}"
    Ouvrir La Page Produits
    Ajouter Au Panier    ${nom}

Quand J'ajoute Encore "${nom}"
    Ajouter Au Panier    ${nom}

Alors Le Total Affiché Est "${montant}"
    Ouvrir La Page Panier
    Le Total Doit Être    ${montant}
```

L'exercice 10 vérifie autant le nettoyage que la page : si la panne n'était pas retirée, tous les tests suivants échoueraient.

```powershell
# Copier les corrigés dans ton projet, depuis la racine du dépôt du cours
Copy-Item -Recurse tp\projet\solution\exercices C:\tp-qa\tp-robot\corriges
```

**Résultat** : rien ne s'affiche. Le dossier `corriges` apparaît dans ton projet.

```powershell
# Depuis C:\tp-qa\tp-robot : lancer les douze corrigés
.venv\Scripts\python -m robot -d resultats corriges
```

**Résultat** : `12 tests, 12 passed, 0 failed`.

## Avant de passer au TP 3

- [ ] Aucun sélecteur n'est écrit dans un fichier de test.
- [ ] Aucun `Sleep` ne remplace une attente.
- [ ] Chaque test passe seul, et dans n'importe quel ordre.
- [ ] Robocop ne signale rien.
