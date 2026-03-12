import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  static final _auth = FirebaseAuth.instance;
  static final _db = FirebaseFirestore.instance;

  static final List<Map<String, dynamic>> _preguntas = [
    {
      'question': '¿Cuál es la capital de Francia?',
      'options': ['París', 'Roma', 'Madrid', 'Berlín'],
      'correctIndex': 0, // París (Botón Rojo)
    },
    {
      'question': '¿Qué lenguaje usa Flutter?',
      'options': ['Java', 'Kotlin', 'Dart', 'Swift'],
      'correctIndex': 2, // Dart (Botón Amarillo)
    },
    {
      'question': '¿Cuánto es 5 + 7?',
      'options': ['10', '12', '14', '15'],
      'correctIndex': 1, // 12 (Botón Azul)
    },
    {
      'question': '¿Quién pinto La Mona Lisa?',
      'options': ['Picasso', 'Van Gogh', 'Da Vinci', 'Dali'],
      'correctIndex': 2, // Da Vinci (Botón Amarillo)
    },
    {
      'question': '¿Cuál es el planeta más grande?',
      'options': ['Tierra', 'Marte', 'Júpiter', 'Saturno'],
      'correctIndex': 2, // Júpiter (Botón Amarillo)
    },
    {
      'question': '¿Qué significa CPU?',
      'options': ['Central Process Unit', 'Computer Personal Unit', 'Central Play Unit', 'Control Power Unit'],
      'correctIndex': 0, // Central Process Unit (Botón Rojo)
    },
    {
      'question': '¿En qué año se descubrió América?',
      'options': ['1492', '1592', '1392', '1692'],
      'correctIndex': 0, // 1492 (Botón Rojo)
    }
  ];

  static Future<void> login() async {
    if (_auth.currentUser == null) {
      await _auth.signInAnonymously();
      print("GGA_LOG: Login anónimo Profesor ok.");
    }
  }

  static Future<int> generateUniqueCode() async {
    int code;
    bool exists;
    do {
      code = Random().nextInt(900000) + 100000;
      final query = await _db.collection('games').where('code', isEqualTo: code).where('status', isEqualTo: 'waiting').get();
      exists = query.docs.isNotEmpty;
    } while (exists);
    return code;
  }

  static Future<String> createGame() async {
    await login();
    final code = await generateUniqueCode();
    final doc = await _db.collection('games').add({
      'code': code,
      'status': 'waiting',
      'currentQuestionIndex': 0,
      'questions': _preguntas,
      'createdAt': FieldValue.serverTimestamp(),
    });
    print("GGA_LOG: Partida creada con código $code");
    return doc.id;
  }

  static Future<void> startGame(String gameId) async {
    await _db.collection('games').doc(gameId).update({'status': 'started'});
    print("GGA_LOG: ¡Partida iniciada!");
  }

  static Future<void> nextQuestion(String gameId, int currentIndex) async {
    if (currentIndex + 1 < _preguntas.length) {
      await _db.collection('games').doc(gameId).update({
        'currentQuestionIndex': currentIndex + 1
      });
      print("GGA_LOG: Pasando a pregunta ${currentIndex + 1}");
    } else {
      await _db.collection('games').doc(gameId).update({'status': 'finished'});
      print("GGA_LOG: Partida finalizada.");
    }
  }

  static Stream<DocumentSnapshot> gameStream(String gameId) {
    return _db.collection('games').doc(gameId).snapshots();
  }

  static Stream<QuerySnapshot> playersStream(String gameId) {
    return _db.collection('games').doc(gameId).collection('players').orderBy('score', descending: true).snapshots();
  }
}