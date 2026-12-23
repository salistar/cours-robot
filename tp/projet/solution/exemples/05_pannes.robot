*** Settings ***
Documentation       Module 5 : trois pannes volontaires sur les mots-clés.
Resource            05_prix.resource


*** Test Cases ***
Argument Oublié
    Calculer Le Prix

Remise Impossible
    Calculer Le Prix    100    remise=120

Phrase Inconnue
    le client Sara achète beaucoup de licornes
