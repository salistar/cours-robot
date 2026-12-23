*** Settings ***
Documentation       Corrigés 1 à 3 : lire une page, compter, chercher.
Resource            ../resources/produits.resource
Resource            ../resources/panier.resource
Suite Setup         Ouvrir La Boutique
Suite Teardown      Fermer La Boutique
Test Setup          Repartir De Zéro


*** Test Cases ***
Exercice 1 Titre De La Page Panier
    Ouvrir La Page Panier
    Title Should Be    Panier | Boutique TP

Exercice 2 Quatre Produits Dont Un Seul Bouton Désactivé
    Ouvrir La Page Produits
    Le Nombre De Produits Doit Être    4
    # :disabled ne garde que les boutons désactivés.
    ${desactives}=    Get Element Count    css:[data-testid="produit"] button:disabled
    Should Be Equal As Integers    ${desactives}    1

Exercice 3 Recherche Partielle Puis Effacée
    [Template]    Chercher Doit Donner
    CLA           1
    s             2
    écran         1
    ${EMPTY}      4


*** Keywords ***
Chercher Doit Donner
    [Arguments]    ${texte}    ${nombre}
    Ouvrir La Page Produits
    Rechercher    ${texte}
    Le Nombre De Produits Doit Être    ${nombre}
