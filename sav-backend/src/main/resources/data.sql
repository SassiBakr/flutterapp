-- Insertion des clients
INSERT INTO clients (nom, prenom, email, telephone, adresse, mot_de_passe, actif) VALUES
('Ben Ali', 'Ahmed', 'ahmed.benali@email.com', '+216 20 123 456', '15 Avenue Habib Bourguiba, Tunis', 'password123', true),
('Trabelsi', 'Fatma', 'fatma.trabelsi@email.com', '+216 22 234 567', '42 Rue de la République, Sfax', 'password123', true),
('Jemli', 'Mohamed', 'mohamed.jemli@email.com', '+216 25 345 678', '8 Boulevard du 14 Janvier, Sousse', 'password123', true);

-- Insertion des techniciens
INSERT INTO techniciens (nom, prenom, email, telephone, specialite, mot_de_passe, date_embauche, actif) VALUES
('Karoui', 'Sami', 'sami.karoui@sav.com', '+216 98 111 222', 'Smartphones', 'tech123', '2020-01-15', true),
('Hamdi', 'Leila', 'leila.hamdi@sav.com', '+216 98 222 333', 'Ordinateurs', 'tech123', '2019-06-01', true),
('Mrad', 'Yassine', 'yassine.mrad@sav.com', '+216 98 333 444', 'Tablettes', 'tech123', '2021-03-10', true);

-- Insertion des réparations
INSERT INTO reparations (client_id, technicien_id, numero_ticket, type_appareil, marque, modele, probleme_signale, diagnostic, statut, cout_estime, cout_final, date_depot, date_debut_reparation, date_fin_reparation, commentaires) VALUES
(1, 1, 'TKT-2024-001', 'Smartphone', 'Samsung', 'Galaxy S21', 'Écran cassé suite à une chute', 'Remplacement écran LCD nécessaire', 'EN_COURS', 180.00, 0.00, '2024-12-10 09:30:00', '2024-12-10 14:00:00', NULL, 'Commande des pièces effectuée'),
(1, 2, 'TKT-2024-002', 'Ordinateur portable', 'Dell', 'Latitude 5420', 'Ne démarre plus', 'Diagnostic en cours', 'EN_ATTENTE', 150.00, 0.00, '2024-12-11 11:00:00', NULL, NULL, NULL),
(1, 1, 'TKT-2024-003', 'Smartphone', 'Apple', 'iPhone 12', 'Batterie se décharge rapidement', 'Remplacement batterie effectué', 'PRETE', 120.00, 120.00, '2024-11-15 10:00:00', '2024-11-15 14:30:00', '2024-11-16 16:00:00', 'Réparation terminée, appareil prêt à être récupéré'),
(1, 1, 'TKT-2024-004', 'Tablette', 'Samsung', 'Tab S7', 'Problème de charge', 'Port USB-C remplacé', 'LIVREE', 80.00, 85.00, '2024-10-20 09:00:00', '2024-10-20 15:00:00', '2024-10-21 10:00:00', 'Client satisfait'),
(2, 2, 'TKT-2024-005', 'Ordinateur portable', 'HP', 'Pavilion 15', 'Clavier ne fonctionne plus', 'Remplacement clavier nécessaire', 'EN_COURS', 95.00, 0.00, '2024-12-09 14:00:00', '2024-12-10 09:00:00', NULL, 'Pièce commandée, livraison prévue demain'),
(2, 3, 'TKT-2024-006', 'Tablette', 'Apple', 'iPad Air', 'Écran tactile ne répond plus', 'Écran remplacé', 'PRETE', 250.00, 250.00, '2024-11-25 10:30:00', '2024-11-26 09:00:00', '2024-11-27 17:00:00', 'Réparation terminée avec succès'),
(3, 3, 'TKT-2024-007', 'Smartphone', 'Xiaomi', 'Redmi Note 10', 'Caméra arrière floue', 'Module caméra à remplacer', 'EN_ATTENTE', 75.00, 0.00, '2024-12-12 08:30:00', NULL, NULL, 'En attente de validation du client'),
(3, 1, 'TKT-2024-008', 'Smartphone', 'Samsung', 'Galaxy A52', 'Problèmes de réseau', 'Réparé - problème logiciel', 'LIVREE', 50.00, 50.00, '2024-11-10 13:00:00', '2024-11-10 15:00:00', '2024-11-10 17:00:00', 'Mise à jour logicielle effectuée');
