import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_employee/pdf_helper.dart';

class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key});

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController customerNameController = TextEditingController();
  final TextEditingController customerMobileController = TextEditingController();
  final TextEditingController quantityController = TextEditingController(text: "1");
  
  List _products = [];
  Map? _selectedProduct;
  double _totalAmount = 0.0;
  bool _isLoadingProducts = true;

  @override
  void initState() {
    super.initState();
    _fetchProducts();
    quantityController.addListener(_calculateTotal);
  }

  @override
  void dispose() {
    quantityController.dispose();
    customerNameController.dispose();
    customerMobileController.dispose();
    super.dispose();
  }

  Future<void> _fetchProducts() async {
    try {
      var response = await http.get(Uri.parse("https://shivaay.us.cc/Project2/view.php"));
      if (response.statusCode == 200) {
        setState(() {
          _products = jsonDecode(response.body);
          _isLoadingProducts = false;
        });
      }
    } catch (e) {
      setState(() => _isLoadingProducts = false);
    }
  }

  void _calculateTotal() {
    if (_selectedProduct != null) {
      double price = double.tryParse(_selectedProduct!['fprice'].toString()) ?? 0.0;
      int qty = int.tryParse(quantityController.text) ?? 0;
      setState(() {
        _totalAmount = price * qty;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "Generate Bill",
          style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 22, letterSpacing: -0.5),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        flexibleSpace: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.1),
                border: Border(
                  bottom: BorderSide(color: Colors.white.withOpacity(0.1), width: 0.5),
                ),
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          // Liquid Glass Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF1E1B4B)],
              ),
            ),
          ),
          // Glow Orbs for Mesh Effect
          Positioned(
            top: -150,
            right: -100,
            child: _GlowOrb(color: const Color(0xFF6366F1).withOpacity(0.2)),
          ),
          Positioned(
            bottom: -50,
            left: -100,
            child: _GlowOrb(color: const Color(0xFFA855F7).withOpacity(0.15)),
          ),
          
          _isLoadingProducts
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF6366F1)))
              : SafeArea(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionHeader("CUSTOMER DETAILS"),
                          const SizedBox(height: 16),
                          _buildGlassCard(
                            child: Column(
                              children: [
                                _buildTextField(
                                  controller: customerNameController,
                                  hint: "Customer Name",
                                  icon: Icons.person_add_alt_1_rounded,
                                ),
                                const SizedBox(height: 16),
                                _buildTextField(
                                  controller: customerMobileController,
                                  hint: "Mobile Number",
                                  icon: Icons.phone_enabled_rounded,
                                  keyboardType: TextInputType.phone,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 32),
                          
                          _buildSectionHeader("BILLING ITEMS"),
                          const SizedBox(height: 16),
                          _buildGlassCard(
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.04),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(color: Colors.white.withOpacity(0.08)),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<Map>(
                                      isExpanded: true,
                                      hint: const Text("Select Product", style: TextStyle(color: Colors.white24)),
                                      value: _selectedProduct,
                                      dropdownColor: const Color(0xFF1E293B),
                                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF6366F1)),
                                      style: const TextStyle(color: Colors.white, fontSize: 16),
                                      items: _products.map((p) {
                                        return DropdownMenuItem<Map>(
                                          value: p as Map,
                                          child: Text(p['pname'] ?? "Unknown"),
                                        );
                                      }).toList(),
                                      onChanged: (val) {
                                        setState(() {
                                          _selectedProduct = val;
                                          _calculateTotal();
                                        });
                                      },
                                    ),
                                  ),
                                ),
                                if (_selectedProduct != null) ...[
                                  const SizedBox(height: 24),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text("UNIT PRICE", style: TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
                                            const SizedBox(height: 4),
                                            Text("₹${_selectedProduct!['fprice']}", 
                                              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: -0.5)),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: _buildTextField(
                                          controller: quantityController,
                                          hint: "Qty",
                                          icon: Icons.inventory_2_outlined,
                                          keyboardType: TextInputType.number,
                                          onChanged: (val) {
                                            int stock = int.tryParse(_selectedProduct!['quantity'].toString()) ?? 0;
                                            int entered = int.tryParse(val) ?? 0;
                                            if (entered > stock) {
                                              quantityController.text = stock.toString();
                                              quantityController.selection = TextSelection.fromPosition(
                                                  TextPosition(offset: quantityController.text.length));
                                            }
                                            _calculateTotal();
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                          
                          if (_selectedProduct != null) ...[
                            const SizedBox(height: 32),
                            _buildGlassCard(
                              padding: const EdgeInsets.all(24),
                              color: const Color(0xFF6366F1).withOpacity(0.08),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text("NET PAYABLE", 
                                        style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 1)),
                                      Text("${quantityController.text} Items selected", style: const TextStyle(color: Colors.white30, fontSize: 11)),
                                    ],
                                  ),
                                  Text("₹${_totalAmount.toStringAsFixed(2)}", 
                                    style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: -1.5)),
                                ],
                              ),
                            ),
                            const SizedBox(height: 40),
                            // Liquid Glass Premium Button
                            Container(
                              width: double.infinity,
                              height: 64,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(22),
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF6366F1), Color(0xFFA855F7)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF6366F1).withOpacity(0.3),
                                    blurRadius: 25,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  if (_selectedProduct == null) return;
                                  
                                  if (quantityController.text.isEmpty || (int.tryParse(quantityController.text) ?? 0) <= 0) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text("Please enter a valid quantity")),
                                    );
                                    return;
                                  }

                                  SharedPreferences prefs = await SharedPreferences.getInstance();
                                  String empName = prefs.getString('name') ?? 
                                                  prefs.getString('email')?.split('@')[0] ?? "Manager";

                                  await PdfHelper.generateAndShowBill(
                                    context: context,
                                    shopName: "SHOP PRO",
                                    employeeName: empName,
                                    productName: _selectedProduct!['pname'],
                                    price: _selectedProduct!['fprice'].toString(),
                                    quantity: quantityController.text,
                                    total: _totalAmount.toStringAsFixed(2),
                                    customerName: customerNameController.text.isEmpty ? "Walk-in Customer" : customerNameController.text,
                                    customerMobile: customerMobileController.text.isEmpty ? "Not Provided" : customerMobileController.text,
                                  );
                                },
                                icon: const Icon(Icons.receipt_long_rounded, color: Colors.white, size: 24),
                                label: const Text("FINALIZE & PRINT", 
                                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: Colors.white, letterSpacing: 1.5)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 60),
                        ],
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w900,
          color: Colors.white.withOpacity(0.35),
          letterSpacing: 2.5,
        ),
      ),
    );
  }

  Widget _buildGlassCard({required Widget child, EdgeInsetsGeometry? padding, Color? color}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: padding ?? const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: color ?? Colors.white.withOpacity(0.035),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withOpacity(0.08), width: 0.8),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24, fontSize: 15),
        prefixIcon: Icon(icon, color: const Color(0xFF6366F1), size: 22),
        filled: true,
        fillColor: Colors.white.withOpacity(0.03),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.05)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.05)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Color(0xFF6366F1), width: 1.5),
        ),
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  final Color color;
  const _GlowOrb({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 400,
      height: 400,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 90, sigmaY: 90),
        child: Container(),
      ),
    );
  }
}
