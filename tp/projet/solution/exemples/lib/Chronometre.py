"""Module 11 : un listener signale les tests plus longs qu'un seuil."""
from robot.api.interfaces import ListenerV3


class Chronometre(ListenerV3):
    def __init__(self, seuil: float = 2.0):
        self.seuil = float(seuil)
        self.lents = []

    def end_test(self, data, result):
        duree = result.elapsed_time.total_seconds()
        if duree > self.seuil:
            self.lents.append(f"{result.name} : {duree:.1f} s")
            result.tags.add("lent")

    def close(self):
        for ligne in self.lents:
            print("LENT", ligne)
