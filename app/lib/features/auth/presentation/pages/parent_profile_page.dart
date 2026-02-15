import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../../../profile/domain/entities/child_profile.dart';

class ParentProfilePage extends StatelessWidget {
  const ParentProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        return state.maybeWhen(
          authenticated: (user, children, selectedChildId) {
            return Scaffold(
              appBar: AppBar(
                title: const Text('Parent Dashboard'),
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.logout),
                    onPressed: () => _confirmLogout(context),
                  ),
                ],
              ),
              body: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _buildParentCard(user.parent),
                  const SizedBox(height: 24),
                  const Text(
                    'Your Children',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ...children.map((child) => _buildChildTile(
                    context, 
                    child, 
                    isSelected: child.id == selectedChildId
                  )),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => _showAddChildDialog(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Another Child'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orangeAccent,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            );
          },
          orElse: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
        );
      },
    );
  }

  Widget _buildParentCard(dynamic parent) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.deepPurple.shade100,
              child: const Icon(Icons.person, size: 40, color: Colors.deepPurple),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    parent.name,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    parent.email,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChildTile(BuildContext context, ChildProfile child, {required bool isSelected}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: isSelected 
          ? const BorderSide(color: Colors.deepPurple, width: 2) 
          : BorderSide.none,
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isSelected ? Colors.deepPurple : Colors.grey.shade200,
          child: Icon(
            Icons.child_care, 
            color: isSelected ? Colors.white : Colors.grey.shade600
          ),
        ),
        title: Text(
          child.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('Age: ${child.age} • Interests: ${child.interests.join(", ")}'),
        trailing: isSelected 
          ? const Icon(Icons.check_circle, color: Colors.deepPurple)
          : ElevatedButton(
              onPressed: () {
                context.read<AuthBloc>().add(AuthEvent.childSelected(childId: child.id));
              },
              child: const Text('Switch'),
            ),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<AuthBloc>().add(const AuthEvent.logout());
            },
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showAddChildDialog(BuildContext context) {
    final idController = TextEditingController();
    final nameController = TextEditingController();
    final ageController = TextEditingController();
    final interestsController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add a Child'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: idController,
                  decoration: const InputDecoration(labelText: 'Internal ID'),
                  validator: (v) => v!.isEmpty ? 'Enter ID' : null,
                ),
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Display Name'),
                  validator: (v) => v!.isEmpty ? 'Enter name' : null,
                ),
                TextFormField(
                  controller: ageController,
                  decoration: const InputDecoration(labelText: 'Age'),
                  keyboardType: TextInputType.number,
                  validator: (v) => v!.isEmpty ? 'Enter age' : null,
                ),
                TextFormField(
                  controller: interestsController,
                  decoration: const InputDecoration(labelText: 'Interests (comma separated)'),
                  validator: (v) => v!.isEmpty ? 'Enter interests' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final interests = interestsController.text
                    .split(',')
                    .map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .toList();
                
                context.read<AuthBloc>().add(AuthEvent.onboardChild(
                  childId: idController.text,
                  name: nameController.text,
                  age: int.parse(ageController.text),
                  interests: interests,
                ));
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
