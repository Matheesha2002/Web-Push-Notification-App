importScripts("https://www.gstatic.com/firebasejs/10.12.2/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.12.2/firebase-messaging-compat.js");

firebase.initializeApp({
  apiKey: "AIzaSyBI920gHLA3S1rs460S0Ol9B6Hk8K8psIA",
  authDomain: "webpushnotifyapp.firebaseapp.com",
  projectId: "webpushnotifyapp",
  storageBucket: "webpushnotifyapp.firebasestorage.app",
  messagingSenderId: "848615876442",
  appId: "1:848615876442:web:9e3076c5965ec68a3eb563",
  measurementId: "G-7KX3R1XESY"
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage(function (payload) {
  console.log("Background message received:", payload);

  const notificationTitle = payload.notification?.title || "Notification";
  const notificationOptions = {
    body: payload.notification?.body || "You have a new message",
    icon: "/icons/Icon-192.png"
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
});