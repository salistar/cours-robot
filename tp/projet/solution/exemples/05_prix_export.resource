*** Settings ***
Documentation       Module 5 : à l'export, pas de TVA. Même nom de mot-clé que 05_prix.resource.


*** Keywords ***
Calculer Le Prix
    [Arguments]    ${ht: Decimal}
    RETURN    ${ht}
