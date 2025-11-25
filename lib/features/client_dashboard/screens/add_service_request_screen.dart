import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/models/models.dart';
import '../../../core/providers/firebase_providers.dart';

class AddServiceRequestScreen extends ConsumerStatefulWidget {
  const AddServiceRequestScreen({super.key});

  @override
  ConsumerState<AddServiceRequestScreen> createState() => _AddServiceRequestScreenState();
}

class _AddServiceRequestScreenState extends ConsumerState<AddServiceRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();
  final _addressController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _submitRequest() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final user = ref.read(authStateChangesProvider).value;
      if (user == null) return;

      final firestoreService = ref.read(firestoreServiceProvider);
      final newRequest = ServiceRequestModel(
        id: '', // Firestore will generate it
        clientId: user.uid,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _categoryController.text.trim(),
        address: _addressController.text.trim(),
        location: const GeoPoint(0, 0), // Placeholder, can be improved with a map picker
        status: ServiceRequestStatus.ouverte,
        createdAt: DateTime.now(),
      );

      await firestoreService.addServiceRequest(newRequest);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Votre demande a été envoyée')),
        );
        context.go('/client/dashboard');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la création: ${e.toString()}')),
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
        title: const Text('Nouvelle Demande de Service'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(controller: _titleController, decoration: const InputDecoration(labelText: 'Titre'), validator: (v) => v!.isEmpty ? 'Champ requis' : null),
                const SizedBox(height: 8),
                TextFormField(controller: _descriptionController, decoration: const InputDecoration(labelText: 'Description'), maxLines: 5, validator: (v) => v!.isEmpty ? 'Champ requis' : null),
                const SizedBox(height: 8),
                TextFormField(controller: _categoryController, decoration: const InputDecoration(labelText: 'Catégorie (ex: Plomberie)'), validator: (v) => v!.isEmpty ? 'Champ requis' : null),
                const SizedBox(height: 8),
                TextFormField(controller: _addressController, decoration: const InputDecoration(labelText: 'Adresse'), validator: (v) => v!.isEmpty ? 'Champ requis' : null),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isLoading ? null : _submitRequest,
                  style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                  child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Soumettre la demande'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
