-- Créer la base de données
CREATE DATABASE IF NOT EXISTS sav_database CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE sav_database;

-- Table des clients
CREATE TABLE IF NOT EXISTS clients (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    telephone VARCHAR(20),
    adresse TEXT,
    mot_de_passe VARCHAR(255) NOT NULL,
    date_inscription DATETIME DEFAULT CURRENT_TIMESTAMP,
    actif BOOLEAN DEFAULT TRUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Table des techniciens
CREATE TABLE IF NOT EXISTS techniciens (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    telephone VARCHAR(20),
    specialite VARCHAR(100),
    mot_de_passe VARCHAR(255) NOT NULL,
    date_embauche DATE,
    actif BOOLEAN DEFAULT TRUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Table des réparations
CREATE TABLE IF NOT EXISTS reparations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    client_id INT NOT NULL,
    technicien_id INT,
    numero_ticket VARCHAR(50) UNIQUE NOT NULL,
    type_appareil VARCHAR(100) NOT NULL,
    marque VARCHAR(100) NOT NULL,
    modele VARCHAR(100) NOT NULL,
    probleme_signale TEXT NOT NULL,
    diagnostic TEXT,
    statut ENUM('en_attente', 'en_cours', 'terminee', 'prete', 'livree') DEFAULT 'en_attente',
    cout_estime DECIMAL(10, 2) DEFAULT 0.00,
    cout_final DECIMAL(10, 2) DEFAULT 0.00,
    date_depot DATETIME NOT NULL,
    date_debut_reparation DATETIME,
    date_fin_reparation DATETIME,
    date_retrait DATETIME,
    commentaires TEXT,
    FOREIGN KEY (client_id) REFERENCES clients(id) ON DELETE CASCADE,
    FOREIGN KEY (technicien_id) REFERENCES techniciens(id) ON DELETE SET NULL,
    INDEX idx_client (client_id),
    INDEX idx_statut (statut),
    INDEX idx_ticket (numero_ticket)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Données de test pour les clients
INSERT INTO clients (nom, prenom, email, telephone, adresse, mot_de_passe) VALUES
('Ben Ali', 'Ahmed', 'ahmed.benali@email.com', '+216 20 123 456', '15 Avenue Habib Bourguiba, Tunis', '$2y$10$abcdefghijklmnopqrstuv'),
('Trabelsi', 'Fatma', 'fatma.trabelsi@email.com', '+216 22 234 567', '42 Rue de la République, Sfax', '$2y$10$abcdefghijklmnopqrstuv'),
('Jemli', 'Mohamed', 'mohamed.jemli@email.com', '+216 25 345 678', '8 Boulevard du 14 Janvier, Sousse', '$2y$10$abcdefghijklmnopqrstuv');

-- Données de test pour les techniciens
INSERT INTO techniciens (nom, prenom, email, telephone, specialite, mot_de_passe, date_embauche) VALUES
('Karoui', 'Sami', 'sami.karoui@sav.com', '+216 98 111 222', 'Smartphones', '$2y$10$abcdefghijklmnopqrstuv', '2020-01-15'),
('Hamdi', 'Leila', 'leila.hamdi@sav.com', '+216 98 222 333', 'Ordinateurs', '$2y$10$abcdefghijklmnopqrstuv', '2019-06-01'),
('Mrad', 'Yassine', 'yassine.mrad@sav.com', '+216 98 333 444', 'Tablettes', '$2y$10$abcdefghijklmnopqrstuv', '2021-03-10');

-- Données de test pour les réparations
INSERT INTO reparations (
    client_id, technicien_id, numero_ticket, type_appareil, marque, modele, 
    probleme_signale, diagnostic, statut, cout_estime, cout_final, 
    date_depot, date_debut_reparation, date_fin_reparation, commentaires
) VALUES
-- Réparations en cours pour le client 1
(1, 1, 'TKT-2024-001', 'Smartphone', 'Samsung', 'Galaxy S21', 
 'Écran cassé suite à une chute', 'Remplacement écran LCD nécessaire', 'en_cours', 
 180.00, 0.00, '2024-12-10 09:30:00', '2024-12-10 14:00:00', NULL, 
 'Commande des pièces effectuée'),

(1, 2, 'TKT-2024-002', 'Ordinateur portable', 'Dell', 'Latitude 5420', 
 'Ne démarre plus', 'Diagnostic en cours', 'en_attente', 
 150.00, 0.00, '2024-12-11 11:00:00', NULL, NULL, NULL),

-- Réparations terminées pour le client 1
(1, 1, 'TKT-2024-003', 'Smartphone', 'Apple', 'iPhone 12', 
 'Batterie se décharge rapidement', 'Remplacement batterie effectué', 'prete', 
 120.00, 120.00, '2024-11-15 10:00:00', '2024-11-15 14:30:00', '2024-11-16 16:00:00', 
 'Réparation terminée, appareil prêt à être récupéré'),

(1, 1, 'TKT-2024-004', 'Tablette', 'Samsung', 'Tab S7', 
 'Problème de charge', 'Port USB-C remplacé', 'livree', 
 80.00, 85.00, '2024-10-20 09:00:00', '2024-10-20 15:00:00', '2024-10-21 10:00:00', 
 'Client satisfait'),

-- Réparations pour le client 2
(2, 2, 'TKT-2024-005', 'Ordinateur portable', 'HP', 'Pavilion 15', 
 'Clavier ne fonctionne plus', 'Remplacement clavier nécessaire', 'en_cours', 
 95.00, 0.00, '2024-12-09 14:00:00', '2024-12-10 09:00:00', NULL, 
 'Pièce commandée, livraison prévue demain'),

(2, 3, 'TKT-2024-006', 'Tablette', 'Apple', 'iPad Air', 
 'Écran tactile ne répond plus', 'Écran remplacé', 'prete', 
 250.00, 250.00, '2024-11-25 10:30:00', '2024-11-26 09:00:00', '2024-11-27 17:00:00', 
 'Réparation terminée avec succès'),

-- Réparations pour le client 3
(3, 3, 'TKT-2024-007', 'Smartphone', 'Xiaomi', 'Redmi Note 10', 
 'Caméra arrière floue', 'Module caméra à remplacer', 'en_attente', 
 75.00, 0.00, '2024-12-12 08:30:00', NULL, NULL, 
 'En attente de validation du client'),

(3, 1, 'TKT-2024-008', 'Smartphone', 'Samsung', 'Galaxy A52', 
 'Problèmes de réseau', 'Réparé - problème logiciel', 'livree', 
 50.00, 50.00, '2024-11-10 13:00:00', '2024-11-10 15:00:00', '2024-11-10 17:00:00', 
 'Mise à jour logicielle effectuée');

-- Vue pour faciliter les requêtes
CREATE OR REPLACE VIEW vue_reparations_details AS
SELECT 
    r.*,
    CONCAT(c.prenom, ' ', c.nom) as nom_complet_client,
    c.email as email_client,
    c.telephone as telephone_client,
    CONCAT(t.prenom, ' ', t.nom) as nom_technicien,
    t.specialite as specialite_technicien,
    DATEDIFF(COALESCE(r.date_fin_reparation, NOW()), r.date_depot) as duree_jours
FROM reparations r
JOIN clients c ON r.client_id = c.id
LEFT JOIN techniciens t ON r.technicien_id = t.id;

-- Procédure stockée pour créer un numéro de ticket unique
DELIMITER //
CREATE PROCEDURE generer_numero_ticket(OUT nouveau_ticket VARCHAR(50))
BEGIN
    DECLARE annee VARCHAR(4);
    DECLARE compteur INT;
    
    SET annee = YEAR(NOW());
    
    SELECT COUNT(*) + 1 INTO compteur 
    FROM reparations 
    WHERE YEAR(date_depot) = annee;
    
    SET nouveau_ticket = CONCAT('TKT-', annee, '-', LPAD(compteur, 3, '0'));
END //
DELIMITER ;
