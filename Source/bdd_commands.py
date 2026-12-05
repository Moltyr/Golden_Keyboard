import mariadb
from bdd_link import get_connexion


def ajouter_joueur(nom):
    """
    Ajoute un joueur dans la table JOUEUR.
    
    Paramètre :
        nom (str) : Nom du joueur à enregistrer.

    Retour :
        True  : si l'insertion a réussi.
        False : si le nom existe déjà ou si la connexion a échoué.
    """
    connexion = get_connexion()
    if connexion is None:
        return False

    curseur = None
    try:
        curseur = connexion.cursor()
        curseur.execute(
            "INSERT INTO JOUEUR (nom_joueur) VALUES (?)",
            (nom,)
        )
        return True

    except mariadb.IntegrityError:
        return False

    finally:
        if curseur is not None:
            curseur.close()
        connexion.close()


def recuperer_joueur(nom):
    """
    Recherche un joueur par son nom.

    Paramètre :
        nom (str) : Nom du joueur à chercher.

    Retour :
        tuple : ligne trouvée dans la base de données.
        None  : si aucun joueur n'est trouvé ou si la connexion a échoué.
    """
    connexion = get_connexion()
    if connexion is None:
        return None

    curseur = None
    try:
        curseur = connexion.cursor()
        curseur.execute(
            "SELECT nom_joueur FROM JOUEUR WHERE nom_joueur = ?",
            (nom,)
        )
        return curseur.fetchone()

    finally:
        if curseur is not None:
            curseur.close()
        connexion.close()


def supprimer_joueur(nom):
    """
    Supprime un joueur par son nom.

    Paramètre :
        nom (str) : Nom du joueur à supprimer.

    Retour :
        int   : nombre de lignes supprimées.
        False : si la connexion a échoué.
    """
    connexion = get_connexion()
    if connexion is None:
        return False

    curseur = None
    try:
        curseur = connexion.cursor()
        curseur.execute(
            "DELETE FROM JOUEUR WHERE nom_joueur = ?",
            (nom,)
        )
        return curseur.rowcount

    finally:
        if curseur is not None:
            curseur.close()
        connexion.close()