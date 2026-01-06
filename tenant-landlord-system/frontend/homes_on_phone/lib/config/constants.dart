class Constants {
  // API Configuration
  static const String baseUrl = 'http://localhost:5000/api/v1';

  // Firebase Configuration (add your Firebase config here)
  static const String firebaseApiKey = 'your-firebase-api-key';
  static const String firebaseAuthDomain = 'your-project.firebaseapp.com';
  static const String firebaseProjectId = 'your-project-id';
  static const String firebaseStorageBucket = 'your-project.appspot.com';
  static const String firebaseMessagingSenderId = '123456789';
  static const String firebaseAppId = '1:123456789:web:abcdef123456';

  // Colors
  static const int primaryColor = 0xFF2196F3;
  static const int secondaryColor = 0xFF03DAC6;
  static const int errorColor = 0xFFB00020;

  // User Roles
  static const String roleTenant = 'Tenant';
  static const String roleLandlord = 'Landlord';
  static const String roleCaretaker = 'Caretaker';
  static const String roleAdmin = 'Admin';

  // Unit Status
  static const String unitOccupied = 'Occupied';
  static const String unitVacant = 'Vacant';

  // Payment Status
  static const String paymentPending = 'Pending';
  static const String paymentPaid = 'Paid';
  static const String paymentOverdue = 'Overdue';

  // Tenancy Status
  static const String tenancyActive = 'Active';
  static const String tenancyInactive = 'Inactive';
}
