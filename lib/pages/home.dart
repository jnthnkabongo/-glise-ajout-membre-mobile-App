import 'package:flutter/material.dart';
import 'package:mobile_eglise/api_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic>? _userData;
  Map<String, dynamic>? _dashboardData;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserEmail();
    _getDashboard();
  }

  Future<void> _loadUserEmail() async {
    setState(() {
      _isLoading = true;
    });
    final prefs = await ApiService.recupererData('user');

    setState(() {
      _isLoading = false;
      _userData = prefs;
    });
  }

  Future<void> _getDashboard() async {
    setState(() {
      _isLoading = true;
    });

    final dashboardData = await ApiService.getDashboard();

    setState(() {
      _isLoading = false;
      _dashboardData = dashboardData;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'D.a.JC Ministry',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        automaticallyImplyActions: false,
        backgroundColor: const Color(0xFF1F307D),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SizedBox(height: 10),
            // Carte de bienvenue
            Card(
              elevation: 15,
              shadowColor: Color(0xFF1F307D).withValues(alpha: 0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Container(
                padding: EdgeInsets.all(32),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  color: const Color(0xFF1F307D),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFF1F307D).withOpacity(0.15),
                      blurRadius: 25,
                      offset: Offset(0, 10),
                      spreadRadius: 2,
                    ),
                    BoxShadow(
                      color: Colors.white.withOpacity(0.1),
                      blurRadius: 30,
                      offset: Offset(0, -5),
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFFFFFFFF).withOpacity(0.15),
                        border: Border.all(
                          color: Color(0xFFFFFFFF).withOpacity(0.3),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withOpacity(0.2),
                            blurRadius: 15,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.transparent,
                        child: Icon(
                          Icons.person,
                          size: 38,
                          color: Color(0xFFFFFFFF),
                        ),
                      ),
                    ),
                    SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bienvenue ! ${_userData?['name'] ?? 'Utilisateur'}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFFFFFF),
                              letterSpacing: 0.5,
                            ),
                          ),
                          SizedBox(height: 15),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Color(0xFFFFFFFF).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Color(0xFFFFFFFF).withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              'Ravis de vous revoir parmi nous !',
                              style: TextStyle(
                                color: Color(0xFFFFFFFF),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // Cartes de statistiques individuelles
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Fidèles enregistrés par moi',
                    '${_dashboardData?['contact_enregistre_par_moi'] ?? '0'}',
                    Icons.people,
                    Colors.blue,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'Fidèles enregistrés aujourd\'hui par moi',
                    '${_dashboardData?['contact_enregistre_aujourdhui'] ?? '0'}',
                    Icons.person_add,
                    Colors.green,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Les fidèles de l\'eglise',
                    '${_dashboardData?['fideles'] ?? '0'}',
                    Icons.church_outlined,
                    Colors.red,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'Personnes protégées',
                    '${_dashboardData?['bakambis'] ?? '0'}',
                    Icons.admin_panel_settings,
                    Colors.orange,
                  ),
                ),
              ],
            ),

            //SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 10,
      shadowColor: Color(0xFF1F307D).withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: const Color(0xFF1F307D),
          boxShadow: [
            BoxShadow(
              color: Color(0xFF1F307D).withOpacity(0.15),
              blurRadius: 20,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFFFFFFFF).withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Color(0xFFFFFFFF).withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: Icon(icon, color: color, size: 36),
            ),
            SizedBox(height: 16),
            Text(
              value,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFFFFFF),
              ),
            ),
            SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFFFFFFFF).withOpacity(0.8),
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
