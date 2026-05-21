import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const SariTrackApp());
}

class SariTrackApp extends StatelessWidget {
  const SariTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SariTrack',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
      ),
      home: const MainNavigationController(),
    );
  }
}

class MainNavigationController extends StatefulWidget {
  const MainNavigationController({super.key});

  @override
  State<MainNavigationController> createState() => _MainNavigationControllerState();
}

class _MainNavigationControllerState extends State<MainNavigationController> {
  final PageController _pageController = PageController();
  late final StreamSubscription<User?> _authSubscription;
  int _currentPage = 0;
  String? _selectedCategory; // For Home Page drill-down
  final ScrollController _listScrollController = ScrollController();
  bool _isGridView = true;
  String _sortOption = 'Category'; // Category, Alphabetical, Distributor
  final Set<String> _selectedProductIds = {};
  bool _isSavingProduct = false;
  bool _obscureSignInPassword = true;
  bool _obscureSignUpPassword = true;
  bool _obscureProfilePassword = true;

  // Controllers for Adding Product
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _distributorController = TextEditingController();
  final _costPriceController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _quantityController = TextEditingController();
  final _minStockController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _searchController = TextEditingController();

  // Controllers for Authentication
  final _signInEmailController = TextEditingController();
  final _signInPasswordController = TextEditingController();
  final _signUpNameController = TextEditingController();
  final _signUpEmailController = TextEditingController();
  final _signUpPasswordController = TextEditingController();
  final _profileNameController = TextEditingController();
  final _profilePasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _navigateTo(2);
      } else if (_currentPage != 1 && _currentPage != 7) {
        _navigateTo(1);
      }
    });

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigateTo(2);
      });
    }
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    _pageController.dispose();
    _listScrollController.dispose();
    _nameController.dispose();
    _categoryController.dispose();
    _distributorController.dispose();
    _costPriceController.dispose();
    _sellingPriceController.dispose();
    _quantityController.dispose();
    _minStockController.dispose();
    _imageUrlController.dispose();
    _signInEmailController.dispose();
    _signInPasswordController.dispose();
    _signUpNameController.dispose();
    _signUpEmailController.dispose();
    _signUpPasswordController.dispose();
    _searchController.dispose();
    _profileNameController.dispose();
    _profilePasswordController.dispose();
    super.dispose();
  }

  void _navigateTo(int page) {
    if (page == 2) setState(() => _selectedCategory = null); // Reset home view
    if (page != 3) setState(() => _selectedProductIds.clear());
    setState(() => _currentPage = page);
    _pageController.jumpToPage(page);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ((_currentPage >= 2 && _currentPage <= 6) || _currentPage == 8) ? _customAppBar("SariTrack") : null, // AppBar for main app screens
      // Drawer only shows if we are past the Splash and Sign In screens
      drawer: ((_currentPage >= 2 && _currentPage <= 6) || _currentPage == 8) ? _buildSidebar() : null, 
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildSplashScreen(),
          _buildSignInScreen(),
          _buildHomeScreen(),
          _buildManageInventoryScreen(),
          _buildDashboardScreen(),
          _buildAddProductScreen(),
          _buildReportsScreen(), // This is the screen from Group 14.png
          _buildSignUpScreen(), // New Sign Up Screen at index 7
          _buildProfileScreen(), // Profile Screen at index 8
        ],
      ),
    );
  }

  // --- 1. SPLASH SCREEN ---
  Widget _buildSplashScreen() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFF8A50), Color(0xFFFFD180), Colors.white],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.storefront, size: 100, color: Colors.black87),
            const Text(
              'SariTrack',
              style: TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 50),
            ElevatedButton(
              onPressed: () => _navigateTo(1),
              child: const Text("Get Started"),
            )
          ],
        ),
      ),
    );
  }

  // --- 2. SIGN IN SCREEN ---
  Widget _buildSignInScreen() {
    return Stack(
      children: [
        Container(
          height: 250,
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFFFF8A50), Color(0xFFFFD180)]),
          ),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.storefront, size: 40, color: Colors.black87),
                Text('SariTrack', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            height: MediaQuery.of(context).size.height * 0.75,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(topLeft: Radius.circular(150), topRight: Radius.circular(150)),
            ),
            padding: const EdgeInsets.all(30),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  const Text("Sign In", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 40),
                  _buildTextField("Username/Email", "Enter Username/Email", controller: _signInEmailController),
                  const SizedBox(height: 20),
                  _buildTextField(
                    "Password", 
                    "Enter Password", 
                    isPassword: true, 
                    controller: _signInPasswordController,
                    obscureText: _obscureSignInPassword,
                    onToggleVisibility: () => setState(() => _obscureSignInPassword = !_obscureSignInPassword),
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6D2E),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: _handleSignIn,
                      child: const Text("Sign In", style: TextStyle(fontSize: 22, color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Don't have an account?"),
                      TextButton(
                        onPressed: () => _navigateTo(7),
                        child: const Text("Create Account", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        )
      ],
    );
  }

  Future<void> _handleSignIn() async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _signInEmailController.text.trim(),
        password: _signInPasswordController.text.trim(),
      );
      _navigateTo(2);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Sign In Failed: $e")));
    }
  }

  void _showNotification(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: const Color(0xFFFF6D2E),
      ),
    );
  }

  // --- 3. HOME / PRODUCT LIST ---
  Widget _buildHomeScreen() {
    return _inventoryView(isManagement: false);
  }

  Widget _buildManageInventoryScreen() {
    return _inventoryView(isManagement: true);
  }

  Widget _inventoryView({required bool isManagement}) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('products').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        
        final products = snapshot.data?.docs ?? [];
        final query = _searchController.text.toLowerCase();

        bool effectiveIsGridView = _isGridView;

        final filteredProducts = products.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return (data['name'] ?? '').toLowerCase().contains(query) ||
                 (data['category'] ?? '').toLowerCase().contains(query) ||
                 (data['distributor'] ?? '').toLowerCase().contains(query);
        }).toList();
        
        // Sort products alphabetically if needed (for "All Products" or "Alphabetical")
        if (_sortOption == 'All Products' || _sortOption == 'Alphabetical') {
          filteredProducts.sort((a, b) {
            final nameA = (a.data() as Map<String, dynamic>)['name'] ?? '';
            final nameB = (b.data() as Map<String, dynamic>)['name'] ?? '';
            return nameA.toLowerCase().compareTo(nameB.toLowerCase());
          });
        }

        // Group products
        Map<String, List<QueryDocumentSnapshot>> groups = {};
        for (var doc in filteredProducts) {
          final data = doc.data() as Map<String, dynamic>;
          String key = _getGroupingKey(data);
          groups.putIfAbsent(key, () => []).add(doc);
        }

        bool showProducts = _selectedCategory != null || _sortOption == 'All Products';
        List<QueryDocumentSnapshot> productsToDisplay = showProducts 
            ? (_selectedCategory != null ? (groups[_selectedCategory] ?? []) : filteredProducts)
            : [];
            
        // Ensure items are sorted alphabetically for the scroller
        if (showProducts) {
          productsToDisplay.sort((a, b) {
            final nameA = (a.data() as Map<String, dynamic>)['name'] ?? '';
            final nameB = (b.data() as Map<String, dynamic>)['name'] ?? '';
            return nameA.toLowerCase().compareTo(nameB.toLowerCase());
          });
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: _headerBanner(
                isManagement && _selectedProductIds.isNotEmpty 
                    ? "${_selectedProductIds.length} Selected" 
                    : (isManagement ? "Manage Inventory" : "My Inventory"), 
                "Search and Organize",
                actions: [
                  if (isManagement && _selectedProductIds.isNotEmpty)
                    IconButton(icon: const Icon(Icons.delete_sweep, color: Colors.white), onPressed: _confirmBulkDelete),
                  if (isManagement && _sortOption == 'Category' && !showProducts)
                    IconButton(icon: const Icon(Icons.settings_suggest, color: Colors.white), onPressed: _showCategoryManager),
                  IconButton(
                    icon: Icon(_isGridView ? Icons.list : Icons.grid_view, color: Colors.white),
                    onPressed: () => setState(() => _isGridView = !_isGridView),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.sort, color: Colors.white),
                    onSelected: (val) => setState(() {
                      _sortOption = val;
                      if (val == 'All Products') _selectedCategory = null;
                    }),
                    itemBuilder: (ctx) => [
                      const PopupMenuItem(value: 'Category', child: Text('By Category')),
                      const PopupMenuItem(value: 'Alphabetical', child: Text('By Alphabet')),
                      const PopupMenuItem(value: 'Distributor', child: Text('By Distributor')),
                      const PopupMenuItem(value: 'All Products', child: Text('All Products')),
                    ],
                  )
                ]
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() {}),
                decoration: InputDecoration(
                  hintText: "Search products, categories...",
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (_selectedCategory != null) _drillDownHeader(),
            Expanded(
              child: showProducts
                ? (effectiveIsGridView ? _buildGridView(productsToDisplay, isManagement) : _buildListView(productsToDisplay, isManagement))
                : (effectiveIsGridView ? _buildGroupsViewGrid(groups) : _buildGroupsViewList(groups)),
            ),
          ],
        );
      },
    );
  }

  String _getGroupingKey(Map<String, dynamic> data) {
    switch (_sortOption) {
      case 'All Products':
        return 'All Products';
      case 'Alphabetical':
        String name = data['name'] ?? '#';
        return name.isEmpty ? '#' : name[0].toUpperCase();
      case 'Distributor':
        return data['distributor'] ?? 'Unknown Distributor';
      case 'Category':
      default:
        return data['category'] ?? 'Uncategorized';
    }
  }

  IconData _getGroupIcon() {
    switch (_sortOption) {
      case 'Alphabetical': return Icons.sort_by_alpha;
      case 'Distributor': return Icons.local_shipping_outlined;
      default: return Icons.category_outlined;
    }
  }

  Widget _buildGroupsViewGrid(Map<String, List<QueryDocumentSnapshot>> groups) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, crossAxisSpacing: 15, mainAxisSpacing: 15, childAspectRatio: 1.1,
      ),
      itemCount: groups.keys.length,
      itemBuilder: (context, index) {
        String groupName = groups.keys.elementAt(index);
        int count = groups[groupName]!.length;

        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance.collection('categories').doc(groupName).snapshots(),
          builder: (ctx, catSnap) {
            Color catColor = Colors.orange;
            if (catSnap.hasData && catSnap.data!.exists) {
              final d = catSnap.data!.data() as Map<String, dynamic>;
              if (d['color'] != null) catColor = Color(d['color']);
            }

            return InkWell(
              onTap: () => setState(() => _selectedCategory = groupName),
              child: Card(
                elevation: 2,
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: Colors.grey.shade200)),
                child: Stack(
                  children: [
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(_getGroupIcon(), size: 40, color: catColor),
                          const SizedBox(height: 10),
                          Text(groupName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), textAlign: TextAlign.center),
                          Text("$count Products", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),
                    if (_currentPage == 3 && _sortOption == 'Category')
                      Positioned(
                        bottom: 8, right: 8,
                        child: InkWell(
                          onTap: () => _pickCategoryColor(groupName, catColor),
                          child: Container(width: 20, height: 20, decoration: BoxDecoration(color: catColor, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2))),
                        ),
                      )
                  ],
                ),
              ),
            );
          }
        );
      },
    );
  }

  Widget _buildGroupsViewList(Map<String, List<QueryDocumentSnapshot>> groups) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: groups.keys.length,
      itemBuilder: (ctx, idx) {
        String groupName = groups.keys.elementAt(idx);
        int count = groups[groupName]!.length;
        return ListTile(
          leading: Icon(_getGroupIcon(), color: Colors.orange),
          title: Text(groupName, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text("$count Products"),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () => setState(() => _selectedCategory = groupName),
        );
      },
    );
  }

  Widget _drillDownHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => setState(() => _selectedCategory = null)),
          Text(_selectedCategory!, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildListView(List<QueryDocumentSnapshot> products, bool isManagement) {
    // Map letters to indices for scroller
    Map<String, int> alphabetMap = {};
    for (int i = 0; i < products.length; i++) {
      final data = products[i].data() as Map<String, dynamic>;
      String name = (data['name'] ?? '').toUpperCase();
      if (name.isNotEmpty) {
        String firstLetter = name[0];
        if (RegExp(r'[A-Z]').hasMatch(firstLetter) && !alphabetMap.containsKey(firstLetter)) {
          alphabetMap[firstLetter] = i;
        }
      }
    }

    return Row(
      children: [
        Expanded(
          child: ListView.builder(
            controller: _listScrollController,
            itemCount: products.length,
            itemBuilder: (ctx, idx) {
              final doc = products[idx];
              final data = doc.data() as Map<String, dynamic>;
              final docId = doc.id;

              return ListTile(
                leading: isManagement 
                    ? Checkbox(
                        value: _selectedProductIds.contains(docId),
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              _selectedProductIds.add(docId);
                            } else {
                              _selectedProductIds.remove(docId);
                            }
                          });
                        },
                      )
                    : _productImage(data['imageUrl'], size: 50),
                title: Text(data['name'] ?? 'N/A'),
                subtitle: Text("Stock: ${data['quantity']}"),
                trailing: Text("₱${data['sellingPrice']}",
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                onTap: () => _showProductDetailsPopup(docId, data),
              );
            },
          ),
        ),
        Container(
          width: 30,
          color: Colors.grey[50],
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: "ABCDEFGHIJKLMNOPQRSTUVWXYZ".split("").map((letter) {
                bool hasData = alphabetMap.containsKey(letter);
                return GestureDetector(
                  onTap: () {
                    if (hasData) {
                      _listScrollController.animateTo(
                        alphabetMap[letter]! * 72.0, // approx height of ListTile
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeIn,
                      );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      letter,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: hasData ? Colors.orange : Colors.grey[400],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGridView(List<QueryDocumentSnapshot> products, bool isManagement) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.8,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
              final data = products[index].data() as Map<String, dynamic>;
              final docId = products[index].id;
              int qty = data['quantity'] ?? 0;
              int min = data['minStock'] ?? 5;
              
              String status = "Normal";
              Color statusColor = Colors.orange;
              if (qty <= min) { status = "Low"; statusColor = Colors.red; }
              else if (qty > min * 2) { status = "High"; statusColor = Colors.green; }

              return InkWell(
                onTap: () => _showProductDetailsPopup(docId, data),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Stack(
                            children: [
                              Center(child: _productImage(data['imageUrl'])),
                              if (isManagement)
                                Positioned(
                                  top: 0, right: 0,
                                  child: Checkbox(
                                    value: _selectedProductIds.contains(docId),
                                    onChanged: (val) {
                                      setState(() {
                                        if (val == true) {
                                          _selectedProductIds.add(docId);
                                        } else {
                                          _selectedProductIds.remove(docId);
                                        }
                                      });
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(data['name'] ?? 'N/A', style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                        const Spacer(),
                        Text("Stock: $qty", style: const TextStyle(fontSize: 13)),
                        Text("₱${data['sellingPrice']}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: statusColor.withAlpha(40), borderRadius: BorderRadius.circular(5)),
                          child: Text(status, style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
    );
  }

  Widget _productImage(String? url, {double size = 80}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
      ),
      child: url != null
        ? ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(url, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.image_not_supported)),
          )
        : Icon(Icons.inventory_2_outlined, color: Colors.grey, size: size * 0.6),
    );
  }

  // --- 4. DASHBOARD ---
  Widget _buildDashboardScreen() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('products').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final products = snapshot.data?.docs ?? [];
        
        int totalItems = products.length;
        int lowStock = 0;
        double stockValue = 0;

        for (var doc in products) {
          final data = doc.data() as Map<String, dynamic>;
          int qty = data['quantity'] ?? 0;
          int min = data['minStock'] ?? 5;
          double price = (data['costPrice'] ?? 0).toDouble(); // Use costPrice for inventory valuation
          
          if (qty < min) lowStock++;
          stockValue += (qty * price);
        }

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('sales').snapshots(),
          builder: (context, salesSnapshot) {
            double totalSalesRevenue = 0;
            if (salesSnapshot.hasData) {
              for (var doc in salesSnapshot.data!.docs) {
                final sale = doc.data() as Map<String, dynamic>;
                totalSalesRevenue += (sale['unitsSold'] ?? 0) * (sale['sellingPrice'] ?? 0.0);
              }
            }

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _headerBanner("Dashboard Overview", "Monitor Store's Inventory"),
                  const SizedBox(height: 20),
                  const Align(alignment: Alignment.centerLeft, child: Text("Key Metrics", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                  const SizedBox(height: 10),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      children: [
                        _metricCard("Total Products", "$totalItems", "Items in catalog", Colors.orange),
                        _metricCard("Low Stock Items", "$lowStock", "Needs restocking", Colors.red),
                        _metricCard("Total Sales", "₱ ${totalSalesRevenue.toStringAsFixed(0)}", "Total Revenue", Colors.blue),
                        _metricCard("Stock Value", "₱ ${stockValue.toStringAsFixed(0)}", "Inventory value", Colors.green),
                      ],
                    ),
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- 5. ADD PRODUCT ---
  Widget _buildAddProductScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _headerBanner(
            "Add Product", 
            "Enter New Details",
            actions: [
              IconButton(
                icon: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 28),
                onPressed: _openScanner,
                tooltip: "Scan Barcode",
              )
            ]
          ),
          const SizedBox(height: 20),
          
          // Helper to get suggestions from Firestore
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('products').snapshots(),
            builder: (context, snapshot) {
              List<String> categories = [];
              List<String> distributors = [];
              if (snapshot.hasData) {
                for (var doc in snapshot.data!.docs) {
                  final d = doc.data() as Map<String, dynamic>;
                  if (d['category'] != null) categories.add(d['category']);
                  if (d['distributor'] != null) distributors.add(d['distributor']);
                }
              }

              return Column(
                children: [
                  _buildFormSection("Basic Details", [
                    if (_imageUrlController.text.isNotEmpty)
                      Center(
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 15),
                          height: 120,
                          width: 120,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.orange.shade200),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image.network(
                              _imageUrlController.text,
                              fit: BoxFit.cover,
                              errorBuilder: (ctx, err, stack) => const Icon(Icons.broken_image, size: 50),
                            ),
                          ),
                        ),
                      ),
                    _buildTextField("Product Name *", "Enter Name", controller: _nameController),
                    const SizedBox(height: 10),
                    const Text("Category *", style: TextStyle(fontWeight: FontWeight.bold)),
                    Autocomplete<String>(
                      optionsBuilder: (v) => categories.toSet().where((c) => c.toLowerCase().contains(v.text.toLowerCase())),
                      onSelected: (s) => _categoryController.text = s,
                      fieldViewBuilder: (ctx, ctrl, focus, onSubmitted) {
                        // Ensure the field reflects the controller's current value
                        if (ctrl.text != _categoryController.text) {
                          ctrl.text = _categoryController.text;
                        }
                        return TextField(
                          controller: ctrl, 
                          focusNode: focus, 
                          onChanged: (v) => _categoryController.text = v,
                          decoration: InputDecoration(hintText: "Search/Enter Category", filled: true, fillColor: Colors.grey[50], border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))));
                      },
                    ),
                    const SizedBox(height: 10),
                    const Text("Distributor", style: TextStyle(fontWeight: FontWeight.bold)),
                    Autocomplete<String>(
                      optionsBuilder: (v) => distributors.toSet().where((d) => d.toLowerCase().contains(v.text.toLowerCase())),
                      onSelected: (s) => _distributorController.text = s,
                      fieldViewBuilder: (ctx, ctrl, focus, onSubmitted) {
                        if (ctrl.text != _distributorController.text) {
                          ctrl.text = _distributorController.text;
                        }
                        return TextField(
                          controller: ctrl, 
                          focusNode: focus, 
                          onChanged: (v) => _distributorController.text = v,
                          decoration: InputDecoration(hintText: "Enter Distributor", filled: true, fillColor: Colors.grey[50], border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))));
                      },
                    ),
                    const SizedBox(height: 10),
                    _buildTextField("Image URL", "Auto-filled on scan", controller: _imageUrlController),
                  ]),
                  _buildFormSection("Pricing & Stock", [
                    _buildTextField("Cost Price *", "0.00", controller: _costPriceController, keyboardType: TextInputType.number),
                    _buildTextField("Selling Price *", "0.00", controller: _sellingPriceController, keyboardType: TextInputType.number),
                    _buildTextField("Stock Quantity *", "0", controller: _quantityController, keyboardType: TextInputType.number),
                    _buildTextField("Min Stock *", "5", controller: _minStockController, keyboardType: TextInputType.number),
                  ]),
                ],
              );
            },
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: _isSavingProduct ? null : _saveProduct,
              child: _isSavingProduct
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text("Save Product", style: TextStyle(color: Colors.white, fontSize: 22)),
            ),
          ),
        ],
      ),
    );
  }

  void _openScanner() {
    if (!Platform.isAndroid && !Platform.isIOS) {
      _showNotification("Scanner is only supported on Android and iOS devices.");
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            AppBar(
              title: const Text("Scan Product Barcode"),
              leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(ctx)),
            ),
            Expanded(
              child: MobileScanner(
                errorBuilder: (context, error, child) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red, size: 60),
                        const SizedBox(height: 10),
                        Text("Scanner Error: ${error.errorCode.name}", style: const TextStyle(fontWeight: FontWeight.bold)),
                        const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text("Ensure camera permissions are granted and you are using a real device.", textAlign: TextAlign.center),
                        ),
                      ],
                    ),
                  );
                },
                onDetect: (capture) {
                  final List<Barcode> barcodes = capture.barcodes;
                  if (barcodes.isNotEmpty) {
                    final String? code = barcodes.first.rawValue;
                    if (code != null) {
                      Navigator.pop(ctx);
                      _fetchProductData(code);
                    }
                  }
                },
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(20.0),
              child: Text("Align the barcode within the frame to fetch data automatically."),
            )
          ],
        ),
      ),
    );
  }

  Future<void> _fetchProductData(String barcode) async {
    _showNotification("Searching for barcode: $barcode...");
    try {
      // Using Open Food Facts API (supports GTIN/UPC/EAN)
      final url = Uri.parse('https://world.openfoodfacts.org/api/v0/product/$barcode.json');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 1) {
          final product = data['product'];
          setState(() {
            _nameController.text = product['product_name'] ?? _nameController.text;

            // Try to map categories
            if (product['categories_tags'] != null && (product['categories_tags'] as List).isNotEmpty) {
              String cat = product['categories_tags'][0].toString().replaceAll('en:', '').replaceAll('-', ' ');
              if (cat.isNotEmpty) {
                _categoryController.text = cat[0].toUpperCase() + cat.substring(1);
              }
            }

            _distributorController.text = product['brands'] ?? _distributorController.text;
            _imageUrlController.text = product['image_front_url'] ?? product['image_url'] ?? '';
          });
          _showNotification("Product data fetched!");
        } else {
          _showNotification("Product not found in global database.");
        }
      } else {
        _showNotification("Error connecting to database.");
      }
    } catch (e) {
      debugPrint("API Error: $e");
      _showNotification("Could not fetch online data.");
    }
  }

  Future<void> _saveProduct() async {
    if (_nameController.text.trim().isEmpty || _categoryController.text.trim().isEmpty) {
      _showNotification('Product name and category are required.');
      return;
    }

    setState(() {
      _isSavingProduct = true;
    });

    try {
      await FirebaseFirestore.instance.collection('products').add({
        'name': _nameController.text.trim(),
        'category': _categoryController.text.trim(),
        'distributor': _distributorController.text.trim(),
        'imageUrl': _imageUrlController.text.trim(),
        'costPrice': double.tryParse(_costPriceController.text) ?? 0.0,
        'sellingPrice': double.tryParse(_sellingPriceController.text) ?? 0.0,
        'quantity': int.tryParse(_quantityController.text) ?? 0,
        'minStock': int.tryParse(_minStockController.text) ?? 5,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      _nameController.clear();
      _categoryController.clear();
      _distributorController.clear();
      _costPriceController.clear();
      _sellingPriceController.clear();
      _quantityController.clear();
      _minStockController.clear();
      _imageUrlController.clear();

      if (!mounted) return;

      _showNotification("Product Saved!");
      _navigateTo(4); // Navigate to Dashboard to see changes
    } catch (e) {
      debugPrint("Error saving product: $e");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) {
        setState(() {
          _isSavingProduct = false;
        });
      }
    }
  }

  // --- 6. REPORTS (EXACTLY AS GROUP 14.PNG) ---
  Widget _buildReportsScreen() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('products').snapshots(),
      builder: (context, snapshot) {
        int totalItems = 0;
        int lowStock = 0;
        int outOfStock = 0;
        double inventoryValue = 0;

        if (snapshot.hasData) {
          totalItems = snapshot.data!.docs.length;
          for (var doc in snapshot.data!.docs) {
            final data = doc.data() as Map<String, dynamic>;
            int qty = data['quantity'] ?? 0;
            int min = data['minStock'] ?? 5;
            inventoryValue += (qty * (data['costPrice'] ?? 0.0));
            if (qty == 0) {
              outOfStock++;
            } else if (qty < min) lowStock++;
          }
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _headerBanner("Generate Reports", ""),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(20)),
                child: Column(
                  children: [
                    _reportHeader("Inventory Summary", "Live stock evaluation", Icons.inventory_2_outlined),
                    const SizedBox(height: 10),
                    _buildReportTable([
                      ['Total Catalog', '$totalItems Items'],
                      ['Stock Value', '₱ ${inventoryValue.toStringAsFixed(0)}'],
                      ['Low Stock', '$lowStock Alerts'],
                      ['Out of Stock', '$outOfStock Items'],
                      ['', ''],
                    ]),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFA9866), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: () => _navigateTo(2),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        label: const Text("Back to Home Page", style: TextStyle(color: Colors.white, fontSize: 18)),
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  // --- UI HELPER METHODS ---

  void _showProductDetailsPopup(String docId, Map<String, dynamic> data) {
    showDialog(
      context: context,
      builder: (ctx) => _ProductDetailsPopup(
        docId: docId, 
        data: data, 
        onNotify: _showNotification,
        onEdit: (id, d) => _showEditProductPopup(id, d),
      ),
    );
  }

  void _showEditProductPopup(String docId, Map<String, dynamic> data) {
    showDialog(
      context: context,
      builder: (ctx) => _EditProductDialog(
        docId: docId,
        data: data,
        onNotify: _showNotification,
      ),
    );
  }

    Widget _reportHeader(String title, String sub, IconData icon) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start, 
          children: [
            Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(sub, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
        Icon(icon, size: 40, color: Colors.black87),
      ],
    );
  }

  Widget _buildReportTable(List<List<String>> data) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: data.asMap().entries.map((entry) {
          int index = entry.key;
          List<String> row = entry.value;
          return Container(
            decoration: BoxDecoration(
              border: Border(bottom: index == data.length - 1 ? BorderSide.none : BorderSide(color: Colors.grey.shade400)),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 1,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    color: const Color(0xFFFFEBE3),
                    child: Text(row[0], style: const TextStyle(fontSize: 16)),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    color: const Color(0xFFFFF9EE),
                    alignment: Alignment.center,
                    child: Text(row[1], style: const TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  AppBar _customAppBar(String title) {
    return AppBar(
      title: Row(
        children: [
          const Icon(Icons.storefront, color: Colors.black),
          const SizedBox(width: 12),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFF6D2E), fontSize: 24)),
        ],
      ),
      backgroundColor: Colors.white,
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.orange),
    );
  }

  Widget _buildSidebar() {
    return Drawer(
      child: Column(
        children: [
          const SizedBox(height: 60),
          const Center(child: Icon(Icons.storefront, size: 80, color: Color(0xFFFF6D2E))),
          const Center(child: Text("SariTrack", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFFF6D2E)))),
          const SizedBox(height: 30),
          _sidebarItem(Icons.home_outlined, "Home", 2),
          _sidebarItem(Icons.inventory_2_outlined, "Manage Inventory", 3),
          _sidebarItem(Icons.analytics_outlined, "Dashboard", 4),
          _sidebarItem(Icons.add_box_outlined, "Add Product", 5),
          _sidebarItem(Icons.assessment_outlined, "Reports", 6),
          _sidebarItem(Icons.person_outline, "Profile", 8),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6D2E),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                _navigateTo(1);
              },
              child: const Text("Sign Out", style: TextStyle(color: Colors.white)),
            ),
          )
        ],
      ),
    );
  }

  Widget _sidebarItem(IconData icon, String title, int index) {
    bool isSelected = _currentPage == index;
    return ListTile(
      leading: Icon(icon, color: isSelected ? Colors.orange : Colors.black54),
      title: Text(title, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      tileColor: isSelected ? Colors.orange.withAlpha(25) : null,
      onTap: () {
        Navigator.pop(context);
        _navigateTo(index);
      },
    );
  }

  Widget _headerBanner(String title, String sub, {List<Widget>? actions}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFFF8A50), Color(0xFFFFD180)]),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
              if (actions != null) Row(children: actions),
            ],
          ),
          if (sub.isNotEmpty) Text(sub, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _metricCard(String title, String val, String sub, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title, style: const TextStyle(color: Colors.black54)),
            Text(val, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(sub, style: TextStyle(color: color, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildFormSection(String title, List<Widget> fields) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        const Divider(),
        ...fields.map((f) => Padding(padding: const EdgeInsets.only(bottom: 10), child: f)),
      ],
    );
  }

  Widget _buildTextField(String label, String hint, {bool isPassword = false, TextEditingController? controller, TextInputType? keyboardType, bool? obscureText, VoidCallback? onToggleVisibility}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscureText ?? isPassword,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            suffixIcon: isPassword 
                ? IconButton(
                    icon: Icon(
                      (obscureText ?? true) ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: Colors.grey,
                    ),
                    onPressed: onToggleVisibility,
                  ) 
                : null,
            filled: true,
            fillColor: Colors.grey[50],
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15), // Ensures the icon is vertically centered
          ),
        ),
      ],
    );
  }

  // --- 7. SIGN UP SCREEN ---
  Widget _buildSignUpScreen() {
    return Stack(
      children: [
        Container(
          height: 200,
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFFFF8A50), Color(0xFFFFD180)]),
          ),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.person_add_alt_1, size: 40, color: Colors.black87),
                Text('Create Account', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            height: MediaQuery.of(context).size.height * 0.78,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(topLeft: Radius.circular(100), topRight: Radius.circular(100)),
            ),
            padding: const EdgeInsets.all(30),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _buildTextField("Full Name", "Enter your full name", controller: _signUpNameController),
                  const SizedBox(height: 15),
                  _buildTextField("Email Address", "Enter your email", controller: _signUpEmailController),
                  const SizedBox(height: 15),
                  _buildTextField(
                    "Password", 
                    "Create a password", 
                    isPassword: true, 
                    controller: _signUpPasswordController,
                    obscureText: _obscureSignUpPassword,
                    onToggleVisibility: () => setState(() => _obscureSignUpPassword = !_obscureSignUpPassword),
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6D2E),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: _createAccount,
                      child: const Text("Sign Up", style: TextStyle(fontSize: 22, color: Colors.white)),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _navigateTo(1),
                    child: const Text("Already have an account? Sign In", style: TextStyle(color: Colors.orange)),
                  ),
                ],
              ),
            ),
          ),
        )
      ],
    );
  }

  Future<void> _createAccount() async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _signUpEmailController.text.trim(),
        password: _signUpPasswordController.text.trim(),
      );
      
      await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
        'fullName': _signUpNameController.text.trim(),
        'email': _signUpEmailController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Account Created!")));
      _navigateTo(2);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  // --- 8. PROFILE SCREEN ---
  Widget _buildProfileScreen() {
    final user = FirebaseAuth.instance.currentUser;
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('users').doc(user?.uid).get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
          final userData = snapshot.data!.data() as Map<String, dynamic>;
          if (_profileNameController.text.isEmpty) {
            _profileNameController.text = userData['fullName'] ?? '';
          }
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _headerBanner("My Profile", "Manage your account settings"),
              const SizedBox(height: 30),
              _buildTextField("Full Name", "Update your name", controller: _profileNameController),
              const SizedBox(height: 20),
              _buildTextField(
                "New Password", 
                "Enter new password", 
                isPassword: true, 
                controller: _profilePasswordController,
                obscureText: _obscureProfilePassword,
                onToggleVisibility: () => setState(() => _obscureProfilePassword = !_obscureProfilePassword),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  onPressed: _updateProfile,
                  child: const Text("Update Profile", style: TextStyle(color: Colors.white, fontSize: 18)),
                ),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: _confirmDeleteAccount,
                child: const Text("Delete Account", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _updateProfile() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // Update Name in Firestore
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'fullName': _profileNameController.text.trim(),
      });

      // Update Password if provided
      if (_profilePasswordController.text.isNotEmpty) {
        await user.updatePassword(_profilePasswordController.text.trim());
        _profilePasswordController.clear();
      }

      _showNotification("Profile updated successfully!");
    } catch (e) {
      _showNotification("Update failed: $e");
    }
  }

  void _confirmDeleteAccount() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Account?"),
        content: const Text("This will permanently remove your data and access. This action cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              try {
                final user = FirebaseAuth.instance.currentUser;
                if (user != null) {
                  // Delete from Firestore first
                  await FirebaseFirestore.instance.collection('users').doc(user.uid).delete();
                  // Delete from Auth
                  await user.delete();
                  Navigator.pop(ctx);
                  _navigateTo(1);
                  _showNotification("Account Deleted");
                }
              } catch (e) {
                Navigator.pop(ctx);
                _showNotification("Action requires recent login. Please re-sign in.");
              }
            },
            child: const Text("Confirm Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _confirmBulkDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Delete ${_selectedProductIds.length} Products"),
        content: const Text("Are you sure you want to delete all selected products?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              final batch = FirebaseFirestore.instance.batch();
              for (var id in _selectedProductIds) {
                batch.delete(FirebaseFirestore.instance.collection('products').doc(id));
              }
              await batch.commit();
              setState(() => _selectedProductIds.clear());
              Navigator.pop(ctx);
              _showNotification("Selected products deleted");
            },
            child: const Text("Delete All", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showCategoryManager() {
    showDialog(
      context: context,
      builder: (ctx) => _CategoryManagerDialog(onNotify: _showNotification),
    );
  }

  void _pickCategoryColor(String catName, Color current) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Color for $catName"),
        content: Wrap(
          spacing: 10, runSpacing: 10,
          children: [Colors.red, Colors.pink, Colors.purple, Colors.deepPurple, Colors.indigo, Colors.blue, Colors.lightBlue, Colors.cyan, Colors.teal, Colors.green, Colors.lightGreen, Colors.lime, Colors.yellow, Colors.amber, Colors.orange, Colors.deepOrange, Colors.brown, Colors.grey, Colors.blueGrey, Colors.black]
            .map((c) => InkWell(
              onTap: () async {
                await FirebaseFirestore.instance.collection('categories').doc(catName).set({'color': c.value}, SetOptions(merge: true));
                Navigator.pop(ctx);
              },
              child: Container(width: 40, height: 40, decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2))),
            )).toList(),
        ),
      ),
    );
  }
}

