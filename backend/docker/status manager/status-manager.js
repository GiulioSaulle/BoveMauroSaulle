const express = require('express');
const admin = require('firebase-admin');

const app = express();
const PORT = process.env.PORT || 8080;

// Initialize Firebase Admin SDK
admin.initializeApp({
  credential: admin.credential.applicationDefault(),
  databaseURL: "https://sandc-a6d1a.firebaseio.com",
});

const db = admin.firestore();

// Main logic to update internship statuses
async function updateInternshipStatuses() {
  const today = new Date();
  today.setHours(0, 0, 0, 0); // Reset time to midnight
  console.log(`Today's date for comparison: ${today}`);

  try {
    const internshipsRef = db.collection('internships');

    // Query all internships
    const querySnapshot = await internshipsRef.get();

    let updatedCount = 0;
    const batch = db.batch();

    querySnapshot.forEach((doc) => {
      const data = doc.data();
      console.log(`Processing internship with ID: ${doc.id}`);

      //define cvCollectionDeadline
      const cvCollectionDeadline = data.cvCollectionDeadline ? data.cvCollectionDeadline.toDate() : null;

      //update status to 'Interviewing' from 'CVcollection' if today is after or equal to cvCollection
      //termination date
      if ( today >= cvCollectionDeadline && data.status === 'CVcollection') {
        batch.update(doc.ref, { status: 'Interviewing' });
        updatedCount++;
      }

      //handle status changes for 'Interviewing'
      if (data.status === 'Interviewing') {
        //define starting date and end date
        const startingDate = data.startingDate ? data.startingDate.toDate() : null;
        const endDate = data.endingDate ? data.endingDate.toDate() : null;

        if (startingDate && today >= startingDate && !data.accepted) {
          batch.update(doc.ref, { status: 'Archived' });
          console.log(`ID: ${doc.id} moved to Archived (no accepted field).`);
          updatedCount++;
        }

        if (endDate && today >= endDate) {
          batch.update(doc.ref, { status: 'Completed', completedDate: admin.firestore.Timestamp.now() });
          console.log(`ID: ${doc.id} moved to Completed (endDate reached).`);
          updatedCount++;
        }
      }

      //handle status changes for 'Completed'
      if (data.status === 'Completed') {
        //define completedDate as starting from the ending one
        const completedDate = data.endingDate ? data.endingDate.toDate() : null;

        //handle notification of the user (company, university, student) if there isn't at least
        //one feedback

        //if not null
        if (completedDate) {
          const daysSinceCompletion = Math.floor((today - completedDate) / (1000 * 60 * 60 * 24));
          console.log(`day since completion: ${daysSinceCompletion}`)
          if (daysSinceCompletion >= 7) {
            batch.update(doc.ref, { status: 'Archived' });
            console.log(`ID: ${doc.id} moved to Archived (Completed -> Archived after 7 days).`);
            updatedCount++;
          }
        }
      }
    });

    //count how many to update
    if (updatedCount > 0) {
      await batch.commit();
      console.log(`${updatedCount} internship(s) updated successfully!`);
    } else {
      console.log('No internships to update.');
    }
  } catch (error) {
    console.error('Error updating statuses:', error.message);
  }
}

//define a route for Cloud Run
app.get('/', async (req, res) => {
  await updateInternshipStatuses();
  res.send('Internship statuses updated successfully!');
});

//start the server
app.listen(PORT, () => {
  console.log(`Service running on port ${PORT}`);
});
