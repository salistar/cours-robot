*** Settings ***
Documentation       Page « Panier » : lignes, total et vidage.
Resource            commun.resource


*** Variables ***
${LIGNE}            css:[data-testid="ligne"]
${TOTAL}            css:[data-testid="total"]
${BOUTON_VIDER}     id:vider


*** Keywords ***
Ouvrir La Page Panier
    Go To    ${URL}/panier

La Ligne Doit Être Présente
    [Arguments]    ${nom}    ${quantite}
    # Le signe × est le caractère affiché par le site, pas la lettre x.
    Element Should Be Visible    xpath://article[h2="${nom} × ${quantite}"]

Le Total Doit Être
    [Arguments]    ${attendu}
    Element Text Should Be    ${TOTAL}    ${attendu}

Vider Le Panier
    Click Button    ${BOUTON_VIDER}

Le Panier Doit Être Vide
    Page Should Contain    Votre panier est vide.
    Page Should Not Contain Element    ${LIGNE}
