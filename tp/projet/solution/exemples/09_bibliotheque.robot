*** Settings ***
Documentation       Module 9 : appeler nos mots-clés écrits en Python.
Library             lib/texte_outils.py
Library             lib/PaiementLibrary.py    plafond=3000


*** Test Cases ***
Fonctions Simples
    ${nombre}=    Compter Les Mots    Robot appelle Python
    Should Be Equal    ${nombre}    ${3}
    Le Texte Doit Finir Par    rapport.html    .html

Paiement Accepté
    ${code}=    Demander Autorisation    200    1000    canal=INTERNET
    Should Be Equal    ${code}    00

Solde Insuffisant
    ${code}=    Demander Autorisation    1001    1000
    Should Be Equal    ${code}    51

Plafond Dépassé
    ${code}=    Demander Autorisation    3001    9000
    Should Be Equal    ${code}    61

Carte Masquée
    # Numéro de test public, jamais une vraie carte.
    ${carte}=    Masquer Carte    4242 4242 4242 4242
    Should Be Equal    ${carte}    424242******4242
