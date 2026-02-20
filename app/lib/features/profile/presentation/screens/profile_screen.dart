import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/theme/brand_theme.dart';
import '../../../../core/widgets/error_display_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/child_profile.dart';
import '../providers/profile_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  final String childId;

  const ProfileScreen({
    super.key,
    required this.childId,
  });

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _interestsController;
  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _interestsController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _interestsController.dispose();
    super.dispose();
  }

  void _initializeControllers(ChildProfile profile) {
    if (!_isEditing && !_isSaving) {
      _nameController.text = profile.name;
      _interestsController.text = profile.interests.join(', ');
    }
  }

  Future<void> _saveProfile(ChildProfile profile) async {
    setState(() => _isSaving = true);
    
    final interests = _interestsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final updatedProfile = profile.copyWith(
      name: _nameController.text,
      interests: interests,
      updatedAt: DateTime.now(),
    );

    try {
      await ref.read(updateChildProfileProvider(updatedProfile).future);
      if (mounted) {
        setState(() {
          _isSaving = false;
          _isEditing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Update failed: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(childProfileProvider(widget.childId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Child Profile'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit_rounded),
              onPressed: () => setState(() => _isEditing = true),
            )
          else
            IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => setState(() => _isEditing = false),
            ),
        ],
      ),
      body: profileAsync.when(
        data: (profile) {
          _initializeControllers(profile);
          return _buildContent(profile);
        },
        loading: () => const LoadingWidget(message: 'Loading profile...'),
        error: (error, stack) => ErrorDisplayWidget(
          failure: ServerFailure(error.toString()),
          onRetry: () => ref.invalidate(childProfileProvider(widget.childId)),
        ),
      ),
      bottomNavigationBar: _isEditing ? _buildSaveButton(profileAsync) : null,
    );
  }

  Widget _buildContent(ChildProfile profile) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundColor: BrandTheme.primaryPurple.withOpacity(0.1),
                  child: Text(
                    profile.name.isNotEmpty
                        ? profile.name[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: BrandTheme.primaryPurple,
                    ),
                  ),
                ),
                if (_isEditing)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: BrandTheme.primaryPurple,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          
          if (_isEditing) ...[
            _buildTextField('Display Name', _nameController, Icons.face),
            const SizedBox(height: 16),
            _buildTextField('Interests (comma separated)', _interestsController, Icons.star),
            const SizedBox(height: 24),
          ] else ...[
            _buildInfoTile('Name', profile.name, Icons.face),
            _buildInfoTile('Age', '${profile.age} years old', Icons.calendar_today),
            const SizedBox(height: 16),
            const Text(
              'Interests',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: profile.interests.map((interest) => Chip(
                label: Text(interest),
                backgroundColor: BrandTheme.primaryPurple.withOpacity(0.05),
                side: BorderSide.none,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              )).toList(),
            ),
          ],
          
          const SizedBox(height: 32),
          const Divider(),
          const SizedBox(height: 24),
          const Text(
            'Skill Progress',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
          ),
          const SizedBox(height: 16),
          if (profile.skillLedger.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Text('No skills tracked yet. Start a session to begin!'),
              ),
            )
          else
            ...profile.skillLedger.values.map((skill) => _buildSkillTile(skill)).toList(),
          
          const SizedBox(height: 40),
          if (!_isEditing)
            Center(
              child: TextButton.icon(
                onPressed: () => _confirmDelete(),
                icon: const Icon(Icons.delete_forever, color: Colors.red),
                label: const Text('Delete Profile', style: TextStyle(color: Colors.red)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildInfoTile(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: BrandTheme.primaryPurple, size: 24),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSkillTile(SkillLedgerEntry skill) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(skill.skillName, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Level ${skill.level} • ${skill.successes}/${skill.attempts} successes'),
        trailing: CircularProgressIndicator(
          value: skill.successRate,
          backgroundColor: Colors.grey.shade200,
          color: BrandTheme.primaryPurple,
          strokeWidth: 6,
        ),
      ),
    );
  }

  Widget _buildSaveButton(AsyncValue<ChildProfile> profileAsync) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: _isSaving ? null : () {
            profileAsync.whenData((profile) => _saveProfile(profile));
          },
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 54),
            backgroundColor: BrandTheme.primaryPurple,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(BrandTheme.cornerRadiusLarge)),
          ),
          child: _isSaving
              ? const CircularProgressIndicator(color: Colors.white)
              : const Text('Save Changes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Profile?'),
        content: const Text('This will permanently remove all learning progress and history. This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteProfile();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteProfile() async {
    try {
      await ref.read(deleteChildProfileProvider(widget.childId).future);
      if (mounted) {
        context.go(AppRouter.home);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile deleted')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Delete failed: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
}
