*** Settings ***
Documentation       Premier fichier : il prouve que Robot Framework marche, sans navigateur ni site.


*** Test Cases ***
Le Calcul Fonctionne
    # Evaluate confie le calcul à Python et range le résultat dans ${total}.
    ${total}=    Evaluate    49.9 * 2 + 19.9
    # La vérification : sans elle, le test passerait toujours.
    Should Be Equal As Numbers    ${total}    119.7

Le Texte Est Lu Avec Ses Accents
    # Ce test échoue si le fichier n'est pas enregistré en UTF-8.
    Should Contain    Écran, souris, clavier    Écran
