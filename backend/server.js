const express = require("express");
const { initializeApp, cert } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");
const { getMessaging } = require("firebase-admin/messaging");

const serviceAccount = require("./serviceAccountKey.json");
initializeApp({ credential: cert(serviceAccount) });

const db = getFirestore();
const messaging = getMessaging();
const app = express();
app.use(express.json());

const TOPIC = "orders";

const STATUS_LABELS = {
  draft: "Draft",
  confirmed: "Confirmed",
  pickup_rider_assigned: "Pickup Rider Assigned",
  picked_up: "Picked Up",
  delivered: "Delivered",
  partially_delivered: "Partially Delivered",
  rescheduled: "Rescheduled",
  failed_to_deliver: "Failed To Deliver",
  cancelled: "Cancelled",
};

// Updates the status, adds a history entry, then pushes to the "orders" topic.
// The app sees the change through its Firestore stream.
app.patch("/orders/:code/status", async (req, res) => {
  const code = req.params.code;
  const status = (req.body || {}).status;
  const label = STATUS_LABELS[status];

  if (!label) {
    return res.status(400).json({
      error: "Invalid or missing status",
      allowed: Object.keys(STATUS_LABELS),
    });
  }

  try {
    const ref = db.collection("orders").doc(code);
    const snapshot = await ref.get();
    if (!snapshot.exists) {
      return res.status(404).json({ error: `Order ${code} not found` });
    }

    const order = snapshot.data();
    if (order.status === status) {
      return res.json({
        message: "Status unchanged, no notification sent",
        orderCode: code,
        status,
      });
    }

    const event = {
      title: label.toUpperCase(),
      note: `Status updated to ${label}`,
      actorName: "Demo Admin",
      actorRole: "Super Admin",
    };
    await ref.update({ status, history: [event, ...(order.history || [])] });

    let notificationSent = true;
    try {
      await messaging.send({
        topic: TOPIC,
        notification: {
          title: `Order ${code} updated`,
          body: `Status changed to ${label}`,
        },
        data: { orderCode: code, status },
        android: { priority: "high" },
      });
    } catch (err) {
      notificationSent = false;
      console.error("Push failed:", err.message);
    }

    res.json({
      orderCode: code,
      previousStatus: order.status,
      status,
      notificationSent,
    });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: "Internal server error" });
  }
});

app.use((err, req, res, next) => {
  res.status(400).json({ error: "Invalid JSON body" });
});

const port = process.env.PORT || 3000;
app.listen(port, () => {
  console.log(`Order update API running on http://localhost:${port}`);
});
