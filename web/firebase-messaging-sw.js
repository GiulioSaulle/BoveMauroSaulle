importScripts('https://www.gstatic.com/firebasejs/9.15.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/9.15.0/firebase-messaging-compat.js');

// Inizializza Firebase
firebase.initializeApp({
  apiKey: "AIzaSyDMoJ3R5e3DUNY-WwMWATleFklI0CH4gPE",
  authDomain: "sandc-a6d1a.firebaseapp.com",
  projectId: "sandc-a6d1a",
  storageBucket: "sandc-a6d1a.appspot.com",
  messagingSenderId: "278081153138",
  appId: "1:278081153138:web:99102d6ad5c56aa30e7aeb"
});

// Ottieni l'istanza di Firebase Messaging
const messaging = firebase.messaging();

// Gestisce i messaggi ricevuti in background
messaging.onBackgroundMessage(function(payload) {
  console.log('[firebase-messaging-sw.js] Messaggio ricevuto in background:', payload);

  // Personalizza la notifica
  const notificationTitle = payload.notification.title;
  const notificationOptions = {
    body: payload.notification.body,
    icon: '/firebase-logo.png' // Cambia con il logo della tua app
  };

  // Mostra la notifica
  self.registration.showNotification(notificationTitle, notificationOptions);
});
