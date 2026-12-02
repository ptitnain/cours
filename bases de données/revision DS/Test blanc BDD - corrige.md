# Test blanc Bases de données (INF3031) : corrigé

Passé le 30/11/2026 sur Moodle (11 questions, 45 min, correcteur automatique **SQLite**, pénalité 0 %).

## Schéma relationnel (bibliothèque)

- CATEGORIES (<u>id_categorie</u>, nom_categorie)
- AUTEURS (<u>id_auteur</u>, nom, prenom)
- LIVRES (<u>id_livre</u>, titre, annee_publication, #id_categorie, #id_auteur, disponible)
- UTILISATEURS (<u>id_utilisateur</u>, nom, prenom, email, date_inscription)
- EMPRUNTS (<u>id_emprunt</u>, #id_utilisateur, #id_livre, date_emprunt, date_retour)
- RESERVATIONS (<u>id_reservation</u>, #id_utilisateur, #id_livre, date_reservation)

`#` = clé étrangère. Pour les jointures, on suit ces clés.

---

## Q1. Prénom, nom et date d'inscription de tous les utilisateurs

```sql
SELECT prenom, nom, date_inscription
FROM UTILISATEURS;
```
Une seule table, pas de WHERE. Colonnes **dans l'ordre demandé**, pas de `SELECT *`.

## Q2. Livres jamais empruntés

```sql
SELECT titre
FROM LIVRES
WHERE id_livre NOT IN (SELECT id_livre FROM EMPRUNTS);
```
Variante : `LEFT JOIN EMPRUNTS e ... WHERE e.id_emprunt IS NULL` (le LEFT JOIN garde tous les livres, ceux sans emprunt ont des NULL).

## Q3. Livres empruntés par Alice Dupont (titre, date d'emprunt)

```sql
SELECT l.titre, e.date_emprunt
FROM UTILISATEURS u
JOIN EMPRUNTS e ON u.id_utilisateur = e.id_utilisateur
JOIN LIVRES l ON e.id_livre = l.id_livre
WHERE u.nom = 'Dupont' AND u.prenom = 'Alice';
```
Filtrer sur nom **et** prénom. Chaînes entre apostrophes simples.

## Q4. Livres de Victor Hugo (titre, année, nom, prénom)

```sql
SELECT l.titre, l.annee_publication, a.nom, a.prenom
FROM LIVRES l
JOIN AUTEURS a ON l.id_auteur = a.id_auteur
WHERE a.nom = 'Hugo' AND a.prenom = 'Victor';
```
Le résultat attendu avait 4 colonnes alors que l'énoncé ne citait que le nom : **toujours se fier aux en-têtes du tableau Résultat**.

## Q5. Livres actuellement empruntés (date_retour NULL)

```sql
SELECT l.titre, e.date_emprunt, u.nom, u.prenom
FROM EMPRUNTS e
JOIN LIVRES l ON e.id_livre = l.id_livre
JOIN UTILISATEURS u ON e.id_utilisateur = u.id_utilisateur
WHERE e.date_retour IS NULL;
```
`= NULL` ne marche jamais (renvoie 0 ligne) : il faut `IS NULL` / `IS NOT NULL`.

## Q6. Nombre total d'emprunts par utilisateur

```sql
SELECT u.nom, u.prenom, COUNT(*) AS total_emprunts
FROM UTILISATEURS u
JOIN EMPRUNTS e ON u.id_utilisateur = e.id_utilisateur
GROUP BY u.id_utilisateur, u.nom, u.prenom;
```
Toute colonne du SELECT hors fonction (COUNT, SUM, AVG…) doit être dans le GROUP BY. On groupe aussi par id (homonymes). `AS` renomme la colonne.

## Q7. Catégories empruntées au moins une fois

```sql
SELECT DISTINCT c.nom_categorie
FROM CATEGORIES c
JOIN LIVRES l ON c.id_categorie = l.id_categorie
JOIN EMPRUNTS e ON l.id_livre = e.id_livre;
```
Erreurs faites :
- La version `WHERE id_categorie IN (sous-requête)` donnait les bonnes lignes **dans le mauvais ordre** : le correcteur compare ligne par ligne.
- Sans `DISTINCT`, une catégorie revient une fois par emprunt (doublons).
- Chaque `ON` relie la table qu'on vient d'ajouter à une table déjà présente (ne pas utiliser un alias avant de l'avoir déclaré).

## Q8. Emprunts entre le 1er janvier et le 31 mars 2023

```sql
SELECT *
FROM EMPRUNTS
WHERE date_emprunt BETWEEN '2023-01-01' AND '2023-03-31';
```
`BETWEEN` inclut les bornes. Dates au format `'AAAA-MM-JJ'`. Ici `SELECT *` est correct car toutes les colonnes sont attendues.

## Q9. Délai moyen (en jours) entre emprunt et retour

```sql
SELECT AVG(julianday(date_retour) - julianday(date_emprunt)) AS delai_moyen
FROM EMPRUNTS
WHERE date_retour IS NOT NULL;
```
En SQLite, `julianday()` convertit une date en nombre de jours. (MySQL : `DATEDIFF(date_retour, date_emprunt)`.)
Erreur faite : parenthèse fermante oubliée → `syntax error near "AS"`. Quand l'erreur dit « near X », regarder juste **avant** X.

## Q10. Les 3 utilisateurs ayant fait le plus d'emprunts

```sql
SELECT u.nom, u.prenom, COUNT(*) AS total_emprunts
FROM UTILISATEURS u
JOIN EMPRUNTS e ON u.id_utilisateur = e.id_utilisateur
GROUP BY u.id_utilisateur, u.nom, u.prenom
ORDER BY total_emprunts DESC, u.nom DESC
LIMIT 3;
```
`DESC` = décroissant. `LIMIT` toujours à la fin. Le 2e critère (`u.nom DESC`) départage les ex-aequo pour coller à l'ordre attendu.

## Q11. Titre et nombre d'emprunts des livres les plus populaires

```sql
SELECT l.titre, COUNT(*) AS nombre_emprunts
FROM LIVRES l
JOIN EMPRUNTS e ON l.id_livre = e.id_livre
GROUP BY l.id_livre, l.titre
ORDER BY nombre_emprunts DESC, l.id_livre DESC;
```
Tous les livres avaient 1 emprunt : l'ordre attendu n'était pas alphabétique (`ORDER BY titre` refusé), il suivait les id décroissants.

---

## Pièges à retenir pour le vrai examen

1. **Copier les en-têtes du tableau « Résultat »** : colonnes, noms (alias `AS`) et ordre.
2. **`IS NULL`**, jamais `= NULL`.
3. **`DISTINCT`** dès qu'une jointure peut dupliquer des lignes.
4. **Ordre des lignes** : le correcteur compare ligne par ligne. Pas d'ORDER BY si l'exemple n'est pas trié ; en cas d'ex-aequo, ajouter un 2e critère.
5. **GROUP BY** : toutes les colonnes non agrégées du SELECT.
6. **Dates SQLite** : `julianday()`, `BETWEEN 'AAAA-MM-JJ' AND ...`.
7. **Compter ses parenthèses** ; erreur « near X » = regarder avant X.
8. Pénalité 0 % : on peut cliquer « Vérifier » autant qu'on veut, s'en servir pour tester.
