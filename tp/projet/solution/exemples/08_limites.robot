*** Settings ***
Documentation       Module 8 : un modèle, les valeurs autour des limites 18 et 65.
Test Template       L'Âge Doit Donner


*** Test Cases ***              AGE     STATUT
Juste Sous Le Minimum           17      refusé
Âge Minimum                     18      accepté
Âge Maximum                     65      accepté
Juste Au Dessus Du Maximum      66      refusé


*** Keywords ***
L'Âge Doit Donner
    [Arguments]    ${age: int}    ${attendu}
    # Simulation de la règle : dans un vrai projet, on appelle ici l'application.
    ${obtenu}=    Set Variable If    18 <= $age <= 65    accepté    refusé
    Should Be Equal    ${obtenu}    ${attendu}
