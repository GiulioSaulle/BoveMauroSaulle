import firebase_admin
from firebase_admin import firestore
from sklearn.metrics.pairwise import cosine_similarity
from sentence_transformers import SentenceTransformer
import numpy as np
import functions_framework

#initialize Firebase Admin SDK
firebase_admin.initialize_app()
db = firestore.client()

#load the pre-trained CLIP model IF YOU CAN!
#NOTICE: this is a heavy model, so if you want to use it you NEED a big backend machine!
#model = SentenceTransformer('clip-ViT-B-32')

#instead we settle for
    model = SentenceTransformer('all-MiniLM-L6-v2')

def get_text_embedding(text):
    """generates the vector embedding for a given text."""
    return model.encode(text, convert_to_tensor=True)

@functions_framework.http
def match_student_with_internships(request):
    """
    finds the best matches for a student given their ID.
    """
    try:
        #retrieve parameters from the HTTP request
        request_json = request.get_json(silent=True)
        if not request_json or 'studentId' not in request_json:
            return {"error": "Missing 'studentId' in request."}, 400

        student_id = request_json['studentId']

        #retrieve student data from Firestore
        student_doc = db.collection('student').document(student_id).get()
        if not student_doc.exists:
            return {"error": f"Student {student_id} not found."}, 404

        student_data = student_doc.to_dict()

        #combine the student's CV into a single description
        student_description = f"Skills: {', '.join(student_data['cv']['skills'])}. " \
                              f"Experience: {', '.join(student_data['cv']['experience'])}. " \
                              f"Attitudes: {', '.join(student_data['cv']['attitudes'])}."

        #compute the student's embedding
        student_embedding = get_text_embedding(student_description)

        #retrieve all internships from Firestore
        internships = db.collection('internships').stream()

        #compute similarities between the student and each internship
        matches = []
        for internship in internships:
            internship_data = internship.to_dict()

            #combine the tasks and description of the internship into a single text
            internship_description = f"Tasks: {', '.join(internship_data['tasks'])}. " \
                                     f"Description: {internship_data['description']}."

            #compute the internship's embedding
            internship_embedding = get_text_embedding(internship_description)

            #compute cosine similarity
            similarity = cosine_similarity(
                student_embedding.reshape(1, -1),
                internship_embedding.reshape(1, -1)
            )[0][0]

            matches.append((internship.id, similarity))

        #sort internships by similarity
        matches.sort(key=lambda x: x[1], reverse=True)

        #get the top 3 matches
        top_matches = [match[0] for match in matches[:3]]

        #return the IDs of the top matches
        return {"top_matches": top_matches}, 200

    except Exception as e:
        return {"error": str(e)}, 500
