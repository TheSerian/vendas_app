import 'package:sqflite/sqflite.dart';
import 'package:vendas_app/src/data/datasources/local/database/database_helper.dart';
import 'package:vendas_app/src/models/client_model.dart';
import 'client_local_datasource.dart';

class ClientSqliteLocalDatasource implements ClientLocalDatasource {
  final DatabaseHelper _dbHelper;

  ClientSqliteLocalDatasource(this._dbHelper);

  @override
  Future<List<ClientModel>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query('clients', orderBy: 'name ASC');
    return maps.map(ClientModel.fromMap).toList();
  }

  @override
  Future<void> add(ClientModel client) async {
    final db = await _dbHelper.database;
    await db.insert(
      'clients',
      client.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> update(ClientModel client) async {
    final db = await _dbHelper.database;
    await db.update(
      'clients',
      client.toMap(),
      where: 'id = ?',
      whereArgs: [client.id],
    );
  }

  @override
  Future<void> delete(String id) async {
    final db = await _dbHelper.database;
    await db.delete(
      'clients',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}