# Fiche cours 3 BDD : utilisateurs, index, transactions, séquences, vues

Source : `Cours3_BD.pdf` (intitulé « CM4 » dans le PDF, Safa BETTOUMI ZOGHLAMI). Le cours est écrit pour **Oracle**. Les encadrés « SQLite » disent ce qui change pour un DS corrigé en SQLite.

---

## ⚡ À retenir pour un DS en SQLite

| Notion | Oracle (cours) | SQLite |
|---|---|---|
| Utilisateurs, rôles, profils, GRANT/REVOKE | oui | **n'existe pas** (pas de gestion d'utilisateurs) → seulement en théorie/QCM |
| Index | `CREATE [UNIQUE\|BITMAP] INDEX` | `CREATE [UNIQUE] INDEX` (pas de BITMAP) |
| Transactions | `COMMIT` / `ROLLBACK` | `BEGIN;` … `COMMIT;` ou `ROLLBACK;` |
| Séquences | `CREATE SEQUENCE`, `NEXTVAL` | **n'existe pas** → `INTEGER PRIMARY KEY` (auto-incrémenté) |
| Vues | `CREATE OR REPLACE VIEW`, `WITH CHECK OPTION`, `WITH READ ONLY` | `CREATE VIEW [IF NOT EXISTS]` seulement. Les vues sont **en lecture seule** (INSERT/UPDATE/DELETE refusés) |
| Supprimer une vue | `DROP VIEW v` | `DROP VIEW [IF EXISTS] v` |

Vérifié sur SQLite 3.53 : `CREATE OR REPLACE VIEW` et `WITH CHECK OPTION` donnent une erreur de syntaxe, et un INSERT dans une vue donne « cannot modify v because it is a view ». Pour « modifier » une vue en SQLite : `DROP VIEW IF EXISTS v;` puis `CREATE VIEW v AS ...;`.

---

## 1. Gestion des utilisateurs (Oracle)

**Idée clé** : sous Oracle, un utilisateur qui vient d'être créé n'a **aucun droit**. Le créateur d'un objet a tous les droits dessus, les autres n'ont rien tant qu'on ne leur donne pas.

Étapes pour créer un utilisateur : nom, méthode d'authentification, tablespaces utilisables, quotas sur chaque tablespace, rôles et privilèges.

- **Authentification** : par la base (mot de passe), par le système d'exploitation, ou par le réseau.
- **Tablespace** = structure logique qui regroupe des fichiers et contient les objets (tables, vues…). Par défaut : `SYSTEM` (objets système), `TEMP` (tris), `UNDO` (transactions, commit/rollback), `USERS` (objets des utilisateurs).

```sql
CREATE USER paul
  IDENTIFIED BY motdepasse          -- ou IDENTIFIED EXTERNALLY (OS) / GLOBALLY AS 'nom' (réseau)
  DEFAULT TABLESPACE users
  TEMPORARY TABLESPACE temp
  QUOTA 10M ON users
  PROFILE mon_profil
  PASSWORD EXPIRE                   -- doit changer son mot de passe à la 1re connexion
  ACCOUNT UNLOCK;                   -- ou ACCOUNT LOCK
```

**En résumé** : ressources qu'il peut consommer (sessions, CPU…) → **profil**. Ce qu'il peut faire sur les objets et s'il peut en créer → **rôle / privilèges**.

### Privilèges

Deux familles :
- **Privilèges objet** : agir sur un objet existant (`SELECT`, `INSERT`, `UPDATE`, `DELETE`, `REFERENCES`, `ALL`).
- **Privilèges système** : agir sur la définition des objets (`CREATE TABLE`, `CREATE VIEW`, `ALTER TABLE`, `DROP TABLE`…).

```sql
-- Privilège objet
GRANT SELECT ON Individu TO paul;                     -- Jean donne la lecture de sa table à Paul
GRANT UPDATE (adresse, tel) ON employe TO paul;       -- on peut limiter les colonnes (INSERT, UPDATE, REFERENCES)
GRANT ALL ON employe TO paul WITH GRANT OPTION;       -- paul pourra retransmettre
REVOKE SELECT ON Individu FROM paul;
REVOKE REFERENCES ON employe FROM paul CASCADE CONSTRAINTS;  -- supprime aussi ses clés étrangères basées dessus

-- Privilège système
GRANT CREATE TABLE, CREATE VIEW TO paul WITH ADMIN OPTION;
REVOKE CREATE TABLE FROM paul;
```

