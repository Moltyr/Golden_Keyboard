import mariadb

print(mariadb.__file__)
connexion = mariadb.connect(
    host = "127.0.0.1",
    port = 3306,
    user = "root",
    password = "",
    database = "golden_keyboard",
    connect_timeout = 15
)
print("Connexion à la base de données réussi !")
curseur = connexion.cursor()
curseur.execute("SELECT VERSION()")
resultat = curseur.fetchone()
print(resultat)

