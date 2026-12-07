import 'package:sqflite/sqflite.dart';
import 'package:vendas_app/src/data/datasources/local/database/database_helper.dart';
import 'package:vendas_app/src/models/client_model.dart';
import 'package:vendas_app/src/models/order_model.dart';
import 'package:vendas_app/src/models/product_model.dart';
import 'order_local_datasource.dart';

class OrderSqliteLocalDatasource implements OrderLocalDatasource {
  final DatabaseHelper _dbHelper;

  OrderSqliteLocalDatasource(this._dbHelper);

  @override
  Future<List<OrderModel>> getAll() async {
    final db = await _dbHelper.database;
    final orderMaps = await db.query('orders', orderBy: 'date DESC');

    final List<OrderModel> orders = [];

    for (final orderMap in orderMaps) {
      final orderId = orderMap['id'] as String;

      final itemMaps = await db.query(
        'order_items',
        where: 'order_id = ?',
        whereArgs: [orderId],
      );

      final items = itemMaps.map((itemMap) {
        final product = ProductModel(
          id: itemMap['product_id'] as String,
          name: itemMap['product_name'] as String,
          price: (itemMap['product_price'] as num).toDouble(),
          imageUrl: itemMap['product_image_url'] as String,
          category: itemMap['product_category'] as String,
        );

        return OrderItem(
          product: product,
          quantity: itemMap['quantity'] as int,
        );
      }).toList();

      final client = ClientModel(
        id: orderMap['client_id'] as String,
        name: orderMap['client_name'] as String,
        email: orderMap['client_email'] as String,
        phone: orderMap['client_phone'] as String,
      );

      orders.add(
        OrderModel(
          id: orderId,
          client: client,
          items: items,
          date: DateTime.parse(orderMap['date'] as String),
        ),
      );
    }

    return orders;
  }

  @override
  Future<void> add(OrderModel order) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      await txn.insert(
        'orders',
        {
          'id': order.id,
          'client_id': order.client.id,
          'client_name': order.client.name,
          'client_email': order.client.email,
          'client_phone': order.client.phone,
          'date': order.date.toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      for (final item in order.items) {
        await txn.insert('order_items', {
          'order_id': order.id,
          'product_id': item.product.id,
          'product_name': item.product.name,
          'product_price': item.product.price,
          'product_image_url': item.product.imageUrl,
          'product_category': item.product.category,
          'quantity': item.quantity,
        });
      }
    });
  }

  @override
  Future<void> update(OrderModel order) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      await txn.update(
        'orders',
        {
          'client_id': order.client.id,
          'client_name': order.client.name,
          'client_email': order.client.email,
          'client_phone': order.client.phone,
          'date': order.date.toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [order.id],
      );

      await txn.delete(
        'order_items',
        where: 'order_id = ?',
        whereArgs: [order.id],
      );

      for (final item in order.items) {
        await txn.insert('order_items', {
          'order_id': order.id,
          'product_id': item.product.id,
          'product_name': item.product.name,
          'product_price': item.product.price,
          'product_image_url': item.product.imageUrl,
          'product_category': item.product.category,
          'quantity': item.quantity,
        });
      }
    });
  }

  @override
  Future<void> delete(String id) async {
    final db = await _dbHelper.database;
    await db.delete(
      'orders',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}