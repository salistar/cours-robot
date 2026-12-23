*** Settings ***
Documentation       Module 4 : la ligne de commande passe avant le fichier.


*** Variables ***
${LANGUE}           fr


*** Test Cases ***
Afficher La Langue
    Log To Console    \nLangue utilisée : ${LANGUE}
