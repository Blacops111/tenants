const admin = require('firebase-admin');

// Initialize Firebase Admin SDK
const serviceAccount = require('../firebase-service-account-key.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  databaseURL: 'https://homes-on-phone-default-rtdb.firebaseio.com',
  projectId: 'homes-on-phone'
});

module.exports = admin;
