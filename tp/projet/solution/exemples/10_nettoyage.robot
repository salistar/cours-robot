*** Settings ***
Documentation       Module 10 : le nettoyage s'exécute même après un échec.
Library             OperatingSystem
Test Setup          Create File    ${FICHIER}    contenu
Test Teardown       Nettoyer


*** Variables ***
${FICHIER}          ${TEMPDIR}${/}cours-robot.txt


*** Test Cases ***
Un Test Qui Échoue
    ${texte}=    Get File    ${FICHIER}
    Should Be Equal    ${texte}    autre chose

Le Suivant Repart Proprement
    File Should Exist    ${FICHIER}


*** Keywords ***
Nettoyer
    Run Keyword If Test Failed    Log File    ${FICHIER}
    Remove File    ${FICHIER}
    File Should Not Exist    ${FICHIER}
    Log To Console    \nFichier supprimé
