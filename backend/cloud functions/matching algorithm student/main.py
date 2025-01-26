import firebase_admin
from firebase_admin import firestore
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity
from geopy.geocoders import Nominatim
from geopy.distance import geodesic
import datetime

# Initialize Firebase Admin
if not firebase_admin._apps:
    firebase_admin.initialize_app()

db = firestore.client()
geolocator = Nominatim(user_agent="geo-matching")

def calculate_score(student, internship, weights):
    try:
        #location
        if internship.get('terms', {}).get('remoteWorkOption') is True:
            location_score = weights['location']
        else:
            student_location = geolocator.geocode(student.get('location', ''))
            print(f"student location: {student_location}")
            internship_location = geolocator.geocode(internship.get('location', ''))
            print(f"internship location: {internship_location}")
            if student_location and internship_location:
                student_coords = (student_location.latitude, student_location.longitude)
                print(f"student coordinates: {student_coords}")
                internship_coords = (internship_location.latitude, internship_location.longitude)
                print(f"internship coordinates: {internship_coords}")
                distance = geodesic(student_coords, internship_coords).kilometers
                #max distance changeable
                max_distance = 100
                location_score = max(0, (1 - min(distance / max_distance, 1)) * weights['location'])
            else:
                location_score = 0
    except Exception as e:
        print(f"Error during location matching: {e}")
        location_score = 0

    #text matching
    student_text = ""
    cv = student.get('cv', {})
    student_text += " ".join(cv.get('skills', [])) + " "
    student_text += " ".join(cv.get('experience', [])) + " "
    student_text += " ".join(cv.get('attitudes', [])) + " "
    student_text += student.get('bio', '')

    internship_text = f"{internship.get('title', '')} {internship.get('applicationDomain', '')} "
    tasks = internship.get('tasks', [])
    internship_text += " ".join(tasks) + " "
    internship_text += internship.get('description', '')

    try:
        vectorizer = TfidfVectorizer().fit_transform([student_text, internship_text])
        text_similarity = cosine_similarity(vectorizer[0:1], vectorizer[1:2])[0][0]
    except ValueError as e:
        print(f"Error during text similarity calculation: {e}")
        text_similarity = 0

    text_score = text_similarity * weights['cv']

    terms_score = 0
    benefits_score = 0

    #additional score
    #others are not taken into account
    terms_score = sum(1 for key in ['isPaid', 'providesMentorship', 'providesTraining']
                      if internship['terms'].get(key) is True)
    benefits_score = sum(1 for key in ['healthInsurance', 'transportationAllowance', 'remoteWorkOption', 'gymMembership']
                         if internship['benefits'].get(key) is True)

    max_terms = 3
    max_benefits = 4
    additional_score = ((terms_score / max_terms) + (benefits_score / max_benefits)) * weights['additional']


    total_score = location_score + text_score + additional_score
    print(f"Calculated score: {total_score} (Location: {location_score}, Text: {text_score}, Additional: {additional_score})")
    return total_score

def on_student_cv_update(event, context):
    doc_id = context.resource.split('/')[-1]

    old_fields = event.get('oldValue', {}).get('fields', {})
    new_fields = event.get('value', {}).get('fields', {})

    # Skip if there is no `cv` in new document
    if 'cv' not in new_fields:
        print("No 'cv' map in the new document. Skipping.")
        return

    # Skip if `cv` has not changed
    if 'cv' in old_fields and new_fields.get('cv') == old_fields.get('cv'):
        print("The 'cv' map did not change. Skipping.")
        return

    # Fetch the student document
    student_ref = db.collection('student').document(doc_id)
    student_snapshot = student_ref.get()
    if not student_snapshot.exists:
        print(f"Student document {doc_id} not found.")
        return

    student_data = student_snapshot.to_dict()

    # Fetch internships
    try:
        internships_query = db.collection('internships').where('status', '==', 'CVcollection')
        internships = internships_query.stream()
    except Exception as e:
        print(f"Error fetching internships: {e}")
        return

    weights = {'location': 30, 'cv': 50, 'additional': 20}

    matches = []
    for internship_doc in internships:
        internship_data = internship_doc.to_dict()
        if not internship_data:
            continue

        # Log before calculating score
        print(f"Calculating score for internship ID: {internship_doc.id}")
        score = calculate_score(student_data, internship_data, weights)
        matches.append({'id': internship_doc.id, 'score': score})

    matches = sorted(matches, key=lambda x: x['score'], reverse=True)[:3]

    # Save matches to Firestore
    match_doc_ref = db.collection('match').document(doc_id)
    existing_match_snapshot = match_doc_ref.get()

    new_match_ids = [m['id'] for m in matches]
    if existing_match_snapshot.exists:
        existing_data = existing_match_snapshot.to_dict()
        if existing_data.get('matches') == new_match_ids:
            print("Matches remain the same. No update needed.")
            return

    match_data = {
        'matches': new_match_ids,
        'calculatedAt': datetime.datetime.utcnow().isoformat(),
        'isRead': False,
    }
    try:
        match_doc_ref.set(match_data)
        print(f"Matches updated for student {doc_id}: {new_match_ids}")
    except Exception as e:
        print(f"Error saving matches for student {doc_id}: {e}")
