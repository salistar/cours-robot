*** Settings ***
Documentation       Module 4 : trois pannes volontaires sur les variables.


*** Test Cases ***
Cinq N'est Pas Cinq
    ${quantite}=    Evaluate    2 + 3
    Should Be Equal    ${quantite}    5

Variable Locale Perdue
    Calculer Sans Renvoyer
    Log    ${reste}

Texte Dans Un Nombre
    VAR    ${age: int}=    quarante


*** Keywords ***
Calculer Sans Renvoyer
    ${reste}=    Evaluate    1000 - 200
