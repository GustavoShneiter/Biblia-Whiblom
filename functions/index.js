const {onCall, HttpsError} = require("firebase-functions/v2/https");
const {initializeApp} = require("firebase-admin/app");
const {getAuth} = require("firebase-admin/auth");
const {getFirestore} = require("firebase-admin/firestore");
const {getStorage} = require("firebase-admin/storage");

initializeApp();

exports.deleteAccount = onCall(
  {
    enforceAppCheck: true,
    region: "southamerica-east1",
  },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Entre novamente para excluir sua conta.");
    }

    const uid = request.auth.uid;
    const firestore = getFirestore();
    const bucket = getStorage().bucket();

    await firestore.recursiveDelete(firestore.doc(`users/${uid}`));
    await bucket.deleteFiles({prefix: `users/${uid}/`});
    await getAuth().deleteUser(uid);

    return {deleted: true};
  },
);
