import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/firebase_providers.dart';

class ReviewWorkerScreen extends ConsumerStatefulWidget {
  final String serviceRequestId;
  final String assignedWorkerId;
  final String clientId;

  const ReviewWorkerScreen({
    super.key,
    required this.serviceRequestId,
    required this.assignedWorkerId,
    required this.clientId,
  });

  @override
  ConsumerState<ReviewWorkerScreen> createState() => _ReviewWorkerScreenState();
}

class _ReviewWorkerScreenState extends ConsumerState<ReviewWorkerScreen> {
  double _rating = 3.0;
  final _commentController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submitReview() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final firestoreService = ref.read(firestoreServiceProvider);
      final review = ReviewModel(
        id: '', // Firestore will generate
        serviceRequestId: widget.serviceRequestId,
        workerId: widget.assignedWorkerId,
        clientId: widget.clientId,
        rating: _rating,
        comment: _commentController.text.trim(),
        createdAt: DateTime.now(),
      );

      await firestoreService.addReview(review);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Évaluation soumise avec succès!')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la soumission: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Évaluer l\'Ouvrier'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Note: ${_rating.toStringAsFixed(1)}'),
            Slider(
              value: _rating,
              min: 1.0,
              max: 5.0,
              divisions: 4,
              label: _rating.toStringAsFixed(1),
              onChanged: (newValue) {
                setState(() {
                  _rating = newValue;
                });
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _commentController,
              decoration: const InputDecoration(
                labelText: 'Commentaire (optionnel)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _submitReview,
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Soumettre l\'évaluation'),
            ),
          ],
        ),
      ),
    );
  }
}
