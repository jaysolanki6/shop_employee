import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class EmployeeModel extends StatefulWidget {
  final List list;
  final VoidCallback onRefresh;

  const EmployeeModel({
    super.key,
    required this.list,
    required this.onRefresh,
  });

  @override
  State<EmployeeModel> createState() => _EmployeeModelState();
}

class _EmployeeModelState extends State<EmployeeModel> {
  bool _isDeleting = false;

  Future<void> deleteEmployee(String id) async {
    setState(() => _isDeleting = true);
    var url = "https://shivaay.us.cc/Project2/delete_employee.php";

    try {
      var response = await http.post(Uri.parse(url), body: {"id": id});
      if (!mounted) return;

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Staff record removed"),
            backgroundColor: Color(0xFFA855F7),
            behavior: SnackBarBehavior.floating,
          ),
        );
        widget.onRefresh();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: widget.list.length,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      physics: const BouncingScrollPhysics(),
      itemBuilder: (context, index) {
        final employee = widget.list[index];
        final String id = (employee["id"] ?? "").toString();
        final String name = (employee["name"] ?? "Unknown").toString();
        final String mobile = (employee["mobile"] ?? "N/A").toString();

        return Container(
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withOpacity(0.08), width: 0.8),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                color: Colors.white.withOpacity(0.03),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  leading: Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: const Color(0xFFA855F7).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFA855F7).withOpacity(0.2)),
                    ),
                    child: Center(
                      child: Text(
                        name[0].toUpperCase(),
                        style: const TextStyle(
                          color: Color(0xFFA855F7),
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                  title: Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Colors.white),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Row(
                      children: [
                        const Icon(Icons.phone_iphone_rounded, size: 14, color: Colors.white38),
                        const SizedBox(width: 6),
                        Text(
                          mobile,
                          style: const TextStyle(color: Colors.white38, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  trailing: Container(
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      onPressed: _isDeleting ? null : () => _confirmDelete(id),
                      icon: const Icon(Icons.person_remove_rounded, color: Colors.redAccent, size: 20),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Colors.white10),
          ),
          title: const Text("Remove Staff?"),
          content: const Text("This will permanently remove the employee from the directory."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.white60)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                deleteEmployee(id);
              },
              child: const Text("Remove", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