⚠️ **Piège** : objet → `WITH GRANT OPTION` ; système → `WITH ADMIN OPTION`. `PUBLIC` = tout le monde.

### Rôles

Un **rôle** = ensemble nommé de privilèges, qu'on donne à un utilisateur ou à un autre rôle.

```sql
CREATE ROLE gestionnaire [IDENTIFIED BY mdp];
GRANT SELECT, INSERT ON employe TO gestionnaire;   -- privilèges dans le rôle
GRANT gestionnaire TO paul;                        -- rôle à un utilisateur
REVOKE gestionnaire FROM paul;
DROP ROLE gestionnaire;
```

Rôles prédéfinis : **CONNECT** (CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE…), **RESOURCE** (CREATE TABLE, PROCEDURE, TRIGGER, SEQUENCE, TYPE…), **DBA** (tous les privilèges système avec ADMIN OPTION).

### Profils

Un **profil** = ensemble de limites sur les ressources (sessions simultanées, temps CPU, temps de connexion, tentatives de mot de passe…). On l'attribue à la création de l'utilisateur.

```sql
CREATE PROFILE mon_profil LIMIT SESSIONS_PER_USER 2 FAILED_LOGIN_ATTEMPTS 3;
ALTER PROFILE mon_profil LIMIT ...;
```

---

## 2. Index

Un **index** est un objet rattaché à une table, sur une ou plusieurs colonnes, qui **accélère la recherche** sur ces colonnes.

- **Implicite** : créé automatiquement par le SGBD sur une **clé primaire** ou une contrainte **UNIQUE**.
- **Explicite** : créé à la main pour chercher vite sur d'autres colonnes.

```sql
CREATE [UNIQUE | BITMAP] INDEX idx_nom ON employe (nom [ASC|DESC], prenom);
DROP INDEX idx_nom;
```
`UNIQUE` refuse les doublons. `BITMAP` = index « chaîne de bits » (Oracle seulement).

**Types** :
- **B-Tree** (défaut) : arbre équilibré, toutes les branches ont la même longueur. Efficace pour une **forte cardinalité** (beaucoup de valeurs différentes : nom, téléphone).
- **Bitmap** : une chaîne de bits par valeur. Efficace pour une **faible cardinalité** (peu de valeurs distinctes, valeurs répétées 100 fois et plus : sexe, ville…).

