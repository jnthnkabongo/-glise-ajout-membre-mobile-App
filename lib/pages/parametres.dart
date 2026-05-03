import 'package:flutter/material.dart';
import 'package:mobile_eglise/api_service.dart';
import 'package:mobile_eglise/authentification.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ParametresPage extends StatefulWidget {
  const ParametresPage({super.key});

  @override
  State<ParametresPage> createState() => _ParametresPageState();
}

class _ParametresPageState extends State<ParametresPage> {
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  bool _darkModeEnabled = false;
  bool _locationEnabled = true;
  bool _dataCollectionEnabled = false;
  bool _isLoading = false;

  Map<String, dynamic>? _userEmail;

  @override
  void initState() {
    super.initState();
    _loadUserEmail();
  }

  Future<void> _loadUserEmail() async {
    setState(() {
      _isLoading = true;
    });
    final prefs = await ApiService.recupererData('user');
    //final userJson = prefs.getString('user');
    // if (userJson != null) {
    //   final user = jsonDecode(userJson);
    //   setState(() {
    //     _userEmail = user;
    //   });
    // }
    setState(() {
      _isLoading = false;
      _userEmail = prefs;
    });
  }

  Future<void> _logout() async {
    await ApiService.logout();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'D.a.JC Ministry',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        automaticallyImplyActions: false,
        backgroundColor: const Color(0xFF1F307D),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Section Profil
            _buildSectionHeader('Profil'),
            _buildProfileSection(),

            const SizedBox(height: 24),

            // Section Confidentialité
            _buildSectionHeader('Confidentialité'),
            _buildPrivacySection(),

            const SizedBox(height: 24),

            // Section Apparence
            _buildSectionHeader('Apparence'),
            _buildAppearanceSection(),

            const SizedBox(height: 24),

            // Section Compte
            _buildSectionHeader('Compte'),
            _buildAccountSection(),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: const Color(0xFF1F307D).withValues(alpha: 0.05),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF1F307D),
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildProfileSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFF1F307D).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(25),
              ),
              child: const Icon(
                Icons.person,
                color: Color(0xFF1F307D),
                size: 28,
              ),
            ),
            title: Text(
              '${_userEmail?['name'] ?? 'Utilisateur'}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
            subtitle: Text(
              '${_userEmail?['email'] ?? 'Aucun e-mail'}',
              style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
            ),
            trailing: const Icon(Icons.chevron_right, color: Color(0xFF9CA3AF)),
            onTap: () {
              // Navigation vers le profil
            },
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          ListTile(
            leading: const Icon(Icons.edit_outlined, color: Color(0xFF1F307D)),
            title: const Text(
              'Modifier le profil',
              style: TextStyle(fontSize: 16, color: Color(0xFF1F2937)),
            ),
            trailing: const Icon(Icons.chevron_right, color: Color(0xFF9CA3AF)),
            onTap: () {
              // Navigation vers l'édition du profil
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSwitchTile(
            'Notifications push',
            'Recevoir des notifications sur votre appareil',
            _notificationsEnabled,
            (value) => setState(() => _notificationsEnabled = value),
            Icons.notifications_outlined,
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          _buildSwitchTile(
            'Son',
            'Activer les sons pour les notifications',
            _soundEnabled,
            (value) => setState(() => _soundEnabled = value),
            Icons.volume_up_outlined,
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          _buildSwitchTile(
            'Vibration',
            'Vibrer lors des notifications',
            _vibrationEnabled,
            (value) => setState(() => _vibrationEnabled = value),
            Icons.vibration,
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacySection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSwitchTile(
            'Localisation',
            'Autoriser l\'accès à votre position',
            _locationEnabled,
            (value) => setState(() => _locationEnabled = value),
            Icons.location_on_outlined,
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          _buildSwitchTile(
            'Collecte de données',
            'Aider à améliorer l\'application',
            _dataCollectionEnabled,
            (value) => setState(() => _dataCollectionEnabled = value),
            Icons.analytics_outlined,
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          ListTile(
            leading: const Icon(
              Icons.security_outlined,
              color: Color(0xFF1F307D),
            ),
            title: const Text(
              'Politique de confidentialité',
              style: TextStyle(fontSize: 16, color: Color(0xFF1F2937)),
            ),
            trailing: const Icon(Icons.chevron_right, color: Color(0xFF9CA3AF)),
            onTap: () {
              // Navigation vers la politique de confidentialité
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAppearanceSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildSwitchTile(
            'Mode sombre',
            'Activer le thème sombre',
            _darkModeEnabled,
            (value) => setState(() => _darkModeEnabled = value),
            Icons.dark_mode_outlined,
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          ListTile(
            leading: const Icon(
              Icons.language_outlined,
              color: Color(0xFF1F307D),
            ),
            title: const Text(
              'Langue',
              style: TextStyle(fontSize: 16, color: Color(0xFF1F2937)),
            ),
            subtitle: const Text(
              'Français',
              style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
            ),
            trailing: const Icon(Icons.chevron_right, color: Color(0xFF9CA3AF)),
            onTap: () {
              // Sélection de la langue
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.help_outline, color: Color(0xFF1F307D)),
            title: const Text(
              'Aide et support',
              style: TextStyle(fontSize: 16, color: Color(0xFF1F2937)),
            ),
            trailing: const Icon(Icons.chevron_right, color: Color(0xFF9CA3AF)),
            onTap: () {
              // Navigation vers l'aide
            },
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          ListTile(
            leading: const Icon(Icons.info_outline, color: Color(0xFF1F307D)),
            title: const Text(
              'À propos',
              style: TextStyle(fontSize: 16, color: Color(0xFF1F2937)),
            ),
            trailing: const Icon(Icons.chevron_right, color: Color(0xFF9CA3AF)),
            onTap: () {},
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          ListTile(
            leading: const Icon(
              Icons.logout_outlined,
              color: Color(0xFFEF4444),
            ),
            title: const Text(
              'Déconnexion',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFFEF4444),
                fontWeight: FontWeight.w600,
              ),
            ),
            onTap: () {
              _showLogoutDialog();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
    IconData icon,
  ) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF1F307D)),
      title: Text(
        title,
        style: const TextStyle(fontSize: 16, color: Color(0xFF1F2937)),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFF1F307D),
        activeTrackColor: const Color(0xFF1F307D).withValues(alpha: 0.3),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text(
            'Déconnexion',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F307D),
            ),
          ),
          content: const Text(
            'Êtes-vous sûr de vouloir vous déconnecter?',
            style: TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text(
                'Annuler',
                style: TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                _logout();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                'Déconnexion',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }
}
