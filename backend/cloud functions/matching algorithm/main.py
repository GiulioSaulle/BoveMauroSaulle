import firebase_admin
from firebase_admin import firestore
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity
from geopy.geocoders import Nominatim
from geopy.distance import geodesic
import datetime

# Initialize Firebase Admin SDK
firebase_admin.initialize_app()
db = firestore.client()
geolocator = Nominatim(user_agent="geo-matching")

# Calculate similarity score
def calculate_score(student, internship, weights, is_student):
    # 1. Location matching based on distance (30%)
    try:
        student_location = geolocator.geocode(student['location'])
        internship_location = geolocator.geocode(internship['location'])

        if student_location and internship_location:
            student_coords = (student_location.latitude, student_location.longitude)
            internship_coords = (internship_location.latitude, internship_location.longitude)
            distance = geodesic(student_coords, internship_coords).kilometers
            location_score = max(0, weights['location'] - (distance / 10))  # Deduct points for every 10 km
        else:
            location_score = 0  # Default to 0 if geocoding fails
    except Exception as e:
        print(f"Error in location matching: {e}")
        location_score = 0  # Default to 0 if geocoding fails

    # 2. CV and description matching (50%)
    student_text = f"{', '.join(student['cv']['skills'])} {', '.join(student['cv']['experience'])} {', '.join(student['cv']['attitudes'])} {student['bio']}"
    internship_text = f"{internship['title']} {internship['applicationDomain']} {', '.join(internship['tasks'])} {internship['description']}"

    # Compute text similarity using TF-IDF and cosine similarity
    vectorizer = TfidfVectorizer().fit_transform([student_text, internship_text])
    text_similarity = cosine_similarity(vectorizer[0:1], vectorizer[1:2])[0][0]
    text_score = text_similarity * weights['cv']

    # 3. Additional attributes matching (20%)
    if is_student:
        # For students: match terms and benefits in the internship
        terms_score = sum(1 for key in ['isPaid', 'providesMentorship', 'providesTraining'] if internship['terms'].get(key, False))
        benefits_score = sum(1 for key in ['healthInsurance', 'transportationAllowance', 'remoteWorkOption', 'gymMembership'] if internship['benefits'].get(key, False))
        additional_score = (terms_score + benefits_score) * weights['additional']
    else:
        # For internships: check student fields for completeness
        additional_score = sum(1 for key in ['phone', 'bio', 'website'] if student.get(key, 'Unknown') != 'Unknown') * weights['additional']

    # Total score
    return location_score + text_score + additional_score

# Trigger for matching
def match_trigger(event, context):
    # Retrieve the document ID and data
    doc_id = context.resource.split('/')[-1]
    doc_data = event['value']['fields']

    # Determine if it's a student or internship
    is_student = 'cv' in doc_data

    # Check if relevant fields have been modified
    if is_student and 'cv' not in doc_data:
        print("No CV changes detected. Skipping.")
        return

    if not is_student and 'status' not in doc_data:
        print("No relevant changes detected. Skipping.")
        return

    # Retrieve the list of items to compare
    if is_student:
        comparisons = db.collection('internships').where('status', '==', 'CVcollection').stream()
    else:
        comparisons = db.collection('student').stream()

    # Load weights
    weights = {'location': 30, 'cv': 50, 'additional': 20}

    # Calculate matches
    matches = []
    for comparison in comparisons:
        comparison_data = comparison.to_dict()
        score = calculate_score(doc_data, comparison_data, weights, is_student) if is_student \
            else calculate_score(comparison_data, doc_data, weights, is_student)
        matches.append({'id': comparison.id, 'score': score})

    # Sort by score and take top 3
    matches = sorted(matches, key=lambda x: x['score'], reverse=True)[:3]

    # Check for existing match document
    existing_match = db.collection('match').document(doc_id).get()
    if existing_match.exists:
        existing_data = existing_match.to_dict()
        if existing_data.get('matches') == [m['id'] for m in matches]:
            print("No changes in matches. Skipping update.")
            return

    # Save results to Firestore
    match_data = {
        'id': doc_id,
        'matches': [m['id'] for m in matches],
        'calculatedAt': datetime.datetime.utcnow().isoformat()
    }
    db.collection('match').document(doc_id).set(match_data)