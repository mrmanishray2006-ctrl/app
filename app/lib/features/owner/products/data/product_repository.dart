import 'dart:io';
import 'package:appwrite/appwrite.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_qr_billing/core/config/app_config.dart';
import 'package:smart_qr_billing/core/providers/appwrite_provider.dart';
import 'package:smart_qr_billing/core/utils/qr_utils.dart';
import 'package:smart_qr_billing/features/owner/products/domain/product_model.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(
    databases: ref.watch(appwriteDatabasesProvider),
    storage: ref.watch(appwriteStorageProvider),
    functions: ref.watch(appwriteFunctionsProvider),
  );
});

/// Repository for product CRUD operations.
class ProductRepository {
  final Databases _databases;
  final Storage _storage;
  final Functions _functions;

  ProductRepository({
    required Databases databases,
    required Storage storage,
    required Functions functions,
  })  : _databases = databases,
        _storage = storage,
        _functions = functions;

  /// Get all products for a store.
  Future<List<Product>> getProducts({
    required String storeId,
    String? category,
    String? searchQuery,
    String orderBy = 'createdAt',
    bool descending = true,
  }) async {
    final queries = <String>[
      Query.equal('storeId', storeId),
      Query.equal('isActive', true),
      descending ? Query.orderDesc(orderBy) : Query.orderAsc(orderBy),
      Query.limit(100),
    ];

    if (category != null && category.isNotEmpty) {
      queries.add(Query.equal('category', category));
    }

    if (searchQuery != null && searchQuery.isNotEmpty) {
      queries.add(Query.search('name', searchQuery));
    }

    final response = await _databases.listDocuments(
      databaseId: AppConfig.appwriteDatabaseId,
      collectionId: AppConfig.productsCollectionId,
      queries: queries,
    );

    return response.documents.map((doc) => Product.fromMap(doc.data)).toList();
  }

  /// Get a single product by ID.
  Future<Product> getProduct(String productId) async {
    final doc = await _databases.getDocument(
      databaseId: AppConfig.appwriteDatabaseId,
      collectionId: AppConfig.productsCollectionId,
      documentId: productId,
    );
    return Product.fromMap(doc.data);
  }

  /// Create a new product.
  Future<Product> createProduct({
    required String storeId,
    required String ownerId,
    required String name,
    required String sku,
    required double price,
    required int stockQty,
    String? category,
    String? description,
    double taxPercent = 0,
    double discountPercent = 0,
    File? imageFile,
  }) async {
    String? imageUrl;

    // Upload product image if provided
    if (imageFile != null) {
      final uploadResult = await _storage.createFile(
        bucketId: AppConfig.productImagesBucketId,
        fileId: ID.unique(),
        file: InputFile.fromPath(path: imageFile.path),
      );
      imageUrl =
          '${AppConfig.appwriteEndpoint}/storage/buckets/${AppConfig.productImagesBucketId}/files/${uploadResult.$id}/view?project=${AppConfig.appwriteProjectId}';
    }

    final now = DateTime.now().toIso8601String();
    final productId = ID.unique();

    // Generate QR code value
    final qrValue = QrUtils.encodeQrValue(
      storeId: storeId,
      productId: productId,
      sku: sku,
    );

    final doc = await _databases.createDocument(
      databaseId: AppConfig.appwriteDatabaseId,
      collectionId: AppConfig.productsCollectionId,
      documentId: productId,
      data: {
        'storeId': storeId,
        'ownerId': ownerId,
        'name': name,
        'sku': sku,
        'category': category,
        'description': description,
        'price': price,
        'stockQty': stockQty,
        'taxPercent': taxPercent,
        'discountPercent': discountPercent,
        'imageUrl': imageUrl,
        'qrCodeValue': qrValue,
        'qrCodeUrl': null,
        'isActive': true,
        'createdAt': now,
        'updatedAt': now,
      },
      permissions: [
        Permission.read(Role.any()),
        Permission.update(Role.user(ownerId)),
        Permission.delete(Role.user(ownerId)),
      ],
    );

    return Product.fromMap(doc.data);
  }

  /// Update an existing product.
  Future<Product> updateProduct({
    required String productId,
    String? name,
    String? sku,
    String? category,
    String? description,
    double? price,
    int? stockQty,
    double? taxPercent,
    double? discountPercent,
    File? imageFile,
  }) async {
    final data = <String, dynamic>{
      'updatedAt': DateTime.now().toIso8601String(),
    };

    if (name != null) data['name'] = name;
    if (sku != null) data['sku'] = sku;
    if (category != null) data['category'] = category;
    if (description != null) data['description'] = description;
    if (price != null) data['price'] = price;
    if (stockQty != null) data['stockQty'] = stockQty;
    if (taxPercent != null) data['taxPercent'] = taxPercent;
    if (discountPercent != null) data['discountPercent'] = discountPercent;

    if (imageFile != null) {
      final uploadResult = await _storage.createFile(
        bucketId: AppConfig.productImagesBucketId,
        fileId: ID.unique(),
        file: InputFile.fromPath(path: imageFile.path),
      );
      data['imageUrl'] =
          '${AppConfig.appwriteEndpoint}/storage/buckets/${AppConfig.productImagesBucketId}/files/${uploadResult.$id}/view?project=${AppConfig.appwriteProjectId}';
    }

    final doc = await _databases.updateDocument(
      databaseId: AppConfig.appwriteDatabaseId,
      collectionId: AppConfig.productsCollectionId,
      documentId: productId,
      data: data,
    );

    return Product.fromMap(doc.data);
  }

  /// Soft delete a product.
  Future<void> deleteProduct(String productId) async {
    await _databases.updateDocument(
      databaseId: AppConfig.appwriteDatabaseId,
      collectionId: AppConfig.productsCollectionId,
      documentId: productId,
      data: {
        'isActive': false,
        'updatedAt': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Get low stock products.
  Future<List<Product>> getLowStockProducts({
    required String storeId,
    int threshold = 10,
  }) async {
    final response = await _databases.listDocuments(
      databaseId: AppConfig.appwriteDatabaseId,
      collectionId: AppConfig.productsCollectionId,
      queries: [
        Query.equal('storeId', storeId),
        Query.equal('isActive', true),
        Query.lessThanEqual('stockQty', threshold),
        Query.orderAsc('stockQty'),
      ],
    );

    return response.documents.map((doc) => Product.fromMap(doc.data)).toList();
  }

  /// Get all unique categories for a store.
  Future<List<String>> getCategories(String storeId) async {
    final products = await getProducts(storeId: storeId);
    final categories = products
        .where((p) => p.category != null && p.category!.isNotEmpty)
        .map((p) => p.category!)
        .toSet()
        .toList();
    categories.sort();
    return categories;
  }

  /// Update stock quantity.
  Future<void> updateStock(String productId, int newQty) async {
    await _databases.updateDocument(
      databaseId: AppConfig.appwriteDatabaseId,
      collectionId: AppConfig.productsCollectionId,
      documentId: productId,
      data: {
        'stockQty': newQty,
        'updatedAt': DateTime.now().toIso8601String(),
      },
    );
  }
}
