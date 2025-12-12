# SAV Backend - Spring Boot avec H2

Backend API pour l'application de gestion SAV (Service Après-Vente).

## Configuration

### Base de données H2
- **URL**: `jdbc:h2:mem:savdb`
- **Console H2**: http://localhost:8080/h2-console
- **Utilisateur**: `sa`
- **Mot de passe**: (vide)

### Technologies
- Java 17
- Spring Boot 3.2.0
- Spring Data JPA
- H2 Database
- Maven

## Démarrage

### Prérequis
- Java 17 ou supérieur
- Maven 3.8.1 ou supérieur

### Compilation et exécution

```bash
# Compiler le projet
mvn clean compile

# Exécuter les tests
mvn test

# Démarrer l'application
mvn spring-boot:run
```

L'application démarrera sur `http://localhost:8080`

## API Endpoints

### Récupérer les réparations en cours d'un client
```
GET /api/reparations/en-cours?clientId=1
```

### Récupérer l'historique des réparations
```
GET /api/reparations/historique?clientId=1
```

### Rechercher dans l'historique
```
GET /api/reparations/historique?clientId=1&numeroTicket=TKT-2024-001&statut=en_cours
```

### Récupérer une réparation spécifique
```
GET /api/reparations/{id}?clientId=1
```

### Créer une nouvelle réparation
```
POST /api/reparations
Content-Type: application/json

{
  "clientId": 1,
  "numeroTicket": "TKT-2024-009",
  "typeAppareil": "Smartphone",
  "marque": "Apple",
  "modele": "iPhone 13",
  "problemeSignale": "Écran cassé",
  "diagnostic": "Remplacement écran",
  "statut": "en_attente",
  "coutEstime": 200.00
}
```

## Console H2

Accédez à la console H2 à l'adresse: `http://localhost:8080/h2-console`

- **JDBC URL**: `jdbc:h2:mem:savdb;MODE=MySQL`
- **User Name**: `sa`
- **Password**: (vide)

## Structure du projet

```
sav-backend/
├── src/main/
│   ├── java/com/sav/
│   │   ├── SavBackendApplication.java
│   │   ├── controller/
│   │   ├── service/
│   │   ├── repository/
│   │   ├── entity/
│   │   └── dto/
│   └── resources/
│       ├── application.properties
│       └── data.sql
└── pom.xml
```

## Données de test

Les données de test sont chargées automatiquement au démarrage via `data.sql`:
- 3 clients
- 3 techniciens
- 8 réparations

## Notes

- La base H2 est en mode mémoire (`:mem:savdb`)
- Les données sont réinitialisées à chaque redémarrage
- Pour persister les données, changez l'URL en: `jdbc:h2:./data/savdb`

## Intégration avec Flutter

Mettez à jour le `baseUrl` dans `lib/services/reparation_service.dart`:

```dart
static const String baseUrl = 'http://localhost:8080/api';
```

Pour tester sur un appareil physique, utilisez l'IP locale de votre PC:
```dart
static const String baseUrl = 'http://192.168.1.X:8080/api';
```
