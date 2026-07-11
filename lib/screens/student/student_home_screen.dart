import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/opportunity_model.dart';
import '../../models/user_model.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_provider.dart';
import '../shared/onboarding_screen.dart';
import '../../widgets/job_card.dart';

class StudentHomeScreen extends ConsumerStatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  ConsumerState<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends ConsumerState<StudentHomeScreen> {
  int _selectedIndex = 0;
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> applyToOpportunity(
    OpportunityModel opportunity,
    UserModel profile,
  ) async {
    final firestoreService = ref.read(firestoreServiceProvider);
    final alreadyApplied = await firestoreService.alreadyApplied(
      studentId: profile.uid,
      opportunityId: opportunity.id,
    );

    if (alreadyApplied) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You have already applied to this opportunity.'),
        ),
      );
      return;
    }

    await firestoreService.applyToOpportunity(
      opportunityId: opportunity.id,
      opportunityTitle: opportunity.title,
      studentId: profile.uid,
      studentName: profile.name,
      studentEmail: profile.email,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Application submitted. Great job!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(currentUserProfileProvider);
    final opportunitiesState = ref.watch(opportunitiesProvider);

    return profileState.when(
      data: (profile) {
        if (profile == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          backgroundColor: Theme.of(context).colorScheme.surface,
          body: Column(
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(32),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(24, 40, 24, 28),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, ${profile.name}',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Discover internships and startup roles tailored for you.',
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: IndexedStack(
                  index: _selectedIndex,
                  children: [
                    _buildDiscoverTab(profile, opportunitiesState),
                    _buildApplicationsTab(profile),
                    _buildProfileTab(profile),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) =>
                setState(() => _selectedIndex = index),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.explore),
                label: 'Discover',
              ),
              NavigationDestination(
                icon: Icon(Icons.assignment_turned_in),
                label: 'Applications',
              ),
              NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
            ],
          ),
        );
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, _) =>
          const Scaffold(body: Center(child: Text('Unable to load profile'))),
    );
  }

  Widget _buildDiscoverTab(
    UserModel profile,
    AsyncValue<List<OpportunityModel>> opportunitiesState,
  ) {
    return opportunitiesState.when(
      data: (opportunities) {
        final filtered = opportunities.where((opportunity) {
          final query = searchController.text.toLowerCase();
          if (query.isEmpty) return true;
          return opportunity.title.toLowerCase().contains(query) ||
              opportunity.description.toLowerCase().contains(query) ||
              opportunity.category.toLowerCase().contains(query) ||
              opportunity.skills.join(' ').toLowerCase().contains(query);
        }).toList();

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(opportunitiesProvider),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            children: [
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Recommended for you',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Tap into fresh opportunities from startups and community projects.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search opportunities',
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 20),
              if (filtered.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'No opportunities match your search yet. Try a broader keyword.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                )
              else
                ...filtered.map(
                  (opportunity) => OpportunityCard(
                    opportunity: opportunity,
                    onApply: () => applyToOpportunity(opportunity, profile),
                  ),
                ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) =>
          const Center(child: Text('Unable to load opportunities')),
    );
  }

  Widget _buildApplicationsTab(UserModel profile) {
    final applicationsState = ref.watch(
      studentApplicationsProvider(profile.uid),
    );

    return applicationsState.when(
      data: (applications) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          children: [
            Text(
              'Your applications',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (applications.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'You have not applied to any opportunities yet. Browse the discover tab to start applying.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              )
            else
              ...applications.map(
                (application) => Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFF7C3AED),
                      child: Icon(Icons.assignment_turned_in_outlined,
                          color: Colors.white),
                    ),
                    title: Text(application.opportunityTitle),
                    subtitle: Text('Status: ${application.status}'),
                  ),
                ),
              ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => const Center(child: Text('Unable to load applications')),
    );
  }

  Widget _buildProfileTab(UserModel profile) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: Text(
                        profile.name.isNotEmpty ? profile.name[0] : 'S',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.name,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(profile.email),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  profile.bio.isEmpty
                      ? 'Add a short bio to describe your interests and goals.'
                      : profile.bio,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: profile.skills.isEmpty
                      ? [const Chip(label: Text('Build your skills'))]
                      : profile.skills
                          .map((skill) => Chip(label: Text(skill)))
                          .toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => OnboardingScreen(role: profile.role),
              ),
            );
          },
          icon: const Icon(Icons.edit),
          label: const Text('Update profile'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () async {
            await ref.read(authProvider).logout();
          },
          icon: const Icon(Icons.logout),
          label: const Text('Sign out'),
        ),
      ],
    );
  }
}
