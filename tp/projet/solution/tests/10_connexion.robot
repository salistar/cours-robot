*** Settings ***
Documentation       Connexion : cas réussi, refus et champs vides.
Resource            ../resources/connexion.resource
Suite Setup         Ouvrir La Boutique
Suite Teardown      Fermer La Boutique
Test Setup          Repartir De Zéro
Test Tags           web    connexion


*** Test Cases ***
Connexion Réussie
    [Tags]    fumee
    Se Connecter    ${EMAIL}    ${MOT_DE_PASSE}
    La Connexion Doit Réussir

Mot De Passe Incorrect
    [Tags]    negatif
    Se Connecter    ${EMAIL}    mauvais
    La Connexion Doit Être Refusée

Champs Vides
    [Tags]    negatif
    # ${EMPTY} est la variable fournie par Robot Framework pour un texte vide.
    Se Connecter    ${EMPTY}    ${EMPTY}
    Le Champ Doit Être Signalé Comme Vide    email
    Le Champ Doit Être Signalé Comme Vide    mdp
