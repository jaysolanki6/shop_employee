import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shop_employee/EmployeeModel.dart';
import 'package:shop_employee/add_employee.dart';

class EmployeeView extends StatefulWidget {
  const EmployeeView({super.key});

  @override
  State<EmployeeView> createState() => _EmployeeViewState();
}

class _EmployeeViewState extends State<EmployeeView> {
  late Future<List> employeeFuture;
  final TextEditingController _searchController = TextEditingController();
  List _allEmployees = [];
  List _filteredEmployees = [];

  @override
  void initState() {
    super.initState();
    employeeFuture = getEmployees();
  }

  Future<List> getEmployees() async {
    var url = "https://shivaay.us.cc/Project2/view_employee.php";
    try {
      var response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data is List) {
          _allEmployees = data;
          _filteredEmployees = data;
          return data;
        }
        return [];
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  void _filterEmployees(String query) {
    setState(() {
      _filteredEmployees = _allEmployees
          .where((e) => (e["name"] ?? "").toString().toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  Future<void> refreshEmployees() async {
    setState(() {
      employeeFuture = getEmployees();
    });
    await employeeFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "Staff Directory",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, letterSpacing: -0.5),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
            onPressed: refreshEmployees,
          ),
          const SizedBox(width: 8),
        ],
        flexibleSpace: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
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
          // Mesh Gradient Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF1E1B4B)],
              ),
            ),
          ),
          // Glow Orbs
          Positioned(
            top: 50,
            left: -50,
            child: _GlowOrb(color: const Color(0xFF6366F1).withOpacity(0.15)),
          ),
          
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 16),
                // Premium Glass Search Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: TextField(
                        controller: _searchController,
                        onChanged: _filterEmployees,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: "Search staff members...",
                          hintStyle: const TextStyle(color: Colors.white24),
                          prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFFA855F7)),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.05),
                          contentPadding: const EdgeInsets.symmetric(vertical: 18),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: refreshEmployees,
                    color: const Color(0xFFA855F7),
                    backgroundColor: const Color(0xFF1E293B),
                    child: FutureBuilder<List>(
                      future: employeeFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator(color: Color(0xFFA855F7)));
                        }

                        if (_filteredEmployees.isEmpty) {
                          return _buildEmptyState("No staff members found.");
                        }

                        return EmployeeModel(
                          list: _filteredEmployees,
                          onRefresh: refreshEmployees,
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFA855F7).withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            )
          ],
        ),
        child: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddEmployeeScreen()),
            ).then((_) => refreshEmployees());
          },
          backgroundColor: const Color(0xFFA855F7),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: 400,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.people_outline_rounded, size: 80, color: Colors.white.withOpacity(0.05)),
              const SizedBox(height: 20),
              Text(message, style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 16)),
            ],
          ),
        ),
      ],
    );
  }
}

class _GlowOrb extends StatelessWidget {
  final Color color;
  const _GlowOrb({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      height: 300,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 70, sigmaY: 70),
        child: Container(),
      ),
    );
  }
}
