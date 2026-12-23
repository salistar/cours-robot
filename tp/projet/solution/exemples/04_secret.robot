*** Settings ***
Documentation       Module 4 : une valeur de type Secret est masquée dans le journal.


*** Test Cases ***
Le Secret Est Masqué
    # JETON_API est lu dans l'environnement, avec une valeur fictive par défaut.
    VAR    ${jeton: Secret}=    %{JETON_API=valeur-de-test}
    Log To Console    \nJeton : ${jeton}
