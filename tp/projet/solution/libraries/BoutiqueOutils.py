"""Mots-clés maison, écrits en Python, pour la Boutique TP."""
import csv
from decimal import Decimal

from robot.api import logger
from robot.api.deco import keyword, library
from robot.libraries.BuiltIn import BuiltIn


# scope="SUITE" : un objet neuf par fichier de tests, rien ne fuit de l'un à l'autre.
@library(scope="SUITE")
class BoutiqueOutils:
    def __init__(self):
        self._script_panne = None

    @keyword
    def convertir_prix(self, texte: str) -> Decimal:
        """Transforme « 119,70 € » en nombre décimal exact 119.70."""
        return Decimal(texte.replace("€", "").replace(",", ".").strip())

    @keyword
    def lire_cas_csv(self, chemin: str) -> list:
        """Lit un fichier CSV séparé par des points-virgules : une ligne = un dictionnaire."""
        with open(chemin, encoding="utf-8", newline="") as fichier:
            return list(csv.DictReader(fichier, delimiter=";"))

    @keyword
    def simuler_une_erreur_serveur(self, chemin: str, code: int = 500):
        """Fait répondre `code` à tout appel fetch vers `chemin` (Chrome et Edge)."""
        # Ce script s'exécute dans la page avant celui du site : il remplace fetch.
        script = """
            const vraiFetch = window.fetch;
            window.fetch = (url, options) => String(url).includes("%s")
                ? Promise.resolve(new Response("{}", {status: %d}))
                : vraiFetch(url, options);
        """ % (chemin, code)
        reponse = self._navigateur().execute_cdp_cmd(
            "Page.addScriptToEvaluateOnNewDocument", {"source": script}
        )
        # On garde l'identifiant pour pouvoir retirer la panne ensuite.
        self._script_panne = reponse["identifier"]
        logger.info(f"Panne simulée : {chemin} répond {code}")

    @keyword
    def rétablir_le_serveur(self):
        """Retire la panne simulée, s'il y en a une."""
        if self._script_panne:
            self._navigateur().execute_cdp_cmd(
                "Page.removeScriptToEvaluateOnNewDocument",
                {"identifier": self._script_panne},
            )
            self._script_panne = None

    def _navigateur(self):
        # Le navigateur ouvert par SeleniumLibrary, partagé avec nos mots-clés.
        return BuiltIn().get_library_instance("SeleniumLibrary").driver
