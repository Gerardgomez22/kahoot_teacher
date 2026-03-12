import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';

class TeacherScreen extends StatefulWidget {
  const TeacherScreen({super.key});

  @override
  State<TeacherScreen> createState() => _TeacherScreenState();
}

class _TeacherScreenState extends State<TeacherScreen> {
  String? gameId;
  int? gameCode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kahoot Profesor - GGA')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (gameId == null)
              ElevatedButton(
                onPressed: () async {
                  print("GGA_LOG: Profesor crea Kahoot.");
                  final id = await FirebaseService.createGame();
                  final doc = await FirebaseFirestore.instance.collection('games').doc(id).get();
                  setState(() {
                    gameId = id;
                    gameCode = doc['code'];
                  });
                },
                child: const Text('Crear Kahoot'),
              ),
            if (gameId != null) ...[
              StreamBuilder<DocumentSnapshot>(
                stream: FirebaseService.gameStream(gameId!),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const SizedBox();
                  final gameData = snapshot.data!.data() as Map<String, dynamic>;
                  final status = gameData['status'];
                  final currentIndex = gameData['currentQuestionIndex'];

                  return Column(
                    children: [
                      Text('Código: $gameCode', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.amber)),
                      const SizedBox(height: 10),
                      if (status == 'waiting')
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                          onPressed: () => FirebaseService.startGame(gameId!),
                          child: const Text('Empezar Partida', style: TextStyle(fontSize: 20)),
                        )
                      else if (status == 'started')
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                          onPressed: () => FirebaseService.nextQuestion(gameId!, currentIndex),
                          child: Text('Siguiente Pregunta (${currentIndex + 1}/7)', style: const TextStyle(fontSize: 20)),
                        )
                      else
                        const Text('¡Juego Terminado!', style: TextStyle(fontSize: 24, color: Colors.red)),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              const Text('Ranking en Vivo:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseService.playersStream(gameId!),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                    final docs = snapshot.data!.docs;
                    if (docs.isEmpty) return const Text('Ningún alumno conectado');
                    return ListView.builder(
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final doc = docs[index];
                        return Card(
                          color: index == 0 ? Colors.amber.shade900 : Colors.blueGrey.shade800,
                          child: ListTile(
                            leading: CircleAvatar(child: Text('${index + 1}')),
                            title: Text(doc['name'], style: const TextStyle(fontSize: 20)),
                            trailing: Text('${doc['score']} pts', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.greenAccent)),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}