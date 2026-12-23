*** Settings ***
Documentation       Module 4 : variables, types et portées.
Library             Collections


*** Variables ***
${CLIENT}           Sara
@{VILLES}           Meknès    Rabat    Casablanca
&{COMPTE}           numero=C-104    solde=${1000}


*** Test Cases ***
Lire Les Trois Formes
    Should Be Equal    ${CLIENT}    Sara
    Should Be Equal    ${VILLES}[0]    Meknès
    Should Be Equal    ${VILLES}[-1]    Casablanca
    Length Should Be    ${VILLES}    3
    Should Be Equal    ${COMPTE}[numero]    C-104
    Dictionary Should Contain Key    ${COMPTE}    solde

Déclarer Un Type
    VAR    ${age: int}=    42
    VAR    ${prix: Decimal}=    19.90
    VAR    ${fin: date}=    2026-12-31
    Should Be Equal    ${age}    ${42}
    Should Be Equal    ${prix * 2}    39.80    type=Decimal
    Should Be Equal As Integers    ${fin.year}    2026

Changer La Portée
    VAR    ${jeton}=    abc123    scope=TEST
    Le Jeton Est Visible

Lire L'Environnement
    # PORT_TP n'existe pas : la valeur par défaut, après le signe égal, est utilisée.
    Should Be Equal    %{PORT_TP=4300}    4300


*** Keywords ***
Le Jeton Est Visible
    Should Be Equal    ${jeton}    abc123
