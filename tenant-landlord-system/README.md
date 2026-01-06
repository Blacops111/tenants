# Tenant-Landlord Management System

## Overview

This is an investor-grade, secure, and scalable multi-apartment Tenant-Landlord Management System designed as a mobile-first application. The system enforces strict black-box separation between the frontend (Flutter) and backend (Node.js), with Firebase used solely as a managed service for authentication, notifications, and storage.

### Core Architecture Principles
- **Black-Box Separation**: Frontend handles UI only; backend is the single source of truth for business logic, security, and data operations.
- **Multi-Apartment Support**: Supports multiple properties (apartments/branches) with mandatory data isolation.
- **Role-Based Access Control (RBAC)**: Enforces roles (Tenant, Landlord, Caretaker, Admin) with apartment-scoped access.
- **Security**: Investor-grade with encryption, audit logs, and compliance features.

### Data Hierarchy
```
User (Landlord)
   ↓
Property (Apartment / Branch)
   ↓
Unit
   ↓
Tenancy
   ↓
RentPayment
```

### Technologies
- **Frontend**: Flutter (Mobile-first UI)
- **Backend**: Node.js (Authority layer)
- **Services**: Firebase (Auth, Notifications, Storage)
- **Database**: MongoDB (with Mongoose for schema enforcement)

## Multi-Apartment ER Diagram

```mermaid
erDiagram
    User ||--o{ Property : owns
    Property ||--o{ Unit : contains
    Unit ||--o{ Tenancy : has
    Tenancy ||--o{ RentPayment : generates

    User {
        string id PK
        string email
        string role "Tenant|Landlord|Caretaker|Admin"
        string firebaseUid
        date createdAt
        date updatedAt
    }

    Property {
        string id PK
        string landlordId FK
        string name
        string address
        int totalUnits
        date createdAt
        date updatedAt
    }

    Unit {
        string id PK
        string propertyId FK
        string unitNumber
        string status "Occupied|Vacant"
        date createdAt
        date updatedAt
    }

    Tenancy {
        string id PK
        string unitId FK
        string tenantId FK
        date startDate
        date endDate
        decimal rentAmount
        string status "Active|Inactive"
        date createdAt
        date updatedAt
    }

    RentPayment {
        string id PK
        string tenancyId FK
        decimal amount
        date dueDate
        date paidDate
        string status "Pending|Paid|Overdue"
        date createdAt
        date updatedAt
    }

    AuditLog {
        string id PK
        string userId FK
        string propertyId FK
        string action
        json details
        date timestamp
    }
```

## System Architecture Diagram

```
[Mobile Device]
    ↓ (HTTPS)
[Flutter App (UI Only)]
    ↓ (API Calls)
[Node.js Backend (Authority Layer)]
    ↓ (Business Logic, Security, RBAC)
[Database (MongoDB)]
    ↓ (Data Storage)
[Firebase Services]
    - Authentication
    - Cloud Messaging (Notifications)
    - Storage (Files)
```

### Key Components
- **Frontend (Flutter)**: Screens for login, property list, unit management, payments, etc. Calls backend APIs for all operations.
- **Backend (Node.js)**: Express server with routes, controllers, services for logic, middlewares for auth/RBAC/apartment isolation.
- **Firebase**: Used for user auth, push notifications, and file storage (e.g., issue photos).

## Security & RBAC Flow

### Authentication Flow
1. User logs in via Firebase Auth (email/password or OAuth).
2. Firebase returns ID token.
3. Flutter sends token to Node.js API.
4. Node.js verifies token with Firebase Admin SDK.
5. If valid, extracts user info and role.
6. Proceeds with request if authorized.

### RBAC Enforcement
- Every API request includes JWT token.
- Middleware checks:
  - Token validity.
  - User role.
  - Property ownership/assignment (for multi-apartment isolation).
- Actions logged in AuditLog with user ID, role, property ID, action, timestamp.

### Data Isolation
- All queries filtered by property ID.
- Tenants see only their tenancy data.
- Landlords see only their properties.
- Caretakers assigned to specific properties.

### Security Features
- Encryption at rest (MongoDB encryption).
- HTTPS in transit.
- Field-level encryption for sensitive data (e.g., payment details).
- Soft deletes for compliance.
- Audit logs for all critical actions.

## Backend API Design

Base URL: `/api/v1`

### Authentication
- `POST /auth/login` - Login with Firebase token (All roles)
- `POST /auth/logout` - Logout (All roles)

