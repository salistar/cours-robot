*** Settings ***
Documentation       Page « Produits » : recherche et ajout au panier.
Resource            commun.resource


*** Variables ***
${CHAMP_RECHERCHE}      id:q
${CARTE_PRODUIT}        css:[data-testid="produit"]
${MESSAGE}              css:[role="status"]
${COMPTEUR}             css:[data-testid="compteur"]


*** Keywords ***
Ouvrir La Page Produits
    [Documentation]    La liste arrive après environ 400 ms : on attend la première carte.
    Go To    ${URL}/produits
    Wait Until Element Is Visible    ${CARTE_PRODUIT}

Rechercher
    [Arguments]    ${texte}
    Input Text    ${CHAMP_RECHERCHE}    ${texte}

Le Nombre De Produits Doit Être
    [Arguments]    ${attendu}
    # limit = nombre exact d'éléments attendus.
    Page Should Contain Element    ${CARTE_PRODUIT}    limit=${attendu}

Le Produit Doit Être Affiché
    [Arguments]    ${nom}
    Element Should Be Visible    xpath://article[h2="${nom}"]

Ajouter Au Panier
    [Arguments]    ${nom}
    # aria-label nomme le bouton pour les lecteurs d'écran : c'est un repère stable.
    Click Button    css:button[aria-label="Ajouter ${nom}"]
    Wait Until Element Contains    ${MESSAGE}    ${nom} ajouté au panier.

Le Produit Doit Être Épuisé
    [Arguments]    ${nom}
    VAR    ${bouton}=    css:button[aria-label="Ajouter ${nom}"]
    Element Should Be Disabled    ${bouton}
    Element Text Should Be    ${bouton}    Épuisé

Le Compteur Doit Afficher
    [Arguments]    ${attendu}
    Element Text Should Be    ${COMPTEUR}    ${attendu}
