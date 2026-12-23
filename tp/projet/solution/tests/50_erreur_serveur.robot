*** Settings ***
Documentation       L'interface face à un serveur en panne, simulée dans le navigateur.
Resource            ../resources/produits.resource
Suite Setup         Ouvrir La Boutique
Suite Teardown      Fermer La Boutique
Test Setup          Repartir De Zéro
# La panne est retirée même si le test échoue.
Test Teardown       Rétablir Le Serveur
Test Tags           web    negatif


*** Test Cases ***
Message Clair Si Le Serveur Répond 500
    # La panne doit être posée AVANT d'ouvrir la page.
    Simuler Une Erreur Serveur    /api/produits    500
    Go To    ${URL}/produits
    Wait Until Element Is Visible    css:[role="alert"]
    Element Text Should Be    css:[role="alert"]    Produits indisponibles.
    Le Nombre De Produits Doit Être    0
