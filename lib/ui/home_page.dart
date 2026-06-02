import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:ricoins/ui/showCartoonPage.dart';

import '../app_navigation.dart';
import '../components/character_info_card.dart';
import '../components/top_bar_widget.dart';
import '../model/btn_cartoon_model.dart';
import '../services/char_api_service.dart';
import '../providers/user_provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  FirebaseAuth auth = FirebaseAuth.instance;
  User? get currentUser => auth.currentUser;

  final FirebaseFirestore _firestore_user_collection =
      FirebaseFirestore.instance.collection('user_persons').firestore;

  final List<BtnCartoonModel> cartoonList =
      BtnCartoonModel.getListCartoonModels();

  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = "";
  List<dynamic> _allCharacters = [];
  List<dynamic> _filteredCharacters = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final data = await CharApiService().getAllCharacters();
      setState(() {
          _allCharacters = data;
          _filteredCharacters = data;
          _isLoading = false;
      });
    } catch (e) {
      print("Error: $e");
    }
  }

  void _filterCharacters(String query) {
    setState(() {
      _searchQuery = query;
      _filteredCharacters = _allCharacters
          .where(
            (char) => char['name'].toString().toLowerCase().contains(
          query.toLowerCase(),
        ),
      )
          .toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();

    return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF1A1A2E),
                Color(0xFF16213E),
                Color(0xFF0F3460),
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 8),
                TopBarWidget(showLogoutButton: true),
                const SizedBox(height: 16),
                _buildSearchBar(userProvider),
                const SizedBox(height: 20),
                _buildListViewCharacters(),
                const SizedBox(height: 20),
                showListCartoon(),
                const SizedBox(height: 16),
                _buildEarnCard(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        )
    );
  }

  Widget _buildSearchBar(UserProvider userProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Color(0xFFE94560).withOpacity(0.3),
              blurRadius: 15,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          onChanged: _filterCharacters,
          style: TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: "Search character...",
            hintStyle: TextStyle(color: Colors.white60),
            prefixIcon: const Icon(Icons.search, color: Color(0xFFE94560)),
            filled: true,
            fillColor: Color(0xFF16213E),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildListViewCharacters() {
    return SizedBox(
      height: 250,
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _filteredCharacters.length,
        itemBuilder: (context, index) {
          return CharacterInfoCard(char: _filteredCharacters[index]);
        },
      ),
    );
  }

  Widget showListCartoon() {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: cartoonList.length,
        itemBuilder: (context, index) {
          final cartoonModel = cartoonList[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ShowCartoonPage(cartoonModel: cartoonModel),
                  ),
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  cartoonModel.image,
                  width: 170,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
  Widget _buildEarnCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFE94560),
            Color(0xFFFF6B9D),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFE94560).withOpacity(0.4),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: Lottie.asset('assets/lottie/coin.json'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "Start earning RiCoins now!\nJoin our platform and\ntrade with confidence.",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.white,
                    height: 1.4,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  if (currentUser == null) {
                    Navigator.pushNamed(context, '/offerta');
                  }
                },
                child: Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, AppNavigation.market);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Color(0xFFE94560),
                padding: EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Open Market',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