// Separate Widget for the Product Detail Dialog to handle its own state/logic
class _ProductDetailsPopup extends StatelessWidget {
  final String docId;
  final Map<String, dynamic> data;
  final void Function(String) onNotify;
  final void Function(String, Map<String, dynamic>) onEdit;

  const _ProductDetailsPopup({
    required this.docId,
    required this.data,
    required this.onNotify,
    required this.onEdit,
  });

  void _updateStock(int delta) async {
    int newQty = (data['quantity'] ?? 0) + delta;
    if (newQty < 0) return;

    if (delta < 0) {
      // Record the sale in Firestore
      await FirebaseFirestore.instance.collection('sales').add({
        'productId': docId,
        'productName': data['name'],
        'unitsSold': delta.abs(),
        'sellingPrice': data['sellingPrice'] ?? 0.0,
        'costPrice': data['costPrice'] ?? 0.0,
        'timestamp': FieldValue.serverTimestamp(),
      });
    }

    await FirebaseFirestore.instance.collection('products').doc(docId).update({'quantity': newQty});
    onNotify("Stock updated to $newQty units");
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 300,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(child: Text(data['name'] ?? 'Details', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.orange),
                      onPressed: () {
                        Navigator.pop(context);
                        onEdit(docId, data);
                      },
                    ),
                  ],
                ),
                const Divider(),
                if (data['imageUrl'] != null)
                  Image.network(data['imageUrl'], height: 100, width: double.infinity, fit: BoxFit.cover)
                else
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey),
                    ),
                  ),
                _infoRow("Category", data['category'] ?? '-'),
                _infoRow("Distributor", data['distributor'] ?? '-'),
                _infoRow("Price", "₱${data['sellingPrice']}"),
                _infoRow("Min Stock", "${data['minStock']} units"),
                const SizedBox(height: 15),
                Text("Current Stock: ${data['quantity']}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.orange)),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () async {
                    await FirebaseFirestore.instance.collection('products').doc(docId).delete();
                    Navigator.pop(context);
                    onNotify("Product Deleted");
                  }, 
                  child: const Text("Delete Product", style: TextStyle(color: Colors.red))
                ),
              ],
            ),
          ),
          Positioned(
            right: -25, top: 40,
            child: _stockBtn(Icons.add, () => _updateStock(1), Colors.green),
          ),
          Positioned(
            right: -25, top: 110,
            child: _stockBtn(Icons.remove, () => _updateStock(-1), Colors.red),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String val) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Text("$label: ", style: const TextStyle(fontWeight: FontWeight.bold)), Expanded(child: Text(val))]));
  
  Widget _stockBtn(IconData icon, VoidCallback tap, Color color) => FloatingActionButton.small(onPressed: tap, backgroundColor: color, child: Icon(icon, color: Colors.white));
}

