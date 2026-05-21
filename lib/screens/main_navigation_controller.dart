import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class MainNavigationController extends StatefulWidget {
  const MainNavigationController({super.key});

  @override
  State<MainNavigationController> createState() =>
      _MainNavigationControllerState();
}

class _MainNavigationControllerState extends State<MainNavigationController> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final AuthService _auth = AuthService();

  void _navigateTo(int page) {
    setState(() => _currentPage = page);
    _pageController.jumpToPage(page);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildSidebar(),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildHomeScreen(),
          _buildDashboardScreen(),
          _buildAddProductScreen(),
          _buildReportsScreen(),
        ],
      ),
    );
  }

  // --- HOME / PRODUCT LIST ---
  Widget _buildHomeScreen() {
    return Scaffold(
      appBar: _customAppBar("SariTrack"),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildQuickStats(),
            const SizedBox(height: 20),
            TextField(
              decoration: InputDecoration(
                hintText: "Search by name or category",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Product List",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            // Placeholder items from UI project
            _buildStaticProductCard("Cooking Oil 1L", "5 units", "₱ 85.00"),
            _buildStaticProductCard("Rice 25kg", "2 units", "₱ 1,250.00"),
          ],
        ),
      ),
    );
  }

  // --- DASHBOARD ---
  Widget _buildDashboardScreen() {
    return Scaffold(
      appBar: _customAppBar("Dashboard"),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _headerBanner("Dashboard Overview", "Monitor Store's Inventory"),
            const SizedBox(height: 20),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Key Metrics",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              children: [
                _metricCard(
                  "Total Products",
                  "248",
                  "+ 12 this week",
                  Colors.orange,
                ),
                _metricCard(
                  "Low Stock Items",
                  "18",
                  "Needs Attention",
                  Colors.red,
                ),
                _metricCard("Total Sales", "5,240", "", Colors.blue),
                _metricCard(
                  "Stock Value",
                  "124,500",
                  "Current Inventory",
                  Colors.green,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- ADD PRODUCT ---
  Widget _buildAddProductScreen() {
    return Scaffold(
      appBar: _customAppBar("Add Product"),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _headerBanner("Add New Product", "Fill in Product Details"),
            const SizedBox(height: 20),
            _formSection("Basic Details", [
              "Product Name *",
              "# Product ID",
              "Barcode",
              "Brand",
            ]),
            _formSection("Pricing & Stock", [
              "Cost Price *",
              "Selling Price *",
              "Stock Quantity *",
              "Min Stock *",
            ]),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                    ),
                    onPressed: () => _navigateTo(0),
                    child: const Text(
                      "Cancel",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                    onPressed: () {},
                    child: const Text(
                      "Save",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- REPORTS ---
  Widget _buildReportsScreen() {
    return Scaffold(
      appBar: _customAppBar("Reports"),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _headerBanner("Generate Reports", ""),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  _reportHeader(
                    "Daily Sales Report",
                    "Today's Total sales and top products",
                    Icons.calendar_today_outlined,
                  ),
                  const SizedBox(height: 10),
                  _buildReportTable([
                    ['Total Sales', '₱ 5,450'],
                    ['Products Sold', '42 Items'],
                    ['Top Product', 'Cooking Oil'],
                    ['Transaction', '18'],
                  ]),
                  const SizedBox(height: 30),
                  _reportHeader(
                    "Inventory Report",
                    "Stock levels, low stock alerts & evaluation",
                    Icons.inventory_2_outlined,
                  ),
                  const SizedBox(height: 10),
                  _buildReportTable([
                    ['Total Products', '120'],
                    ['Low Stock Items', '8'],
                    ['Out of Stock', '2'],
                    ['Most Available', 'Cooking Oil'],
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- UI HELPERS ---

  AppBar _customAppBar(String title) {
    return AppBar(
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Color(0xFFFF6D2E),
        ),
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
          const DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFF8A50), Color(0xFFFFD180)],
              ),
            ),
            child: Center(
              child: Icon(Icons.storefront, size: 60, color: Colors.white),
            ),
          ),
          _sidebarItem(Icons.home, "Home", 0),
          _sidebarItem(Icons.analytics, "Dashboard", 1),
          _sidebarItem(Icons.add_box, "Add Product", 2),
          _sidebarItem(Icons.assessment, "Reports", 3),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6D2E),
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () async => await _auth.logout(),
              child: const Text(
                "Sign Out",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sidebarItem(IconData icon, String title, int index) {
    bool isSelected = _currentPage == index;
    return ListTile(
      leading: Icon(icon, color: isSelected ? Colors.orange : Colors.black54),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      tileColor: isSelected ? Colors.orange.withOpacity(0.1) : null,
      onTap: () {
        Navigator.pop(context);
        _navigateTo(index);
      },
    );
  }

  Widget _headerBanner(String title, String sub) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF8A50), Color(0xFFFFD180)],
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          if (sub.isNotEmpty)
            Text(sub, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF8A50), Color(0xFFFFD180)],
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _miniStatCard("Total", "248", Icons.inventory),
          _miniStatCard("Low Stock", "18", Icons.warning),
          _miniStatCard("Critical", "2", Icons.error),
        ],
      ),
    );
  }

  Widget _miniStatCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 10)),
          Row(
            children: [
              Icon(icon, size: 14, color: Colors.orange),
              const SizedBox(width: 4),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStaticProductCard(String name, String stock, String price) {
    return Card(
      margin: const EdgeInsets.only(top: 10),
      color: const Color(0xFFFFF9E6),
      child: ListTile(
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("Stock: $stock"),
        trailing: Text(
          price,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.orange,
          ),
        ),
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
            Text(
              title,
              style: const TextStyle(color: Colors.black54, fontSize: 12),
            ),
            Text(
              val,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(sub, style: TextStyle(color: color, fontSize: 10)),
          ],
        ),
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
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(sub, style: const TextStyle(color: Colors.grey, fontSize: 11)),
          ],
        ),
        Icon(icon, size: 30, color: Colors.black54),
      ],
    );
  }

  Widget _buildReportTable(List<List<String>> data) {
    return Table(
      border: TableBorder.all(color: Colors.grey.shade300),
      children: data
          .map(
            (row) => TableRow(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  color: const Color(0xFFFFEBE3),
                  child: Text(row[0]),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  color: const Color(0xFFFFF9EE),
                  child: Text(row[1], textAlign: TextAlign.center),
                ),
              ],
            ),
          )
          .toList(),
    );
  }

  Widget _formSection(String title, List<String> fields) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const Divider(),
        ...fields.map(
          (f) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TextField(
              decoration: InputDecoration(
                labelText: f,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
