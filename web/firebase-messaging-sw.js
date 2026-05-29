importScripts('https://www.gstatic.com/firebasejs/10.13.2/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.13.2/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: "AIzaSyBrHO7-_hHdqRb1TptYWTWFIGCf8P_f7yY",
  authDomain: "deulenbom.firebaseapp.com",
  projectId: "deulenbom",
  storageBucket: "deulenbom.firebasestorage.app",
  messagingSenderId: "114613032737",
  appId: "1:114613032737:web:c2f90e333c938459405060"
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  const notificationTitle = payload.notification.title;
  const notificationOptions = {
    body: payload.notification.body,
    icon: '/favicon.png',
    badge: '/icons/Icon-192.png',
    tag: 'deulenbom-notification'
  };
  self.registration.showNotification(notificationTitle, notificationOptions);
});
