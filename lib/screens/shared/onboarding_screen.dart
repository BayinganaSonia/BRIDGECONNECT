import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import '../startup/startup_home_screen.dart';
import '../student/student_home_screen.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  final String role;

  const OnboardingScreen({super.key, required this.role});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final nameController = TextEditingController();
  final bioController = TextEditingController();
  final skillsController = TextEditingController();
  final companyController = TextEditingController();
  bool isSaving = false;

  @override
  void dispose() {
    nameController.dispose();
    bioController.dispose();
    skillsController.dispose();
    companyController.dispose();
    super.dispose();
  }

  Future<void> completeOnboarding() async {
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) {
      return;
    }

    setState(() => isSaving = true);

    final firestoreService = ref.read(firestoreServiceProvider);
    final skills = skillsController.text
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();

    try {
      await firestoreService.updateUserProfile(
        uid: user.uid,
        updates: {
          'name': nameController.text.trim(),
          'bio': bioController.text.trim(),
          'skills': skills,
          'companyName': widget.role == 'Startup'
              ? companyController.text.trim()
              : '',
          'isOnboarded': true,
        },
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Welcome aboard! Your profile is ready.')),
      );

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => widget.role == 'Startup'
              ? const StartupHomeScreen()
              : const StudentHomeScreen(),
        ),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(currentUserProfileProvider);

    return profileState.when(
      data: (profile) {
        if (profile != null && nameController.text.isEmpty) {
          nameController.text = profile.name;
          bioController.text = profile.bio;
          skillsController.text = profile.skills.join(', ');
          companyController.text = profile.companyName;
        }

        return Scaffold(
          backgroundColor: Theme.of(context).colorScheme.surface,
          appBar: AppBar(
            title: const Text('Welcome to BridgeConnect'),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.role == 'Startup'
                              ? 'Tell us about your venture'
                              : 'Set up your student profile',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          widget.role == 'Startup'
                              ? 'Add your company details so students can discover your opportunities.'
                              : 'Showcase your interests and skills to attract the right opportunities.',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Display name',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: bioController,
                  minLines: 3,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Short bio',
                    alignLabelWithHint: true,
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(top: 16),
                      child: Icon(Icons.notes_outlined),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (widget.role == 'Startup')
                  TextField(
                    controller: companyController,
                    decoration: const InputDecoration(
                      labelText: 'Startup / venture name',
                      prefixIcon: Icon(Icons.business_outlined),
                    ),
                  ),
                if (widget.role == 'Startup') const SizedBox(height: 16),
                TextField(
                  controller: skillsController,
                  decoration: const InputDecoration(
                    labelText: 'Skills (comma separated)',
                    prefixIcon: Icon(Icons.star_border),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: isSaving ? null : completeOnboarding,
                    child: isSaving
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Continue'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, _) =>
          const Scaffold(body: Center(child: Text('Unable to load profile'))),
    );
  }
}
