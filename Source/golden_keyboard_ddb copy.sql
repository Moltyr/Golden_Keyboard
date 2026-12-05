-- ============================================================
-- GOLDEN KEYBOARD (version 2 : réponses dissociées des questions)
-- 5 catégories x 30 questions = 150 questions, 3 réponses chacune
-- (1 seule bonne réponse : est_bonne = TRUE, les 2 autres = FALSE)
-- Import terminal :  mysql -u root -p < golden_keyboard_ddb.sql
-- Import phpMyAdmin : ouvrir le fichier et exécuter.
-- Encodage : utf8mb4 (les accents sont conservés).
--
-- ATTENTION : les DROP TABLE ci-dessous effacent les anciennes tables
-- (donc aussi les parties sauvegardées). Retire-les si tu veux garder
-- des données existantes.
-- ============================================================

CREATE DATABASE IF NOT EXISTS golden_keyboard
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE golden_keyboard;

-- ------------------------------------------------------------
-- Nettoyage (ordre inverse des dépendances)
-- ------------------------------------------------------------
DROP TABLE IF EXISTS POSER;
DROP TABLE IF EXISTS REPONSE;
DROP TABLE IF EXISTS ETAPE;
DROP TABLE IF EXISTS QUESTION;
DROP TABLE IF EXISTS PARTIE;
DROP TABLE IF EXISTS CATEGORIE;
DROP TABLE IF EXISTS JOUEUR;

-- ------------------------------------------------------------
-- Schéma
-- ------------------------------------------------------------

-- Un joueur = un nom unique (insensible à la casse avec cette collation)
CREATE TABLE JOUEUR (
  id_joueur  INT AUTO_INCREMENT PRIMARY KEY,
  nom_joueur VARCHAR(16) NOT NULL UNIQUE
) ENGINE = InnoDB;

-- Une ligne par partie, mise à jour (UPDATE) à chaque sauvegarde :
-- jamais de doublon pour une même partie.
-- statut_partie : FALSE = en cours (reprenable), TRUE = terminée
-- resultat_partie : NULL tant que la partie est en cours
CREATE TABLE PARTIE (
  id_partie       INT AUTO_INCREMENT PRIMARY KEY,
  id_joueur       INT NOT NULL,
  score_total     INT NOT NULL DEFAULT 0,
  statut_partie   BOOLEAN NOT NULL DEFAULT FALSE,
  resultat_partie ENUM('defaite', 'sans_clavier', 'victoire') NULL,
  date_sauvegarde DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_joueur) REFERENCES JOUEUR(id_joueur),
  CHECK (score_total BETWEEN 0 AND 135),
  CHECK ((statut_partie = 0 AND resultat_partie IS NULL)
      OR (statut_partie = 1 AND resultat_partie IS NOT NULL))
) ENGINE = InnoDB;

CREATE TABLE CATEGORIE (
  id_categorie INT AUTO_INCREMENT PRIMARY KEY,
  nom_theme    VARCHAR(100) NOT NULL UNIQUE
) ENGINE = InnoDB;

-- Une étape = 20 questions d'une catégorie, OU un mini-boss (5 questions),
-- OU le boss final (10 questions, id_categorie NULL car mélange des thèmes).
-- nb_bonnes_reponses : compteur de l'étape (11/20, 3/5, 6/10 pour réussir)
-- statut_etape : FALSE = en cours, TRUE = terminée
-- Une catégorie est "terminée" quand son étape 'mini_boss' est réussie.
CREATE TABLE ETAPE (
  id_etape           INT AUTO_INCREMENT PRIMARY KEY,
  id_partie          INT NOT NULL,
  id_categorie       INT NULL,
  type_etape         ENUM('categorie', 'mini_boss', 'boss_final') NOT NULL,
  nb_bonnes_reponses INT NOT NULL DEFAULT 0,
  statut_etape       BOOLEAN NOT NULL DEFAULT FALSE,
  FOREIGN KEY (id_partie)    REFERENCES PARTIE(id_partie) ON DELETE CASCADE,
  FOREIGN KEY (id_categorie) REFERENCES CATEGORIE(id_categorie),
  UNIQUE (id_partie, type_etape, id_categorie),
  CHECK ((type_etape = 'boss_final' AND id_categorie IS NULL)
      OR (type_etape <> 'boss_final' AND id_categorie IS NOT NULL))
) ENGINE = InnoDB;

-- L'énoncé seul : les réponses sont dans la table REPONSE
CREATE TABLE QUESTION (
  id_question  INT AUTO_INCREMENT PRIMARY KEY,
  id_categorie INT NOT NULL,
  enonce       VARCHAR(500) NOT NULL,
  FOREIGN KEY (id_categorie) REFERENCES CATEGORIE(id_categorie)
) ENGINE = InnoDB;

-- 3 réponses par question.
-- numero_reponse (1, 2 ou 3) = ce que le joueur tape dans le terminal.
-- est_bonne : TRUE pour la bonne réponse, FALSE pour les 2 fausses.
CREATE TABLE REPONSE (
  id_question    INT NOT NULL,
  numero_reponse TINYINT NOT NULL,
  texte_reponse  VARCHAR(255) NOT NULL,
  est_bonne      BOOLEAN NOT NULL,
  PRIMARY KEY (id_question, numero_reponse),
  FOREIGN KEY (id_question) REFERENCES QUESTION(id_question) ON DELETE CASCADE,
  CHECK (numero_reponse BETWEEN 1 AND 3)
) ENGINE = InnoDB;

