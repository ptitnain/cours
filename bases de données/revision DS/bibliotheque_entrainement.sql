-- Base d'entraînement "bibliothèque" (même schéma que le test blanc, données inventées)
-- À coller dans https://sqliteonline.com ou DB Browser for SQLite, puis tester tes requêtes.
DROP TABLE IF EXISTS RESERVATIONS; DROP TABLE IF EXISTS EMPRUNTS; DROP TABLE IF EXISTS LIVRES;
DROP TABLE IF EXISTS UTILISATEURS; DROP TABLE IF EXISTS AUTEURS; DROP TABLE IF EXISTS CATEGORIES;

CREATE TABLE CATEGORIES (id_categorie INTEGER PRIMARY KEY, nom_categorie TEXT NOT NULL);
CREATE TABLE AUTEURS (id_auteur INTEGER PRIMARY KEY, nom TEXT NOT NULL, prenom TEXT);
CREATE TABLE LIVRES (
  id_livre INTEGER PRIMARY KEY, titre TEXT NOT NULL, annee_publication INTEGER,
  id_categorie INTEGER REFERENCES CATEGORIES(id_categorie),
  id_auteur INTEGER REFERENCES AUTEURS(id_auteur),
  disponible INTEGER DEFAULT 1 CHECK (disponible IN (0,1)));
CREATE TABLE UTILISATEURS (id_utilisateur INTEGER PRIMARY KEY, nom TEXT, prenom TEXT, email TEXT UNIQUE, date_inscription TEXT);
CREATE TABLE EMPRUNTS (id_emprunt INTEGER PRIMARY KEY,
  id_utilisateur INTEGER REFERENCES UTILISATEURS(id_utilisateur),
  id_livre INTEGER REFERENCES LIVRES(id_livre), date_emprunt TEXT, date_retour TEXT);
CREATE TABLE RESERVATIONS (id_reservation INTEGER PRIMARY KEY,
  id_utilisateur INTEGER REFERENCES UTILISATEURS(id_utilisateur),
  id_livre INTEGER REFERENCES LIVRES(id_livre), date_reservation TEXT);

INSERT INTO CATEGORIES VALUES (1,'Roman'),(2,'Science-fiction'),(3,'Poésie'),(4,'Histoire'),(5,'BD');
INSERT INTO AUTEURS VALUES (1,'Hugo','Victor'),(2,'Asimov','Isaac'),(3,'Baudelaire','Charles'),(4,'Zola','Emile'),(5,'Herbert','Frank'),(6,'Goscinny','René');
INSERT INTO LIVRES VALUES
 (1,'Les Misérables',1862,1,1,0),(2,'Notre-Dame de Paris',1831,1,1,1),(3,'Fondation',1951,2,2,0),
 (4,'Les Robots',1950,2,2,1),(5,'Les Fleurs du mal',1857,3,3,1),(6,'Germinal',1885,1,4,0),
 (7,'Dune',1965,2,5,1),(8,'Les Contemplations',1856,3,1,1),(9,'Astérix le Gaulois',1961,5,6,1),
 (10,'L''Assommoir',1877,1,4,1);
INSERT INTO UTILISATEURS VALUES
 (1,'Dupont','Alice','alice@mail.fr','2022-09-01'),(2,'Martin','Bob','bob@mail.fr','2022-10-15'),
 (3,'Durand','Chloé','chloe@mail.fr','2023-01-20'),(4,'Petit','David',NULL,'2023-02-11'),
 (5,'Dupont','Eric','eric@mail.fr','2023-05-30'),(6,'Leroy','Fanny','fanny@mail.fr','2024-01-08');
INSERT INTO EMPRUNTS VALUES
 (1,1,1,'2023-01-05','2023-01-20'),(2,1,3,'2023-02-10','2023-02-25'),(3,2,3,'2023-03-01','2023-03-10'),
 (4,2,6,'2023-03-15',NULL),(5,3,1,'2023-04-02','2023-04-30'),(6,1,7,'2023-04-10','2023-04-12'),
 (7,3,3,'2023-05-01',NULL),(8,5,2,'2023-06-12','2023-06-20'),(9,1,1,'2023-07-01',NULL),
 (10,2,5,'2023-07-15','2023-08-01'),(11,5,9,'2023-08-03','2023-08-05'),(12,3,6,'2023-09-09','2023-09-30');
INSERT INTO RESERVATIONS VALUES (1,4,1,'2023-07-02'),(2,6,3,'2023-05-02'),(3,2,1,'2023-07-05'),(4,4,6,'2023-03-20');
