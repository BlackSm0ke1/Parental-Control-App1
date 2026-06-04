import 'package:cloud_firestore/cloud_firestore.dart';

// Assuming you have a Firestore instance
final FirebaseFirestore firestore = FirebaseFirestore.instance;

// Function to print a document
void printDocument(String collectionName, String documentId) async {
  try {
    // Get document reference
    DocumentReference docRef = firestore.collection(collectionName).doc(documentId);

    // Get document snapshot
    DocumentSnapshot docSnapshot = await docRef.get();

    // Check if the document exists
    if (docSnapshot.exists) {
      // Print document data
      print('Document data: ${docSnapshot.data()}');
    } else {
      print('Document does not exist');
    }
  } catch (e) {
    print('Error: $e');
  }
}

// Assuming you have a Firestore instance
final FirebaseFirestore field = FirebaseFirestore.instance;

// Function to get a specific field from a document
Future<void> getField(String collectionName, String documentId, String fieldName) async {
  try {
    // Get document reference
    DocumentReference docRef = field.collection(collectionName).doc(documentId);

    // Get document snapshot
    DocumentSnapshot docSnapshot = await docRef.get();

    // Check if the document exists
    if (docSnapshot.exists) {
      // Get the specific field
      dynamic fieldValue = docSnapshot.get(fieldName);

      if (fieldValue != null) {
        // Print or use the field value
        print('Field value: $fieldValue');
      } else {
        print('Field does not exist in the document');
      }
    } else {
      print('Document does not exist');
    }
  } catch (e) {
    print('Error: $e');
  }
}

