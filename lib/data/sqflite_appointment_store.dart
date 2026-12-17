
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../contract/services.dart';
import '../models/appointment.dart';

class SqfliteAppointmentStore implements AppointmentStore {
  SqfliteAppointmentStore({
    DatabaseFactory? factory,
    String? path,
  })  : _factory = factory ?? databaseFactory,
        _path = path;

  final DatabaseFactory _factory;
  final String? _path;

  Database? _database;

  Future<Database> get _db async {
    if (_database != null) return _database!;

    final databasePath = _path ??
        p.join(await getDatabasesPath(), 'medibook.db');

    _database = await _factory.openDatabase(
      databasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE appointments (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              doctorId INTEGER,
              doctorName TEXT,
              patientName TEXT,
              phone TEXT,
              date TEXT,
              time TEXT,
              userEmail TEXT
            )
          ''');
        },
      ),
    );

    return _database!;
  }

  @override
  Future<int> insert(Appointment appointment) async {
    final db = await _db;

    final data = appointment.toMap()
      ..remove('id');

    return db.insert('appointments', data);
  }

  @override
  Future<List<Appointment>> getAll() async {
    final db = await _db;

    final results = await db.query(
      'appointments',
      orderBy: 'date DESC, time DESC',
    );

    return results
        .map(
          (row) => Appointment.fromMap(
        Map<String, Object?>.from(row),
      ),
    )
        .toList();
  }

  @override
  Future<void> delete(int id) async {
    final db = await _db;

    await db.delete(
      'appointments',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
