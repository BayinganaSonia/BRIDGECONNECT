import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_theme.dart';
import 'create_opportunity_screen.dart';

class StartupHomeScreen extends ConsumerStatefulWidget {
  const StartupHomeScreen({super.key});

  @override
  ConsumerState<StartupHomeScreen> createState() => _StartupHomeScreenState();
}

class _StartupHomeScreenState extends ConsumerState<StartupHomeScreen> {
  int _selectedIndex = 0;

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

        final myPosts = opportunitiesState.when(
          data: (opportunities) => opportunities
              .where((opportunity) => opportunity.postedBy == profile.uid)
              .toList(),
          loading: () => <dynamic>[],
          error: (_, _) => <dynamic>[],
        );

        return Scaffold(
          backgroundColor: Theme.of(context).colorScheme.surface,
          body: Column(
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(32),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(24, 44, 24, 28),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.companyName.isNotEmpty
                            ? profile.companyName
                            : 'Startup Hub',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Create opportunities, connect with students, and grow your impact.',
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
                    _buildOverview(profile, myPosts),
                    _buildManagePage(profile, myPosts),
                  ],
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CreateOpportunityScreen(),
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Post'),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) =>
                setState(() => _selectedIndex = index),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.dashboard),
                label: 'Overview',
              ),
              NavigationDestination(
                icon: Icon(Icons.work_history),
                label: 'My Posts',
              ),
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

  Widget _buildOverview(dynamic profile, dynamic myPosts) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back, ${profile.name}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                Text(
                  'You have ${myPosts.length} active opportunity posts in BridgeConnect.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'What students can expect',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.lightbulb_outline,
                color: AppTheme.primary, size: 28),
            title: const Text('Flexible internship roles'),
            subtitle: const Text(
              'Post software, design, business, and community roles for ALU students.',
            ),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.groups_outlined,
                color: AppTheme.primary, size: 28),
            title: const Text('Real student engagement'),
            subtitle: const Text(
              'Students can discover your startup and apply with one tap.',
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildManagePage(dynamic profile, dynamic myPosts) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      children: [
        Text(
          'Your posted opportunities',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        if (myPosts.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'No opportunities posted yet. Create your first one to start attracting students.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          )
        else
          ...myPosts.map(
            (opportunity) => Card(
              margin: const EdgeInsets.only(bottom: 14),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppTheme.primary,
                  child: Icon(Icons.work_outline, color: Colors.white),
                ),
                title: Text(opportunity.title),
                subtitle: Text(opportunity.description),
              ),
            ),
          ),
      ],
    );
  }
}
