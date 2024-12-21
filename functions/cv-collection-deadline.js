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

    // Query documents where cvCollectionDeadline is greater than or equal to today
    const querySnapshot = await internshipsRef.where('cvCollectionDeadline', '<=', today).get();

    let updatedCount = 0;
    const batch = db.batch();

    querySnapshot.forEach((doc) => {
      const data = doc.data();
      console.log(`cvCollectionDeadline: ${data.cvCollectionDeadline.toDate()}`);
      console.log(`Processing internship with ID: ${doc.id}`);

      if (data.status === 'CVcollection') {
        // Update the status to "Updated"
        batch.update(doc.ref, { status: 'Interviewing' });
        updatedCount++;
      }
    });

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

// Define a route for Cloud Run
app.get('/', async (req, res) => {
  await updateInternshipStatuses();
  res.send('Internship statuses updated successfully!');
});

// Start the server
app.listen(PORT, () => {
  console.log(`Service running on port ${PORT}`);
});
