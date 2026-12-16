# co2-Data-Viz
# Émissions de CO₂ par pays : une même donnée, plusieurs interprétations

## 1. Contexte et problématique
Ce travail s'inscrit dans le cours de **Data Visualization** et s'appuie sur le jeu de données **Our World in Data (`owid-co2-data`)** ainsi que sur le cadre méthodologique **GoldenViz** (*Les 25 règles d'or de la visualisation de données*, Wajdi Ben Saad, 2026).

**Problématique :** Quels pays contribuent le plus aux émissions de CO₂, et comment notre interprétation change-t-elle selon les indicateurs et les représentations graphiques utilisés ?

L'application **R Shiny** (`co2_app/app.R`) permet d'explorer les données à partir du fichier `owid_co2.csv` (filtrage sur `iso_code` non nul pour isoler les pays).

---

## 2. Deux visualisations divergentes (même donnée, lectures opposées)

### Lecture A — Volume total annuel (`co2`)
* **Ce que montre le graphique :** Le classement des pays selon leurs émissions territoriales annuelles en millions de tonnes (Mt CO₂).
* **Interprétation suggérée :** La responsabilité climatique semble concentrée sur quelques grands émetteurs (Chine, États-Unis, Inde, Russie, etc.).

### Lecture B — Émissions par habitant (`co2_per_capita`)
* **Ce que montre le graphique :** Le classement selon les tonnes de CO₂ émises en moyenne par habitant (`t / hab.`).
* **Interprétation suggérée :** L'accent se déplace vers l'intensité individuelle et fait apparaître des pays souvent absents du haut du classement en volume brut (notamment de petits pays exportateurs d'hydrocarbures lorsque le filtre de population est à 0).

---

## 3. Limites et risques de mauvaise interprétation
* **Biais démographique :** Un pays très peuplé peut avoir un volume total élevé avec une empreinte par habitant modérée, tandis qu'un pays peu peuplé peut afficher un ratio par habitant très élevé tout en représentant une faible part du total mondial.
* **Effet de seuil / filtrage :** Modifier le seuil minimal de population transforme nettement le classement par habitant.
* **Périmètre des indicateurs :** `co2` correspond aux émissions territoriales (hors usage des sols / changement d'affectation des sols et hors émissions liées au commerce international).
* **Fenêtre temporelle :** Observer une seule année ne reflète pas les émissions cumulées historiques.

---

## 4. Version améliorée et règles GoldenViz appliquées

Dans la version améliorée (onglet *Version améliorée (GoldenViz)* et *Période & cumul historique*), l'objectif est de comparer les pays sans déformer la perception :

| Règle GoldenViz | Principe | Application concrète dans l'analyse |
| :--- | :--- | :--- |
| **Règle 3 — Clarté des unités et de l'échelle** | Complétude | Unités explicites (`Mt CO₂`, `Gt CO₂`, `t CO₂ / hab.`) dans les axes, étiquettes et titres. |
| **Règle 12 — Trier les barres catégorielles** | Lisibilité | Barres horizontales ordonnées pour faciliter la lecture et la comparaison des écarts. |
| **Règle 17 — Échelle appropriée** | Intégrité | Axes quantitatifs des diagrammes en barres démarrant à `0` pour éviter toute exagération visuelle. |
| **Règle 18 — Type de graphique adapté** | Intégrité | Barres horizontales pour comparer des pays à un instant donné ; courbes pour l'évolution temporelle. |
| **Règle 20 — Éviter les doubles axes** | Intégrité | Séparation en deux panneaux distincts plutôt que d'utiliser un double axe aux unités non comparables. |
| **Règle 24 — Cohérence des couleurs catégorielles** | Intégrité | Encodage couleur stable par indicateur / pays pour éviter de fausses associations visuelles. |

---

## 5. Exécution de l'application R Shiny

```r
shiny::runApp("C:/Cours/Année 3/DataViz/co2/co2_app")
