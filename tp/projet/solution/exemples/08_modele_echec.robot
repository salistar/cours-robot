*** Settings ***
Documentation       Module 8 : un modèle nourri par un fichier CSV, avec une ligne fausse exprès.
Library             RequestsLibrary
Library             ../libraries/BoutiqueOutils.py
Suite Setup         Préparer
Suite Teardown      Delete All Sessions


*** Variables ***
${URL}              %{BOUTIQUE_URL=http://localhost:4300}


*** Test Cases ***
Tous Les Cas Du Fichier
    [Template]    Le Cas Répond
    FOR    ${ligne}    IN    @{CAS}
        ${ligne}[cas]    ${ligne}[email]    ${ligne}[mdp]    ${ligne}[attendu]
    END


*** Keywords ***
Préparer
    Create Session    boutique    ${URL}
    ${lignes}=    Lire Cas Csv    ${CURDIR}/../donnees/connexions_fausses.csv
    VAR    @{CAS}=    @{lignes}    scope=SUITE

Le Cas Répond
    [Arguments]    ${cas}    ${email}    ${mdp}    ${attendu}
    VAR    &{corps}=    email=${email}    mdp=${mdp}
    POST On Session    boutique    /api/connexion    json=${corps}
    ...    expected_status=${attendu}    msg=Cas ${cas}
