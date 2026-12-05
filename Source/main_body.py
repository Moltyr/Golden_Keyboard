import os
import time

import bdd_commands
from bdd_link import initialiser_bdd


def main():
    """Point de lancement du programme."""
    # Point d'entrée.
    os.system("cls")

    connexion = initialiser_bdd()
    if connexion is None:
        return

    connexion.close()

    main_menu()


def main_menu():
    """Affiche le menu principal et récupère le choix de l'utilisateur."""
    os.system("cls")
    print("""
  Bienvenue dans le jeu du Golden Keyboard !

  Veuillez choisir un menu suivant a l'aide de son numéro.
  1. Démarer une nouvelle partie.
  2. Reprendre un partie non fini.
  3. Voir le tableau des meilleurs scores.
  4. Menu de configuration.
  5. Quitter le jeux.
          """)

    main_menu_input = input("Saisissez votre choix : ")

    while not main_menu_input.isdigit():
        os.system("cls")
        print("""
  Valeur incorrect, veuillez recommencer.

  Bienvenue dans le jeu du Golden Keyboard !

  Veuillez choisir un menu suivant a l'aide de son numéro.
  1. Démarer une nouvelle partie.
  2. Reprendre un partie non fini.
  3. Voir le tableau des meilleurs scores.
  4. Menu de configuration.
  5. Quitter le jeu.
              """)
        main_menu_input = input("Saisissez votre choix : ")

    main_menu_choice(int(main_menu_input))


def main_menu_choice(choice):
    """
    Exécute l'action correspondant au choix du menu principal.
    
    Paramètre :
        choice (int) : Choix de l'utilisateur.
    """
    if choice == 5:
        os.system("cls")
        print("A bientôt.")
        time.sleep(2)
        return

    elif choice == 4:
        configuration_menu()

    elif choice == 3:
        os.system("cls")
        print("Tableau des meilleurs scores :")
        print("Fonction non encore développée.")
        time.sleep(2)
        main_menu()

    elif choice == 2:
        os.system("cls")
        print("Fonction non encore développée.")
        time.sleep(2)
        main_menu()

    elif choice == 1:
        new_partie()

    else:
        os.system("cls")
        print("Choix invalide.")
        time.sleep(2)
        main_menu()


def configuration_menu():
    """Affiche le menu de configuration et récupère le choix de l'utilisateur."""
    os.system("cls")
    print("""
  Menu de configuration.

  1. Suprimer un joueur.
  2. Retour au menu principal.
          """)

    config_menu_user_input = input("Saisisser votre choix : ")

    while not config_menu_user_input.isdigit():
        os.system("cls")
        print("""
  Menu de configuration.

  1. Suprimer un joueur.
  2. Retour au menu principal.
              """)
        config_menu_user_input = input("Saisisser votre choix : ")

    configuration_menu_choice(int(config_menu_user_input))


def configuration_menu_choice(choice):
    """
    Exécute l'action correspondant au choix du menu de configuration.
    
    Paramètre:
        choice (int): Choix de l'utilisateur
    """
    if choice == 2:
        main_menu()

    elif choice == 1:
        print()
        supp_user_choice = input("Quelle est le nom du joueur : ")

        resultat = bdd_commands.supprimer_joueur(supp_user_choice)

        if resultat == 1:
            print(f"Le joueur '{supp_user_choice}' a bien été supprimé.")
        elif resultat == 0:
            print(f"Aucun joueur nommé '{supp_user_choice}' n'a été trouvé.")
        else:
            print("Erreur lors de la suppression.")

        time.sleep(2)
        configuration_menu()

    else:
        os.system("cls")
        print("Choix invalide.")
        time.sleep(2)
        configuration_menu()


def new_partie():
    """Crée une nouvelle partie en enregistrant un nouveau joueur dans la bdd."""
    os.system("cls")

    player_name = input("Quelle est votre nom de joueur : ")

    while len(player_name) > 16:
        player_name = input("Nom trop long, veuillez recommencer avec une longueur de 16 max : ")

    resultat = bdd_commands.ajouter_joueur(player_name)

    if resultat == False:
        os.system("cls")
        print("Nom déjà utilisé, veuillez en choisir un autre.")
        time.sleep(2)
        return new_partie()

    if resultat is None:
        os.system("cls")
        print("Erreur de connexion à la base de données.")
        time.sleep(2)
        return main_menu()

    joueur = bdd_commands.recuperer_joueur(player_name)

    if joueur is None:
        os.system("cls")
        print("Erreur lors de la récupération du joueur.")
        time.sleep(2)
        return main_menu()

    print(f"Votre nom '{joueur[0]}' a bien été enregistré.")
    time.sleep(2)
    main_menu()


if __name__ == "__main__":
    main()




#Tirer 20 questions au hasard dans la catégorie un catégorie :
#  SELECT id_question, ennonce, reponse_1, reponse_2, reponse_3
#  FROM QUESTION
#  WHERE id_categorie = (?)
#  ORDER BY RAND() #Pioche au hasard
#  LIMIT 20;

#Recuperer une partie en cours pour un joueur :
#  SELECT * FROM partie WHERE nom_joueur(A modifier) = '(?)' AND terminee = 0

#Cloturer une partie :
#  UPDATE partie SET statut = 1, date_fin = (?) WHERE id = (?);

#Classement des scores en ordre descendant (Seulement les parties terminées) :
#  SELECT joueur, score_final FROM partie
#  WHERE terminee = 1
#  ORDER BY score_final DESC;
