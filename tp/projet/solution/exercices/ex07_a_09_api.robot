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
