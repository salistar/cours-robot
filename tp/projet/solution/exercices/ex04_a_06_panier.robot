*** Settings ***
Documentation       Corrigés 4 à 6 : compteur, mémoire du panier, somme des lignes.
Resource            ../resources/produits.resource
Resource            ../resources/panier.resource
Suite Setup         Ouvrir La Boutique
Suite Teardown      Fermer La Boutique
Test Setup          Préparer La Page Produits


*** Test Cases ***
Exercice 4 Le Compteur Suit Chaque Ajout
    FOR    ${rang}    ${nom}    IN ENUMERATE    Clavier    Souris    Souris    start=1
        Ajouter Au Panier    ${nom}
        Le Compteur Doit Afficher    ${rang}
    END

Exercice 5 Le Panier Survit Au Rechargement
    Ajouter Au Panier    Écran
    Ouvrir La Page Panier
    Reload Page
    La Ligne Doit Être Présente    Écran    1
    Le Total Doit Être    189,00 €

Exercice 6 Le Total Est La Somme Des Lignes
    Ajouter Au Panier    Clavier
    Ajouter Au Panier    Écran
    Ouvrir La Page Panier
    ${somme}=    Additionner Les Lignes
    ${texte}=    Get Text    ${TOTAL}
    ${total}=    Convertir Prix    ${texte}
    Should Be Equal    ${total}    ${somme}


*** Keywords ***
Préparer La Page Produits
    Repartir De Zéro
    Ouvrir La Page Produits

Additionner Les Lignes
    [Documentation]    Renvoie la somme des montants affichés, en décimal exact.
    ${somme}=    Convertir Prix    0
    ${montants}=    Get WebElements    ${LIGNE} span
    FOR    ${montant}    IN    @{montants}
        ${valeur}=    Convertir Prix    ${montant.text}
        ${somme}=    Evaluate    $somme + $valeur
    END
    RETURN    ${somme}
