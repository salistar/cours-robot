*** Settings ***
Documentation       Recherche, ajout et produit épuisé.
Resource            ../resources/produits.resource
Suite Setup         Ouvrir La Boutique
Suite Teardown      Fermer La Boutique
Test Setup          Préparer La Page Produits
Test Tags           web    produits


*** Test Cases ***
Recherche Avec Résultat
    # Une partie du nom, en minuscules : la recherche doit suffire.
    Rechercher    clav
    Le Nombre De Produits Doit Être    1
    Le Produit Doit Être Affiché    Clavier

Recherche Sans Résultat
    [Tags]    negatif
    Rechercher    imprimante
    Le Nombre De Produits Doit Être    0
    Page Should Contain    Aucun produit trouvé.

Ajout Au Panier
    [Tags]    fumee
    Ajouter Au Panier    Souris
    Le Compteur Doit Afficher    1

Produit Épuisé
    [Tags]    negatif
    # Le casque a un stock de 0 dans les données du site.
    Le Produit Doit Être Épuisé    Casque
    Le Compteur Doit Afficher    0


*** Keywords ***
Préparer La Page Produits
    Repartir De Zéro
    Ouvrir La Page Produits
