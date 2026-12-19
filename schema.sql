CREATE DATABASE kraya
CHARACTER SET utf8mb4;

USE  kraya;

CREATE TABLE voitures (
    voiture_id INT PRIMARY KEY AUTO_INCREMENT,
    immatriculation VARCHAR(9) NOT NULL UNIQUE,
    marque VARCHAR(200) NOT NULL,
    modele VARCHAR(200) NOT NULL,
    annee INT NOT NULL,
    carburant VARCHAR(50) NOT NULL,
    couleur VARCHAR(50) NOT NULL,
    prix_jour_centimes INT NOT NULL,
    kilometrage INT NOT NULL,

    CONSTRAINT chk_immatriculation_format
    CHECK (
        REGEXP_LIKE(
            immatriculation,
            '^[0-9]{5}-[A-Z]-[0-9]$',
            'c'
        )
    ),

    CONSTRAINT chk_prix_jour
    CHECK (prix_jour_centimes BETWEEN 20000 AND 80000)
);

CREATE TABLE clients (
    client_id INT PRIMARY KEY AUTO_INCREMENT,
    nom VARCHAR(50) NOT NULL,
    prenom VARCHAR(50) NOT NULL,
    telephone VARCHAR(10) NOT NULL UNIQUE,
    email VARCHAR(320) NOT NULL,
    ville VARCHAR(100) NOT NULL,
    date_permis DATE NOT NULL,
    source VARCHAR(50),
    remarque VARCHAR(500),
    CONSTRAINT chk_telephone_format 
        CHECK (
            REGEXP_LIKE (
                telephone,
                '^[0][567][0-9]{8}$'
            )
        ),
    CONSTRAINT chk_email_format
        CHECK (
            REGEXP_LIKE (
                email,
                '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+[.][A-Za-z]{2,}$'
            )

        )
);

create TABLE entretiens (
    entretiens_id INT PRIMARY KEY AUTO_INCREMENT,
    voiture_id INT NOT NULL,
    type VARCHAR(200) NOT NULL,
    date_prevue DATE NOT NULL,
    date_realisee DATE,
    cout_centimes INT UNSIGNED NOT NULL,
    detail VARCHAR(500),
    CONSTRAINT fk_entretien_voiture FOREIGN KEY (voiture_id) REFERENCES voitures(voiture_id) ON DELETE CASCADE
);

create table reservations (
    reservation_id INT PRIMARY KEY AUTO_INCREMENT,
    voiture_id INT NOT NULL,
    client_id INT NOT NULL,
    creation_date DATE NOT NULL,
    date_debut DATE NOT NULL,
    date_fin DATE NOT NULL,
    prix_jour_centimes INT UNSIGNED NOT NULL,
    caution_centimes INT UNSIGNED NOT NULL,
    statut VARCHAR(20) NOT NULL DEFAULT 'en_attente',
    note VARCHAR(500), 
    CONSTRAINT fk_reservation_voiture FOREIGN KEY (voiture_id) REFERENCES voitures(voiture_id) ON DELETE CASCADE,
    CONSTRAINT fk_reservation_client FOREIGN KEY (client_id) REFERENCES clients(client_id) ON DELETE CASCADE, 
    CONSTRAINT chk_reservation_statut
    CHECK (
        statut IN (
            'en_attente',
            'confirmee',
            'en_cours',
            'terminee',
            'annulee'
        )
    ),
    CONSTRAINT chk_reservation_caution 
    CHECK (
        caution_centimes BETWEEN 0 AND 500000
    ),
    CONSTRAINT chk_reservation_datefin 
    CHECK (
        date_fin > date_debut
    ),
    CONSTRAINT chk_reservation_prixjour 
    CHECK (
        prix_jour_centimes BETWEEN 20000 AND 80000
    )
);

create table paiements (
    paiement_id INT PRIMARY KEY AUTO_INCREMENT,
    reservation_id INT NOT NULL,
    date_paiement DATE NOT NULL,
    montant_centimes INT UNSIGNED NOT NULL,
    mode VARCHAR(20) NOT NULL,
    CONSTRAINT fk_paiement_reservation FOREIGN KEY (reservation_id) REFERENCES reservations(reservation_id) ON DELETE CASCADE,
    CONSTRAINT chk_paiement_mode 
    CHECK (
        mode IN (
            'especes',
            'carte',
            'virement'
        )
    )
);
