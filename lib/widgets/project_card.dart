import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

class ItemHomepage {
  final String name;
  final IconData icon;
  final Color color;
  final bool opensProjectForm;
  final bool opensProjectList;
  final bool opensExperienceList;
  final bool opensExperienceForm;

  const ItemHomepage({
    required this.name,
    required this.icon,
    required this.color,
    this.opensProjectForm = false,
    this.opensProjectList = false,
    this.opensExperienceList = false,
    this.opensExperienceForm = false,
  });
}

class ItemCard extends StatelessWidget {
  final ItemHomepage item;
  const ItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: item.color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text('Kamu telah menekan tombol ${item.name}!'),
              ),
            );
          if (item.opensProjectList) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProjectListScreen()),
            );
          } else if (item.opensExperienceList) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ExperienceListScreen()),
            );
          } else if (item.opensExperienceForm) {
            openExperienceForm(context);
          } else if (item.opensProjectForm) {
            ensureLoggedIn(context).then((allowed) {
              if (!allowed || !context.mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProjectFormPage(),
                ),
              );
            });
          } else if (item.name == 'Logout') {
            final auth = context.read<AuthState>();
            if (auth.isLoggedIn) {
              auth
                  .logout()
                  .then((_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Berhasil logout.')),
                      );
                    }
                  })
                  .catchError((Object error) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Logout gagal: $error')),
                      );
                    }
                  });
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            }
          }
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item.icon, color: Colors.white, size: 30),
                const SizedBox(height: 8),
                Text(
                  item.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
