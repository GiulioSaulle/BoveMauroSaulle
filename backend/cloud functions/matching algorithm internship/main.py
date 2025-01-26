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
    #check additional fields in the student object
    phone_score = 1 if student.get('phone') not in (None, "") else 0
    webpage_score = 1 if student.get('webpage') not in (None, "") else 0
    bio_score = 1 if student.get('bio') not in (None, "") else 0

    max_fields = 3

    additional_score = ((phone_score + webpage_score + bio_score)/max_fields) * weights['additional']

    total_score = location_score + text_score + additional_score
    print(f"Calculated score: {total_score} (Location: {location_score}, Text: {text_score}, Additional: {additional_score})")
    return total_score


def on_student_cv_update(event, context):
    doc_id = context.resource.split('/')[-1]

    old_fields = event.get('oldValue', {}).get('fields', {})
    new_fields = event.get('value', {}).get('fields', {})

    if 'cv' not in new_fields or ('cv' in old_fields and new_fields.get('cv') == old_fields.get('cv')):
        print(f"No changes in CV for student {doc_id}. Skipping.")
        return

    student_ref = db.collection('student').document(doc_id)
    student_snapshot = student_ref.get()
    if not student_snapshot.exists:
        print(f"Student document {doc_id} not found.")
        return

    student_data = student_snapshot.to_dict()

    try:
        internships = db.collection('internships').where('status', '==', 'CVcollection').stream()
    except Exception as e:
        print(f"Error fetching internships: {e}")
        return

    weights = {'location': 30, 'cv': 50, 'additional': 20}
    matches = [{'id': doc.id, 'score': calculate_score(student_data, doc.to_dict(), weights)} for doc in internships]

    matches = sorted(matches, key=lambda x: x['score'], reverse=True)[:3]

    match_doc_ref = db.collection('match').document(doc_id)
    match_doc_ref.set({
        'id': doc_id,
        'matches': [m['id'] for m in matches],
        'calculatedAt': datetime.datetime.utcnow().isoformat()
    })
    print(f"Matches updated for student {doc_id}.")


def on_internship_update(event, context):
    doc_id = context.resource.split('/')[-1]

    old_fields = event.get('oldValue', {}).get('fields', {})
    new_fields = event.get('value', {}).get('fields', {})

    if old_fields == new_fields:
        print(f"No changes in internship {doc_id}. Skipping.")
        return

    internship_ref = db.collection('internships').document(doc_id)
    internship_snapshot = internship_ref.get()
    if not internship_snapshot.exists:
        print(f"Internship document {doc_id} not found.")
        return

    internship_data = internship_snapshot.to_dict()

    try:
        students = db.collection('student').stream()
    except Exception as e:
        print(f"Error fetching students: {e}")
        return

    weights = {'location': 30, 'cv': 50, 'additional': 20}
    matches = [{'id': doc.id, 'score': calculate_score(doc.to_dict(), internship_data, weights)} for doc in students]

    matches = sorted(matches, key=lambda x: x['score'], reverse=True)[:3]

    match_doc_ref = db.collection('match').document(doc_id)
    match_doc_ref.set({
        'matches': [m['id'] for m in matches],
        'calculatedAt': datetime.datetime.utcnow().isoformat(),
        'isRead': False
    })
    print(f"Matches updated for internship {doc_id}.")
