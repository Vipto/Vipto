import requests
import json
import time

url = 'http://127.0.0.1:8000/upload-multi'
print(f"Testing {url} with 5 bottle image.jpg...")
start = time.time()

with open('input/5 bottle image.jpg', 'rb') as f:
    files = {'file': f}
    data = {
        'shop_id': '+919876543210',
        'price': '499',
        'quantity': '5',
        'save_to_firestore': 'true'
    }
    resp = requests.post(url, files=files, data=data, timeout=120)

elapsed = round(time.time() - start, 2)
print(f"HTTP Status: {resp.status_code} (took {elapsed}s)")

if resp.status_code == 200:
    res = resp.json()
    count = res.get('product_count', 0)
    print(f"Detected and created {count} products in Firestore!")
    for idx, p in enumerate(res.get('products', []), start=1):
        print(f"\nProduct #{idx}:")
        print(f"  - ID: {p.get('id')}")
        print(f"  - Name: {p.get('name')}")
        print(f"  - Category: {p.get('category')}")
        print(f"  - Color: {p.get('color')}")
        print(f"  - Tags: {p.get('tags')}")
        print(f"  - Image URL: {p.get('imageUrl')}")
        print(f"  - Firestore Created: {p.get('created_in_firestore')}")
else:
    print("Error response:", resp.text)
