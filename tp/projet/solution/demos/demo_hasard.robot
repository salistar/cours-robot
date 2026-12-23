*** Settings ***
Documentation       Test instable fabriqué exprès : il échoue au premier passage, réussit au suivant.
Library             OperatingSystem


*** Variables ***
${MARQUE}       ${TEMPDIR}/tp-robot-deja-passe.txt


*** Test Cases ***
Réussit Au Deuxième Passage
    ${deja}=    Run Keyword And Return Status    File Should Exist    ${MARQUE}
    Create File    ${MARQUE}    vu
    Should Be True    ${deja}    Premier passage : échec voulu.
    [Teardown]    Run Keyword If Test Passed    Remove File    ${MARQUE}

Réussit Toujours
    Should Be Equal    boutique    boutique
