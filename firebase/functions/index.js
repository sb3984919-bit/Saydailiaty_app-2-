// Cloud Function: عندما يصبح صنف متوفراً (من صفر إلى أكثر من صفر، أو صنف جديد بكمية)
// تطابقه مع طلبات المتابعة المنتظرة، وترسل إشعار FCM لكل طلب مطابق،
// وتحدّث الطلب إلى «أُرسل» ليظهر في شاشة الإشعارات.
// هي نسخة الخادم من SampleAvailabilityMatcher في التطبيق.

const { onDocumentWritten } = require('firebase-functions/v2/firestore');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');

initializeApp();

// نفس توحيد الصيغة في التطبيق (normalizeKey)
const norm = (s) =>
  String(s ?? '')
    .trim()
    .toLowerCase()
    .replace(/[\u064B-\u065F\u0670\u0640]/g, '')
    .replace(/[أإآ]/g, 'ا')
    .replace(/ة/g, 'ه')
    .replace(/ى/g, 'ي')
    .replace(/\s+/g, ' ');

// نفس صيغة boxesText في التطبيق
const boxesText = (n) => {
  if (n === 1) return 'علبة واحدة';
  if (n === 2) return 'علبتان';
  if (n >= 3 && n <= 10) return `${n} علب`;
  return `${n} علبة`;
};

exports.matchAvailability = onDocumentWritten('inventory_items/{itemId}', async (event) => {
  const before = event.data.before.data();
  const after = event.data.after.data();
  if (!after) return; // حُذف الصنف

  // الشرط نفسه في becameAvailable: من صفر (أو لا شيء) إلى أكثر من صفر
  const wasAvailable = (before?.quantity ?? 0) > 0;
  if (!(after.quantity > 0) || wasAvailable) return;

  const db = getFirestore();
  const pharmacySnap = await db.doc(`pharmacies/${after.pharmacyId}`).get();
  const pharmacyName = pharmacySnap.data()?.name ?? 'إحدى الصيدليات';

  // كل كلمة كتبها المريض يجب أن تظهر في الاسم العلمي أو التجاري أو التركيز
  const haystack = norm(`${after.searchKey} ${after.tradeName ?? ''} ${after.formStrength}`);

  const pending = await db.collection('notification_requests').where('status', '==', 'pending').get();

  for (const doc of pending.docs) {
    const request = doc.data();
    const tokens = norm(request.medicineName).split(' ').filter(Boolean);
    if (tokens.length === 0 || !tokens.every((t) => haystack.includes(t))) continue;

    const title = `توفر دواء ${after.scientificName}`;
    const body = `أصبح متوفراً في ${pharmacyName} – ${boxesText(after.quantity)}`;

    // الإرسال عبر FCM؛ فشله (رمز قديم مثلاً) لا يمنع ظهور الإشعار داخل التطبيق
    if (request.fcmToken) {
      try {
        await getMessaging().send({
          token: request.fcmToken,
          notification: { title, body },
          data: { route: 'notifications' },
          android: { priority: 'high' },
        });
      } catch (error) {
        console.warn('تعذر إرسال FCM للطلب', doc.id, error.message);
      }
    }

    await doc.ref.update({
      status: 'sent',
      matchedPharmacyId: after.pharmacyId,
      sentAt: FieldValue.serverTimestamp(),
      title,
      body,
      isRead: false,
    });
  }
});
