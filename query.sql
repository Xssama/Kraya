-- ten asked queries:
-- 1) véhicules disponibles aujourd'hui ; 

SELECT v.* FROM voitures as v
WHERE NOT EXISTS(
    SELECT r.* FROM RESERVATIONS AS r 
        WHERE r.voiture_id = v.voiture_id 
        AND (date_debut <= CURDATE() AND date_fin >= CURDATE() AND statut IN ('en_attente', 'confirmee', 'en_cours')
        )
)  AND NOT EXISTS(
    SELECT * FROM entretiens AS e
    WHERE e.voiture_id = v.voiture_id
        AND ( date_prevue <= CURDATE() AND  date_realisee IS NULL)
)
;

-- 2) réservations d'un client avec modèle et immatriculation ;

SELECT c.client_id, c.nom, c.prenom, v.modele, v.immatriculation, r.creation_date, r.date_debut, r.date_fin, r.statut FROM clients as c
INNER JOIN reservations as r on c.client_id = r.client_id
INNER JOIN voitures as v on v.voiture_id = r.voiture_id
WHERE c.client_id = 1;

-- 3) chiffre d'affaires par mois ;

SELECT MONTH(date_paiement), YEAR(date_paiement), SUM(montant_centimes) AS "Chaiffre d'affaires" from paiements
GROUP BY MONTH(date_paiement) AND YEAR(date_paiement);

-- 4) clients sans réservation avec LEFT JOIN ; 

SELECT c.* FROM clients as c
left join reservations as r on c.client_id = r.client_id
where r.reservation_id is NULL;

-- 5) véhicules dont le prix_jour dépasse la moyenne.

SELECT * FROM voitures
WHERE prix_jour_centimes > (SELECT AVG(prix_jour_centimes) FROM voitures);

-- 6) réservations par statut avec GROUP BY ;

SELECT statut, COUNT(*) AS nombre_reservations FROM reservations
GROUP BY statut;

-- 7) clients ayant plus de 2 réservations avec HAVING ;

SELECT c.client_id, c.nom, c.prenom, c.telephone, COUNT(*) AS "Number of reservations" FROM reservations as r
JOIN clients as c on c.client_id = r.client_id
GROUP BY r.client_id
HAVING COUNT(r.client_id) > 2;

-- 8) total encaissé par véhicule ;

WITH R1 AS (SELECT r.reservation_id, r.voiture_id, SUM(montant_centimes) as reserv_total_montant FROM reservations as r
LEFT JOIN paiements as p on p.reservation_id = r.reservation_id
GROUP BY r.reservation_id)

select v.voiture_id,v.immatriculation, v.marque, v.modele, SUM(R1.reserv_total_montant) AS total_voiture_encaisse  from voitures as v
left join R1 on R1.voiture_id = v.voiture_id
GROUP BY v.voiture_id
;
-- 9) entretiens prévus dans 30 jours ;

select v.voiture_id, e.entretiens_id,v.immatriculation, v.marque, v.modele, e.date_prevue from voitures as v
RIGHT JOIN entretiens as e on e.voiture_id = v.voiture_id
WHERE  (e.date_prevue BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 30 DAY)) AND (e.date_realisee IS NULL);

-- 10) top 3 des véhicules les plus loués avec LIMIT.

SELECT v.voiture_id,v.marque, v.modele, COUNT(r.reservation_id) AS total_reserv_voiture FROM voitures AS v
left join reservations as r on r.voiture_id = v.voiture_id
WHERE r.statut IN ('en_cours', 'terminee')
GROUP BY v.voiture_id
ORDER BY COUNT(r.reservation_id) DESC
LIMIT 3;    