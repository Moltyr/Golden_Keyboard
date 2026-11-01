import os
import random
import time

import jeu
import mariadb

os.system("cls")
#print(mariadb.__file__)
try:
    connexion = mariadb.connect(
        host = "127.0.0.1",
        port = 3306,
        user = "root",
        password = "",
        database = "golden_keyboard",
        autocommit = True,
        reconnect = True,
        connect_timeout = 15)
    connexion.auto_reconnect = True
    print("Connexion à la base de données réussi !")
except mariadb.Error as e:
    print(f"Connexion à la base de donnée échoué : {e}")
    os.abort()

curseur = connexion.cursor()
curseur.execute("SELECT VERSION()")
resultat = curseur.fetchone()
print(resultat)
time.sleep(3)
os.system("cls")

def main_menu():
    print("Bienvenue dans le jeu du Golden Keyboard !")
    print()
    print("Veuillez choisir un menu suivant a l'aide de son numéro.")
    print("1. Démarer une nouvelle partie.")
    print("2. Reprendre un partie non fini.")
    print("3. Voir le tableau des meilleurs scores.")
    print("4. Quitter le jeu.")
    print()

    main_menu_choice = input("Saisissez votre choix : ")
    while not main_menu_choice.isdigit():
        os.system("cls")
        print("Valeur incorrect, veuillez recommencer.")
        print()
        print("1. Démarer une nouvelle partie.")
        print("2. Reprendre un partie non fini.")
        print("3. Voir le tableau des meilleurs scores.")
        print("4. Quitter le jeu.")
        main_menu_choice = input("Saisissez votre choix : ")
    jeu.main_menu_choice(int(main_menu_choice))

main_menu()





#Tirer 10 QUESTION au hasard dans la catégorie 1 :
#  SELECT id, ennonce, reponse_1, reponse_2, reponse_3
#  FROM QUESTION
#  WHERE id_categorie = 1
#  ORDER BY RAND()
#  LIMIT 10;

#Recuperer une partie en cours pour un joueur :
#  SELECT * FROM partie WHERE joueur = 'alice' AND terminee = 0
#  ORDER BY date_debut DESC LIMIT 1;

#Sauvegarder la progression (ex. à chaque question) :
#  UPDATE partie SET question_index = 4, score = 3 WHERE id = 1;

#Cloturer une partie :
#  UPDATE partie SET terminee = 1, date_fin = NOW() WHERE id = 1;

#Classement des scores (parties terminées) :
#  SELECT joueur, score, nb_QUESTION FROM partie
#  WHERE terminee = 1
#  ORDER BY score DESC;

#Vérifier le nombre de QUESTION par catégorie (doit faire 20 partout) :
#  SELECT c.nom, COUNT(q.id) AS nb
#  FROM categories c LEFT JOIN QUESTION q ON q.id_categorie = c.id
#  GROUP BY c.id, c.nom;

connexion.close()