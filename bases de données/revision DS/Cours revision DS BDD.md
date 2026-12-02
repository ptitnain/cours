# Révision DS Bases de données (TP sur machine, SQLite)

Basé sur ton cours CM2 (SQL), ton **TP2 cinéma**, tes **exercices supplémentaires** (base employees) et ton **test blanc** (bibliothèque).

**Comment t'entraîner** : ouvre https://sqliteonline.com (ou DB Browser for SQLite), colle le fichier `bibliotheque_entrainement.sql` (même schéma que le test blanc), exécute-le, puis fais les mini-exos. Les corrigés sont **à la fin**, ne regarde qu'après.

Schéma bibliothèque (rappel) :
- CATEGORIES (id_categorie, nom_categorie)
- AUTEURS (id_auteur, nom, prenom)
- LIVRES (id_livre, titre, annee_publication, #id_categorie, #id_auteur, disponible)
- UTILISATEURS (id_utilisateur, nom, prenom, email, date_inscription)
- EMPRUNTS (id_emprunt, #id_utilisateur, #id_livre, date_emprunt, date_retour)
- RESERVATIONS (id_reservation, #id_utilisateur, #id_livre, date_reservation)

---

## 0. La méthode pour CHAQUE question (le plus important)

Le correcteur exécute ta requête et compare **ligne par ligne** avec le résultat attendu. Donc :

1. **Lis les en-têtes du tableau « Résultat attendu »** : ce sont les colonnes à mettre, dans cet ordre. Même si l'énoncé en cite moins (Q4 du test blanc : 4 colonnes attendues).
2. **Regarde l'ordre des lignes** attendu : trié par quoi ? croissant/décroissant ? Pas trié du tout → pas d'ORDER BY.
3. **Doublons ?** Si une jointure peut faire répéter une ligne → `DISTINCT`.
4. Écris dans l'ordre logique : `FROM / JOIN` → `WHERE` → `GROUP BY` → `HAVING` → `SELECT` → `ORDER BY` → `LIMIT`.
5. **Attention aux pénalités** : au TP2, chaque essai raté t'a coûté 10 % (Q21 : 0,60/1 après 4 essais). Si le DS a une pénalité, **teste d'abord dans un bac à sable** (sqliteonline) avant de cliquer « Vérifier ».

Ordre d'écriture obligatoire d'une requête :

```sql
SELECT ...      -- colonnes (dans l'ordre des en-têtes)
FROM ...        -- table de départ
JOIN ... ON ... -- tables reliées par leurs clés
WHERE ...       -- filtre sur les LIGNES
GROUP BY ...    -- regroupement
HAVING ...      -- filtre sur les GROUPES (après agrégat)
ORDER BY ...    -- tri
LIMIT n;        -- toujours en dernier
```

---

## Lexique : chaque mot SQL, ce qu'il fait

### Le vocabulaire de base
| Mot | Ce que c'est |
|---|---|
| **base de données** | l'ensemble de toutes les tables (ex. « bibliothèque »). On ne la met **jamais** dans une requête. |
| **table** | un tableau (ex. `LIVRES`). C'est ce qu'on écrit après `FROM`. |
| **colonne** (attribut) | une case d'en-tête (ex. `titre`). C'est ce qu'on écrit après `SELECT`. |
| **ligne** (tuple, enregistrement) | une entrée du tableau (un livre précis). |
| **clé primaire** (souligné dans le schéma) | la colonne qui identifie chaque ligne de façon unique (ex. `id_livre`). |
| **clé étrangère** (`#` dans le schéma) | une colonne qui pointe vers la clé primaire d'une autre table (ex. `LIVRES.id_auteur` → `AUTEURS.id_auteur`). C'est elle qu'on utilise dans les jointures. |
| **NULL** | « valeur inconnue / vide ». Ce n'est ni 0 ni `''`. |
| **requête** | une phrase SQL qui finit par `;`. |

### Lire des données
| Mot-clé | Ce qu'il fait | Exemple |
|---|---|---|
| `SELECT` | choisit les **colonnes** à afficher | `SELECT titre, annee_publication` |
| `*` | toutes les colonnes | `SELECT *` |
| `FROM` | dit dans quelle **table** on cherche | `FROM LIVRES` |
| `WHERE` | garde seulement les **lignes** qui vérifient une condition | `WHERE annee_publication < 1900` |
| `AND` | les deux conditions doivent être vraies | `WHERE a = 1 AND b = 2` |
| `OR` | au moins une des deux est vraie | `WHERE a = 1 OR a = 2` |
| `NOT` | inverse la condition | `WHERE NOT disponible = 1` |
| `( )` | regroupe des conditions, comme en maths | `WHERE (a = 1 OR a = 3) AND b = 1` |
| `=  <>  !=  <  >  <=  >=` | égal, différent, différent, inférieur, supérieur, inf. ou égal, sup. ou égal | `WHERE nom <> 'Hugo'` |
| `BETWEEN x AND y` | entre x et y, **bornes comprises** | `WHERE annee_publication BETWEEN 1850 AND 1900` |
| `IN (...)` | la valeur est dans la liste | `WHERE id_categorie IN (1, 3)` |
| `NOT IN (...)` | la valeur n'est **pas** dans la liste | `WHERE id_livre NOT IN (SELECT id_livre FROM EMPRUNTS)` |
| `LIKE` | compare avec un motif | `WHERE nom LIKE 'H%'` |
| `%` (dans LIKE) | n'importe quelle suite de caractères (même vide) | `'H%'` = commence par H, `'%ard'` = finit par ard, `'%or%'` = contient or |
| `_` (dans LIKE) | exactement un caractère | `'_ugo'` = 4 lettres finissant par ugo |
| `IS NULL` | la case est vide | `WHERE email IS NULL` |
| `IS NOT NULL` | la case est remplie | `WHERE date_retour IS NOT NULL` |
| `AS` | renomme une colonne (ou une table) dans le résultat | `COUNT(*) AS total_emprunts` |
| `'texte'` | une chaîne de caractères, **apostrophes simples** | `WHERE nom = 'Hugo'` |
| `\|\|` | colle deux textes | `nom \|\| ' ' \|\| prenom` → `Hugo Victor` |
| `DISTINCT` | supprime les lignes **en double** du résultat | `SELECT DISTINCT nom FROM UTILISATEURS` |
| `ORDER BY` | trie le résultat | `ORDER BY nom` |
| `ASC` / `DESC` | croissant (par défaut) / décroissant | `ORDER BY annee_publication DESC` |
| `LIMIT n` | garde seulement les n premières lignes (toujours en dernier) | `LIMIT 3` |

### Relier plusieurs tables
| Mot-clé | Ce qu'il fait | Exemple |
|---|---|---|
| `JOIN` (= `INNER JOIN`) | colle deux tables, garde seulement les lignes qui ont une correspondance des deux côtés | `FROM LIVRES l JOIN AUTEURS a ON ...` |
| `ON` | dit **comment** relier les tables (clé étrangère = clé primaire) | `ON l.id_auteur = a.id_auteur` |
| `LEFT JOIN` | comme JOIN, mais garde **toutes** les lignes de la table de gauche, même sans correspondance (le reste est mis à NULL) | utilisateurs + leurs emprunts, y compris ceux qui n'en ont aucun |
| alias (`l`, `a`) | surnom court donné à une table après son nom | `FROM LIVRES l` → ensuite `l.titre` |
| `table.colonne` | précise de quelle table vient la colonne | `u.nom` (utilisateur) vs `a.nom` (auteur) |

### Calculer (agrégats)
| Mot-clé | Ce qu'il fait | Exemple |
|---|---|---|
| `COUNT(*)` | compte les lignes | `SELECT COUNT(*) FROM EMPRUNTS` |
| `COUNT(col)` | compte les valeurs non NULL de la colonne | `COUNT(e.id_emprunt)` |
| `COUNT(DISTINCT col)` | compte les valeurs **différentes** | `COUNT(DISTINCT id_utilisateur)` |
| `SUM(col)` | additionne | `SUM(Capacite)` |
| `AVG(col)` | moyenne | `AVG(salary)` |
| `MIN(col)` / `MAX(col)` | plus petite / plus grande valeur | `MAX(annee_publication)` |
| `ROUND(x, n)` | arrondit à n décimales (0 si on ne met pas n) | `ROUND(AVG(salary), 2)` |
| `GROUP BY` | fait des **paquets** de lignes qui ont la même valeur, puis calcule un agrégat **par paquet** | `GROUP BY id_categorie` → un COUNT par catégorie |
| `HAVING` | filtre les **paquets** (après le GROUP BY), condition sur un agrégat | `HAVING COUNT(*) >= 2` |

`WHERE` trie les lignes **avant** de faire les paquets ; `HAVING` trie les paquets **après**.

### Sous-requêtes et ensembles
| Mot-clé | Ce qu'il fait | Exemple |
|---|---|---|
| sous-requête `( SELECT ... )` | une requête dans une requête ; son résultat sert de valeur ou de liste | `WHERE annee > (SELECT AVG(annee) FROM LIVRES)` |
| `EXISTS (...)` | vrai si la sous-requête renvoie **au moins une** ligne | « il existe un emprunt de cet utilisateur » |
| `NOT EXISTS (...)` | vrai si la sous-requête ne renvoie **rien** | « il n'existe aucun emprunt » = jamais emprunté |
| `ALL` / `ANY` | comparer à toutes / au moins une valeur d'une liste (Oracle ; en SQLite → MAX / MIN) | `> ALL (...)` = `> (SELECT MAX(...))` |
| `UNION` | lignes du 1er résultat **ou** du 2e (sans doublons) | |
| `INTERSECT` | lignes présentes **dans les deux** résultats | |
| `EXCEPT` (`MINUS` en Oracle) | lignes du 1er **mais pas** du 2e | |

### Dates (SQLite)
| Fonction | Ce qu'elle fait | Exemple |
|---|---|---|
| `julianday(d)` | transforme une date en nombre de jours → on peut soustraire | `julianday(date_retour) - julianday(date_emprunt)` = durée en jours |
| `strftime('%Y', d)` | extrait l'année (texte) ; `%m` = mois, `%d` = jour | `strftime('%Y', date_emprunt) = '2023'` |
| `date('now')` | la date d'aujourd'hui | `UPDATE ... SET date_retour = date('now')` |
| `date(d, '+7 days')` | ajoute (ou enlève) des jours/mois | `date('2023-01-01', '+1 month')` |

### Modifier la base
| Mot-clé | Ce qu'il fait | Exemple |
|---|---|---|
| `CREATE TABLE` | crée une table | `CREATE TABLE T (id INTEGER PRIMARY KEY, nom TEXT)` |
| `PRIMARY KEY` | déclare la clé primaire (unique + non vide) | |
| `NOT NULL` | interdit les cases vides | `nom TEXT NOT NULL` |
| `UNIQUE` | interdit les doublons dans la colonne | `email TEXT UNIQUE` |
| `CHECK (...)` | impose une condition sur les valeurs | `CHECK (sal >= 0)` |
| `DEFAULT v` | valeur mise automatiquement si on ne donne rien | `sal DEFAULT 0` |
| `REFERENCES T(col)` / `FOREIGN KEY` | déclare une clé étrangère | `id_auteur INTEGER REFERENCES AUTEURS(id_auteur)` |
| `ALTER TABLE` | modifie une table existante (ajouter/supprimer une colonne…) | `ALTER TABLE T ADD COLUMN adr TEXT` |
| `DROP TABLE` | supprime la table entière | `DROP TABLE T` |
| `INSERT INTO ... VALUES` | ajoute une ligne | `INSERT INTO T (id, nom) VALUES (1, 'Martin')` |
| `UPDATE ... SET ... WHERE` | modifie des lignes existantes | `UPDATE T SET nom = 'Durand' WHERE id = 1` |
| `DELETE FROM ... WHERE` | supprime des lignes (sans WHERE : **toutes**) | `DELETE FROM T WHERE id = 1` |

---

## 1. SELECT et WHERE

```sql
SELECT titre, annee_publication FROM LIVRES WHERE annee_publication < 1900;
```

**Ce qui se passe :**
1. `FROM LIVRES` : SQL ouvre la table LIVRES (10 lignes).
2. `WHERE annee_publication < 1900` : il regarde chaque ligne une par une et ne garde que celles où l'année est < 1900. Dune (1965), Fondation (1951), Les Robots (1950) et Astérix (1961) sont éliminés, il en reste 6.
3. `SELECT titre, annee_publication` : de ces 6 lignes, il n'affiche que 2 colonnes (on ne voit plus id_livre, disponible…).
```
titre               | annee_publication
Les Misérables      | 1862
Notre-Dame de Paris | 1831
Les Fleurs du mal   | 1857
Germinal            | 1885
Les Contemplations  | 1856
L'Assommoir         | 1877
```

Opérateurs utiles dans le WHERE :

| Besoin | Syntaxe |
|---|---|
| comparaison | `=  <>  <  >  <=  >=` (`!=` marche aussi en SQLite) |
| intervalle (bornes incluses) | `x BETWEEN 10 AND 20`, `NOT BETWEEN` |
| liste | `x IN ('A','B')`, `NOT IN` |
| motif | `nom LIKE 'H%'` (% = 0 à n caractères, `_` = 1 caractère) |
| combiner | `AND`, `OR`, `NOT` + **parenthèses** dès qu'on mélange AND et OR |

- Chaînes entre **apostrophes simples** : `'Hugo'`. Une apostrophe dans le texte se double : `'L''Assommoir'`.
- `AS` renomme une colonne : `hire_date AS StartDate`, ou avec espaces `AS "Monthly Salary"`.
- Concaténer : `nom || ' ' || prenom` (tu l'as fait en exo sup Q13).
- Piège AND/OR : `WHERE a = 1 OR a = 2 AND b = 3` se lit `a=1 OR (a=2 AND b=3)`. Mets des parenthèses.

**Mini-exos 1**
- 1a. Titre et année des livres publiés entre 1850 et 1900 (bornes incluses).
- 1b. Nom et prénom des auteurs dont le nom commence par « H ».
- 1c. Titres des livres de la catégorie 1 **ou** 3 qui sont disponibles (`disponible = 1`).

---

## 2. NULL (piège classique)

`NULL` = valeur inconnue. **`= NULL` ne renvoie jamais rien.** Toujours :

```sql
WHERE date_retour IS NULL       -- pas encore rendu
WHERE email IS NOT NULL
```

- `COUNT(*)` compte les lignes, `COUNT(colonne)` ignore les NULL.
- `AVG`, `SUM`… ignorent aussi les NULL.
- `NOT IN (sous-requête)` : si la sous-requête renvoie un NULL, le résultat est **vide**. Ajoute `WHERE col IS NOT NULL` dans la sous-requête en cas de doute.

**Mini-exos 2**
- 2a. Nom et prénom des utilisateurs sans email.
- 2b. Combien d'emprunts sont encore en cours ? (une seule valeur)

---

## 3. ORDER BY, LIMIT, DISTINCT

```sql
SELECT nom, prenom FROM UTILISATEURS ORDER BY nom ASC, prenom DESC;
SELECT DISTINCT nom FROM UTILISATEURS;
SELECT titre FROM LIVRES ORDER BY annee_publication DESC LIMIT 3;
```

**Ce qui se passe :**
- Requête 1 : prend les 6 utilisateurs, trie par nom (A→Z) ; les deux Dupont sont départagés par prénom, à l'envers (Eric avant Alice).
- Requête 2 : prend la colonne nom des 6 utilisateurs (Dupont, Martin, Durand, Petit, Dupont, Leroy) puis `DISTINCT` enlève le 2e Dupont → 5 lignes.
- Requête 3 : trie les 10 livres du plus récent au plus ancien (Dune 1965, Astérix 1961, Fondation 1951, Les Robots 1950…), puis `LIMIT 3` coupe après les 3 premières lignes → Dune, Astérix, Fondation. On peut trier sur une colonne qu'on n'affiche pas.

- `ASC` par défaut. `ORDER BY 2 DESC` = trier par la 2e colonne du SELECT (tu l'as utilisé en exo sup Q2).
- **Ex-aequo** : si deux lignes ont la même valeur de tri, ajoute un **2e critère** pour coller exactement à l'ordre attendu (test blanc Q10 et Q11). Regarde dans le résultat attendu ce qui départage : nom ? id ?
- Résultat attendu dans un ordre « bizarre », ni alpha ni numérique ? C'est souvent **l'ordre d'insertion** (= `rowid` / id croissant). Astuces que tu as déjà utilisées : `ORDER BY C.ROWID` (TP2 Q24), `ORDER BY MIN(R.ID_film)` (TP2 Q17).
- `DISTINCT` porte sur **toute la ligne**, pas sur une colonne. `COUNT(DISTINCT col)` compte les valeurs différentes (exo sup Q6).

**Mini-exos 3**
- 3a. Les 3 livres les plus récents (titre, année), du plus récent au plus ancien.
- 3b. Liste des noms de famille des utilisateurs, sans doublon, triée alphabétiquement.
- 3c. Combien d'utilisateurs différents ont déjà emprunté au moins un livre ? (une valeur)

---

## 4. Jointures

Principe : on suit les clés étrangères (`#`). Chaque `ON` relie la table qu'on ajoute à une table **déjà présente**.

```sql
SELECT l.titre, a.nom
FROM LIVRES l
JOIN AUTEURS a ON l.id_auteur = a.id_auteur;
```

**Ce qui se passe :**
1. `FROM LIVRES l` : SQL prend les 10 livres. Chaque livre a un `id_auteur` (ex. Les Misérables → 1).
2. `JOIN AUTEURS a ON l.id_auteur = a.id_auteur` : pour chaque livre, il va chercher dans AUTEURS la ligne qui a **le même id_auteur** et la colle à droite. Les Misérables (id_auteur 1) + Hugo Victor (id_auteur 1) → une seule grande ligne.
```
l.titre        | l.id_auteur | a.id_auteur | a.nom  | a.prenom
Les Misérables | 1           | 1           | Hugo   | Victor
Fondation      | 2           | 2           | Asimov | Isaac
...
```
3. `SELECT l.titre, a.nom` : on n'affiche que le titre (venu de LIVRES) et le nom (venu d'AUTEURS). Résultat : 10 lignes, une par livre.

Pour aller de UTILISATEURS à LIVRES, il faut passer par EMPRUNTS (table de liaison) :

```sql
FROM UTILISATEURS u
JOIN EMPRUNTS e ON u.id_utilisateur = e.id_utilisateur
JOIN LIVRES l   ON e.id_livre = l.id_livre
```

**Ce qui se passe :** UTILISATEURS et LIVRES n'ont **aucune colonne en commun**, donc on ne peut pas les relier directement. EMPRUNTS sert de pont : il contient `id_utilisateur` **et** `id_livre`. Le 1er JOIN colle chaque emprunt à son utilisateur, le 2e colle ensuite le livre emprunté. On obtient une ligne par emprunt : « Alice Dupont | emprunt 1 | Les Misérables », etc.

**JOIN vs LEFT JOIN, sur un exemple :**
```sql
SELECT u.nom, u.prenom, e.id_emprunt
FROM UTILISATEURS u
LEFT JOIN EMPRUNTS e ON u.id_utilisateur = e.id_utilisateur
WHERE e.id_emprunt IS NULL;
```
1. `LEFT JOIN` : colle chaque utilisateur à ses emprunts, comme JOIN. Mais David et Fanny, qui n'ont **aucun** emprunt, sont **gardés** quand même, avec des NULL dans les colonnes d'EMPRUNTS (avec un JOIN simple, ils disparaîtraient).
2. `WHERE e.id_emprunt IS NULL` : ne garde que ces lignes-là.
3. Résultat : Petit David, Leroy Fanny = les utilisateurs qui n'ont jamais emprunté.

- **Alias** (`l`, `a`, `u`) obligatoires dès que deux tables ont une colonne du même nom (ex. `nom` dans AUTEURS et UTILISATEURS).
- Ancienne syntaxe du cours (équivalente) : `FROM LIVRES l, AUTEURS a WHERE l.id_auteur = a.id_auteur`. Oublier la condition = **produit cartésien** (toutes les combinaisons).
- Jointure sur **deux colonnes** quand la clé est double (TP2 Q14 : `ON Sa.Nom_cinema = Se.Nom_cinema AND Sa.No_salle = Se.No_salle`).
- **Auto-jointure** : même table deux fois avec deux alias (exo sup Q10 : employé et son manager).
- **LEFT JOIN** : garde toutes les lignes de la table de gauche, même sans correspondance (colonnes de droite à NULL). Sert à :
  - afficher aussi ceux qui n'ont rien (exo sup Q9) ;
  - trouver ceux qui n'ont rien : `LEFT JOIN ... WHERE droite.id IS NULL`.
- Une jointure **multiplie les lignes** (un livre emprunté 3 fois apparaît 3 fois) → pense à `DISTINCT`.

**Mini-exos 4**
- 4a. Titre de chaque livre avec le nom de sa catégorie.
- 4b. Titre et date d'emprunt des livres empruntés par Alice Dupont (attention, il y a 2 Dupont).
- 4c. Nom et prénom des auteurs dont au moins un livre a été emprunté, **sans doublon**.
- 4d. Tous les utilisateurs (nom, prénom) avec le nombre de leurs emprunts, **y compris ceux qui ont 0**.
- 4e. Titre des livres en cours d'emprunt + nom et prénom de l'emprunteur.

---

## 5. Agrégats, GROUP BY, HAVING

Fonctions : `COUNT(*)`, `SUM(x)`, `AVG(x)`, `MIN(x)`, `MAX(x)`, `ROUND(x)` / `ROUND(x, 2)`.

```sql
SELECT u.nom, u.prenom, COUNT(*) AS total_emprunts
FROM UTILISATEURS u
JOIN EMPRUNTS e ON u.id_utilisateur = e.id_utilisateur
GROUP BY u.id_utilisateur, u.nom, u.prenom
HAVING COUNT(*) >= 2
ORDER BY total_emprunts DESC;
```

**Ce qui se passe** (SQL ne lit pas de haut en bas, il exécute dans cet ordre) :
1. `FROM UTILISATEURS u` : prend les 6 utilisateurs.
2. `JOIN EMPRUNTS e ON ...` : colle chaque emprunt à son utilisateur → **une ligne par emprunt** (12 lignes). David et Fanny disparaissent (aucun emprunt).
```
id | nom    | prenom | id_emprunt
1  | Dupont | Alice  | 1
1  | Dupont | Alice  | 2
1  | Dupont | Alice  | 6
1  | Dupont | Alice  | 9
2  | Martin | Bob    | 3
2  | Martin | Bob    | 4
2  | Martin | Bob    | 10
3  | Durand | Chloé  | 5
3  | Durand | Chloé  | 7
3  | Durand | Chloé  | 12
5  | Dupont | Eric   | 8
5  | Dupont | Eric   | 11
```
3. `GROUP BY u.id_utilisateur, ...` : fait des **paquets** de lignes ayant le même id → 4 paquets : Alice (4 lignes), Bob (3), Chloé (3), Eric (2). Grouper par id évite de mélanger les deux Dupont.
4. `COUNT(*)` : compte les lignes de chaque paquet → 4, 3, 3, 2.
5. `HAVING COUNT(*) >= 2` : garde les paquets d'au moins 2 lignes (ici tous).
6. `SELECT ... AS total_emprunts` : une ligne par paquet : nom, prénom, compte (colonne renommée).
7. `ORDER BY total_emprunts DESC` : trie du plus grand au plus petit.
```
nom    | prenom | total_emprunts
Dupont | Alice  | 4
Martin | Bob    | 3
Durand | Chloé  | 3
Dupont | Eric   | 2
```
Bob et Chloé sont ex-aequo : leur ordre n'est pas garanti → ajoute un 2e critère (`, u.nom`) pour coller au résultat attendu.

Règles :
- Toute colonne du SELECT **qui n'est pas dans une fonction** doit être dans le `GROUP BY`.
- Groupe aussi par l'**id** pour ne pas fusionner deux homonymes (Alice Dupont / Eric Dupont).
- `WHERE` filtre les lignes **avant** le regroupement ; `HAVING` filtre les groupes **après** (condition sur COUNT/SUM/AVG…). Un agrégat dans un WHERE = erreur.
- **Nom de colonne** : si le résultat attendu affiche `sum(Capacite)` en en-tête, n'ajoute pas d'alias ; s'il affiche `total_emprunts`, mets `AS total_emprunts`. Copie l'en-tête.
- Sans GROUP BY, un agrégat donne **une seule ligne** pour toute la table (TP2 Q19, Q20).

**Mini-exos 5**
- 5a. Nombre de livres par catégorie (nom_categorie, nb_livres), y compris une catégorie sans livre s'il y en a, triés par nom de catégorie.
- 5b. Les livres empruntés au moins 2 fois (titre, nb).
- 5c. Année du livre le plus ancien et du plus récent (une ligne, 2 colonnes).
- 5d. Les catégories ayant plus de 2 livres (nom_categorie).

---

## 6. Sous-requêtes

### Une seule valeur → `=`, `<`, `>`…
```sql
SELECT titre FROM LIVRES
WHERE annee_publication < (SELECT AVG(annee_publication) FROM LIVRES);
```

**Ce qui se passe :** SQL exécute **d'abord** la sous-requête entre parenthèses : la moyenne des années vaut 1899.5. La requête devient alors `WHERE annee_publication < 1899.5`, et on obtient les 6 livres du XIXe siècle.
(Exo sup Q12 : embauchés après Davies.) Si la sous-requête peut renvoyer **plusieurs** lignes, `=` est faux : utilise `IN`.

### Plusieurs valeurs → `IN` / `NOT IN`
```sql
SELECT titre FROM LIVRES
WHERE id_livre NOT IN (SELECT id_livre FROM EMPRUNTS);   -- jamais empruntés
```

**Ce qui se passe :** la sous-requête donne la liste des livres déjà empruntés : (1, 3, 3, 6, 1, 7, 3, 2, 1, 5, 9, 6). Puis, pour chaque livre, SQL vérifie si son id n'est **pas** dans cette liste. Les livres 4, 8 et 10 n'y sont pas → Les Robots, Les Contemplations, L'Assommoir.

### `EXISTS` / `NOT EXISTS` (sous-requête corrélée : elle utilise l'alias de la requête externe)
```sql
SELECT u.nom, u.prenom FROM UTILISATEURS u
WHERE NOT EXISTS (SELECT 1 FROM EMPRUNTS e WHERE e.id_utilisateur = u.id_utilisateur);
```

**Ce qui se passe :** ici la sous-requête utilise `u` (l'utilisateur de la requête principale), donc elle est **relancée pour chaque utilisateur** :
- Alice (u.id = 1) : « y a-t-il un emprunt avec id_utilisateur = 1 ? » → oui (4 lignes) → `NOT EXISTS` est faux → Alice est éliminée.
- David (u.id = 4) : « y a-t-il un emprunt avec id_utilisateur = 4 ? » → aucune ligne → `NOT EXISTS` est vrai → David est gardé.
- Résultat : David et Fanny. Le `SELECT 1` ne sert à rien d'autre qu'à renvoyer « quelque chose » : seule compte la présence d'au moins une ligne.

### `ALL` / `ANY` (cours CM2)
`x > ALL (sous-req)` = plus grand que tous (= `> MAX`). `x > ANY (...)` = plus grand qu'au moins un (= `> MIN`). **SQLite ne connaît pas ALL/ANY** : remplace par MAX/MIN.

### Négation « qui n'a jamais / qui ne … pas » (TP2 Q16, Q17, Q18)
Réflexe : `NOT IN` ou `NOT EXISTS`. Exemple TP2 Q16 « cinémas dont **toutes** les salles ont plus de 100 places » = cinémas qui n'ont **aucune** salle ≤ 100 :
```sql
WHERE Nom_cinema NOT IN (SELECT Nom_cinema FROM Salle WHERE Capacite <= 100)
```

### Division « qui a fait TOUS les … » (TP2 Q24)
Double `NOT EXISTS` : « il n'existe aucun film de Kubrick que ce cinéma ne passe pas ».
```sql
SELECT C.Nom_cinema FROM Cinema C
WHERE NOT EXISTS (
  SELECT * FROM Film F WHERE F.Nom_Realisateur = 'Kubrick'
  AND NOT EXISTS (SELECT * FROM Seance S
                  WHERE S.Nom_cinema = C.Nom_cinema AND S.ID_film = F.ID_film));
```

**Ce qui se passe :** pour chaque cinéma C, SQL cherche « un film de Kubrick que C **ne passe pas** » (le NOT EXISTS du milieu : aucune séance de ce film dans C). S'il n'en trouve **aucun** (NOT EXISTS du haut), c'est que C passe tous les films de Kubrick → C est gardé. On traduit « tous » par « il n'y en a aucun qui manque ».
Alternative plus simple à écrire avec GROUP BY : compter.
```sql
-- cinémas qui passent autant de films de Kubrick différents qu'il en existe
SELECT S.Nom_cinema FROM Seance S JOIN Film F ON S.ID_film = F.ID_film
WHERE F.Nom_Realisateur = 'Kubrick'
GROUP BY S.Nom_cinema
HAVING COUNT(DISTINCT F.ID_film) = (SELECT COUNT(*) FROM Film WHERE Nom_Realisateur = 'Kubrick');
```

**Ce qui se passe :** la jointure donne toutes les séances de films de Kubrick, groupées par cinéma. Pour chaque cinéma on compte combien de films de Kubrick **différents** il passe, et on compare au nombre total de films de Kubrick (sous-requête). Égalité → il les passe tous.

**Mini-exos 6**
- 6a. Titres des livres jamais empruntés (avec `NOT IN`), puis refais-le avec `LEFT JOIN ... IS NULL`.
- 6b. Nom et prénom des utilisateurs qui ont réservé mais n'ont jamais emprunté.
- 6c. Titres des livres publiés après le plus récent livre de Victor Hugo.
- 6d. (division) Nom et prénom des utilisateurs ayant emprunté **tous** les livres d'Isaac Asimov.

---

## 7. Opérateurs ensemblistes

```sql
SELECT ... UNION SELECT ...       -- l'un ou l'autre, sans doublons (UNION ALL garde les doublons)
SELECT ... INTERSECT SELECT ...   -- dans les deux
SELECT ... EXCEPT SELECT ...      -- dans le 1er mais pas le 2e
```
- Même nombre de colonnes, mêmes types, même ordre.
- **`MINUS` (Oracle, dans ton cours) n'existe pas en SQLite → `EXCEPT`.**
- Un seul `ORDER BY`, tout à la fin (exo sup Q14, Q15).

**Mini-exo 7**
- 7a. id des utilisateurs qui ont à la fois emprunté **et** réservé (avec INTERSECT).

---

## 8. Dates en SQLite

Les dates sont du texte `'AAAA-MM-JJ'`, donc on peut les comparer directement : `date_emprunt >= '2023-01-01'`, `BETWEEN '2023-01-01' AND '2023-03-31'`.

| Besoin | SQLite |
|---|---|
| différence en jours | `julianday(d2) - julianday(d1)` |
| année / mois | `strftime('%Y', d)`, `strftime('%m', d)` (renvoient du **texte**) |
| aujourd'hui | `date('now')` |
| ajouter des jours | `date(d, '+30 days')` |

**Exemple déroulé :** `SELECT id_emprunt, julianday(date_retour) - julianday(date_emprunt) FROM EMPRUNTS WHERE date_retour IS NOT NULL;`
- Emprunt 1 : `julianday('2023-01-20')` vaut 2459964.5 et `julianday('2023-01-05')` vaut 2459949.5 ; la différence fait 15.0 jours.
- On ne peut pas faire directement `date_retour - date_emprunt` : ce sont des textes, et SQLite donnerait 0.
- Le `WHERE ... IS NOT NULL` enlève les emprunts pas encore rendus, sinon la différence vaudrait NULL.

- `strftime('%Y', d) = '2023'` (avec apostrophes, c'est du texte). Ou `CAST(strftime('%Y', d) AS INTEGER) = 2023`.
- Oracle (cours) : `TO_DATE`, `SYSDATE`, `MONTHS_BETWEEN` → n'existent pas en SQLite. MySQL `DATEDIFF`, `YEAR()` → non plus.

**Mini-exos 8**
- 8a. Emprunts du mois d'avril 2023 (toutes les colonnes).
- 8b. Pour chaque emprunt rendu : id_emprunt et durée en jours.
- 8c. Nombre d'emprunts par mois de 2023 (mois, nb), trié par mois.
- 8d. Délai moyen de retour arrondi à 1 décimale.

---

## 9. LDD / LMD (CREATE, INSERT, UPDATE, DELETE) — au cas où

```sql
CREATE TABLE Pilote (
  numpil INTEGER PRIMARY KEY,
  nompil VARCHAR(20) NOT NULL,
  sal    DECIMAL(8,2) DEFAULT 0 CHECK (sal >= 0),
  numav  INTEGER REFERENCES Avion(numav)       -- clé étrangère
);
ALTER TABLE Pilote ADD COLUMN adr VARCHAR(50);
DROP TABLE Pilote;

INSERT INTO Pilote (numpil, nompil, sal) VALUES (1, 'Martin', 5000);
UPDATE Pilote SET sal = sal * 1.10 WHERE numpil = 1;
DELETE FROM Pilote WHERE sal = 0;      -- sans WHERE : vide toute la table !
```
Contraintes : `PRIMARY KEY`, `NOT NULL`, `UNIQUE`, `CHECK (...)`, `DEFAULT`, `REFERENCES` / `FOREIGN KEY (col) REFERENCES T(col)`.

**Mini-exos 9**
- 9a. Ajoute l'utilisatrice Gina Roux (id 7, email gina@mail.fr, inscrite le 2024-03-01).
- 9b. Marque l'emprunt n°4 comme rendu aujourd'hui.
- 9c. Supprime les réservations faites avant le 1er avril 2023.

---

## 10. Lire les erreurs SQLite

| Message | Cause probable |
|---|---|
| `near "X": syntax error` | regarde **juste avant** X : parenthèse/virgule oubliée, virgule en trop avant FROM |
| `no such column: X` | faute de frappe, ou alias pas encore déclaré / mauvaise table |
| `ambiguous column name: nom` | colonne présente dans 2 tables → préfixe avec l'alias |
| `misuse of aggregate` | agrégat dans un WHERE → mettre dans HAVING |
| 0 ligne alors qu'il en faut | `= NULL`, mauvaise casse dans une chaîne (`'hugo'` ≠ `'Hugo'`), espace en trop |
| bonnes lignes, faux | ordre des lignes, ordre des colonnes, doublons, en-tête |

---

## Checklist finale avant de cliquer « Vérifier »

- [ ] Colonnes = en-têtes attendus, même ordre, même nom (alias si besoin)
- [ ] `IS NULL` et pas `= NULL`
- [ ] `DISTINCT` si la jointure duplique
- [ ] GROUP BY contient toutes les colonnes non agrégées (+ l'id)
- [ ] Condition sur un agrégat → HAVING
- [ ] ORDER BY conforme à l'exemple, 2e critère pour les ex-aequo
- [ ] Parenthèses comptées, apostrophes simples, `LIMIT` en dernier
- [ ] Fonctions SQLite (julianday, strftime, EXCEPT), pas Oracle/MySQL

---
---

# CORRIGÉS (testés sur la base d'entraînement)

**1a**
```sql
SELECT titre, annee_publication FROM LIVRES
WHERE annee_publication BETWEEN 1850 AND 1900;
```
**1b**
```sql
SELECT nom, prenom FROM AUTEURS WHERE nom LIKE 'H%';
```
**1c** (sans les parenthèses, le `disponible = 1` ne s'applique qu'à la catégorie 3)
```sql
SELECT titre FROM LIVRES
WHERE (id_categorie = 1 OR id_categorie = 3) AND disponible = 1;
```
**2a**
```sql
SELECT nom, prenom FROM UTILISATEURS WHERE email IS NULL;
```
**2b**
```sql
SELECT COUNT(*) FROM EMPRUNTS WHERE date_retour IS NULL;
```
**3a**
```sql
SELECT titre, annee_publication FROM LIVRES
ORDER BY annee_publication DESC LIMIT 3;
```
**3b**
```sql
SELECT DISTINCT nom FROM UTILISATEURS ORDER BY nom;
```
**3c**
```sql
SELECT COUNT(DISTINCT id_utilisateur) FROM EMPRUNTS;
```
**4a**
```sql
SELECT l.titre, c.nom_categorie
FROM LIVRES l JOIN CATEGORIES c ON l.id_categorie = c.id_categorie;
```
**4b**
```sql
SELECT l.titre, e.date_emprunt
FROM UTILISATEURS u
JOIN EMPRUNTS e ON u.id_utilisateur = e.id_utilisateur
JOIN LIVRES l ON e.id_livre = l.id_livre
WHERE u.nom = 'Dupont' AND u.prenom = 'Alice';
```
**4c** (sans DISTINCT, Hugo sort 4 fois et Asimov 3 fois)
```sql
SELECT DISTINCT a.nom, a.prenom
FROM AUTEURS a
JOIN LIVRES l ON a.id_auteur = l.id_auteur
JOIN EMPRUNTS e ON l.id_livre = e.id_livre;
```
**4d** (LEFT JOIN + `COUNT(e.id_emprunt)` et pas `COUNT(*)`, sinon ceux à 0 comptent 1)
```sql
SELECT u.nom, u.prenom, COUNT(e.id_emprunt) AS nb_emprunts
FROM UTILISATEURS u
LEFT JOIN EMPRUNTS e ON u.id_utilisateur = e.id_utilisateur
GROUP BY u.id_utilisateur, u.nom, u.prenom;
```
**4e**
```sql
SELECT l.titre, u.nom, u.prenom
FROM EMPRUNTS e
JOIN LIVRES l ON e.id_livre = l.id_livre
JOIN UTILISATEURS u ON e.id_utilisateur = u.id_utilisateur
WHERE e.date_retour IS NULL;
```
**5a**
```sql
SELECT c.nom_categorie, COUNT(l.id_livre) AS nb_livres
FROM CATEGORIES c
LEFT JOIN LIVRES l ON c.id_categorie = l.id_categorie
GROUP BY c.id_categorie, c.nom_categorie
ORDER BY c.nom_categorie;
```
**5b**
```sql
SELECT l.titre, COUNT(*) AS nb
FROM LIVRES l JOIN EMPRUNTS e ON l.id_livre = e.id_livre
GROUP BY l.id_livre, l.titre
HAVING COUNT(*) >= 2;
```
**5c**
```sql
SELECT MIN(annee_publication), MAX(annee_publication) FROM LIVRES;
```
**5d**
```sql
SELECT c.nom_categorie
FROM CATEGORIES c JOIN LIVRES l ON c.id_categorie = l.id_categorie
GROUP BY c.id_categorie, c.nom_categorie
HAVING COUNT(*) > 2;
```
**6a**
```sql
SELECT titre FROM LIVRES
WHERE id_livre NOT IN (SELECT id_livre FROM EMPRUNTS);

SELECT l.titre FROM LIVRES l
LEFT JOIN EMPRUNTS e ON l.id_livre = e.id_livre
WHERE e.id_emprunt IS NULL;
```
**6b**
```sql
SELECT nom, prenom FROM UTILISATEURS
WHERE id_utilisateur IN (SELECT id_utilisateur FROM RESERVATIONS)
  AND id_utilisateur NOT IN (SELECT id_utilisateur FROM EMPRUNTS);
```
**6c**
```sql
SELECT titre FROM LIVRES
WHERE annee_publication > (SELECT MAX(l.annee_publication)
                           FROM LIVRES l JOIN AUTEURS a ON l.id_auteur = a.id_auteur
                           WHERE a.nom = 'Hugo' AND a.prenom = 'Victor');
```
**6d** (double NOT EXISTS ; personne ici, Asimov a 2 livres et seul « Fondation » a été emprunté)
```sql
SELECT u.nom, u.prenom FROM UTILISATEURS u
WHERE NOT EXISTS (
  SELECT * FROM LIVRES l JOIN AUTEURS a ON l.id_auteur = a.id_auteur
  WHERE a.nom = 'Asimov'
    AND NOT EXISTS (SELECT * FROM EMPRUNTS e
                    WHERE e.id_utilisateur = u.id_utilisateur AND e.id_livre = l.id_livre));
```
**7a**
```sql
SELECT id_utilisateur FROM EMPRUNTS
INTERSECT
SELECT id_utilisateur FROM RESERVATIONS;
```
**8a**
```sql
SELECT * FROM EMPRUNTS
WHERE date_emprunt BETWEEN '2023-04-01' AND '2023-04-30';
```
**8b**
```sql
SELECT id_emprunt, julianday(date_retour) - julianday(date_emprunt) AS duree
FROM EMPRUNTS
WHERE date_retour IS NOT NULL;
```
**8c**
```sql
SELECT strftime('%m', date_emprunt) AS mois, COUNT(*) AS nb
FROM EMPRUNTS
WHERE strftime('%Y', date_emprunt) = '2023'
GROUP BY mois
ORDER BY mois;
```
**8d** (compte bien les parenthèses : ROUND( AVG( julianday() - julianday() ), 1 ))
```sql
SELECT ROUND(AVG(julianday(date_retour) - julianday(date_emprunt)), 1) AS delai_moyen
FROM EMPRUNTS WHERE date_retour IS NOT NULL;
```
**9a**
```sql
INSERT INTO UTILISATEURS (id_utilisateur, nom, prenom, email, date_inscription)
VALUES (7, 'Roux', 'Gina', 'gina@mail.fr', '2024-03-01');
```
**9b**
```sql
UPDATE EMPRUNTS SET date_retour = date('now') WHERE id_emprunt = 4;
```
**9c**
```sql
DELETE FROM RESERVATIONS WHERE date_reservation < '2023-04-01';
```
