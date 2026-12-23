*** Settings ***
Documentation       Module 10 : IF, FOR, WHILE, TRY et attente active.


*** Variables ***
&{CLAVIER}          nom=clavier    prix=${300}    quantite=${2}
&{SOURIS}           nom=souris    prix=${150}    quantite=${1}
@{PANIER}           ${CLAVIER}    ${SOURIS}
@{VIDE}
${APPELS}           ${0}


*** Test Cases ***
La Remise Dépend Du Total
    ${remise}=    Choisir La Remise    ${1200}
    Should Be Equal    ${remise}    ${10}
    ${remise}=    Choisir La Remise    ${500}
    Should Be Equal    ${remise}    ${0}

Le Total Du Panier
    ${total}=    Calculer Le Total    @{PANIER}
    Should Be Equal    ${total}    ${750}
    ${total}=    Calculer Le Total    @{VIDE}
    Should Be Equal    ${total}    ${0}

Attendre La Fin D'un Traitement
    VAR    ${APPELS}=    ${0}    scope=SUITE
    VAR    ${statut}=    INCONNU
    WHILE    $statut != "TERMINE"    limit=5s
        ${statut}=    Lire Le Statut
        IF    $statut == "ERREUR"    Fail    Le traitement a échoué
        IF    $statut != "TERMINE"    Sleep    200ms
    END

Attendre En Une Ligne
    VAR    ${APPELS}=    ${0}    scope=SUITE
    Wait Until Keyword Succeeds    5s    200ms    Le Statut Doit Être    TERMINE

Une Erreur Attendue
    ${message}=    Run Keyword And Expect Error    Stock insuffisant*    Retirer Du Stock    5    2
    Should Contain    ${message}    demandé 5

Une Erreur Tolérée
    TRY
        Fermer Le Bandeau
    EXCEPT    Bandeau absent
        Log    Pas de bandeau : la suite est normale
    FINALLY
        Log    Toujours exécuté
    END


*** Keywords ***
Choisir La Remise
    [Arguments]    ${total}
    IF    $total > 1000
        VAR    ${remise: int}=    10
    ELSE IF    $total > 500
        VAR    ${remise: int}=    5
    ELSE
        VAR    ${remise: int}=    0
    END
    RETURN    ${remise}

Calculer Le Total
    [Arguments]    @{lignes}
    VAR    ${total: int}=    0
    FOR    ${ligne}    IN    @{lignes}
        ${total}=    Evaluate    $total + $ligne["prix"] * $ligne["quantite"]
    END
    RETURN    ${total}

Lire Le Statut
    [Documentation]    Simulation : le traitement est terminé au troisième appel.
    VAR    ${APPELS}=    ${${APPELS} + 1}    scope=SUITE
    ${statut}=    Set Variable If    ${APPELS} >= 3    TERMINE    EN_COURS
    RETURN    ${statut}

Le Statut Doit Être
    [Arguments]    ${attendu}
    ${statut}=    Lire Le Statut
    Should Be Equal    ${statut}    ${attendu}

Retirer Du Stock
    [Arguments]    ${quantite: int}    ${stock: int}
    IF    $quantite > $stock
        Fail    Stock insuffisant : demandé ${quantite}, disponible ${stock}
    END

Fermer Le Bandeau
    Fail    Bandeau absent