| Créer un index ✅ | Ne pas créer ❌ |
|---|---|
| colonnes de **jointure** | colonnes **souvent modifiées** (mise à jour de l'index coûteuse) |
| colonnes souvent dans le **WHERE** | colonnes rarement interrogées |
| **grosses** tables | **petites** tables |

---

## 3. Transactions

Une **transaction** = ensemble d'ordres SQL formant une unité logique : **tout ou rien**.
- `COMMIT` : valide, les modifications deviennent définitives et visibles par les autres.
- `ROLLBACK` : annule tout ce que la transaction a fait.

Exemple du virement d'Alice (compte 0) à Bob (compte 1), écrit en SQLite :
```sql
BEGIN TRANSACTION;
UPDATE COMPTE SET SOLDE = SOLDE - 100 WHERE NC = 0;
UPDATE COMPTE SET SOLDE = SOLDE + 100 WHERE NC = 1;
COMMIT;          -- ou ROLLBACK; si un des deux UPDATE a échoué
```
Sans transaction, une panne entre les deux UPDATE ferait disparaître 100 €.

---

## 4. Séquences (Oracle)

Une **séquence** est un objet indépendant des tables qui génère des **entiers uniques** (typiquement pour les clés primaires).

```sql
CREATE SEQUENCE seq_emp
  START WITH 1 INCREMENT BY 1
  [MAXVALUE n | NOMAXVALUE] [MINVALUE n | NOMINVALUE]
  [CYCLE | NOCYCLE] [CACHE n | NOCACHE];

INSERT INTO employe (num, nom) VALUES (seq_emp.NEXTVAL, 'Dupont');
SELECT seq_emp.CURRVAL FROM dual;
```
- `NEXTVAL` incrémente et renvoie la nouvelle valeur. `CURRVAL` renvoie la valeur courante. **Premier appel obligatoirement `NEXTVAL`**.
- `NOCYCLE` (défaut) : s'arrête à la limite. `CYCLE` : recommence. **Jamais CYCLE pour une clé primaire** (doublons).
- `CACHE n` (min 2) : valeurs pré-allouées en mémoire, plus rapide.
- Des numéros peuvent être « perdus » (ligne supprimée, insertion refusée par une contrainte) : les trous sont normaux.

> **SQLite** : pas de séquence. On écrit `id INTEGER PRIMARY KEY` (ou `INTEGER PRIMARY KEY AUTOINCREMENT`) et on omet la colonne à l'INSERT : `INSERT INTO employe(nom) VALUES ('Dupont');`.

---

## 5. Vues

Une **vue** = une requête `SELECT` à laquelle on donne un nom. C'est une **table virtuelle** : rien n'est stocké, le SELECT est **ré-exécuté à chaque utilisation**. On l'utilise comme une table (SELECT, et sous Oracle UPDATE, DELETE, INSERT, GRANT). Une vue peut servir à définir une autre vue.

```sql
CREATE VIEW nom_vue [(col1, col2, ...)] AS
SELECT ...
[WITH CHECK OPTION];       -- Oracle seulement
```
Les noms de colonnes sont facultatifs : par défaut ce sont ceux du SELECT.

**Exemples du cours** :
```sql
-- Ex.1 : élèves du département informatique (colonnes renommées)
CREATE VIEW v_Ing_info (num_etud, nom, prenom, niveau, specialite) AS
SELECT * FROM Etudiants WHERE specialite = 'Sc-informatique';

-- Ex.2 : employés du département 10
CREATE VIEW empvu10 AS
SELECT num, nom, fonction FROM emp WHERE deptno = 10;

-- Ex.3 : vue sur plusieurs tables (jointure)
CREATE VIEW empDept AS
SELECT e.nom, d.nom, loc FROM emp e, dept d WHERE e.deptno = d.deptno;

-- Ex.4 : on l'interroge comme une table
SELECT * FROM empDept;
```
Ex.5 : `SELECT * FROM empvu10 WHERE fonction = 'Manager'` est réécrit par le SGBD en `SELECT num, nom, fonction FROM emp WHERE deptno = 10 AND fonction = 'Manager'`.

**Suppression / renommage** :
```sql
DROP VIEW nom_vue;                 -- ne supprime PAS les données des tables
RENAME ancien_nom TO nouveau_nom;  -- Oracle
```
Les vues qui utilisaient la vue supprimée deviennent invalides. Dictionnaire Oracle : `USER_VIEWS` (mes vues), `ALL_VIEWS` (vues accessibles), `DBA_VIEWS` (toutes, admin).

### À quoi servent les vues

1. **Simplifier** : effet macro, une requête compliquée devient `SELECT * FROM vue` ; cache la complexité du schéma.
2. **Indépendance logique** : si le schéma change, on adapte la vue et les applications ne bougent pas.
3. **Confidentialité** : ne montrer que certaines lignes / colonnes, puis donner les droits sur la vue et pas sur la table.
4. **Intégrité** (avec `WITH CHECK OPTION`).

```sql
-- Ex.7 : chacun ne voit que sa ligne, et ne peut modifier que adresse et tel
CREATE VIEW v_info_privee_employe AS
SELECT * FROM Employe WHERE UPPER(nom) = UPPER(USER);
GRANT SELECT, UPDATE (adresse, tel) ON v_info_privee_employe TO PUBLIC;

-- Ex.8 : la compta voit les gros salaires sans les noms
CREATE VIEW employes_riches AS
SELECT numero, salaire FROM Emp WHERE salaire > 10000;
GRANT SELECT ON employes_riches TO service_comptable;
```

### Quand une vue est-elle modifiable ? (Oracle, norme SQL)

INSERT / UPDATE / DELETE possibles seulement si le SELECT de la vue :
1. est un SELECT simple : **pas de JOIN, UNION, INTERSECT, EXCEPT/MINUS** ;
2. la modification ne touche **qu'une seule table** ;
3. **pas de DISTINCT** ;
4. **pas d'expression** dans les colonnes (pas de `salaire*12`, pas de colonne calculée) ;
5. une sous-requête ne doit pas porter sur la même table que la requête externe ;
6. **pas de GROUP BY ni HAVING**.

> **SQLite** : aucune vue n'est modifiable directement (il faudrait un trigger `INSTEAD OF`, hors cours). En DS SQLite, une vue sert à **lire**.

### Options Oracle

```sql
CREATE [OR REPLACE] [[NO] FORCE] VIEW nom AS SELECT ...
  [WITH READ ONLY | WITH CHECK OPTION [CONSTRAINT nom_contrainte]];
```
- `OR REPLACE` : remplace la vue si elle existe déjà (pas besoin de DROP).
- `FORCE` : crée la vue même si les tables n'existent pas encore ou sans les droits. Défaut `NOFORCE`.
- `WITH READ ONLY` : aucun INSERT/UPDATE/DELETE (erreur ORA-01752).
- `WITH CHECK OPTION` : toute ligne insérée ou modifiée via la vue **doit encore respecter le WHERE de la vue**.

**Exemples avec Compagnie(comp, nrue, rue, ville, nomComp) et Pilote(brevet, nom, nbHVol, #compa)** :

- **Ex.11** : vue `Etat_civil = SELECT nom, nbHVol, compa FROM Pilote`. `DELETE ... WHERE compa='ASO'` et `UPDATE ... SET nbHVol = nbHVol*2 WHERE nom='Yassin'` sont **autorisés** (vue mono-table simple).
- **Ex.12** : `INSERT INTO Etat_civil VALUES ('Raffarin', 10, 'ASO')` est **refusé** (ORA-01400) : la vue ne contient pas la clé `brevet`, qui serait NULL. → **On ne peut pas insérer via une vue qui ne contient pas la clé primaire**.
- **Ex.13** : `PilotesAF = SELECT * FROM Pilote WHERE compa='AF' WITH CHECK OPTION`. Insérer un pilote 'AF' → OK. Insérer un pilote 'ASO' → **refusé** (ORA-01402, violation du WHERE).
- **Ex.14** : `UPDATE PilotesAF SET compa='ASO'` → **refusé** : la ligne sortirait de la vue.
- **Ex.16** : insérer dans une vue de jointure Pilote+Compagnie avec des colonnes des deux tables → **impossible** (ORA-01776 : on ne peut pas modifier plus d'une table de base via une vue de jointure).

### Vues multi-tables : table protégée par sa clé (key preserved)

Une table est **protégée par sa clé** si sa clé primaire se retrouve dans la vue et identifie chaque ligne de la vue. Dans la vue Pilote ⋈ Compagnie, c'est **Pilote** (chaque `brevet` est unique dans la vue ; `comp` se répète).

Règles pour modifier une vue multi-tables (Oracle) :
- la modification ne touche **qu'une seule table**, la table protégée ;
- seules les **colonnes de la table protégée** sont modifiables (`nbHVol` oui, `ville` non) ;
- les DELETE suppriment dans la table protégée ;
- **aucune insertion** dans la table non protégée ; avec `WITH CHECK OPTION`, aucune insertion du tout (ORA-01733) ;
- pas de colonnes calculées.

Pour vérifier : `SELECT column_name, insertable, updatable, deletable FROM USER_UPDATABLE_COLUMNS WHERE table_name = 'VUE_MULTI_COMP_PILOTE';` (colonnes de Pilote → YES, colonnes de Compagnie → NO).

---

## Pièges classiques

- Une vue **ne stocke pas** de données ; `DROP VIEW` ne supprime aucune donnée.
- Index implicite = **clé primaire et UNIQUE** ; ne pas indexer une petite table ou une colonne souvent modifiée.
- B-Tree ↔ forte cardinalité ; Bitmap ↔ faible cardinalité.
- `WITH GRANT OPTION` (objet) ≠ `WITH ADMIN OPTION` (système).
- Séquence : `NEXTVAL` avant `CURRVAL`, jamais `CYCLE` pour une clé primaire.
- `WITH CHECK OPTION` : la ligne doit rester visible dans la vue après INSERT/UPDATE.
- En **SQLite** : pas de `CREATE OR REPLACE VIEW`, pas de `WITH CHECK OPTION`, pas de séquence, pas de GRANT, vues en lecture seule.
