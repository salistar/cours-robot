*** Settings ***
Documentation       La version corrigée de demo_echec.robot.
Resource            ../resources/produits.resource
Resource            ../resources/panier.resource
Suite Setup         Ouvrir La Boutique
Suite Teardown      Fermer La Boutique
Test Setup          Repartir De Zéro


*** Test Cases ***
Total De Deux Claviers
    Ouvrir La Page Produits
    Ajouter Au Panier    Clavier
    Ajouter Au Panier    Clavier
    Ouvrir La Page Panier
    # Corrigé : 2 x 49,90 € font 99,80 €.
    Le Total Doit Être    99,80 €

Panier Vide
    Ouvrir La Page Panier
    Le Panier Doit Être Vide
