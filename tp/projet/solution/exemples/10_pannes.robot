*** Settings ***
Documentation       Module 10 : une boucle bloquée, un test menteur, un contrôle qui continue.


*** Test Cases ***
Boucle Sans Fin
    VAR    ${statut}=    EN_COURS
    WHILE    $statut != "TERMINE"    limit=5
        Log    J'attends encore
    END

Test Menteur
    TRY
        Fail    Le paiement a échoué
    EXCEPT
        Log    Problème ignoré
    END

Trois Contrôles Indépendants
    [Tags]    robot:continue-on-failure
    Should Be Equal    Sara    Sarah    Le nom est faux
    Should Be Equal    Rabat    Rabat    La ville est fausse
    Should Be Equal    actif    inactif    Le statut est faux
