*** Settings ***
Documentation       Un test sans attente, puis le même avec la bonne attente.
Resource            ../resources/produits.resource
Suite Setup         Ouvrir La Boutique
Suite Teardown      Fermer La Boutique
Test Setup          Repartir De Zéro


*** Test Cases ***
Sans Attente
    Go To    ${URL}/produits
    # Mauvais : la liste met environ 400 ms à arriver, on regarde trop tôt.
    Le Nombre De Produits Doit Être    4

Avec Attente
    Go To    ${URL}/produits
    # Bon : on attend la première carte, sans durée fixe.
    Wait Until Element Is Visible    ${CARTE_PRODUIT}
    Le Nombre De Produits Doit Être    4
