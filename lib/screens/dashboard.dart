import 'package:flutter/material.dart';
import 'package:tp7_front/components/drawer.dart'; // Assurez-vous que ce chemin est correct
import 'package:tp7_front/models/user.dart';
import 'package:tp7_front/screens/NoteDepartementScreen.dart';

import 'package:tp7_front/screens/classe_screen.dart';
import 'package:tp7_front/screens/departement_list_screen.dart';
import 'package:tp7_front/screens/etudiants_screen.dart';
import 'package:tp7_front/screens/formations_screen.dart';
import 'package:tp7_front/screens/matieres_screen.dart';

class Dashboard extends StatelessWidget {
  final User user;
  const Dashboard({required this.user, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Définir une couleur principale pour l'application
    const Color primaryColor = Color.fromARGB(255, 58, 183, 106);

    // Définir les éléments de navigation sous forme de liste de cartes
    final List<Map<String, dynamic>> menuItems = [
      {
        'title': 'Formations',
        'icon': Icons.school,
        'screen': const FormationScreen()
      },
      {
        'title': 'classes',
        'icon': Icons.local_offer_rounded,
        'screen': const ClasseScreen()
      },
      {
        'title': 'Étudiants',
        'icon': Icons.people,
        'screen': const EtudiantScreen()
      },
      {
        'title': 'Matières',
        'icon': Icons.book_rounded,
        'screen': const MatiereScreen()
      },
      {
        'title': 'Absences',
        'icon': Icons.calendar_today,
        'screen': DepartementListScreen()
      },
      {
        'title': 'Notes',
        'icon': Icons.calendar_today,
        'screen': NoteDepartementScreen()
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Tableau de Bord"),
        backgroundColor: primaryColor,
        elevation: 0,
        centerTitle: true,
      ),
      // Passez l'utilisateur au AppDrawer pour afficher les infos
      drawer: AppDrawer(user: user),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Carte de Bienvenue
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  const Icon(Icons.waving_hand_rounded,
                      color: primaryColor, size: 30),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Bonjour,",
                          style: TextStyle(fontSize: 16, color: Colors.black54),
                        ),
                        Text(
                          user.email ?? 'Utilisateur',
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: primaryColor),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            const Text(
              "Navigation Rapide",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const Divider(),

            // Grille des fonctionnalités
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // 2 cartes par ligne
                crossAxisSpacing: 16.0,
                mainAxisSpacing: 16.0,
                childAspectRatio: 1.2, // Hauteur ajustée
              ),
              itemCount: menuItems.length,
              itemBuilder: (context, index) {
                final item = menuItems[index];
                return _buildDashboardCard(
                  context,
                  title: item['title'],
                  icon: item['icon'],
                  screen: item['screen'],
                  color: primaryColor,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // Widget pour construire les cartes de la grille
  Widget _buildDashboardCard(BuildContext context,
      {required String title,
      required IconData icon,
      required Widget screen,
      required Color color}) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => screen),
          );
        },
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 10),
              Text(
                title,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
