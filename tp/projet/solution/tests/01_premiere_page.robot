*** Settings ***
Documentation       Premier test avec un navigateur : tout est dans un seul fichier.
Library             SeleniumLibrary


*** Variables ***
# L'adresse vient de la variable d'environnement BOUTIQUE_URL, sinon port 4300.
${URL}              %{BOUTIQUE_URL=http://localhost:4300}
# headlesschrome = Chrome sans fenêtre. Mets chrome pour voir la page.
${NAVIGATEUR}       headlesschrome


*** Test Cases ***
La Page De Connexion S'ouvre
    [Tags]    fumee    web
    # Agir : ouvrir la page.
    Open Browser    ${URL}    ${NAVIGATEUR}
    # Vérifier : le titre de l'onglet et la présence du champ e-mail.
    Title Should Be    Connexion | Boutique TP
    Page Should Contain Element    id:email
    # Nettoyer : le Teardown s'exécute même si une vérification échoue.
    [Teardown]    Close Browser
