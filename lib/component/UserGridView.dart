import '../utils/helpers.dart';
import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../style/AppColors.dart';
import 'UserAvatar.dart';

/// Grid of user cards, shared by the doctor / caretaker / patient lists.
///
///  - tapping a card opens [infoBuilder], or – in [selectMode] – closes the
///    screen and returns the chosen user's uid (used when assigning patients);
///  - pull down to reload;
///  - the search icon filters the already-loaded list (no extra queries).
class UserGridView extends StatefulWidget {
  final String title;
  final String emptyText;
  final bool selectMode;
  final Future<List<AppUser>> Function() loader;
  final Widget Function(AppUser user) infoBuilder;

  /// Optional green check on cards, e.g. "this patient already has a doctor".
  final bool Function(AppUser user)? showCheck;

  const UserGridView({
    super.key,
    required this.title,
    required this.emptyText,
    required this.loader,
    required this.infoBuilder,
    this.selectMode = false,
    this.showCheck,
  });

  @override
  State<UserGridView> createState() => _UserGridViewState();
}

class _UserGridViewState extends State<UserGridView> {
  late Future<List<AppUser>> _future;
  List<AppUser> _loaded = [];

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<AppUser>> _load() async {
    _loaded = await widget.loader();
    return _loaded;
  }

  Future<void> _reload() async {
    final next = _load();
    setState(() => _future = next);
    await next;
  }

  void _open(AppUser user) {
    if (widget.selectMode) {
      Navigator.pop(context, user.uid);
    } else {
      Navigator.push(context, MaterialPageRoute(builder: (_) => widget.infoBuilder(user)));
    }
  }

  Future<void> _search() async {
    final picked = await showSearch<AppUser?>(
      context: context,
      delegate: UserSearchDelegate(_loaded),
    );
    if (picked != null && mounted) _open(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          if (!widget.selectMode)
            IconButton(onPressed: _search, icon: const Icon(Icons.search)),
        ],
      ),
      body: FutureBuilder<List<AppUser>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
          final users = snapshot.data ?? [];
          if (users.isEmpty) return Center(child: Text(widget.emptyText));

          final size = MediaQuery.of(context).size;
          return RefreshIndicator(
            onRefresh: _reload,
            child: GridView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: (size.width / 0.6) / (size.height / 1.5),
              ),
              itemCount: users.length,
              itemBuilder: (context, i) => _UserCard(
                user: users[i],
                showCheck: widget.showCheck?.call(users[i]) ?? false,
                onTap: () => _open(users[i]),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  final AppUser user;
  final bool showCheck;
  final VoidCallback onTap;
  const _UserCard({required this.user, required this.showCheck, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            color: AppColors.primary,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              UserAvatar.of(user),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      user.name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.txt),
                    ),
                  ),
                  if (showCheck)
                    const Icon(Icons.check_circle, color: Colors.green, size: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Search box that filters a list of users by name.
class UserSearchDelegate extends SearchDelegate<AppUser?> {
  final List<AppUser> users;
  UserSearchDelegate(this.users);

  @override
  List<Widget> buildActions(BuildContext context) =>
      [IconButton(onPressed: () => query = '', icon: const Icon(Icons.clear))];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        onPressed: () => close(context, null),
        icon: const Icon(Icons.arrow_back),
      );

  @override
  Widget buildResults(BuildContext context) => _matches(context);

  @override
  Widget buildSuggestions(BuildContext context) => _matches(context);

  Widget _matches(BuildContext context) {
    final q = query.trim().toLowerCase();
    final found = users.where((u) => u.name.toLowerCase().contains(q)).toList();
    if (found.isEmpty) return const Center(child: Text('No matches'));
    return ListView(
      children: [
        for (final u in found)
          ListTile(
            leading: UserAvatar.of(u, radius: 20),
            title: Text(u.name),
            onTap: () => close(context, u),
          ),
      ],
    );
  }
}
