*** Settings ***
Documentation       Module 9 : le chemin de la bibliothèque est faux.
Library             lib/texte_outil.py


*** Test Cases ***
Compter
    Compter Les Mots    un deux
