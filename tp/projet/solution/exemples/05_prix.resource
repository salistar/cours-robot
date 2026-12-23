*** Settings ***
Documentation       Module 5 : mots-clés partagés, sans navigateur.


*** Keywords ***
Calculer Le Prix
    [Documentation]    Prix TTC avec 20 % de TVA. La remise est en pourcentage.
    [Arguments]    ${ht: Decimal}    ${remise: Decimal}=0
    IF    not 0 <= $remise <= 100    Fail    Remise invalide : ${remise}
    ${ttc}=    Evaluate    $ht * (100 - $remise) / 100 * 120 / 100
    RETURN    ${ttc}

Décrire Un Client
    [Arguments]    ${nom}    @{etiquettes}    ${ville}=Meknès
    ${nombre}=    Get Length    ${etiquettes}
    RETURN    ${nom}, ${ville}, ${nombre} étiquettes

le client ${nom:\S+} achète ${quantite: int:\d+} ${produit:clavier|souris}
    Should Be True    ${quantite} > 0
    Log    ${nom} prend ${quantite} ${produit}
