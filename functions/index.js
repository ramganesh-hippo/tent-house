/**
 * TentHouse Pro — Firebase Cloud Functions
 *
 * Triggered when a new notification document is created inside
 *   users/{uid}/notifications/{notifId}
 *
 * Reads the target user's FCM token from users/{uid}.fcmToken and
 * sends a push notification so the device is notified even when the
 * app is in the background or completely closed.
 *
 * Deploy:
 *   cd functions && npm install
 *   firebase deploy --only functions
 */

const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const { initializeApp } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");
const { getMessaging } = require("firebase-admin/messaging");

initializeApp();

exports.sendPushOnNotification = onDocumentCreated(
  "users/{uid}/notifications/{notifId}",
  async (event) => {
    const uid = event.params.uid;
    const notif = event.data.data();

    if (!notif) return null;

    // Fetch the target user's FCM token
    const userDoc = await getFirestore().collection("users").doc(uid).get();
    if (!userDoc.exists) return null;

    const fcmToken = userDoc.data().fcmToken;
    if (!fcmToken) return null;

    const message = {
      token: fcmToken,
      notification: {
        title: notif.title || "TentHouse Pro",
        body: notif.body || "",
      },
      data: {
        type: notif.type || "",
        bookingId: notif.bookingId || "",
      },
      android: {
        priority: "high",
        notification: {
          channelId: "tenthouse_channel",
          sound: "default",
        },
      },
      apns: {
        payload: {
          aps: {
            sound: "default",
            badge: 1,
          },
        },
      },
    };

    try {
      await getMessaging().send(message);
    } catch (error) {
      // Token may be stale — clean it up so future sends don't fail
      if (
        error.code === "messaging/registration-token-not-registered" ||
        error.code === "messaging/invalid-registration-token"
      ) {
        await getFirestore()
          .collection("users")
          .doc(uid)
          .update({ fcmToken: getFirestore.FieldValue.delete() });
      }
      console.error("FCM send error:", error);
    }

    return null;
  }
);
