*** Settings ***
Documentation       Module 5 : arguments, valeur renvoyée, argument intégré.
Resource            05_prix.resource


*** Test Cases ***
Prix Sans Remise
    ${ttc}=    Calculer Le Prix    100
    Should Be Equal As Numbers    ${ttc}    120

Prix Avec Remise
    ${ttc}=    Calculer Le Prix    100    remise=10
    Should Be Equal As Numbers    ${ttc}    108

Plusieurs Étiquettes
    ${texte}=    Décrire Un Client    Lina    vip    fidele    ville=Fès
    Should Be Equal    ${texte}    Lina, Fès, 2 étiquettes

Une Phrase Avec Des Valeurs
    le client Sara achète 2 clavier
