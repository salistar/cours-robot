*** Settings ***
Documentation       Module 7 : deux pannes volontaires avec une API.
Library             RequestsLibrary
Suite Setup         Create Session    boutique    ${URL}
Suite Teardown      Delete All Sessions


*** Variables ***
${URL}              %{BOUTIQUE_URL=http://localhost:4300}


*** Test Cases ***
Code Non Prévu
    VAR    &{corps}=    email=testeur@example.com    mdp=faux
    POST On Session    boutique    /api/connexion    json=${corps}

Prix Comparé Comme Un Texte
    ${reponse}=    GET On Session    boutique    /api/produits
    Should Be Equal    ${reponse.json()}[0][prix]    49.9
