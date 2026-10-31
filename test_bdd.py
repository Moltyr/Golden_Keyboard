import mariadb

connexion = mariadb.connect(
    host = "127.0.0.1",
    port = 3306,
    user = "root",
    password = "",
    database = "jeu_apprentissage",
    connect_timeout = 15
)

print("Connexion à la base de données réussi !")

curseur = connexion.cursor()

curseur.execute("SELECT VERSION()")
resultat = curseur.fetchone()

print(resultat)


#curseur.execute("DELETE FROM test_python WHERE id = (?)",
#                (4,))
#connexion.commit()



#table_input = [
#    ("Test cours N°2",),
#    ("Test cours N°1",)
#]
#curseur.executemany("INSERT INTO test_python (message) VALUE (?)",
#                table_input
#)
#connexion.commit()


#curseur.execute("SELECT id, message FROM test_python WHERE id = (?)",
#                (7,)
#)
#
#slct_rslt = curseur.fetchone()
#if slct_rslt != None:
#    for r in slct_rslt:
#        print(r)
#else:
#    print("Résultat vide")


curseur.execute("UPDATE test_python SET message = (?) WHERE id = (?)",
                ("Ce message a été modifié !", 2,)
)
connexion.commit()
curseur.execute("SELECT id, message FROM test_python WHERE id = (?)",
                (2,)
)

slct_rslt = curseur.fetchone()
if slct_rslt != None:
    for r in slct_rslt:
        print(r)
else:
    print("Résultat vide")

connexion.close()
