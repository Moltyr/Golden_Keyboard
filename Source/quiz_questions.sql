-- ============================================================
-- JEU QUIZ CONSOLE (Python / MariaDB) — Projet BAC+1 Dev Informatique
-- 5 catégories x 30 QUESTION = 150 QUESTION, 3 choix (1 seul bon)
--
-- Import :  mysql -u root -p < quiz_QUESTION.sql
-- ou depuis phpMyAdmin / DBeaver : ouvrir le fichier et exécuter.
-- Encodage : utf8mb4 (les accents sont conservés).
-- ============================================================

CREATE DATABASE IF NOT EXISTS quiz_db
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE quiz_db;

-- ⚠️ Les DROP effacent les données existantes : retire-les si tes tables
--    sont déjà remplies (ex. table 'partie' avec des parties en cours).
DROP TABLE IF EXISTS QUESTION;
DROP TABLE IF EXISTS categories;

-- ------------------------------------------------------------
-- Schéma
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS JOUEUR(
  id_joueur INT AUTO_INCREMENT PRIMARY KEY,
  nom_joueur VARCHAR(16) NOT NULL UNIQUE
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS PARTIE (
  id_partie INT AUTO_INCREMENT PRIMARY KEY,
  id_joueur VARCHAR(16) NOT NULL,
  score_final INT,
  statut_partie LOGICAL NOT NULL,
  date_sauvegarde DATETIME NOT NULL,
  FOREIGN KEY (id_joueur) REFERENCES JOUEUR(id_joueur)
  ) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS CATEGORIE (
  id_categorie INT AUTO_INCREMENT PRIMARY KEY,
  nom_theme VARCHAR(100) NOT NULL UNIQUE
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS ETAPE(
  id_etape INT AUTO_INCREMENT PRIMARY KEY,
  nb_QUESTION INT NOT NULL,
  type_etape VARCHAR(50) NOT NULL,
  statut_etape LOGICAL NOT NULL,
  id_partie INT,
  id_categorie INT,
  FOREIGN KEY(id_partie) REFERENCES PARTIE(id_partie),
  FOREIGN KEY(id_categorie) REFERENCES CATEGORIE(id_categorie)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS QUESTION (
  id_question INT AUTO_INCREMENT PRIMARY KEY,
  id_categorie INT NOT NULL,
  ennonce VARCHAR(500) NOT NULL,
  reponse_1 VARCHAR(255) NOT NULL,
  reponse_2 VARCHAR(255) NOT NULL,
  reponse_3 VARCHAR(255) NOT NULL,
  bonne_reponse VARCHAR(1) NOT NULL,
  FOREIGN KEY (id_categorie) REFERENCES CATEGORIE(id_categorie)
) ENGINE = InnoDB;

CREATE TABLE IF NOT EXISTS POSER(
   id_question INT ,
   id_etape INT PRIMARY KEY,
   FOREIGN KEY(id_question) REFERENCES QUESTION(id_question),
   FOREIGN KEY(id_etape) REFERENCES ETAPE(id_etape)
);
-- ------------------------------------------------------------
-- Catégories
-- ------------------------------------------------------------
INSERT INTO categories (id_categorie, nom_theme) VALUES
  (1, 'Algorithmes'),
  (2, 'Metiers de l''informatique'),
  (3, 'Logique'),
  (4, 'Culture generale 1 (francais & cinema)'),
  (5, 'Culture generale 2 (musique & jeux)');

-- ------------------------------------------------------------
-- Catégorie 1 : Algorithmes (30)
-- ------------------------------------------------------------
INSERT INTO QUESTION (id_categorie, ennonce, reponse_1, reponse_2, reponse_3, bonne_reponse) VALUES
  (1, 'Quel mot-cle Python permet de definir une fonction ?', 'function', 'def', 'func', 'b'),
  (1, 'A quel indice se trouve le premier element d''une liste Python ?', '1', 'Le premier element n''a pas d''indice', '0', 'c'),
  (1, 'Combien de fois cette boucle s''execute-t-elle ?  for i in range(5):', '6', '4', '5', 'c'),
  (1, 'Que vaut 10 % 3 en Python ?', '1', '3', '0', 'a'),
  (1, 'Que vaut 2 ** 3 en Python ?', '6', '8', '9', 'b'),
  (1, 'Que renvoie len([10, 20, 30]) ?', '30', '3', '2', 'b'),
  (1, 'Quelle structure repete un bloc tant qu''une condition est vraie ?', 'while', 'for', 'if', 'a'),
  (1, 'Quelle structure de donnees fonctionne en "dernier entre, premier sorti" ?', 'La file (queue)', 'Le tableau', 'La pile (stack)', 'c'),
  (1, 'Quel est le principe d''une file (queue) ?', 'Le dernier entre sort en premier', 'Le premier entre sort en premier', 'Les elements sortent au hasard', 'b'),
  (1, 'Quel caractere permet d''ecrire un commentaire en Python ?', '//', '#', '--', 'b'),
  (1, 'Lequel de ces types n''existe PAS en Python ?', 'arr', 'int', 'str', 'a'),
  (1, 'Quel est le resultat de [1, 2, 3] + [4, 5] ?', '[1, 2, 3]', 'Erreur', '[1, 2, 3, 4, 5]', 'c'),
  (1, 'Que renvoie [1, 2, 3, 4][1:3] ?', '[2, 3]', '[1, 2, 3]', '[2, 3, 4]', 'a'),
  (1, 'Qu''est-ce qu''une fonction recursive ?', 'Une fonction qui s''appelle elle-meme', 'Une fonction appelee plusieurs fois dans une boucle', 'Une fonction copiee dans le programme', 'a'),
  (1, 'Quand une boucle while devient-elle infinie ?', 'Quand la condition ne devient jamais fausse', 'Quand la condition est fausse des le depart', 'Quand elle contient un return', 'a'),
  (1, 'A chaque etape, la recherche dichotomique divise la liste recherchee...', 'En trois parties', 'En deux moities', 'De facon aleatoire', 'b'),
  (1, 'Quelle est la complexite de la recherche dichotomique dans une liste de n elements ?', 'O(n)', 'O(n^2)', 'O(log n)', 'c'),
  (1, 'Quelle est la complexite (pire cas) du tri a bulle ?', 'O(n^2)', 'O(n)', 'O(n log n)', 'a'),
  (1, 'Quelle est la complexite du tri fusion (merge sort) ?', 'O(1)', 'O(n log n)', 'O(n^2)', 'b'),
  (1, 'Dans un organigramme, que represente un losange ?', 'Un test / une condition', 'Une action', 'Le debut du programme', 'a'),
  (1, 'A quoi sert le pseudo-code ?', 'A decrire un algorithme simplement, sans syntaxe imposee', 'A compiler le programme plus vite', 'A afficher l''interface', 'a'),
  (1, 'Quel est le role de l''instruction return dans une fonction ?', 'Afficher le resultat a l''ecran', 'Renvoyer une valeur a l''appelant', 'Arreter definitivement le programme', 'b'),
  (1, 'En Python, que vaut bool(0) ?', 'True', 'Erreur', 'False', 'c'),
  (1, 'Quel mot-cle Python permet d''ajouter une condition supplementaire (sinon si) ?', 'elseif', 'elif', 'else if', 'b'),
  (1, 'Quel conteneur Python stocke des paires cle / valeur ?', 'Le dictionnaire', 'La liste', 'Le tuple', 'a'),
  (1, 'Lequel de ces types Python ne peut PAS etre modifie apres sa creation ?', 'La liste', 'Le dictionnaire', 'Le tuple', 'c'),
  (1, 'Que fait la methode append() sur une liste ?', 'Elle trie la liste', 'Elle ajoute un element a la fin', 'Elle supprime le dernier element', 'b'),
  (1, 'Quel est le resultat de type(3.14) ?', '<class ''float''>', '<class ''int''>', '<class ''str''>', 'a'),
  (1, 'La recherche dichotomique fonctionne uniquement si la liste est...', 'Triee', 'Sans doublons', 'De taille paire', 'a'),
  (1, 'A quoi sert l''operateur modulo (%) ?', 'A faire la division entiere', 'A donner le reste de la division entiere', 'A mettre un nombre au carre', 'b');

-- ------------------------------------------------------------
-- Catégorie 2 : Métiers de l'informatique (30)
-- ------------------------------------------------------------
INSERT INTO QUESTION (id_categorie, ennonce, reponse_1, reponse_2, reponse_3, bonne_reponse) VALUES
  (2, 'Quel est le role principal d''un developpeur web ?', 'Creer et maintenir des applications / sites web', 'Reparer les ordinateurs des utilisateurs', 'Configurer les routeurs du reseau', 'a'),
  (2, 'Que designe l''abreviation DBA ?', 'Database Backup Agent', 'Data Base Analyst', 'Administrateur de bases de donnees', 'c'),
  (2, 'Un administrateur systeme (admin sys) est charge de...', 'La creation des interfaces graphiques', 'Gerer les serveurs et l''infrastructure', 'La redaction des manuels utilisateurs', 'b'),
  (2, 'Quel métier verifie la qualite d''une application avant sa mise en production ?', 'Le testeur / QA', 'Le webdesigner', 'Le technicien helpdesk', 'a'),
  (2, 'Quel metier protege un systeme d''information contre les cyberattaques ?', 'UX designer', 'Ingenieur cybersurite', 'Data scientist', 'b'),
  (2, 'Quel est le role d''un chef de projet informatique ?', 'Coder les fonctionnalites les plus difficiles', 'Planifier, coordonner et livrer le projet dans les delais et budgets', 'Installer les logiciels sur les postes', 'b'),
  (2, 'Un data scientist travaille principalement avec...', 'De la donnee (analyse, modeles, statistiques)', 'Des cables reseau', 'Des imprimantes', 'a'),
  (2, 'Le technicien helpdesk sert a...', 'Reparer les ecrans en atelier', 'Developper des jeux video', 'Assister les utilisateurs par telephone / tickets', 'c'),
  (2, 'Le DevOps est un metier a la croisee de...', 'La comptabilite et l''informatique', 'La conception graphique et du developpement', 'Developpement et exploitation (livraison continue)', 'c'),
  (2, 'Un developpeur front-end travaille sur...', 'La base de donnees', 'La partie visible de l''application (interface)', 'Les cotes serveur', 'b'),
  (2, 'Un developpeur full-stack maitrise...', 'Uniquement le reseau', 'Le front-end et le back-end', 'Seulement la base de donnees', 'b'),
  (2, 'SCRUM est...', 'Un langage de programmation', 'Une methode agile de gestion de projet', 'Un logiciel de gestion de taches', 'b'),
  (2, 'Quel est le role du Scrum Master ?', 'Il s''assure que l''equipe applique la methode Scrum', 'Il valide le budget du projet', 'Il choisit les technologies utilisees', 'a'),
  (2, 'En Scrum, qui priorise le produit (product backlog) ?', 'Le Scrum Master', 'Le Product Owner', 'L''admin systeme', 'b'),
  (2, 'Que designe l''abreviation DSI ?', 'Direction des Systemes d''Information', 'Donnees Sécurisees Informatisees', 'Diplome de Specialistes en Informatique', 'a'),
  (2, 'Le CTO d''une entreprise est...', 'Le directeur technique', 'Le directeur financier', 'Le responsable des ressources humaines', 'a'),
  (2, 'Un freelance est...', 'Un fonctionnaire', 'Un salarie d''une grande ESN', 'Un travailleur independant', 'c'),
  (2, 'Quel est le role de la CNIL ?', 'Immatriculer les entreprises informatiques', 'Veiller au respect des donnees personnelles en France', 'Certifier les diplomes informatiques', 'b'),
  (2, 'Le RGPD est...', 'Une norme de securite reseau', 'Un reglement europeen sur la protection des donnees personnelles', 'Un logiciel libre de gestion de projet', 'b'),
  (2, 'En gestion de projet, la "recette" sert a...', 'Verifier que le logiciel repond au cahier des charges avant la livraison', 'Payer les salaires des developpeurs', 'Tester la vitesse des serveurs', 'a'),
  (2, 'La mise en production, c''est...', 'Supprimer les donnees de test', 'Developper en local', 'Installer l''application sur les serveurs pour les vrais utilisateurs', 'c'),
  (2, 'Dans un projet, le MOA (maitre d''ouvrage) est...', 'Le client qui exprime le besoin', 'L''equipe qui realise le logiciel', 'Le fournisseur de serveurs', 'a'),
  (2, 'Le MOE (maitre d''oeuvre) est...', 'Le client final', 'Celui qui realise techniquement le projet', 'L''utilisateur principal', 'b'),
  (2, 'Un UX designer travaille sur...', 'Le choix du systeme de gestion de bases de donnees', 'L''experience et le parcours de l''utilisateur', 'La facturation du projet', 'b'),
  (2, 'Un diagramme de cas d''utilisation est un diagramme...', 'UML', 'De type Gantt', 'De flux réseau', 'a'),
  (2, 'Le document qui decrit les besoins et contraintes d''un projet s''appelle...', 'Le proces-verbal', 'Le cahier des charges', 'Le reglement de stage', 'b'),
  (2, 'Git sert a...', 'Gerer les versions du code source', 'Dessiner des interfaces', 'Chiffrer les emails', 'a'),
  (2, 'Un technicien de maintenance informatique sur site...', 'Deplace et repare le materiel chez les utilisateurs', 'Concoit des algorithmes de cryptage', 'Redige la documentation juridique', 'a'),
  (2, 'Quel est typiquement le premier poste apres un BTS/BUT informatique ?', 'Chef de projet', 'Directeur informatique', 'Developpeur / technicien junior', 'c'),
  (2, 'La dette technique designe...', 'Les factures impayees du fournisseur cloud', 'Les compromis de code qui rendent la maintenance plus difficile', 'Le pret bancaire finance le projet', 'b');

-- ------------------------------------------------------------
-- Catégorie 3 : Logique (30)
-- ------------------------------------------------------------
INSERT INTO QUESTION (id_categorie, ennonce, reponse_1, reponse_2, reponse_3, bonne_reponse) VALUES
  (3, 'Complete la suite : 2, 4, 6, 8, ...', '12', '10', '9', 'b'),
  (3, 'Complete la suite (Fibonacci) : 1, 1, 2, 3, 5, ...', '8', '7', '6', 'a'),
  (3, 'Complete la suite : 3, 6, 12, 24, ...', '30', '36', '48', 'c'),
  (3, 'Complete la suite : 1, 4, 9, 16, ...', '25', '20', '36', 'a'),
  (3, 'Complete la suite : 100, 99, 97, 94, ...', '92', '90', '88', 'b'),
  (3, 'Complete la suite de lettres : A, C, E, G, ...', 'H', 'J', 'I', 'c'),
  (3, '3 imprimantes impriment 3 feuilles en 3 minutes. Combien de temps pour 100 imprimantes et 100 feuilles ?', '3 minutes', '100 minutes', '300 minutes', 'a'),
  (3, 'Un medecin donne 3 cachets a prendre toutes les 30 minutes. Duree totale du traitement ?', '30 minutes', '1 minute', '1 h 30', 'b'),
  (3, 'Vous avez 7 pommes et vous en prenez 3. Combien de pommes avez-vous ?', '3', '4', '10', 'a'),
  (3, 'Tous les developpeurs sont logiques. Certains etudiants sont developpeurs. Que peut-on conclure ?', 'Tous les etudiants sont logiques', 'Certains etudiants sont logiques', 'Aucun etudiant n''est logique', 'b'),
  (3, 'Que nie la phrase "Tous les chats sont noirs" ?', 'Aucun chat n''est noir', 'Tous les chats ne sont pas noirs', 'Il existe au moins un chat qui n''est pas noir', 'c'),
  (3, 'En logique booleenne, que vaut 1 AND 0 ?', '1', '0', '2', 'b'),
  (3, 'En logique booleenne, que vaut 0 OR 1 ?', '1', '0', 'Erreur', 'a'),
  (3, 'Que vaut NOT 1 ?', '1', '0', '2', 'b'),
  (3, 'Que vaut 1 XOR 1 (OU exclusif) ?', '0', '1', '2', 'a'),
  (3, 'Combien de lignes dans la table de verite de 3 variables booleennes ?', '6', '3', '8', 'c'),
  (3, 'Dans une course, vous doublez le 2e. A quelle place etes-vous ?', '1er', '2e', '3e', 'b'),
  (3, 'Complete la suite (cubes) : 1, 8, 27, 64, ...', '100', '125', '81', 'b'),
  (3, 'Complete la suite : 2, 6, 12, 20, ...', '30', '28', '24', 'a'),
  (3, 'Complete la suite : 1, 2, 4, 8, 16, ...', '24', '64', '32', 'c'),
  (3, 'Complete la suite de lettres a rebours : Z, X, V, T, ...', 'Q', 'S', 'R', 'c'),
  (3, 'Complete la suite : 5, 11, 23, 47, ... (x2 + 1)', '95', '94', '71', 'a'),
  (3, 'Luc est plus grand que Ben, Ben est plus grand que Tom. Qui est le plus petit ?', 'Tom', 'Luc', 'Ben', 'a'),
  (3, 'S''il pleut alors le sol est mouille. Le sol est mouille. Pleut-il forcement ?', 'Non, pas necessairement', 'Oui, forcement', 'Il ne pleut jamais', 'a'),
  (3, 'Un fermier a 17 moutons. Tous meurent sauf 9. Combien en reste-t-il ?', '8', '9', '17', 'b'),
  (3, 'Combien de mois de l''annee ont au moins 28 jours ?', '1', '12', '6', 'b'),
  (3, 'Combien de fois peut-on retirer 10 de 100 ?', '10 fois', '9 fois', '1 fois', 'c'),
  (3, 'Que vaut le nombre binaire 1010 en decimal ?', '10', '5', '8', 'a'),
  (3, 'Que vaut le nombre binaire 111 en decimal ?', '6', '7', '3', 'b'),
  (3, 'Complete la suite : 7, 14, 28, 56, ...', '112', '70', '84', 'a');

-- ------------------------------------------------------------
-- Catégorie 4 : Culture générale 1 — français & cinéma (30)
-- ------------------------------------------------------------
INSERT INTO QUESTION (id_categorie, ennonce, reponse_1, reponse_2, reponse_3, bonne_reponse) VALUES
  (4, 'Qui a ecrit Les Miserables ?', 'Emile Zola', 'Victor Hugo', 'Albert Camus', 'b'),
  (4, 'Qui a ecrit Le Petit Prince ?', 'Antoine de Saint-Exupery', 'Moliere', 'Jules Verne', 'a'),
  (4, 'Quel roi de France a fait amenager le chateau de Versailles ?', 'Louis XIV', 'Charlemagne', 'Francois Ier', 'a'),
  (4, 'Qui est l''auteur du Cid ?', 'Moliere', 'Victor Hugo', 'Pierre Corneille', 'c'),
  (4, 'Qui a ecrit Germinal ?', 'Marcel Pagnol', 'Emile Zola', 'Gustave Flaubert', 'b'),
  (4, 'Qui a ecrit L''Etranger ?', 'Jean-Paul Sartre', 'Albert Camus', 'Andre Gide', 'b'),
  (4, 'Qui a ecrit Cyrano de Bergerac ?', 'Edmond Rostand', 'Victor Hugo', 'Alfred de Musset', 'a'),
  (4, 'En quelle annee a debute la Revolution francaise ?', '1789', '1815', '1848', 'a'),
  (4, 'Qui est le premier empereur des Francais ?', 'Louis XVI', 'Charlemagne', 'Napoleon Bonaparte', 'c'),
  (4, 'Qui a compose la Marseillaise ?', 'Wolfgang Amadeus Mozart', 'Rouget de Lisle', 'Claude Debussy', 'b'),
  (4, 'Quel est le plus long fleuve entierement en France ?', 'La Seine', 'Le Rhone', 'La Loire', 'c'),
  (4, 'Quelle est la capitale de l''Australie ?', 'Sydney', 'Canberra', 'Melbourne', 'b'),
  (4, 'Qui a ecrit Les Fleurs du Mal ?', 'Charles Baudelaire', 'Paul Verlaine', 'Arthur Rimbaud', 'a'),
  (4, 'Quelle est la fete nationale francaise ?', 'Le 14 juillet', 'Le 11 novembre', 'Le 1er mai', 'a'),
  (4, 'Quel est le point culminant de la France ?', 'Le Mont Blanc', 'Le Pic du Midi', 'Le Puy de Dome', 'a'),
  (4, 'Qui a realise les films Titanic et Avatar ?', 'Steven Spielberg', 'Christopher Nolan', 'James Cameron', 'c'),
  (4, 'Qui a realise le film Star Wars (1977) ?', 'George Lucas', 'Steven Spielberg', 'Ridley Scott', 'a'),
  (4, 'Qui joue Jack Sparrow dans Pirates des Caraibes ?', 'Brad Pitt', 'Johnny Depp', 'Orlando Bloom', 'b'),
  (4, 'Quel studio d''animation a produit Toy Story ?', 'Pixar', 'DreamWorks', 'Studio Ghibli', 'a'),
  (4, 'Combien y a-t-il de nains dans Blanche-Neige ?', '6', '9', '7', 'c'),
  (4, 'Quel film coreen a gagne l''Oscar du meilleur film en 2020 ?', 'Oldboy', 'Parasite', 'Snowpiercer', 'b'),
  (4, 'Dans Matrix, Neo prend la pilule...', 'Rouge', 'Bleue', 'Aucune', 'a'),
  (4, 'Qui joue Harry Potter au cinema ?', 'Rupert Grint', 'Daniel Radcliffe', 'Tom Felton', 'b'),
  (4, 'Qui a realise Inception et Interstellar ?', 'Martin Scorsese', 'Christopher Nolan', 'Denis Villeneuve', 'b'),
  (4, 'Qui a realise Pulp Fiction ?', 'Quentin Tarantino', 'David Fincher', 'Guy Ritchie', 'a'),
  (4, 'Qui joue dans Intouchables (2011) ?', 'Omar Sy et Francois Cluzet', 'Dany Boon et Kad Merad', 'Jean Reno et Gerard Depardieu', 'a'),
  (4, 'Qui a realise le film Bienvenue chez les Ch''tis (2008) ?', 'Dany Boon', 'Alain Chabat', 'Luc Besson', 'a'),
  (4, 'Quelle salle de cinema francaise est celebre pour son festival et sa Palme d''or ?', 'Cannes', 'Venise', 'Berlin', 'a'),
  (4, 'Qui a realise la trilogie Le Seigneur des Anneaux au cinema ?', 'Peter Jackson', 'Guillermo del Toro', 'James Cameron', 'a'),
  (4, 'Dans Le Petit Prince, ou le narrateur est-il arrive au debut du recit ?', 'Sur une ile', 'Dans le desert', 'Sur la Lune', 'b');

-- ------------------------------------------------------------
-- Catégorie 5 : Culture générale 2 — musique & jeux (30)
-- ------------------------------------------------------------
INSERT INTO QUESTION (id_categorie, ennonce, reponse_1, reponse_2, reponse_3, bonne_reponse) VALUES
  (5, 'Qui a compose Lettre a Elise ?', 'Wolfgang Amadeus Mozart', 'Ludwig van Beethoven', 'Jean-Sebastien Bach', 'b'),
  (5, 'Qui a compose Les Quatre Saisons ?', 'Antonio Vivaldi', 'Giuseppe Verdi', 'Frederic Chopin', 'a'),
  (5, 'Elvis Presley est une legende de quel style de musique ?', 'Le rock (rock''n''roll)', 'Le rap', 'La techno', 'a'),
  (5, 'Quel duo francais de musique electronique porte des casques ?', 'Air', 'Justice', 'Daft Punk', 'c'),
  (5, 'Quel groupe a enregistre Bohemian Rhapsody ?', 'Queen', 'The Beatles', 'Pink Floyd', 'a'),
  (5, 'Combien de touches compte un piano standard ?', '66', '88', '108', 'b'),
  (5, 'Quel compositeur autrichien est un enfant prodige, auteur de Don Giovanni ?', 'Wolfgang Amadeus Mozart', 'Richard Wagner', 'Franz Schubert', 'a'),
  (5, 'Quel instrument joue generalement un batteur ?', 'La batterie', 'La basse', 'Le piano', 'a'),
  (5, 'Que designe l''abreviation DJ ?', 'Directeur Jazz', 'Disque Jockey', 'Danseur Junior', 'b'),
  (5, 'Le saxophone est un instrument...', 'A cordes', 'A percussion', 'A vent', 'c'),
  (5, 'A quelle vitesse tourne un vinyle 33 tours ?', '33 tours par minute', '45 tours par minute', '78 tours par minute', 'a'),
  (5, 'Le blues est ne...', 'Dans le sud des Etats-Unis', 'En Angleterre', 'En Jamaique', 'a'),
  (5, 'Quel groupe est auteur de l''album The Wall ?', 'The Rolling Stones', 'Led Zeppelin', 'Pink Floyd', 'c'),
  (5, 'Quel artiste belge a chante Alors on danse ?', 'Stromae', 'MC Solaar', 'Orelsan', 'a'),
  (5, 'Edith Piaf est celebrique pour quelle chanson ?', 'La Vie en rose', 'Ne me quitte pas', 'Les Champs-Elysees', 'a'),
  (5, 'En quelle annee le jeu Pong est-il sorti ?', '1972', '1985', '1990', 'a'),
  (5, 'Que mange Pac-Man dans le labyrinthe (outre les fantomes) ?', 'Des gateaux', 'Des pastilles', 'Des fruits', 'b'),
  (5, 'Quel est le metier de Mario chez Nintendo ?', 'Plombier', 'Medecin', 'Mineur', 'a'),
  (5, 'Quelle entreprise fabrique la console PlayStation ?', 'Nintendo', 'Microsoft', 'Sony', 'c'),
  (5, 'Dans quelle serie de jeux le heros Link apparait-il ?', 'Zelda', 'Final Fantasy', 'Metroid', 'a'),
  (5, 'Qui a cree Minecraft (studio Mojang) ?', 'Markus "Notch" Persson', 'Toby Fox', 'Hidetaka Miyazaki', 'a'),
  (5, 'Quel mode de jeu type fait s''affronter 100 joueurs sur une carte jusqu''au dernier ?', 'Le battle royale', 'Le speedrun', 'Le match 3', 'a'),
  (5, 'Quels sont les premiers jeux Pokemon sortis sur Game Boy ?', 'Rouge et Vert', 'Or et Argent', 'Rubis et Saphir', 'a'),
  (5, 'Quel type de jeu League of Legends est-il ?', 'FPS', 'Sport', 'MOBA', 'c'),
  (5, 'Que signifie FPS dans les jeux video ?', 'Full Screen / First Shot Player', 'First Person Shooter', 'Frame Per Second', 'b'),
  (5, 'Les pieces du Tetris (les tetrominos) sont composees de combien de carres ?', '4 carres', '6 triangles', '5 hexagones', 'a'),
  (5, 'Quel est le jeu de societe dont les pieces sont le pion, le cavalier, la tour et la dame ?', 'Le jeu de dames', 'Les echecs', 'Le go', 'b'),
  (5, 'Quel jeu de societe se joue sur un plateau avec 64 cases ?', 'Le Monopoly', 'Le Scrabble', 'Les echecs', 'c'),
  (5, 'Au Scrabble, on forme des mots sur une grille. Combien de lettres compte l''alphabet francais ?', '26', '24', '28', 'a'),
  (5, 'Quel jeu est un "FPS" celebre ou l''on incarne Master Chief ?', 'Halo', 'Doom', 'Counter-Strike', 'a');