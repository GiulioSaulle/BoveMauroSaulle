const { Firestore } = require("@google-cloud/firestore");
const firestore = new Firestore();

const cosineSimilarity = (vec1, vec2) => {
    const dotProduct = vec1.reduce((acc, val, idx) => acc + val * vec2[idx], 0);
    const magnitudeA = Math.sqrt(vec1.reduce((acc, val) => acc + val * val, 0));
    const magnitudeB = Math.sqrt(vec2.reduce((acc, val) => acc + val * val, 0));
    return dotProduct / (magnitudeA * magnitudeB);
};

exports.calculateMatch = async (req, res) => {
    try {
        const studentsSnapshot = await firestore.collection("students").get();
        const internshipsSnapshot = await firestore.collection("internships").get();

        const students = studentsSnapshot.docs.map((doc) => ({ id: doc.id, ...doc.data() }));
        const internships = internshipsSnapshot.docs.map((doc) => ({ id: doc.id, ...doc.data() }));

        const results = [];
        students.forEach((student) => {
            internships.forEach((internship) => {
                const similarity = cosineSimilarity(student.embedding, internship.embedding);
                results.push({ studentId: student.id, internshipId: internship.id, similarity });
            });
        });

        results.sort((a, b) => b.similarity - a.similarity);
        res.status(200).json({ matches: results });
    } catch (error) {
        console.error("Error calculating matches:", error);
        res.status(500).send("Error calculating matches");
    }
};
