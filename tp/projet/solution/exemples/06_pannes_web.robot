*** Settings ***
Documentation       Module 6 : deux pannes volontaires dans une page web.
Resource            ../resources/produits.resource
Suite Setup         Ouvrir La Boutique
Suite Teardown      Fermer La Boutique
Test Setup          Ouvrir La Page Produits


*** Test Cases ***
Sélecteur Faux
    Click Button    css:button[aria-label="Acheter Souris"]

Élément Jamais Affiché
    Wait Until Element Is Visible    css:[role="alert"]    timeout=2s
