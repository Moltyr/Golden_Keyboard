import os
import time

import jeu
import mariadb


def main_menu(curseur):
    os.system("cls")
    print("Bienvenue dans le jeu du Golden Keyboard !")
    print()
    print("Veuillez choisir un menu suivant a l'aide de son numéro.")
    print("1. Démarer une nouvelle partie.")
    print("2. Reprendre un partie non fini.")
    print("3. Voir le tableau des meilleurs scores.")
    print("4. Menu de configuration.")
    print("5. Quitter le jeu.")
    print()

    main_menu_input = input("Saisissez votre choix : ")
    while not main_menu_input.isdigit():
        os.system("cls")
        print("Valeur incorrect, veuillez recommencer.")
        print()
        print("1. Démarer une nouvelle partie.")
        print("2. Reprendre un partie non fini.")
        print("3. Voir le tableau des meilleurs scores.")
        print("4. Menu de configuration.")
        print("5. Quitter le jeu.")
        print()
        main_menu_input = input("Saisissez votre choix : ")
    jeu.main_menu_choice(int(main_menu_input), curseur, main_menu)

def main():
    os.system("cls")
    try:
        connexion = mariadb.connect(
            host="127.0.0.1",
            port=3306,
            user="root",
            password="",
            database="golden_keyboard",
            autocommit=True,
            reconnect=True,
            connect_timeout=15,
        )
        connexion.auto_reconnect = True
        print("Connexion à la base de données réussie !")
    except mariadb.Error as e:
        print(f"Connexion à la base de données échouée : {e}")
        return

    try:
        curseur = connexion.cursor()
        curseur.execute("SELECT VERSION()")
        print(curseur.fetchone())
        print()
        print("Veuillez patienter...")
        time.sleep(3)
        os.system("cls")
        main_menu(curseur)
    finally:
        connexion.close()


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
