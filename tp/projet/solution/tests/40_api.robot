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
