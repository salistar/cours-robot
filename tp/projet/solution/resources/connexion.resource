*** Settings ***
Documentation       Page « Connexion » : ses sélecteurs et ses actions.
Resource            commun.resource


*** Variables ***
# Les sélecteurs sont ici et nulle part ailleurs : un seul endroit à corriger.
${CHAMP_EMAIL}          id:email
${CHAMP_MDP}            id:mdp
${BOUTON_CONNEXION}     xpath://button[normalize-space()="Se connecter"]
${ALERTE}               css:[role="alert"]


*** Keywords ***
Ouvrir La Page De Connexion
    Go To    ${URL}/
    Wait Until Element Is Visible    ${CHAMP_EMAIL}

Se Connecter
    [Documentation]    Remplit les deux champs puis clique. Un champ vide reste vide.
    [Arguments]    ${email}    ${mdp}
    Input Text    ${CHAMP_EMAIL}    ${email}
    # Input Password n'écrit pas la valeur dans le journal au niveau INFO.
    Input Password    ${CHAMP_MDP}    ${mdp}
    Click Button    ${BOUTON_CONNEXION}

La Connexion Doit Réussir
    # On attend le changement d'adresse : la réponse du serveur n'est pas immédiate.
    Wait Until Location Is    ${URL}/produits

La Connexion Doit Être Refusée
    Wait Until Element Is Visible    ${ALERTE}
    Element Text Should Be    ${ALERTE}    E-mail ou mot de passe incorrect.
    Location Should Be    ${URL}/

Le Champ Doit Être Signalé Comme Vide
    [Documentation]    Le navigateur bloque l'envoi : on lit l'état de validation du champ.
    [Arguments]    ${id}
    # valueMissing vaut vrai quand un champ obligatoire (required) est vide.
    ${vide}=    Execute Javascript
    ...    return document.getElementById("${id}").validity.valueMissing
    Should Be True    ${vide}    Le champ ${id} devrait être signalé comme vide.
    Location Should Be    ${URL}/
    Page Should Not Contain Element    ${ALERTE}
