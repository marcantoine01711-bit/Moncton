# Validation des six archives StatCan — 2026-12-07

940 814 lignes conservées pour les six extraits territoriaux complets. Les archives ZIP ont été fournies par l'utilisateur et ouvertes avec succès. SHA256 conservés dans statcan_provenance.csv. Les séries synthétiques 2015–2025 sont publiées dans data/public; les extraits complets avec métadonnées et statuts ont été fournis séparément sous forme ZIP (non transférés au dépôt). Le traitement a été exécuté en Python; les fichiers synthétiques ont été transférés sous forme de CSV et sont distincts des données originales.

## Codes
- Services policiers : 13709 Codiac; 13007 Fredericton municipal; 13027 Saint John municipal.
- RMR policières : 13305 Moncton; 13320 Fredericton (disponible dès 2021); 13310 Saint John.
- 13 = Nouveau-Brunswick, référence provinciale conservée dans les deux tables (ne pas additionner).
- Logement : 305 Moncton; 320 Fredericton; 310 Saint John. Géographies SCHL différentes des territoires policiers.
- property_count = affaires réelles, code 200; property_rate = taux pour 100 000; property_cleared = affaires classées; property_charge = classées par mise en accusation; csi = IGC global; rent_2bed_6plus = loyer moyen nominal des appartements de deux chambres dans les immeubles de six logements et plus; vacancy_6plus = taux d'inoccupation (%) des immeubles d'appartements de six logements et plus de financement privé (tous types de logement ensemble). Aucun taux pour Fredericton dans 34100127.

## Contrôles
- Aucune clé année × vecteur ou année × coordonnée dupliquée dans chaque extrait; COORDINATE doit rester texte (ne pas interpréter 154.10 comme 154.1).
- 176 lignes provinciales code 200 en commun dans les deux tables DUC 2015–2025, valeurs identiques.
- Somme des douze enfants directs du code 200 égale au total : 44/44 comparaisons services/province et 38/38 comparaisons RMR/province disponibles (5 périodes non disponibles parmi les lignes présentes). Les codes 2132, 2133, 2142, 2143 sont inclus dans les agrégats 230 et 240 : ne pas ajouter aux enfants directs.
- Les cellules manquantes ne sont pas des zéros. Les extraits complets conservent les statuts de StatCan.
- Rupture géographique 2013 des RMR Moncton et Saint John. Les comparaisons principales commencent en 2015. Saint John : estimations en 2016–2017 pour certaines infractions, estimations 2020, sous-déclaration possible 2024–2025 après transition de système.
- Les archives municipales historiques sont conservées comme anciennes éditions, mais remplacées pour les analyses par les séries de cette extraction.

## Résultats initiaux
Codiac : 7 233 à 7 819 affaires contre les biens de 2024 à 2025 (+586; +8,10 %). Taux : 4 647,08 à 4 857,19 (+4,52 %). De 2015 à 2025, volume +31,63 %, taux -3,52 %. Les vols de 5 000 $ ou moins hors vol de véhicule (+317) et les fraudes (+134) expliquent une grande partie de la remontée de 2025. Vols dans un véhicule de 5 000 $ ou moins : +335, inclus dans les +317. Méfaits -66; introductions par effraction -33.
RMR de Moncton : 8 083 à 8 800 affaires (+8,87 %), taux 4 077,90 à 4 320,27 (+5,94 %). IGC 2024 révisé 94,99; 2025 105,63.
Loyer 2 chambres, immeubles 6+ à Moncton : 768 $ (2015), 1 484 $ (2025) en dollars courants. Taux d'inoccupation 1,6 % (2024), 3,7 % (2025).
Aucune association individuelle entre itinérance et criminalité ne peut être déduite des séries agrégées.
