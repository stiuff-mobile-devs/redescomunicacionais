import { onSchedule } from "firebase-functions/v2/scheduler";
import * as logger from "firebase-functions/logger";
import * as admin from "firebase-admin";

const SOURCE_COLLECTION = "news";
const ARCHIVE_COLLECTION = "news_archive";
const TARGET_STATUSES = ["deletada", "rascunho"];
const DAYS_THRESHOLD = 30;
const BATCH_SIZE = 200;

export const archiveOldNews = onSchedule(
  {
    schedule: "0 3 * * *",
    timeZone: "America/Sao_Paulo",
    memory: "256MiB",
    timeoutSeconds: 300,
  },
  async () => {
    const db = admin.firestore();
    const cutoffDate = new Date(Date.now() - DAYS_THRESHOLD * 24 * 60 * 60 * 1000);
    const cutoffTimestamp = admin.firestore.Timestamp.fromDate(cutoffDate);

    let totalArchived = 0;

    while (true) {
      const snapshot = await db
        .collection(SOURCE_COLLECTION)
        .where("status", "in", TARGET_STATUSES)
        .where("lastUpdated", "<=", cutoffTimestamp)
        .limit(BATCH_SIZE)
        .get();

      if (snapshot.empty) {
        break;
      }

      const batch = db.batch();

      for (const doc of snapshot.docs) {
        const archiveRef = db.collection(ARCHIVE_COLLECTION).doc(doc.id);
        batch.set(archiveRef, {
          ...doc.data(),
          archivedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
        batch.delete(doc.ref);
      }

      await batch.commit();
      totalArchived += snapshot.size;

      if (snapshot.size < BATCH_SIZE) {
        break;
      }
    }

    logger.info(
      `Arquivamento concluído. Total de notícias movidas de '${SOURCE_COLLECTION}' para '${ARCHIVE_COLLECTION}': ${totalArchived}`
    );
  }
);
