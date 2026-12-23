*** Settings ***
Documentation       Module 5 : deux ressources ont un mot-clé du même nom.
Resource            05_prix.resource
Resource            05_prix_export.resource


*** Test Cases ***
Nom Ambigu
    Calculer Le Prix    100

Nom Complet
    ${prix}=    05_prix_export.Calculer Le Prix    100
    Should Be Equal As Numbers    ${prix}    100
