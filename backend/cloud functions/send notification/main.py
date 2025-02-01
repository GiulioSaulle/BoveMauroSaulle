import firebase_admin
from firebase_admin import credentials, firestore, messaging

# Inizializza Firebase Admin SDK
cred = credentials.ApplicationDefault()
firebase_admin.initialize_app(cred)
db = firestore.client()

def send_notification(event, context):
    """Function triggered by new message"""
    
    #retrieve data
    resource_path = context.resource
    resource_parts = resource_path.split('/')

    #check on length
    if len(resource_parts) < 6:
        print(f"path not found: {resource_path}")
        return

    user_id = resource_parts[-3] 
    message_id = resource_parts[-1]

    #doc retrieve
    doc_ref = db.collection('messages').document(user_id).collection('application').document(message_id)
    doc = doc_ref.get()

    if not doc.exists:
        print("doc not found, path: messages/{user_id}/application/{message_id}")
        return
    
    message_data = doc.to_dict()

    #token FCM retrieve
    token_doc = db.collection('tokens').document(user_id).get()
    if not token_doc.exists:
        print(f"no token FCM for {user_id}")
        return
    
    fcm_token = token_doc.to_dict().get("token")

    #notification
    message = messaging.Message(
        notification=messaging.Notification(
            title=message_data.get("title"),
            body=message_data.get("message"),
        ),
        token=fcm_token,
    )

    #notification push (FCM)
    try:
        response = messaging.send(message)
        print(f"successfully sent {response}")
    except Exception as e:
        print(f"error: {e}")
