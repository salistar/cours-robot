*** Settings ***
Documentation       Total, quantités et panier vidé.
Resource            ../resources/produits.resource
Resource            ../resources/panier.resource
Suite Setup         Ouvrir La Boutique
Suite Teardown      Fermer La Boutique
Test Setup          Repartir De Zéro
Test Tags           web    panier


*** Test Cases ***
Total De Plusieurs Produits
    [Tags]    fumee
    # 2 claviers à 49,90 € et 1 souris à 19,90 € : 119,70 €.
    Remplir Le Panier    Clavier    Clavier    Souris
    La Ligne Doit Être Présente    Clavier    2
    La Ligne Doit Être Présente    Souris    1
    Le Total Doit Être    119,70 €

Panier Vidé
    Remplir Le Panier    Écran
    Vider Le Panier
    Le Panier Doit Être Vide
    Le Compteur Doit Afficher    0

Panier Vide Au Départ
    Ouvrir La Page Panier
    Le Panier Doit Être Vide


*** Keywords ***
Remplir Le Panier
    [Documentation]    Ajoute chaque nom reçu, puis ouvre le panier.
    # @{noms} accepte autant de valeurs que l'on veut.
    [Arguments]    @{noms}
    Ouvrir La Page Produits
    FOR    ${nom}    IN    @{noms}
        Ajouter Au Panier    ${nom}
    END
    Ouvrir La Page Panier
