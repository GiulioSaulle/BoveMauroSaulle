
import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

admin.initializeApp();

export const notifyOnApplication = functions
    .region("us-east1")
    .firestore
    .document("internships/{internshipId}")
    .onUpdate(async (change) => {
      const beforeData = change.before.data();
      const afterData = change.after.data();

      // Check if an application was added
      if (beforeData.applications.length < afterData.applications.length) {
        const newApplicantId = afterData.applications.slice(-1)[0];
        const internshipTitle = afterData.title;

        try {
          const companyDoc = await admin.firestore()
              .collection("company")
              .doc(afterData.companyId)
              .get();

          const companyToken = companyDoc.exists
              ? companyDoc.data()?.fcmToken
              : null;

          const studentDoc = await admin.firestore()
              .collection("student")
              .doc(newApplicantId)
              .get();

          const studentToken = studentDoc.exists
              ? studentDoc.data()?.fcmToken
              : null;

          const notifications: Promise<string>[] = [];

          if (companyToken) {
            notifications.push(
                admin.messaging().send({
                  token: companyToken,
                  notification: {
                    title: "New Application Received",
                    body: `A student has applied for the internship: ${internshipTitle}`,
                  },
                }),
            );
          }

          if (studentToken) {
            notifications.push(
                admin.messaging().send({
                  token: studentToken,
                  notification: {
                    title: "Application Submitted",
                    body: `You have successfully applied for the internship: ${internshipTitle}`,
                  },
                }),
            );
          }

          await Promise.all(notifications);
          console.log("Notifications sent successfully.");
        } catch (error) {
          console.error("Error sending notifications:", error);
        }
      }
    });
