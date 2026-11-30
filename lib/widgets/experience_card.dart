import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/screens/experience_form.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';

class ItemCard extends StatelessWidget {
  final ItemHomepage item;

  const ItemCard(this.item, {super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      // Menggunakan warna sekunder dari skema tema aplikasi.
      color: item.color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        // Aksi ketika kartu ditekan oleh pengguna.
        onTap: () async {
          // Navigate ke halaman yang sesuai
          if (item.name == "Lihat Pengalaman") {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ExperienceListScreen(),
              ),
            );
          } else if (item.name == "Tambah Pengalaman") {
            if (!await ensureLoggedIn(context)) return;
            if (!context.mounted) return;
            final created = await Navigator.push<bool>(
              context,
              MaterialPageRoute<bool>(
                builder: (_) => const ExperienceFormPage(),
              ),
            );
            if (created == true && context.mounted) {
              await Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const ExperienceListScreen(),
                ),
              );
            }
          } else if (item.name == "Lihat Pendidikan") {
            Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const EducationListScreen(),
              ),
            );
          } else if (item.name == "Tambah Pendidikan") {
            if (await openEducationForm(context) && context.mounted) {
              await Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const EducationListScreen(),
                ),
              );
            }
          } else if (item.name == "Logout") {
            await logoutAndNotify(context);
          }
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item.icon, color: Colors.white, size: 30.0),
                const Padding(padding: EdgeInsets.all(3)),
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
