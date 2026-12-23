*** Settings ***
Documentation       Un seul scénario, plusieurs jeux de données : un test par ligne.
Resource            ../resources/connexion.resource
Suite Setup         Ouvrir La Boutique
Suite Teardown      Fermer La Boutique
Test Setup          Repartir De Zéro
# Chaque ligne de Test Cases donne ses valeurs à ce mot-clé.
Test Template       La Connexion Est Refusée Avec
Test Tags           web    connexion    negatif


*** Test Cases ***                  EMAIL                       MOT DE PASSE
Mot De Passe Faux                   ${EMAIL}                    faux
Mot De Passe Sans Majuscule         ${EMAIL}                    secret123
Compte Inconnu                      inconnu@example.com         ${MOT_DE_PASSE}
Espace En Trop                      ${EMAIL}                    ${MOT_DE_PASSE}${SPACE}


*** Keywords ***
La Connexion Est Refusée Avec
    [Arguments]    ${email}    ${mdp}
    Se Connecter    ${email}    ${mdp}
    La Connexion Doit Être Refusée
