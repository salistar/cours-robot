*** Settings ***
Documentation       Corrigés 10 à 12 : retour à la normale, parcours complet, style Gherkin.
Resource            ../resources/connexion.resource
Resource            ../resources/produits.resource
Resource            ../resources/panier.resource
Suite Setup         Ouvrir La Boutique
Suite Teardown      Fermer La Boutique
Test Setup          Repartir De Zéro
Test Teardown       Rétablir Le Serveur


*** Test Cases ***
Exercice 10 La Page Remarche Après La Panne
    Simuler Une Erreur Serveur    /api/produits    503
    Go To    ${URL}/produits
    Wait Until Element Is Visible    css:[role="alert"]
    Rétablir Le Serveur
    Ouvrir La Page Produits
    Le Nombre De Produits Doit Être    4

Exercice 11 Parcours Complet
    Se Connecter    ${EMAIL}    ${MOT_DE_PASSE}
    La Connexion Doit Réussir
    Wait Until Element Is Visible    ${CARTE_PRODUIT}
    Ajouter Au Panier    Souris
    Click Link    partial link:Panier
    Le Total Doit Être    19,90 €
    Vider Le Panier
    Le Panier Doit Être Vide

Exercice 12 Le Panier En Gherkin
    Étant Donné Un Panier Qui Contient "Clavier"
    Quand J'ajoute Encore "Clavier"
    Alors Le Total Affiché Est "99,80 €"


*** Keywords ***
Étant Donné Un Panier Qui Contient "${nom}"
    Ouvrir La Page Produits
    Ajouter Au Panier    ${nom}

Quand J'ajoute Encore "${nom}"
    Ajouter Au Panier    ${nom}

Alors Le Total Affiché Est "${montant}"
    Ouvrir La Page Panier
    Le Total Doit Être    ${montant}
