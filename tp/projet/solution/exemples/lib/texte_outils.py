"""Module 9 : des fonctions simples deviennent des mots-clés."""


def compter_les_mots(texte: str) -> int:
    """Renvoie le nombre de mots d'un texte."""
    return len(texte.split())


def le_texte_doit_finir_par(texte: str, fin: str):
    """Échoue si le texte ne finit pas par la valeur attendue."""
    if not texte.endswith(fin):
        raise AssertionError(f"« {texte} » ne finit pas par « {fin} »")
