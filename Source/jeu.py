import os
import time

import mariadb


def main_menu_choice(choice, curseur, main_menu):
    # Quitter le jeu
    if choice == 5:
        os.system("cls")
        print("A bientôt.")
        time.sleep(2)
        return
    # Menu de configuration
    elif choice == 4:
        configuration_menu(curseur, main_menu)
    # Tableau des scores
    elif choice == 3:
        print(3)
    # Reprendre un partie
    elif choice == 2:
        print("2")
    # Commencer une nouvelle partie
    elif choice == 1:
        new_partie(curseur, main_menu)

def configuration_menu(curseur, main_menu):
    os.system("cls")
    print("Menu de configuration.")
    print()
    print("1. Suprimer un joueur.")
    print("2. Retour au menu principal.")
    print()
    config_menu_user_input = input("Saisisser votre choix : ")
    while not config_menu_user_input.isdigit():
        os.system("cls")
        print("Valeur incorrect, veuillez recommencer.")
        print()
        print("1. Suprimer un joueur.")
        print("2. Retour au menu principal.")
        print()
        config_menu_user_input = input("Saisisser votre choix : ")
    configuration_menu_choice(int(config_menu_user_input),curseur, main_menu)
    
def configuration_menu_choice(choice,curseur, main_menu):
    # Retour au menu principal
    if choice == 2:
        main_menu(curseur)
    # Suprimer un joueur
    if choice == 1:
        print()
        supp_user_choice = input("Quelle est le nom du joueur : ")
        curseur.execute("DELETE FROM joueur WHERE nom_joueur = (?)",
                    (supp_user_choice,)
                    )

def new_partie(curseur, main_menu):
    os.system("cls")
    player_name = str(input("Quelle est votre nom de joueur : "))
    while len(player_name) > 16:
        player_name = input("Nom trog long, veuillez recommencer avec un longuer de 16 max : ")
    try:
        curseur.execute(
            "INSERT INTO JOUEUR (nom_joueur) VALUE (?)",
            (player_name,)
        )
    except mariadb.IntegrityError:
        os.system("cls")
        print("Nom déjà utilisé, veuillez en choisir un autre.")
        time.sleep(2)
        new_partie(curseur, main_menu)
    curseur.execute(
        "SELECT nom_joueur FROM JOUEUR WHERE nom_joueur = (?)",
        (player_name,)
    )
    slct = curseur.fetchone()
    print(f"Votre nom '{slct}' à bien été enregistré.")
