
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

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
  bool isDeleting = false;

  Future<void> deleteProduct(String id) async {
    setState(() {
      isDeleting = true;
    });

    var url = "https://shivaay.us.cc/Project2/delete.php";

    try {
      var response = await http.post(
        Uri.parse(url),
        body: {
          "id": id,
        },
      );

      print("Delete Response: ${response.body}");

      if (!mounted) return;

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Product Deleted Successfully"),
            backgroundColor: Colors.green,
          ),
        );

        widget.onRefresh();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Product Delete Failed"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isDeleting = false;
        });
      }
    }
  }

  void confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Product"),
        content: const Text(
          "Are you sure you want to delete this product?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              deleteProduct(id);
            },
            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: widget.list.length,
      padding: const EdgeInsets.symmetric(vertical: 5),
      itemBuilder: (context, index) {
        final product = widget.list[index];

        final String pid = (product["id"] ?? "").toString();
        final String pname =
        (product["pname"] ?? "No Name").toString();
        final String dprice =
        (product["dprice"] ?? "0").toString();
        final String fprice =
        (product["fprice"] ?? "0").toString();
        final String quantity =
        (product["quantity"] ?? "0").toString();
        final String imageUrl =
        (product["pimage"] ?? "").toString().trim();

        return Card(
          margin: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 5,
          ),
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(10),

            leading: SizedBox(
              width: 65,
              height: 65,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: imageUrl.isNotEmpty
                    ? Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.broken_image,
                      size: 35,
                    );
                  },
                )
                    : const Icon(
                  Icons.image_not_supported,
                  size: 35,
                ),
              ),
            ),

            title: Text(
              pname,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),

            subtitle: Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Display Price: ₹$dprice"),
                  Text("Final Price: ₹$fprice"),
                  Text("Quantity: $quantity"),
                ],
              ),
            ),

            trailing: IconButton(
              icon: const Icon(
                Icons.delete,
                color: Colors.red,
              ),
              onPressed: isDeleting
                  ? null
                  : () => confirmDelete(pid),
            ),
          ),
        );
      },
    );
  }
}