class _EditProductDialog extends StatefulWidget {
  final String docId;
  final Map<String, dynamic> data;
  final Function(String) onNotify;

  const _EditProductDialog({required this.docId, required this.data, required this.onNotify});

  @override
  State<_EditProductDialog> createState() => _EditProductDialogState();
}

class _EditProductDialogState extends State<_EditProductDialog> {
  late TextEditingController _nameController;
  late TextEditingController _categoryController;
  late TextEditingController _distributorController;
  late TextEditingController _costPriceController;
  late TextEditingController _sellingPriceController;
  late TextEditingController _quantityController;
  late TextEditingController _minStockController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.data['name']);
    _categoryController = TextEditingController(text: widget.data['category']);
    _distributorController = TextEditingController(text: widget.data['distributor']);
    _costPriceController = TextEditingController(text: widget.data['costPrice']?.toString());
    _sellingPriceController = TextEditingController(text: widget.data['sellingPrice']?.toString());
    _quantityController = TextEditingController(text: widget.data['quantity']?.toString());
    _minStockController = TextEditingController(text: widget.data['minStock']?.toString());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _distributorController.dispose();
    _costPriceController.dispose();
    _sellingPriceController.dispose();
    _quantityController.dispose();
    _minStockController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Edit Product Details"),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildField("Product Name", _nameController),
            _buildField("Category", _categoryController),
            _buildField("Distributor", _distributorController),
            _buildField("Cost Price", _costPriceController, isNumber: true),
            _buildField("Selling Price", _sellingPriceController, isNumber: true),
            _buildField("Stock Quantity", _quantityController, isNumber: true),
            _buildField("Min Stock Alert", _minStockController, isNumber: true),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
          onPressed: () async {
            try {
              await FirebaseFirestore.instance.collection('products').doc(widget.docId).update({
                'name': _nameController.text.trim(),
                'category': _categoryController.text.trim(),
                'distributor': _distributorController.text.trim(),
                'costPrice': double.tryParse(_costPriceController.text) ?? 0.0,
                'sellingPrice': double.tryParse(_sellingPriceController.text) ?? 0.0,
                'quantity': int.tryParse(_quantityController.text) ?? 0,
                'minStock': int.tryParse(_minStockController.text) ?? 5,
              });
              Navigator.pop(context);
              widget.onNotify("Product information updated!");
            } catch (e) {
              widget.onNotify("Update failed: $e");
            }
          },
          child: const Text("Save Changes", style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildField(String label, TextEditingController ctrl, {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      ),
    );
  }
}

class _CategoryManagerDialog extends StatefulWidget {
  final Function(String) onNotify;
  const _CategoryManagerDialog({required this.onNotify});

  @override
  State<_CategoryManagerDialog> createState() => _CategoryManagerDialogState();
}

class _CategoryManagerDialogState extends State<_CategoryManagerDialog> {
  final _catCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Manage Categories"),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _catCtrl, decoration: InputDecoration(hintText: "New Category Name", suffixIcon: IconButton(icon: const Icon(Icons.add), onPressed: _addCategory))),
            const SizedBox(height: 10),
            Flexible(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('categories').snapshots(),
                builder: (ctx, snap) {
                  if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                  return ListView(
                    shrinkWrap: true,
                    children: snap.data!.docs.map((doc) => ListTile(
                      title: Text(doc.id),
                      trailing: IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => doc.reference.delete()),
                    )).toList(),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("Close"))],
    );
  }

  void _addCategory() async {
    final name = _catCtrl.text.trim();
    if (name.isNotEmpty) {
      await FirebaseFirestore.instance.collection('categories').doc(name).set({'color': Colors.orange.value});
      _catCtrl.clear();
      widget.onNotify("Category Added");
    }
  }
}
