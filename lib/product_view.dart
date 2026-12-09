
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'ProductModel.dart';

class ProductView extends StatefulWidget {
  const ProductView({super.key});

  @override
  State<ProductView> createState() => _ProductViewState();
}

class _ProductViewState extends State<ProductView> {
  late Future<List> productFuture;

  @override
  void initState() {
    super.initState();
    productFuture = getProducts();
  }

  Future<List> getProducts() async {
    var url = "https://shivaay.us.cc/Project2/view.php";

    try {
      var response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        if (data is List) {
          return data;
        }

        throw Exception("Invalid API Response");
      } else {
        throw Exception("Failed to load products");
      }
    } catch (e) {
      throw Exception("Error: $e");
    }
  }

  Future<void> refreshProducts() async {
    setState(() {
      productFuture = getProducts();
    });

    await productFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Product List"),
        backgroundColor: Colors.orangeAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              refreshProducts();
            },
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: refreshProducts,
        child: FutureBuilder<List>(
          future: productFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.hasError) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(
                    height: 300,
                    child: Center(
                      child: Text(
                        "Server Connection Error. Please Try Again.",
                      ),
                    ),
                  ),
                ],
              );
            }

            if (snapshot.hasData &&
                snapshot.data!.isNotEmpty) {
              return ProductModel(
                list: snapshot.data!,
                onRefresh: () {
                  refreshProducts();
                },
              );
            }

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(
                  height: 300,
                  child: Center(
                    child: Text("No Product Found"),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
