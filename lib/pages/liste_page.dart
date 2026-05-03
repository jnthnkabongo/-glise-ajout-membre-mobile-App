import 'package:flutter/material.dart';
import '../api_service.dart';
import 'inscription.dart';

class ListePage extends StatefulWidget {
  const ListePage({super.key});

  @override
  State<ListePage> createState() => _ListePageState();
}

class _ListePageState extends State<ListePage> {
  List<dynamic> _contacts = [];
  List<dynamic> _filteredContacts = [];
  bool _isLoading = true;
  String? _error;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final contacts = await ApiService.getContacts();
      setState(() {
        _contacts = contacts;
        _filteredContacts = contacts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterContacts(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredContacts = _contacts;
      } else {
        _filteredContacts = _contacts.where((contact) {
          final nom = contact['nom']?.toString().toLowerCase() ?? '';
          final postnom = contact['postnom']?.toString().toLowerCase() ?? '';
          final telephone =
              contact['telephone']?.toString().toLowerCase() ?? '';
          final email = contact['email']?.toString().toLowerCase() ?? '';
          final searchLower = query.toLowerCase();

          return nom.contains(searchLower) ||
              postnom.contains(searchLower) ||
              telephone.contains(searchLower) ||
              email.contains(searchLower);
        }).toList();
      }
    });
  }

  Future<void> _refreshContacts() async {
    await _loadContacts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'D.a.JC Ministry',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF1F307D),
        foregroundColor: const Color(0xFFFFFFFF),
      ),
      body: Column(
        children: [
          _buildSearchField(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshContacts,
              child: _buildBody(),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const InscriptionPage()),
          );
        },
        backgroundColor: const Color(0xFF1F307D),
        child: const Icon(Icons.add, color: Colors.white),
        tooltip: 'Ajouter un contact',
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _filterContacts,
        decoration: InputDecoration(
          hintText: 'Rechercher un contact...',
          prefixIcon: Icon(Icons.search, color: Color(0xFF1F307D)),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.clear, color: Colors.grey[600]),
                  onPressed: () {
                    _searchController.clear();
                    _filterContacts('');
                  },
                )
              : null,
          filled: true,
          fillColor: Color(0xFFF8F9FF),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: Color(0xFF1F307D).withOpacity(0.2),
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Color(0xFF1F307D), width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.red[400]),
            const SizedBox(height: 16),
            Text(
              'Erreur de chargement',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.red[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadContacts,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (_filteredContacts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.contacts_outlined, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Aucun contact trouvé',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Commencez par ajouter un nouveau contact',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredContacts.length,
      itemBuilder: (context, index) {
        final contact = _filteredContacts[index];
        return _ContactCard(contact: contact, onRefresh: _refreshContacts);
      },
    );
  }
}

class _ContactCard extends StatelessWidget {
  final dynamic contact;
  final VoidCallback onRefresh;

  const _ContactCard({required this.contact, required this.onRefresh});

  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      return 'Non spécifié';
    }
    try {
      final date = DateTime.parse(dateString);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: Colors.grey.withOpacity(0.1), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header avec avatar et statut
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1F307D), Color(0xFF2E3F8F)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFF1F307D).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(Icons.person, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contact['nom']?.toString() ?? 'Nom non spécifié',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F307D),
                          letterSpacing: 0.2,
                        ),
                      ),
                      if (contact['postnom']?.toString().isNotEmpty == true)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            contact['postnom']?.toString() ?? '',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    gradient: contact['statut'] == 'actif'
                        ? LinearGradient(
                            colors: [Colors.green[400]!, Colors.green[600]!],
                          )
                        : LinearGradient(
                            colors: [Colors.grey[300]!, Colors.grey[400]!],
                          ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color:
                            (contact['statut'] == 'actif'
                                    ? Colors.green
                                    : Colors.grey)
                                .withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    contact['statut']?.toString().toUpperCase() ?? 'INACTIF',
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),

            // Section informations principales
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Color(0xFFF8F9FF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Color(0xFF1F307D).withOpacity(0.1)),
              ),
              child: Column(
                children: [
                  _buildInfoRowWithIcon(
                    'Téléphone',
                    contact['telephone']?.toString(),
                    Icons.phone,
                  ),
                  const SizedBox(height: 6),
                  _buildInfoRowWithIcon(
                    'Email',
                    contact['email']?.toString(),
                    Icons.email,
                  ),
                  const SizedBox(height: 6),
                  _buildInfoRowWithIcon(
                    'Adresse',
                    contact['adresse']?.toString(),
                    Icons.location_on,
                  ),
                ],
              ),
            ),

            // Section informations personnelles
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Color(0xFFFAFBFF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.withOpacity(0.1)),
              ),
              child: Column(
                children: [
                  _buildInfoRowWithIcon(
                    'Sexe',
                    contact['sexe']?.toString(),
                    Icons.person_outline,
                  ),
                  const SizedBox(height: 6),
                  _buildInfoRowWithIcon(
                    'Date de naissance',
                    _formatDate(contact['date_naissance']?.toString()),
                    Icons.cake,
                  ),
                ],
              ),
            ),

            // Section localisation
            if (contact['province'] != null ||
                contact['commune'] != null ||
                contact['quartier'] != null)
              Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Color(0xFFF0F2FF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Color(0xFF1F307D).withOpacity(0.1),
                      ),
                    ),
                    child: Column(
                      children: [
                        if (contact['province'] != null)
                          _buildInfoRowWithIcon(
                            'Province',
                            contact['province']['nom']?.toString(),
                            Icons.map,
                          ),
                        if (contact['province'] != null &&
                            contact['commune'] != null)
                          const SizedBox(height: 6),
                        if (contact['commune'] != null)
                          _buildInfoRowWithIcon(
                            'Commune',
                            contact['commune']['nom']?.toString(),
                            Icons.location_city,
                          ),
                        if (contact['commune'] != null &&
                            contact['quartier'] != null)
                          const SizedBox(height: 6),
                        if (contact['quartier'] != null)
                          _buildInfoRowWithIcon(
                            'Quartier',
                            contact['quartier']['nom']?.toString(),
                            Icons.home,
                          ),
                      ],
                    ),
                  ),
                ],
              ),

            // Section coordonnées GPS
            if (contact['latitude'] != null && contact['longitude'] != null)
              Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Color(0xFFE8F0FF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.blue.withOpacity(0.2)),
                    ),
                    child: _buildInfoRowWithIcon(
                      'Position GPS',
                      '${contact['latitude']}, ${contact['longitude']}',
                      Icons.gps_fixed,
                    ),
                  ),
                ],
              ),

            // Footer avec date de création
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.access_time, size: 12, color: Colors.grey[600]),
                  const SizedBox(width: 6),
                  Text(
                    'Créé le: ${_formatDate(contact['created_at']?.toString())}',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRowWithIcon(String label, String? value, IconData icon) {
    if (value == null || value.isEmpty) {
      return const SizedBox.shrink();
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: Color(0xFF1F307D).withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 14, color: Color(0xFF1F307D)),
        ),
        const SizedBox(width: 8),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[600],
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1F307D),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
