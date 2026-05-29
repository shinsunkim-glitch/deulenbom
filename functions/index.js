const { onRequest } = require("firebase-functions/v2/https");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();

exports.sendNotification = onRequest({
  cors: true
}, async (req, res) => {
  const { senderDeviceId, title, body } = req.body;

  try {
    const snapshot = await db.collection("fcm_tokens").get();
    let sentCount = 0;
    const failed = [];

    for (const tokenDoc of snapshot.docs) {
      // 발신 기기는 제외
      if (senderDeviceId && tokenDoc.id === senderDeviceId) continue;

      const token = tokenDoc.data().token;
      if (!token) continue;

      try {
        await admin.messaging().send({
          token,
          webpush: {
            notification: {
              title,
              body,
              icon: "/icons/Icon-192.png"
            },
            headers: {
              Urgency: "high",
              TTL: "30",
            },
          },
        });
        sentCount += 1;
      } catch (err) {
        const errorCode = err?.code || err?.errorInfo?.code;
        if (errorCode === "messaging/registration-token-not-registered") {
          try {
            await tokenDoc.ref.delete();
          } catch (cleanupErr) {
            console.error("토큰 정리 실패:", cleanupErr.message);
          }
        }
        failed.push({ deviceId: tokenDoc.id, error: err.message });
      }
    }

    res.json({
      success: true,
      sentCount,
      failedCount: failed.length,
      failed,
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});