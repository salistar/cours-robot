"""Module 9 : une bibliothèque complète qui simule une autorisation de paiement."""
from decimal import Decimal
from enum import Enum

from robot.api import logger
from robot.api.deco import keyword, library


class Canal(Enum):
    GUICHET = "GAB"
    INTERNET = "WEB"


@library(scope="TEST")
class PaiementLibrary:
    """Répond comme un petit serveur d'autorisation, sans réseau."""

    def __init__(self, plafond: Decimal = Decimal("5000")):
        self.plafond = plafond
        self.codes = []

    @keyword
    def demander_autorisation(
        self, montant: Decimal, solde: Decimal, canal: Canal = Canal.GUICHET
    ) -> str:
        """00 accord, 51 solde insuffisant, 61 plafond dépassé."""
        if montant <= 0:
            raise ValueError(f"Montant positif attendu, reçu : {montant}")
        code = "51" if montant > solde else "00"
        code = "61" if montant > self.plafond else code
        self.codes.append(code)
        logger.info(f"Canal {canal.name} : réponse {code} pour {montant} MAD")
        return code

    @keyword
    def masquer_carte(self, numero: str) -> str:
        """Garde les 6 premiers et les 4 derniers chiffres."""
        chiffres = numero.replace(" ", "")
        if not chiffres.isdigit() or not 13 <= len(chiffres) <= 19:
            raise ValueError("Numéro de carte invalide")
        return chiffres[:6] + "*" * (len(chiffres) - 10) + chiffres[-4:]