-- Questions posées dans une étape, dans l'ordre, avec la réponse du joueur.
-- numero_choisi NULL = question pas encore répondue (reprise : on repart
-- de la première question de l'étape dont numero_choisi est NULL).
-- Bonne ou mauvaise ? -> jointure avec REPONSE.est_bonne.
CREATE TABLE POSER (
  id_etape      INT NOT NULL,
  id_question   INT NOT NULL,
  ordre         TINYINT NOT NULL,
  numero_choisi TINYINT NULL,
  PRIMARY KEY (id_etape, id_question),
  UNIQUE (id_etape, ordre),
  FOREIGN KEY (id_etape)    REFERENCES ETAPE(id_etape) ON DELETE CASCADE,
  FOREIGN KEY (id_question) REFERENCES QUESTION(id_question),
  FOREIGN KEY (id_question, numero_choisi)
    REFERENCES REPONSE(id_question, numero_reponse)
) ENGINE = InnoDB;

-- ------------------------------------------------------------
-- Catégories
-- ------------------------------------------------------------
INSERT INTO CATEGORIE (id_categorie, nom_theme) VALUES
  (1, 'Algorithmes'),
  (2, 'Métiers de l''informatique'),
  (3, 'Logique'),
  (4, 'Culture générale 1 — français & cinéma'),
  (5, 'Culture générale 2 — musique & jeux');

-- ------------------------------------------------------------
-- Catégorie 1 : Algorithmes (30 questions)
-- ------------------------------------------------------------
INSERT INTO QUESTION (id_question, id_categorie, enonce) VALUES
  (1, 1, 'Quel mot-cle Python permet de definir une fonction ?'),
  (2, 1, 'A quel indice se trouve le premier element d''une liste Python ?'),
  (3, 1, 'Combien de fois cette boucle s''execute-t-elle ?  for i in range(5):'),
  (4, 1, 'Que vaut 10 % 3 en Python ?'),
  (5, 1, 'Que vaut 2 ** 3 en Python ?'),
  (6, 1, 'Que renvoie len([10, 20, 30]) ?'),
  (7, 1, 'Quelle structure repete un bloc tant qu''une condition est vraie ?'),
  (8, 1, 'Quelle structure de donnees fonctionne en "dernier entre, premier sorti" ?'),
  (9, 1, 'Quel est le principe d''une file (queue) ?'),
  (10, 1, 'Quel caractere permet d''ecrire un commentaire en Python ?'),
  (11, 1, 'Lequel de ces types n''existe PAS en Python ?'),
  (12, 1, 'Quel est le resultat de [1, 2, 3] + [4, 5] ?'),
  (13, 1, 'Que renvoie [1, 2, 3, 4][1:3] ?'),
  (14, 1, 'Qu''est-ce qu''une fonction recursive ?'),
  (15, 1, 'Quand une boucle while devient-elle infinie ?'),
  (16, 1, 'A chaque etape, la recherche dichotomique divise la liste recherchee...'),
  (17, 1, 'Quelle est la complexite de la recherche dichotomique dans une liste de n elements ?'),
  (18, 1, 'Quelle est la complexite (pire cas) du tri a bulle ?'),
  (19, 1, 'Quelle est la complexite du tri fusion (merge sort) ?'),
  (20, 1, 'Dans un organigramme, que represente un losange ?'),
  (21, 1, 'A quoi sert le pseudo-code ?'),
  (22, 1, 'Quel est le role de l''instruction return dans une fonction ?'),
  (23, 1, 'En Python, que vaut bool(0) ?'),
  (24, 1, 'Quel mot-cle Python permet d''ajouter une condition supplementaire (sinon si) ?'),
  (25, 1, 'Quel conteneur Python stocke des paires cle / valeur ?'),
  (26, 1, 'Lequel de ces types Python ne peut PAS etre modifie apres sa creation ?'),
  (27, 1, 'Que fait la methode append() sur une liste ?'),
  (28, 1, 'Quel est le resultat de type(3.14) ?'),
  (29, 1, 'La recherche dichotomique fonctionne uniquement si la liste est...'),
  (30, 1, 'A quoi sert l''operateur modulo (%) ?');

INSERT INTO REPONSE (id_question, numero_reponse, texte_reponse, est_bonne) VALUES
  (1, 1, 'function', FALSE),
  (1, 2, 'def', TRUE),
  (1, 3, 'func', FALSE),
  (2, 1, '1', FALSE),
  (2, 2, 'Le premier element n''a pas d''indice', FALSE),
  (2, 3, '0', TRUE),
  (3, 1, '6', FALSE),
  (3, 2, '4', FALSE),
  (3, 3, '5', TRUE),
  (4, 1, '1', TRUE),
  (4, 2, '3', FALSE),
  (4, 3, '0', FALSE),
  (5, 1, '6', FALSE),
  (5, 2, '8', TRUE),
  (5, 3, '9', FALSE),
  (6, 1, '30', FALSE),
  (6, 2, '3', TRUE),
  (6, 3, '2', FALSE),
  (7, 1, 'while', TRUE),
  (7, 2, 'for', FALSE),
  (7, 3, 'if', FALSE),
  (8, 1, 'La file (queue)', FALSE),
  (8, 2, 'Le tableau', FALSE),
  (8, 3, 'La pile (stack)', TRUE),
  (9, 1, 'Le dernier entre sort en premier', FALSE),
  (9, 2, 'Le premier entre sort en premier', TRUE),
  (9, 3, 'Les elements sortent au hasard', FALSE),
  (10, 1, '//', FALSE),
  (10, 2, '#', TRUE),
  (10, 3, '--', FALSE),
  (11, 1, 'arr', TRUE),
  (11, 2, 'int', FALSE),
  (11, 3, 'str', FALSE),
  (12, 1, '[1, 2, 3]', FALSE),
  (12, 2, 'Erreur', FALSE),
  (12, 3, '[1, 2, 3, 4, 5]', TRUE),
  (13, 1, '[2, 3]', TRUE),
  (13, 2, '[1, 2, 3]', FALSE),
  (13, 3, '[2, 3, 4]', FALSE),
  (14, 1, 'Une fonction qui s''appelle elle-meme', TRUE),
  (14, 2, 'Une fonction appelee plusieurs fois dans une boucle', FALSE),
  (14, 3, 'Une fonction copiee dans le programme', FALSE),
  (15, 1, 'Quand la condition ne devient jamais fausse', TRUE),
  (15, 2, 'Quand la condition est fausse des le depart', FALSE),
  (15, 3, 'Quand elle contient un return', FALSE),
  (16, 1, 'En trois parties', FALSE),
  (16, 2, 'En deux moities', TRUE),
  (16, 3, 'De facon aleatoire', FALSE),
  (17, 1, 'O(n)', FALSE),
  (17, 2, 'O(n^2)', FALSE),
  (17, 3, 'O(log n)', TRUE),
  (18, 1, 'O(n^2)', TRUE),
  (18, 2, 'O(n)', FALSE),
  (18, 3, 'O(n log n)', FALSE),
  (19, 1, 'O(1)', FALSE),
  (19, 2, 'O(n log n)', TRUE),
  (19, 3, 'O(n^2)', FALSE),
  (20, 1, 'Un test / une condition', TRUE),
  (20, 2, 'Une action', FALSE),
  (20, 3, 'Le debut du programme', FALSE),
  (21, 1, 'A decrire un algorithme simplement, sans syntaxe imposee', TRUE),
  (21, 2, 'A compiler le programme plus vite', FALSE),
  (21, 3, 'A afficher l''interface', FALSE),
  (22, 1, 'Afficher le resultat a l''ecran', FALSE),
  (22, 2, 'Renvoyer une valeur a l''appelant', TRUE),
  (22, 3, 'Arreter definitivement le programme', FALSE),
  (23, 1, 'True', FALSE),
  (23, 2, 'Erreur', FALSE),
  (23, 3, 'False', TRUE),
  (24, 1, 'elseif', FALSE),
  (24, 2, 'elif', TRUE),
  (24, 3, 'else if', FALSE),
  (25, 1, 'Le dictionnaire', TRUE),
  (25, 2, 'La liste', FALSE),
  (25, 3, 'Le tuple', FALSE),
  (26, 1, 'La liste', FALSE),
  (26, 2, 'Le dictionnaire', FALSE),
  (26, 3, 'Le tuple', TRUE),
  (27, 1, 'Elle trie la liste', FALSE),
  (27, 2, 'Elle ajoute un element a la fin', TRUE),
  (27, 3, 'Elle supprime le dernier element', FALSE),
  (28, 1, '<class ''float''>', TRUE),
  (28, 2, '<class ''int''>', FALSE),
  (28, 3, '<class ''str''>', FALSE),
  (29, 1, 'Triee', TRUE),
  (29, 2, 'Sans doublons', FALSE),
  (29, 3, 'De taille paire', FALSE),
  (30, 1, 'A faire la division entiere', FALSE),
  (30, 2, 'A donner le reste de la division entiere', TRUE),
  (30, 3, 'A mettre un nombre au carre', FALSE);

-- ------------------------------------------------------------
-- Catégorie 2 : Métiers de l'informatique (30 questions)
-- ------------------------------------------------------------
INSERT INTO QUESTION (id_question, id_categorie, enonce) VALUES
  (31, 2, 'Quel est le role principal d''un developpeur web ?'),
  (32, 2, 'Que designe l''abreviation DBA ?'),
  (33, 2, 'Un administrateur systeme (admin sys) est charge de...'),
  (34, 2, 'Quel métier verifie la qualite d''une application avant sa mise en production ?'),
  (35, 2, 'Quel metier protege un systeme d''information contre les cyberattaques ?'),
  (36, 2, 'Quel est le role d''un chef de projet informatique ?'),
  (37, 2, 'Un data scientist travaille principalement avec...'),
  (38, 2, 'Le technicien helpdesk sert a...'),
  (39, 2, 'Le DevOps est un metier a la croisee de...'),
  (40, 2, 'Un developpeur front-end travaille sur...'),
  (41, 2, 'Un developpeur full-stack maitrise...'),
  (42, 2, 'SCRUM est...'),
  (43, 2, 'Quel est le role du Scrum Master ?'),
  (44, 2, 'En Scrum, qui priorise le produit (product backlog) ?'),
  (45, 2, 'Que designe l''abreviation DSI ?'),
  (46, 2, 'Le CTO d''une entreprise est...'),
  (47, 2, 'Un freelance est...'),
  (48, 2, 'Quel est le role de la CNIL ?'),
  (49, 2, 'Le RGPD est...'),
  (50, 2, 'En gestion de projet, la "recette" sert a...'),
  (51, 2, 'La mise en production, c''est...'),
  (52, 2, 'Dans un projet, le MOA (maitre d''ouvrage) est...'),
  (53, 2, 'Le MOE (maitre d''oeuvre) est...'),
  (54, 2, 'Un UX designer travaille sur...'),
  (55, 2, 'Un diagramme de cas d''utilisation est un diagramme...'),
  (56, 2, 'Le document qui decrit les besoins et contraintes d''un projet s''appelle...'),
  (57, 2, 'Git sert a...'),
  (58, 2, 'Un technicien de maintenance informatique sur site...'),
  (59, 2, 'Quel est typiquement le premier poste apres un BTS/BUT informatique ?'),
  (60, 2, 'La dette technique designe...');

INSERT INTO REPONSE (id_question, numero_reponse, texte_reponse, est_bonne) VALUES
  (31, 1, 'Creer et maintenir des applications / sites web', TRUE),
  (31, 2, 'Reparer les ordinateurs des utilisateurs', FALSE),
  (31, 3, 'Configurer les routeurs du reseau', FALSE),
  (32, 1, 'Database Backup Agent', FALSE),
  (32, 2, 'Data Base Analyst', FALSE),
  (32, 3, 'Administrateur de bases de donnees', TRUE),
  (33, 1, 'La creation des interfaces graphiques', FALSE),
  (33, 2, 'Gerer les serveurs et l''infrastructure', TRUE),
  (33, 3, 'La redaction des manuels utilisateurs', FALSE),
  (34, 1, 'Le testeur / QA', TRUE),
  (34, 2, 'Le webdesigner', FALSE),
  (34, 3, 'Le technicien helpdesk', FALSE),
  (35, 1, 'UX designer', FALSE),
  (35, 2, 'Ingenieur cybersecurite', TRUE),
  (35, 3, 'Data scientist', FALSE),
  (36, 1, 'Coder les fonctionnalites les plus difficiles', FALSE),
  (36, 2, 'Planifier, coordonner et livrer le projet dans les delais et budgets', TRUE),
  (36, 3, 'Installer les logiciels sur les postes', FALSE),
  (37, 1, 'De la donnee (analyse, modeles, statistiques)', TRUE),
  (37, 2, 'Des cables reseau', FALSE),
  (37, 3, 'Des imprimantes', FALSE),
  (38, 1, 'Reparer les ecrans en atelier', FALSE),
  (38, 2, 'Developper des jeux video', FALSE),
  (38, 3, 'Assister les utilisateurs par telephone / tickets', TRUE),
  (39, 1, 'La comptabilite et l''informatique', FALSE),
  (39, 2, 'La conception graphique et du developpement', FALSE),
  (39, 3, 'Developpement et exploitation (livraison continue)', TRUE),
  (40, 1, 'La base de donnees', FALSE),
  (40, 2, 'La partie visible de l''application (interface)', TRUE),
  (40, 3, 'Les cotes serveur', FALSE),
  (41, 1, 'Uniquement le reseau', FALSE),
  (41, 2, 'Le front-end et le back-end', TRUE),
  (41, 3, 'Seulement la base de donnees', FALSE),
  (42, 1, 'Un langage de programmation', FALSE),
  (42, 2, 'Une methode agile de gestion de projet', TRUE),
  (42, 3, 'Un logiciel de gestion de taches', FALSE),
  (43, 1, 'Il s''assure que l''equipe applique la methode Scrum', TRUE),
  (43, 2, 'Il valide le budget du projet', FALSE),
  (43, 3, 'Il choisit les technologies utilisees', FALSE),
  (44, 1, 'Le Scrum Master', FALSE),
  (44, 2, 'Le Product Owner', TRUE),
  (44, 3, 'L''admin systeme', FALSE),
  (45, 1, 'Direction des Systemes d''Information', TRUE),
  (45, 2, 'Donnees Sécurisees Informatisees', FALSE),
  (45, 3, 'Diplome de Specialistes en Informatique', FALSE),
  (46, 1, 'Le directeur technique', TRUE),
  (46, 2, 'Le directeur financier', FALSE),
  (46, 3, 'Le responsable des ressources humaines', FALSE),
  (47, 1, 'Un fonctionnaire', FALSE),
  (47, 2, 'Un salarie d''une grande ESN', FALSE),
  (47, 3, 'Un travailleur independant', TRUE),
  (48, 1, 'Immatriculer les entreprises informatiques', FALSE),
  (48, 2, 'Veiller au respect des donnees personnelles en France', TRUE),
  (48, 3, 'Certifier les diplomes informatiques', FALSE),
  (49, 1, 'Une norme de securite reseau', FALSE),
  (49, 2, 'Un reglement europeen sur la protection des donnees personnelles', TRUE),
  (49, 3, 'Un logiciel libre de gestion de projet', FALSE),
  (50, 1, 'Verifier que le logiciel repond au cahier des charges avant la livraison', TRUE),
  (50, 2, 'Payer les salaires des developpeurs', FALSE),
  (50, 3, 'Tester la vitesse des serveurs', FALSE),
  (51, 1, 'Supprimer les donnees de test', FALSE),
  (51, 2, 'Developper en local', FALSE),
  (51, 3, 'Installer l''application sur les serveurs pour les vrais utilisateurs', TRUE),
  (52, 1, 'Le client qui exprime le besoin', TRUE),
  (52, 2, 'L''equipe qui realise le logiciel', FALSE),
  (52, 3, 'Le fournisseur de serveurs', FALSE),
  (53, 1, 'Le client final', FALSE),
  (53, 2, 'Celui qui realise techniquement le projet', TRUE),
  (53, 3, 'L''utilisateur principal', FALSE),
  (54, 1, 'Le choix du systeme de gestion de bases de donnees', FALSE),
  (54, 2, 'L''experience et le parcours de l''utilisateur', TRUE),
  (54, 3, 'La facturation du projet', FALSE),
  (55, 1, 'UML', TRUE),
  (55, 2, 'De type Gantt', FALSE),
  (55, 3, 'De flux réseau', FALSE),
  (56, 1, 'Le proces-verbal', FALSE),
  (56, 2, 'Le cahier des charges', TRUE),
  (56, 3, 'Le reglement de stage', FALSE),
  (57, 1, 'Gerer les versions du code source', TRUE),
  (57, 2, 'Dessiner des interfaces', FALSE),
  (57, 3, 'Chiffrer les emails', FALSE),
  (58, 1, 'Deplace et repare le materiel chez les utilisateurs', TRUE),
  (58, 2, 'Concoit des algorithmes de cryptage', FALSE),
  (58, 3, 'Redige la documentation juridique', FALSE),
  (59, 1, 'Chef de projet', FALSE),
  (59, 2, 'Directeur informatique', FALSE),
  (59, 3, 'Developpeur / technicien junior', TRUE),
  (60, 1, 'Les factures impayees du fournisseur cloud', FALSE),
  (60, 2, 'Les compromis de code qui rendent la maintenance plus difficile', TRUE),
  (60, 3, 'Le pret bancaire finance le projet', FALSE);

-- ------------------------------------------------------------
-- Catégorie 3 : Logique (30 questions)
-- ------------------------------------------------------------
INSERT INTO QUESTION (id_question, id_categorie, enonce) VALUES
  (61, 3, 'Complete la suite : 2, 4, 6, 8, ...'),
  (62, 3, 'Complete la suite (Fibonacci) : 1, 1, 2, 3, 5, ...'),
  (63, 3, 'Complete la suite : 3, 6, 12, 24, ...'),
  (64, 3, 'Complete la suite : 1, 4, 9, 16, ...'),
  (65, 3, 'Complete la suite : 100, 99, 97, 94, ...'),
  (66, 3, 'Complete la suite de lettres : A, C, E, G, ...'),
  (67, 3, '3 imprimantes impriment 3 feuilles en 3 minutes. Combien de temps pour 100 imprimantes et 100 feuilles ?'),
  (68, 3, 'Un medecin donne 3 cachets a prendre toutes les 30 minutes. Duree totale du traitement ?'),
  (69, 3, 'Vous avez 7 pommes et vous en prenez 3. Combien de pommes avez-vous ?'),
  (70, 3, 'Tous les developpeurs sont logiques. Certains etudiants sont developpeurs. Que peut-on conclure ?'),
  (71, 3, 'Que nie la phrase "Tous les chats sont noirs" ?'),
  (72, 3, 'En logique booleenne, que vaut 1 AND 0 ?'),
  (73, 3, 'En logique booleenne, que vaut 0 OR 1 ?'),
  (74, 3, 'Que vaut NOT 1 ?'),
  (75, 3, 'Que vaut 1 XOR 1 (OU exclusif) ?'),
  (76, 3, 'Combien de lignes dans la table de verite de 3 variables booleennes ?'),
  (77, 3, 'Dans une course, vous doublez le 2e. A quelle place etes-vous ?'),
  (78, 3, 'Complete la suite (cubes) : 1, 8, 27, 64, ...'),
  (79, 3, 'Complete la suite : 2, 6, 12, 20, ...'),
  (80, 3, 'Complete la suite : 1, 2, 4, 8, 16, ...'),
  (81, 3, 'Complete la suite de lettres a rebours : Z, X, V, T, ...'),
  (82, 3, 'Complete la suite : 5, 11, 23, 47, ... (x2 + 1)'),
  (83, 3, 'Luc est plus grand que Ben, Ben est plus grand que Tom. Qui est le plus petit ?'),
  (84, 3, 'S''il pleut alors le sol est mouille. Le sol est mouille. Pleut-il forcement ?'),
  (85, 3, 'Un fermier a 17 moutons. Tous meurent sauf 9. Combien en reste-t-il ?'),
  (86, 3, 'Combien de mois de l''annee ont au moins 28 jours ?'),
  (87, 3, 'Combien de fois peut-on retirer 10 de 100 ?'),
  (88, 3, 'Que vaut le nombre binaire 1010 en decimal ?'),
  (89, 3, 'Que vaut le nombre binaire 111 en decimal ?'),
  (90, 3, 'Complete la suite : 7, 14, 28, 56, ...');

INSERT INTO REPONSE (id_question, numero_reponse, texte_reponse, est_bonne) VALUES
  (61, 1, '12', FALSE),
  (61, 2, '10', TRUE),
  (61, 3, '9', FALSE),
  (62, 1, '8', TRUE),
  (62, 2, '7', FALSE),
  (62, 3, '6', FALSE),
  (63, 1, '30', FALSE),
  (63, 2, '36', FALSE),
  (63, 3, '48', TRUE),
  (64, 1, '25', TRUE),
  (64, 2, '20', FALSE),
  (64, 3, '36', FALSE),
  (65, 1, '92', FALSE),
  (65, 2, '90', TRUE),
  (65, 3, '88', FALSE),
  (66, 1, 'H', FALSE),
  (66, 2, 'J', FALSE),
  (66, 3, 'I', TRUE),
  (67, 1, '3 minutes', TRUE),
  (67, 2, '100 minutes', FALSE),
  (67, 3, '300 minutes', FALSE),
  (68, 1, '30 minutes', FALSE),
  (68, 2, '1 minute', TRUE),
  (68, 3, '1 h 30', FALSE),
  (69, 1, '3', TRUE),
  (69, 2, '4', FALSE),
  (69, 3, '10', FALSE),
  (70, 1, 'Tous les etudiants sont logiques', FALSE),
  (70, 2, 'Certains etudiants sont logiques', TRUE),
  (70, 3, 'Aucun etudiant n''est logique', FALSE),
  (71, 1, 'Aucun chat n''est noir', FALSE),
  (71, 2, 'Tous les chats ne sont pas noirs', FALSE),
  (71, 3, 'Il existe au moins un chat qui n''est pas noir', TRUE),
  (72, 1, '1', FALSE),
  (72, 2, '0', TRUE),
  (72, 3, '2', FALSE),
  (73, 1, '1', TRUE),
  (73, 2, '0', FALSE),
  (73, 3, 'Erreur', FALSE),
  (74, 1, '1', FALSE),
  (74, 2, '0', TRUE),
  (74, 3, '2', FALSE),
  (75, 1, '0', TRUE),
  (75, 2, '1', FALSE),
  (75, 3, '2', FALSE),
  (76, 1, '6', FALSE),
  (76, 2, '3', FALSE),
  (76, 3, '8', TRUE),
  (77, 1, '1er', FALSE),
  (77, 2, '2e', TRUE),
  (77, 3, '3e', FALSE),
  (78, 1, '100', FALSE),
  (78, 2, '125', TRUE),
  (78, 3, '81', FALSE),
  (79, 1, '30', TRUE),
  (79, 2, '28', FALSE),
  (79, 3, '24', FALSE),
  (80, 1, '24', FALSE),
  (80, 2, '64', FALSE),
  (80, 3, '32', TRUE),
  (81, 1, 'Q', FALSE),
  (81, 2, 'S', FALSE),
  (81, 3, 'R', TRUE),
  (82, 1, '95', TRUE),
  (82, 2, '94', FALSE),
  (82, 3, '71', FALSE),
  (83, 1, 'Tom', TRUE),
  (83, 2, 'Luc', FALSE),
  (83, 3, 'Ben', FALSE),
  (84, 1, 'Non, pas necessairement', TRUE),
  (84, 2, 'Oui, forcement', FALSE),
  (84, 3, 'Il ne pleut jamais', FALSE),
  (85, 1, '8', FALSE),
  (85, 2, '9', TRUE),
  (85, 3, '17', FALSE),
  (86, 1, '1', FALSE),
  (86, 2, '12', TRUE),
  (86, 3, '6', FALSE),
  (87, 1, '10 fois', FALSE),
  (87, 2, '9 fois', FALSE),
  (87, 3, '1 fois', TRUE),
  (88, 1, '10', TRUE),
  (88, 2, '5', FALSE),
  (88, 3, '8', FALSE),
  (89, 1, '6', FALSE),
  (89, 2, '7', TRUE),
  (89, 3, '3', FALSE),
  (90, 1, '112', TRUE),
  (90, 2, '70', FALSE),
  (90, 3, '84', FALSE);

-- ------------------------------------------------------------
-- Catégorie 4 : Culture générale 1 — français & cinéma (30 questions)
-- ------------------------------------------------------------
INSERT INTO QUESTION (id_question, id_categorie, enonce) VALUES
  (91, 4, 'Qui a ecrit Les Miserables ?'),
  (92, 4, 'Qui a ecrit Le Petit Prince ?'),
  (93, 4, 'Quel roi de France a fait amenager le chateau de Versailles ?'),
  (94, 4, 'Qui est l''auteur du Cid ?'),
  (95, 4, 'Qui a ecrit Germinal ?'),
  (96, 4, 'Qui a ecrit L''Etranger ?'),
  (97, 4, 'Qui a ecrit Cyrano de Bergerac ?'),
  (98, 4, 'En quelle annee a debute la Revolution francaise ?'),
  (99, 4, 'Qui est le premier empereur des Francais ?'),
  (100, 4, 'Qui a compose la Marseillaise ?'),
  (101, 4, 'Quel est le plus long fleuve entierement en France ?'),
  (102, 4, 'Quelle est la capitale de l''Australie ?'),
  (103, 4, 'Qui a ecrit Les Fleurs du Mal ?'),
  (104, 4, 'Quelle est la fete nationale francaise ?'),
  (105, 4, 'Quel est le point culminant de la France ?'),
  (106, 4, 'Qui a realise les films Titanic et Avatar ?'),
  (107, 4, 'Qui a realise le film Star Wars (1977) ?'),
  (108, 4, 'Qui joue Jack Sparrow dans Pirates des Caraibes ?'),
  (109, 4, 'Quel studio d''animation a produit Toy Story ?'),
  (110, 4, 'Combien y a-t-il de nains dans Blanche-Neige ?'),
  (111, 4, 'Quel film coreen a gagne l''Oscar du meilleur film en 2020 ?'),
  (112, 4, 'Dans Matrix, Neo prend la pilule...'),
  (113, 4, 'Qui joue Harry Potter au cinema ?'),
  (114, 4, 'Qui a realise Inception et Interstellar ?'),
  (115, 4, 'Qui a realise Pulp Fiction ?'),
  (116, 4, 'Qui joue dans Intouchables (2011) ?'),
  (117, 4, 'Qui a realise le film Bienvenue chez les Ch''tis (2008) ?'),
  (118, 4, 'Quelle salle de cinema francaise est celebre pour son festival et sa Palme d''or ?'),
  (119, 4, 'Qui a realise la trilogie Le Seigneur des Anneaux au cinema ?'),
  (120, 4, 'Dans Le Petit Prince, ou le narrateur est-il arrive au debut du recit ?');

INSERT INTO REPONSE (id_question, numero_reponse, texte_reponse, est_bonne) VALUES
  (91, 1, 'Emile Zola', FALSE),
  (91, 2, 'Victor Hugo', TRUE),
  (91, 3, 'Albert Camus', FALSE),
  (92, 1, 'Antoine de Saint-Exupery', TRUE),
  (92, 2, 'Moliere', FALSE),
  (92, 3, 'Jules Verne', FALSE),
  (93, 1, 'Louis XIV', TRUE),
  (93, 2, 'Charlemagne', FALSE),
  (93, 3, 'Francois Ier', FALSE),
  (94, 1, 'Moliere', FALSE),
  (94, 2, 'Victor Hugo', FALSE),
  (94, 3, 'Pierre Corneille', TRUE),
  (95, 1, 'Marcel Pagnol', FALSE),
  (95, 2, 'Emile Zola', TRUE),
  (95, 3, 'Gustave Flaubert', FALSE),
  (96, 1, 'Jean-Paul Sartre', FALSE),
  (96, 2, 'Albert Camus', TRUE),
  (96, 3, 'Andre Gide', FALSE),
  (97, 1, 'Edmond Rostand', TRUE),
  (97, 2, 'Victor Hugo', FALSE),
  (97, 3, 'Alfred de Musset', FALSE),
  (98, 1, '1789', TRUE),
  (98, 2, '1815', FALSE),
  (98, 3, '1848', FALSE),
  (99, 1, 'Louis XVI', FALSE),
  (99, 2, 'Charlemagne', FALSE),
  (99, 3, 'Napoleon Bonaparte', TRUE),
  (100, 1, 'Wolfgang Amadeus Mozart', FALSE),
  (100, 2, 'Rouget de Lisle', TRUE),
  (100, 3, 'Claude Debussy', FALSE),
  (101, 1, 'La Seine', FALSE),
  (101, 2, 'Le Rhone', FALSE),
  (101, 3, 'La Loire', TRUE),
  (102, 1, 'Sydney', FALSE),
  (102, 2, 'Canberra', TRUE),
  (102, 3, 'Melbourne', FALSE),
  (103, 1, 'Charles Baudelaire', TRUE),
  (103, 2, 'Paul Verlaine', FALSE),
  (103, 3, 'Arthur Rimbaud', FALSE),
  (104, 1, 'Le 14 juillet', TRUE),
  (104, 2, 'Le 11 novembre', FALSE),
  (104, 3, 'Le 1er mai', FALSE),
  (105, 1, 'Le Mont Blanc', TRUE),
  (105, 2, 'Le Pic du Midi', FALSE),
  (105, 3, 'Le Puy de Dome', FALSE),
  (106, 1, 'Steven Spielberg', FALSE),
  (106, 2, 'Christopher Nolan', FALSE),
  (106, 3, 'James Cameron', TRUE),
  (107, 1, 'George Lucas', TRUE),
  (107, 2, 'Steven Spielberg', FALSE),
  (107, 3, 'Ridley Scott', FALSE),
  (108, 1, 'Brad Pitt', FALSE),
  (108, 2, 'Johnny Depp', TRUE),
  (108, 3, 'Orlando Bloom', FALSE),
  (109, 1, 'Pixar', TRUE),
  (109, 2, 'DreamWorks', FALSE),
  (109, 3, 'Studio Ghibli', FALSE),
  (110, 1, '6', FALSE),
  (110, 2, '9', FALSE),
  (110, 3, '7', TRUE),
  (111, 1, 'Oldboy', FALSE),
  (111, 2, 'Parasite', TRUE),
  (111, 3, 'Snowpiercer', FALSE),
  (112, 1, 'Rouge', TRUE),
  (112, 2, 'Bleue', FALSE),
  (112, 3, 'Aucune', FALSE),
  (113, 1, 'Rupert Grint', FALSE),
  (113, 2, 'Daniel Radcliffe', TRUE),
  (113, 3, 'Tom Felton', FALSE),
  (114, 1, 'Martin Scorsese', FALSE),
  (114, 2, 'Christopher Nolan', TRUE),
  (114, 3, 'Denis Villeneuve', FALSE),
  (115, 1, 'Quentin Tarantino', TRUE),
  (115, 2, 'David Fincher', FALSE),
  (115, 3, 'Guy Ritchie', FALSE),
  (116, 1, 'Omar Sy et Francois Cluzet', TRUE),
  (116, 2, 'Dany Boon et Kad Merad', FALSE),
  (116, 3, 'Jean Reno et Gerard Depardieu', FALSE),
  (117, 1, 'Dany Boon', TRUE),
  (117, 2, 'Alain Chabat', FALSE),
  (117, 3, 'Luc Besson', FALSE),
  (118, 1, 'Cannes', TRUE),
  (118, 2, 'Venise', FALSE),
  (118, 3, 'Berlin', FALSE),
  (119, 1, 'Peter Jackson', TRUE),
  (119, 2, 'Guillermo del Toro', FALSE),
  (119, 3, 'James Cameron', FALSE),
  (120, 1, 'Sur une ile', FALSE),
  (120, 2, 'Dans le desert', TRUE),
  (120, 3, 'Sur la Lune', FALSE);

-- ------------------------------------------------------------
-- Catégorie 5 : Culture générale 2 — musique & jeux (30 questions)
-- ------------------------------------------------------------
INSERT INTO QUESTION (id_question, id_categorie, enonce) VALUES
  (121, 5, 'Qui a compose Lettre a Elise ?'),
  (122, 5, 'Qui a compose Les Quatre Saisons ?'),
  (123, 5, 'Elvis Presley est une legende de quel style de musique ?'),
  (124, 5, 'Quel duo francais de musique electronique porte des casques ?'),
  (125, 5, 'Quel groupe a enregistre Bohemian Rhapsody ?'),
  (126, 5, 'Combien de touches compte un piano standard ?'),
  (127, 5, 'Quel compositeur autrichien est un enfant prodige, auteur de Don Giovanni ?'),
  (128, 5, 'Quel instrument joue generalement un batteur ?'),
  (129, 5, 'Que designe l''abreviation DJ ?'),
  (130, 5, 'Le saxophone est un instrument...'),
  (131, 5, 'A quelle vitesse tourne un vinyle 33 tours ?'),
  (132, 5, 'Le blues est ne...'),
  (133, 5, 'Quel groupe est auteur de l''album The Wall ?'),
  (134, 5, 'Quel artiste belge a chante Alors on danse ?'),
  (135, 5, 'Edith Piaf est celebre pour quelle chanson ?'),
  (136, 5, 'En quelle annee le jeu Pong est-il sorti ?'),
  (137, 5, 'Que mange Pac-Man dans le labyrinthe (outre les fantomes) ?'),
  (138, 5, 'Quel est le metier de Mario chez Nintendo ?'),
  (139, 5, 'Quelle entreprise fabrique la console PlayStation ?'),
  (140, 5, 'Dans quelle serie de jeux le heros Link apparait-il ?'),
  (141, 5, 'Qui a cree Minecraft (studio Mojang) ?'),
  (142, 5, 'Quel mode de jeu type fait s''affronter 100 joueurs sur une carte jusqu''au dernier ?'),
  (143, 5, 'Quels sont les premiers jeux Pokemon sortis sur Game Boy ?'),
  (144, 5, 'Quel type de jeu League of Legends est-il ?'),
  (145, 5, 'Que signifie FPS dans les jeux video ?'),
  (146, 5, 'Les pieces du Tetris (les tetrominos) sont composees de combien de carres ?'),
  (147, 5, 'Quel est le jeu de societe dont les pieces sont le pion, le cavalier, la tour et la dame ?'),
  (148, 5, 'Quel jeu de societe se joue sur un plateau avec 64 cases ?'),
  (149, 5, 'Au Scrabble, on forme des mots sur une grille. Combien de lettres compte l''alphabet francais ?'),
  (150, 5, 'Quel jeu est un "FPS" celebre ou l''on incarne Master Chief ?');

INSERT INTO REPONSE (id_question, numero_reponse, texte_reponse, est_bonne) VALUES
  (121, 1, 'Wolfgang Amadeus Mozart', FALSE),
  (121, 2, 'Ludwig van Beethoven', TRUE),
  (121, 3, 'Jean-Sebastien Bach', FALSE),
  (122, 1, 'Antonio Vivaldi', TRUE),
  (122, 2, 'Giuseppe Verdi', FALSE),
  (122, 3, 'Frederic Chopin', FALSE),
  (123, 1, 'Le rock (rock''n''roll)', TRUE),
  (123, 2, 'Le rap', FALSE),
  (123, 3, 'La techno', FALSE),
  (124, 1, 'Air', FALSE),
  (124, 2, 'Justice', FALSE),
  (124, 3, 'Daft Punk', TRUE),
  (125, 1, 'Queen', TRUE),
  (125, 2, 'The Beatles', FALSE),
  (125, 3, 'Pink Floyd', FALSE),
  (126, 1, '66', FALSE),
  (126, 2, '88', TRUE),
  (126, 3, '108', FALSE),
  (127, 1, 'Wolfgang Amadeus Mozart', TRUE),
  (127, 2, 'Richard Wagner', FALSE),
  (127, 3, 'Franz Schubert', FALSE),
  (128, 1, 'La batterie', TRUE),
  (128, 2, 'La basse', FALSE),
  (128, 3, 'Le piano', FALSE),
  (129, 1, 'Directeur Jazz', FALSE),
  (129, 2, 'Disque Jockey', TRUE),
  (129, 3, 'Danseur Junior', FALSE),
  (130, 1, 'A cordes', FALSE),
  (130, 2, 'A percussion', FALSE),
  (130, 3, 'A vent', TRUE),
  (131, 1, '33 tours par minute', TRUE),
  (131, 2, '45 tours par minute', FALSE),
  (131, 3, '78 tours par minute', FALSE),
  (132, 1, 'Dans le sud des Etats-Unis', TRUE),
  (132, 2, 'En Angleterre', FALSE),
  (132, 3, 'En Jamaique', FALSE),
  (133, 1, 'The Rolling Stones', FALSE),
  (133, 2, 'Led Zeppelin', FALSE),
  (133, 3, 'Pink Floyd', TRUE),
  (134, 1, 'Stromae', TRUE),
  (134, 2, 'MC Solaar', FALSE),
  (134, 3, 'Orelsan', FALSE),
  (135, 1, 'La Vie en rose', TRUE),
  (135, 2, 'Ne me quitte pas', FALSE),
  (135, 3, 'Les Champs-Elysees', FALSE),
  (136, 1, '1972', TRUE),
  (136, 2, '1985', FALSE),
  (136, 3, '1990', FALSE),
  (137, 1, 'Des gateaux', FALSE),
  (137, 2, 'Des pastilles', TRUE),
  (137, 3, 'Des fruits', FALSE),
  (138, 1, 'Plombier', TRUE),
  (138, 2, 'Medecin', FALSE),
  (138, 3, 'Mineur', FALSE),
  (139, 1, 'Nintendo', FALSE),
  (139, 2, 'Microsoft', FALSE),
  (139, 3, 'Sony', TRUE),
  (140, 1, 'Zelda', TRUE),
  (140, 2, 'Final Fantasy', FALSE),
  (140, 3, 'Metroid', FALSE),
  (141, 1, 'Markus "Notch" Persson', TRUE),
  (141, 2, 'Toby Fox', FALSE),
  (141, 3, 'Hidetaka Miyazaki', FALSE),
  (142, 1, 'Le battle royale', TRUE),
  (142, 2, 'Le speedrun', FALSE),
  (142, 3, 'Le match 3', FALSE),
  (143, 1, 'Rouge et Vert', TRUE),
  (143, 2, 'Or et Argent', FALSE),
  (143, 3, 'Rubis et Saphir', FALSE),
  (144, 1, 'FPS', FALSE),
  (144, 2, 'Sport', FALSE),
  (144, 3, 'MOBA', TRUE),
  (145, 1, 'Full Screen / First Shot Player', FALSE),
  (145, 2, 'First Person Shooter', TRUE),
  (145, 3, 'Frame Per Second', FALSE),
  (146, 1, '4 carres', TRUE),
  (146, 2, '6 triangles', FALSE),
  (146, 3, '5 hexagones', FALSE),
  (147, 1, 'Le jeu de dames', FALSE),
  (147, 2, 'Les echecs', TRUE),
  (147, 3, 'Le go', FALSE),
  (148, 1, 'Le Monopoly', FALSE),
  (148, 2, 'Le Scrabble', FALSE),
  (148, 3, 'Les echecs', TRUE),
  (149, 1, '26', TRUE),
  (149, 2, '24', FALSE),
  (149, 3, '28', FALSE),
  (150, 1, 'Halo', TRUE),
  (150, 2, 'Doom', FALSE),
  (150, 3, 'Counter-Strike', FALSE);

-- ============================================================
-- Vérification : doit renvoyer 0 ligne (chaque question a 3 réponses
-- dont exactement 1 vraie)
-- ============================================================
-- SELECT id_question, COUNT(*) AS nb_reponses, SUM(est_bonne) AS nb_bonnes
-- FROM REPONSE GROUP BY id_question
-- HAVING nb_reponses <> 3 OR nb_bonnes <> 1;

-- ============================================================
-- Requêtes utiles pour le programme (les ? sont les paramètres)
-- ============================================================
-- Tirer 20 questions d'une catégorie :
--   SELECT id_question FROM QUESTION WHERE id_categorie = ? ORDER BY RAND() LIMIT 20;
-- Question suivante d'une étape (position de reprise) :
--   SELECT q.id_question, q.enonce FROM POSER po
--   JOIN QUESTION q ON q.id_question = po.id_question
--   WHERE po.id_etape = ? AND po.numero_choisi IS NULL
--   ORDER BY po.ordre LIMIT 1;
-- Réponses à afficher (1, 2, 3) :
--   SELECT numero_reponse, texte_reponse FROM REPONSE
--   WHERE id_question = ? ORDER BY numero_reponse;
-- Vérifier la réponse tapée :
--   SELECT est_bonne FROM REPONSE WHERE id_question = ? AND numero_reponse = ?;
-- Sauvegarde après une réponse :
--   UPDATE POSER SET numero_choisi = ? WHERE id_etape = ? AND id_question = ?;
--   UPDATE ETAPE SET nb_bonnes_reponses = nb_bonnes_reponses + 1 WHERE id_etape = ?;  -- si bonne
--   UPDATE PARTIE SET score_total = score_total + 1, date_sauvegarde = NOW() WHERE id_partie = ?;
-- Classement (3 meilleurs joueurs, 1 seule ligne par joueur, égalité : plus récent d'abord) :
--   SELECT nom_joueur, score_total, date_sauvegarde FROM (
--     SELECT j.nom_joueur, p.score_total, p.date_sauvegarde,
--            ROW_NUMBER() OVER (PARTITION BY j.id_joueur
--                               ORDER BY p.score_total DESC, p.date_sauvegarde DESC) AS rn
--     FROM PARTIE p JOIN JOUEUR j ON j.id_joueur = p.id_joueur
--     WHERE p.statut_partie = 1) t
--   WHERE rn = 1 ORDER BY score_total DESC, date_sauvegarde DESC LIMIT 3;
-- Historique d'un joueur (parties terminées) :
--   SELECT p.* FROM PARTIE p JOIN JOUEUR j ON j.id_joueur = p.id_joueur
--   WHERE j.nom_joueur = ? AND p.statut_partie = 1 ORDER BY p.date_sauvegarde DESC;