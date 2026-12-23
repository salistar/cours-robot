"""Module 9 : tester la bibliothèque sans Robot. Lancer : python -m unittest"""
import sys
import unittest
from decimal import Decimal
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "lib"))
from PaiementLibrary import PaiementLibrary  # noqa: E402


class CodesDeReponse(unittest.TestCase):
    def test_autour_du_solde(self):
        lib = PaiementLibrary()
        for montant, code in [(999, "00"), (1000, "00"), (1001, "51")]:
            with self.subTest(montant=montant):
                recu = lib.demander_autorisation(Decimal(montant), Decimal(1000))
                self.assertEqual(recu, code)

    def test_carte_invalide(self):
        for numero in ["", "4242", "4242 abcd 4242 4242"]:
            with self.subTest(numero=numero), self.assertRaises(ValueError):
                PaiementLibrary().masquer_carte(numero)


if __name__ == "__main__":
    unittest.main()
