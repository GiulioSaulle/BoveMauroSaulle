from flask import Flask, request, jsonify
import tensorflow_hub as hub

app = Flask(__name__)
model = hub.load("https://tfhub.dev/google/universal-sentence-encoder/4")

@app.route("/generate-embedding", methods=["POST"])
def generate_embedding():
    try:
        data = request.json
        texts = data.get("texts", [])
        if not texts:
            return jsonify({"error": "No texts provided"}), 400

        embeddings = model(texts).numpy().tolist()
        return jsonify({"embeddings": embeddings})
    except Exception as e:
        return jsonify({"error": str(e)}), 500

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)