### Properties (Landlord/Admin)
- `GET /properties` - List properties owned (Landlord/Admin)
- `POST /properties` - Create new property (Landlord/Admin)
- `GET /properties/:id` - Get property details (Landlord/Admin/Caretaker)
- `PUT /properties/:id` - Update property (Landlord/Admin)
- `DELETE /properties/:id` - Soft delete property (Admin)

### Units (Landlord/Caretaker)
- `GET /properties/:propertyId/units` - List units in property (Landlord/Caretaker)
- `POST /properties/:propertyId/units` - Add unit (Landlord/Caretaker)
- `GET /properties/:propertyId/units/:id` - Get unit details (Landlord/Caretaker/Tenant)
- `PUT /properties/:propertyId/units/:id` - Update unit (Landlord/Caretaker)
- `DELETE /properties/:propertyId/units/:id` - Soft delete unit (Landlord/Caretaker)

### Tenancies (Landlord/Caretaker)
- `GET /properties/:propertyId/tenancies` - List tenancies (Landlord/Caretaker)
- `POST /properties/:propertyId/tenancies` - Create tenancy (Landlord/Caretaker)
- `GET /properties/:propertyId/tenancies/:id` - Get tenancy (Landlord/Caretaker/Tenant)
- `PUT /properties/:propertyId/tenancies/:id` - Update tenancy (Landlord/Caretaker)
- `DELETE /properties/:propertyId/tenancies/:id` - End tenancy (Landlord/Caretaker)

### Payments (Landlord/Caretaker/Tenant)
- `GET /properties/:propertyId/payments` - List payments (Landlord/Caretaker)
- `GET /properties/:propertyId/tenancies/:tenancyId/payments` - Tenant payments (Tenant)
- `POST /properties/:propertyId/payments` - Record payment (Landlord/Caretaker)
- `PUT /properties/:propertyId/payments/:id` - Update payment status (Landlord/Caretaker)

### Notifications (Backend-triggered)
- Automated rent reminders via Firebase Cloud Messaging.
- Scheduled jobs in Node.js for due date notifications.

### Audit Logs (Admin)
- `GET /audit-logs` - View logs (Admin)

All endpoints require Bearer token in Authorization header. Responses include success/error messages and data.

## Flutter App Structure

### Screens
- `LoginScreen`: Firebase Auth login.
- `PropertyListScreen`: List properties (with vacancy counts from backend).
- `PropertyDetailScreen`: Units, tenancies, payments per property.
- `UnitDetailScreen`: Unit info, tenancy details.
- `PaymentScreen`: View/make payments.
- `ProfileScreen`: User profile and settings.

### Widgets
- `PropertyCard`: Displays property name, address, vacancy count.
- `UnitCard`: Unit number, status.
- `PaymentCard`: Payment details.

### Models (DTOs only)
- `User.dart`: User data from API.
- `Property.dart`: Property data.
- `Unit.dart`: Unit data.
- `Tenancy.dart`: Tenancy data.
- `Payment.dart`: Payment data.

### Services (API Callers)
- `AuthService`: Handle login/logout.
- `PropertyService`: CRUD for properties.
- `UnitService`: CRUD for units.
- `TenancyService`: CRUD for tenancies.
- `PaymentService`: CRUD for payments.
- `NotificationService`: Handle FCM notifications.

### Main Structure
```
lib/
├── main.dart
├── screens/
│   ├── login_screen.dart
│   ├── property_list_screen.dart
│   └── ...
├── widgets/
│   ├── property_card.dart
│   └── ...
├── models/
│   ├── user.dart
│   └── ...
├── services/
│   ├── auth_service.dart
│   └── ...
└── utils/
    └── constants.dart
```

Flutter app fetches data from backend APIs, displays UI, and sends user inputs back via APIs. No business logic in Flutter.

## Deployment & Scaling
- Backend: Deploy on cloud (e.g., AWS, GCP) with load balancer for scalability.
- Database: MongoDB Atlas for managed, scalable DB.
- Firebase: Use Firebase Hosting for static assets if needed, but primarily for services.
- Monitoring: Integrate logging and monitoring tools (e.g., Winston for logs, PM2 for process management).

## Compliance & Security Checklist
- [ ] Data encryption at rest and in transit.
- [ ] Regular security audits.
- [ ] GDPR/CCPA compliance for data handling.
- [ ] Penetration testing.
- [ ] Backup and disaster recovery plans.

This documentation provides an investor-ready overview of the system. For implementation details, refer to the code in `backend/` and `frontend/` directories.
