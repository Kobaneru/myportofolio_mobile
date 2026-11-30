import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

class LeftDrawer extends StatelessWidget {
  const LeftDrawer({
    super.key,
    this.onExperienceCreated,
    this.onEducationCreated,
  });

  final Future<void> Function()? onExperienceCreated;
  final Future<void> Function()? onEducationCreated;

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthState>().isLoggedIn;
    final scaffold = Scaffold.of(context);

    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.indigo),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'My Portfolio',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Home'),
            // Navigasi ke halaman utama portofolio
            onTap: () {
              scaffold.closeDrawer();
              Navigator.pushReplacement(
                scaffold.context,
                MaterialPageRoute(builder: (context) => MyHomePage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.work_outline),
            title: const Text('Experiences'),
            onTap: () {
              scaffold.closeDrawer();
              Navigator.pushReplacement(
                scaffold.context,
                MaterialPageRoute(
                  builder: (context) => const ExperienceListScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.add_circle_outline),
            title: const Text('Add Experiences'),
            // Navigasi ke halaman tambah pengalaman
            onTap: () async {
              final pageContext = scaffold.context;
              scaffold.closeDrawer();
              if (!await ensureLoggedIn(pageContext) || !pageContext.mounted) {
                return;
              }
              final created = await Navigator.push<bool>(
                pageContext,
                MaterialPageRoute<bool>(
                  builder: (_) => const ExperienceFormPage(),
                ),
              );
              if (created == true) {
                await onExperienceCreated?.call();
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.school_outlined),
            title: const Text('Education'),
            onTap: () {
              scaffold.closeDrawer();
              Navigator.pushReplacement(
                scaffold.context,
                MaterialPageRoute<void>(
                  builder: (_) => const EducationListScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.add_circle_outline),
            title: const Text('Add Education'),
            onTap: () async {
              final pageContext = scaffold.context;
              scaffold.closeDrawer();
              if (!await openEducationForm(pageContext) ||
                  !pageContext.mounted) {
                return;
              }
              final reload = onEducationCreated;
              if (reload != null) {
                await reload();
              } else {
                await Navigator.push<void>(
                  pageContext,
                  MaterialPageRoute<void>(
                    builder: (_) => const EducationListScreen(),
                  ),
                );
              }
            },
          ),
          const Divider(),
          if (!isLoggedIn)
            ListTile(
              leading: const Icon(Icons.login),
              title: const Text('Login'),
              onTap: () {
                scaffold.closeDrawer();
                Navigator.push(
                  scaffold.context,
                  MaterialPageRoute<bool>(
                    builder: (context) => const LoginScreen(),
                  ),
                );
              },
            )
          else
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () async {
                final pageContext = scaffold.context;
                scaffold.closeDrawer();
                await logoutAndNotify(pageContext);
              },
            ),
        ],
      ),
    );
  }
}
