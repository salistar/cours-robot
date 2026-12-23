*** Settings ***
Documentation       Ce que toutes les suites web partagent : navigateur, adresse, nettoyage.
# timeout = durée maximale des mots-clés « Wait Until ... ».
Library             SeleniumLibrary    timeout=5s
Library             ../libraries/BoutiqueOutils.py


*** Variables ***
${URL}              %{BOUTIQUE_URL=http://localhost:4300}
# Valeurs possibles : headlesschrome, chrome, headlessedge, edge.
${NAVIGATEUR}       headlesschrome
# Compte d'essai affiché sur la page de connexion du site d'entraînement.
${EMAIL}            testeur@example.com
${MOT_DE_PASSE}     Secret123


*** Keywords ***
Ouvrir La Boutique
    [Documentation]    Ouvre un seul navigateur pour toute la suite.
    # Une taille fixe évite des différences d'affichage entre deux PC.
    VAR    ${options}=    add_argument("--window-size=1280,900")
    # « headless » devient une option, car SeleniumLibrary ne connaît pas headlessedge.
    IF    $NAVIGATEUR.startswith("headless")
        VAR    ${options}=    ${options};add_argument("--headless=new")
    END
    Open Browser    ${URL}    ${NAVIGATEUR.replace("headless", "")}    options=${options}

Fermer La Boutique
    Close All Browsers

Repartir De Zéro
    [Documentation]    Chaque test commence avec un panier vide, sur la page de connexion.
    Go To    ${URL}
    # Le site range le panier dans localStorage : on l'efface, puis on recharge.
    Execute Javascript    localStorage.clear()
    Reload Page
