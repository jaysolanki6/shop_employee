import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_employee/pdf_helper.dart';

class ProductModel extends StatefulWidget {
  final List list;
  final VoidCallback onRefresh;

  const ProductModel({
    super.key,
    required this.list,
    required this.onRefresh,
  });

  @override
  State<ProductModel> createState() => _ProductModelState();
}

class _ProductModelState extends State<ProductModel> {
  int? _expandedIndex;
  final _qtyController = TextEditingController();
  final _customerNameController = TextEditingController();
  final _customerMobileController = TextEditingController();
  double _totalAmount = 0.0;
  bool isDeleting = false;

  @override
  void dispose() {
    _qtyController.dispose();
    _customerNameController.dispose();
    _customerMobileController.dispose();
    super.dispose();
  }

  void _calculateTotal(String price) {
    double p = double.tryParse(price) ?? 0.0;
    int q = int.tryParse(_qtyController.text) ?? 0;
    setState(() {
      _totalAmount = p * q;
    });
  }

  Future<void> deleteProduct(String id) async {
    setState(() => isDeleting = true);
    var url = "https://shivaay.us.cc/Project2/delete.php";
    try {
      var response = await http.post(Uri.parse(url), body: {"id": id});
      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Product removed from inventory"),
              backgroundColor: Color(0xFF6366F1),
              behavior: SnackBarBehavior.floating,
            ),
          );
          widget.onRefresh();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: widget.list.length,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      physics: const BouncingScrollPhysics(),
      itemBuilder: (context, index) {
        final product = widget.list[index];
        final String pid = (product["id"] ?? "").toString();
        final String pname = (product["pname"] ?? "Unknown").toString();
        final String fprice = (product["fprice"] ?? "0").toString();
        final String quantity = (product["quantity"] ?? "0").toString();
        final String imageUrl = (product["pimage"] ?? "").toString().trim();
        final bool isExpanded = _expandedIndex == index;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOutCubic,
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: isExpanded ? const Color(0xFF6366F1).withOpacity(0.5) : Colors.white.withOpacity(0.08),
              width: isExpanded ? 1.5 : 0.8,
            ),
            boxShadow: isExpanded
                ? [
                    BoxShadow(
                      color: const Color(0xFF6366F1).withOpacity(0.15),
                      blurRadius: 30,
                      offset: const Offset(0, 15),
                    )
                  ]
                : [],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                color: isExpanded ? Colors.white.withOpacity(0.06) : Colors.white.withOpacity(0.03),
                child: Column(
                  children: [
                    // Main Info Section
                    InkWell(
                      onTap: () {
                        setState(() {
                          if (_expandedIndex == index) {
                            _expandedIndex = null;
                          } else {
                            _expandedIndex = index;
                            _qtyController.text = "1";
                            _customerNameController.clear();
                            _customerMobileController.clear();
                            _calculateTotal(fprice);
                          }
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            // Product Image with Glass Frame
                            Container(
                              width: 70,
                              height: 70,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.white.withOpacity(0.1)),
                                color: Colors.black26,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: imageUrl.isNotEmpty
                                    ? Image.network(
                                        imageUrl,
                                        fit: BoxFit.cover,
                                        errorBuilder: (c, e, s) => const Icon(Icons.inventory_2_rounded, color: Colors.white12),
                                      )
                                    : const Icon(Icons.inventory_2_rounded, color: Colors.white12),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    pname,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Colors.white),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Text(
                                        "₹$fprice",
                                        style: const TextStyle(color: Color(0xFF6366F1), fontWeight: FontWeight.w800, fontSize: 16),
                                      ),
                                      const SizedBox(width: 12),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.05),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          "Stock: $quantity",
                                          style: const TextStyle(color: Colors.white38, fontSize: 11, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.delete_sweep_rounded, color: Colors.redAccent, size: 22),
                                  onPressed: () => _confirmDelete(pid),
                                ),
                                Icon(
                                  isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                                  color: Colors.white24,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Expandable Checkout Section
                    if (isExpanded)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Divider(color: Colors.white10, height: 1),
                            const SizedBox(height: 20),
                            const Text(
                              "QUICK BILLING",
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.white30, letterSpacing: 1.5),
                            ),
                            const SizedBox(height: 16),
                            _buildCheckoutField(
                              controller: _customerNameController,
                              hint: "Customer Name",
                              icon: Icons.person_outline_rounded,
                            ),
                            const SizedBox(height: 12),
                            _buildCheckoutField(
                              controller: _customerMobileController,
                              hint: "Mobile Number",
                              icon: Icons.phone_iphone_rounded,
                              keyboard: TextInputType.phone,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  flex: 1,
                                  child: _buildCheckoutField(
                                    controller: _qtyController,
                                    hint: "Qty",
                                    icon: Icons.shopping_cart_outlined,
                                    keyboard: TextInputType.number,
                                    onChanged: (val) {
                                      int stock = int.tryParse(quantity) ?? 0;
                                      int entered = int.tryParse(val) ?? 0;
                                      if (entered > stock) {
                                        _qtyController.text = stock.toString();
                                        _qtyController.selection = TextSelection.fromPosition(
                                            TextPosition(offset: _qtyController.text.length));
                                      }
                                      _calculateTotal(fprice);
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 2,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF6366F1).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: const Color(0xFF6366F1).withOpacity(0.2)),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text("TOTAL:", style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold)),
                                        Text("₹${_totalAmount.toStringAsFixed(2)}",
                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            Container(
                              width: double.infinity,
                              height: 56,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF6366F1), Color(0xFFA855F7)],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF6366F1).withOpacity(0.2),
                                    blurRadius: 15,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  if (_qtyController.text.isEmpty || _qtyController.text == "0") {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text("Please specify quantity")),
                                    );
                                    return;
                                  }
                                  
                                  SharedPreferences prefs = await SharedPreferences.getInstance();
                                  String empName = prefs.getString('name') ?? prefs.getString('email')?.split('@')[0] ?? "Manager";

                                  if (mounted) {
                                    await PdfHelper.generateAndShowBill(
                                      context: context,
                                      shopName: "SHOP PRO",
                                      employeeName: empName,
                                      productName: pname,
                                      price: fprice,
                                      quantity: _qtyController.text,
                                      total: _totalAmount.toStringAsFixed(2),
                                      customerName: _customerNameController.text.isEmpty ? "Walk-in" : _customerNameController.text,
                                      customerMobile: _customerMobileController.text.isEmpty ? "N/A" : _customerMobileController.text,
                                    );
                                  }
                                },
                                icon: const Icon(Icons.receipt_long_rounded, color: Colors.white),
                                label: const Text("GENERATE RECEIPT", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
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
          ),
        );
      },
    );
  }

  Widget _buildCheckoutField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboard = TextInputType.text,
    Function(String)? onChanged,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      onChanged: onChanged,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white24),
        prefixIcon: Icon(icon, color: const Color(0xFF6366F1), size: 18),
        filled: true,
        fillColor: Colors.white.withOpacity(0.04),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.05)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.05)),
        ),
      ),
    );
  }

  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: BorderSide(color: Colors.white10)),
          title: const Text("Remove Product?"),
          content: const Text("This action cannot be undone. Are you sure?"),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Keep", style: TextStyle(color: Colors.white60))),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                deleteProduct(id);
              },
              child: const Text("Delete", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
