*** Settings ***
Documentation       Module 9 : trois pannes volontaires avec une bibliothèque Python.
Library             lib/texte_outils.py
Library             lib/PaiementLibrary.py


*** Test Cases ***
Vérification Python En Échec
    Le Texte Doit Finir Par    rapport.html    .xml

Montant Écrit En Lettres
    Demander Autorisation    deux cents    1000

Montant Négatif
    Demander Autorisation    -5    1000
