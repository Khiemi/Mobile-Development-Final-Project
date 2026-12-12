import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class StoredTransaction {
  const StoredTransaction({
    required this.title,
    required this.wallet,
    required this.amount,
    required this.colorValue,
    required this.group,
    required this.isIncome,
    required this.isManaged,
    required this.isTransfer,
    this.transferTo,
    this.category,
  });

  final String title;
  final String wallet;
  final String amount;
  final int colorValue;
  final String group;
  final bool isIncome;
  final bool isManaged;
  final bool isTransfer;
  final String? transferTo;
  final String? category;

  factory StoredTransaction.fromRow(Map<String, Object?> row) {
    return StoredTransaction(
      title: row['title']! as String,
      wallet: row['wallet']! as String,
      amount: row['amount']! as String,
      colorValue: row['color_value']! as int,
      group: row['date_group']! as String,
      isIncome: row['is_income'] == 1,
      isManaged: row['is_managed'] == 1,
      isTransfer: row['is_transfer'] == 1,
      transferTo: row['transfer_to'] as String?,
      category: row['category'] as String?,
    );
  }

  Map<String, Object?> toRow(int position) => {
    'position': position,
    'title': title,
    'wallet': wallet,
    'amount': amount,
    'color_value': colorValue,
    'date_group': group,
    'is_income': isIncome ? 1 : 0,
    'is_managed': isManaged ? 1 : 0,
    'is_transfer': isTransfer ? 1 : 0,
    'transfer_to': transferTo,
    'category': category,
  };
}

class BudgetSnapshot {
  const BudgetSnapshot({
    required this.transactions,
    required this.walletBalances,
    required this.displayName,
    required this.username,
    required this.monthlyBudget,
    required this.pinEnabled,
    required this.incomeTotal,
    required this.expenseTotal,
  });

  final List<StoredTransaction> transactions;
  final Map<String, double> walletBalances;
  final String displayName;
  final String username;
  final double monthlyBudget;
  final bool pinEnabled;
  final double incomeTotal;
  final double expenseTotal;
}

class BudgetDatabase {
  BudgetDatabase._();

  static final instance = BudgetDatabase._();

  static DatabaseFactory? _factoryOverride;
  static String? _pathOverride;
  Database? _database;
  Future<Database>? _openingDatabase;

  static void configureForPlatform() {
    if (kIsWeb) databaseFactory = databaseFactoryFfiWeb;
  }

  static void configureForTesting({
    required DatabaseFactory factory,
    required String databasePath,
  }) {
    _factoryOverride = factory;
    _pathOverride = databasePath;
  }

  static Future<void> resetForTesting() async {
    await instance.close();
    final factory = _factoryOverride;
    final databasePath = _pathOverride;
    if (factory != null && databasePath != null) {
      await factory.deleteDatabase(databasePath);
    }
  }

  Future<void> close() async {
    final database = _database;
    _database = null;
    _openingDatabase = null;
    if (database != null) await database.close();
  }

  Future<BudgetSnapshot?> loadSnapshot() async {
    final database = await _open();
    final settingRows = await database.query('settings');
    if (settingRows.isEmpty) return null;
    final settings = {
      for (final row in settingRows)
        row['key']! as String: row['value']! as String,
    };
    if (settings['initialized'] != 'true') return null;

    final walletRows = await database.query('wallets', orderBy: 'position');
    final wallets = {
      for (final row in walletRows)
        row['name']! as String: (row['balance']! as num).toDouble(),
    };
    final transactionRows = await database.query(
      'transactions',
      orderBy: 'position',
    );
    return BudgetSnapshot(
      transactions: transactionRows.map(StoredTransaction.fromRow).toList(),
      walletBalances: wallets,
      displayName: settings['display_name']!,
      username: settings['username']!,
      monthlyBudget: double.parse(settings['monthly_budget']!),
      pinEnabled: settings['pin_enabled'] == 'true',
      incomeTotal: double.parse(settings['income_total']!),
      expenseTotal: double.parse(settings['expense_total']!),
    );
  }

  Future<void> saveSnapshot(BudgetSnapshot snapshot) async {
    final database = await _open();
    await database.transaction((transaction) async {
      await transaction.delete('transactions');
      await transaction.delete('wallets');
      final batch = transaction.batch();
      for (var index = 0; index < snapshot.transactions.length; index++) {
        batch.insert('transactions', snapshot.transactions[index].toRow(index));
      }
      var walletPosition = 0;
      for (final entry in snapshot.walletBalances.entries) {
        batch.insert('wallets', {
          'name': entry.key,
          'balance': entry.value,
          'position': walletPosition++,
        });
      }
      final settings = {
        'initialized': 'true',
        'display_name': snapshot.displayName,
        'username': snapshot.username,
        'monthly_budget': snapshot.monthlyBudget.toString(),
        'pin_enabled': snapshot.pinEnabled.toString(),
        'income_total': snapshot.incomeTotal.toString(),
        'expense_total': snapshot.expenseTotal.toString(),
      };
      for (final entry in settings.entries) {
        batch.insert('settings', {
          'key': entry.key,
          'value': entry.value,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await batch.commit(noResult: true);
    });
  }

  Future<Database> _open() {
    final opened = _database;
    if (opened != null) return Future.value(opened);
    return _openingDatabase ??= _createDatabase()
        .then((database) {
          _database = database;
          return database;
        })
        .whenComplete(() {
          _openingDatabase = null;
        });
  }

  Future<Database> _createDatabase() async {
    final factory = _factoryOverride ?? databaseFactory;
    final databasePath =
        _pathOverride ??
        (kIsWeb
            ? 'gobudget.db'
            : path.join(await getDatabasesPath(), 'gobudget.db'));
    return factory.openDatabase(
      databasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (database, version) async {
          await database.execute('''
            CREATE TABLE transactions (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              position INTEGER NOT NULL,
              title TEXT NOT NULL,
              wallet TEXT NOT NULL,
              amount TEXT NOT NULL,
              color_value INTEGER NOT NULL,
              date_group TEXT NOT NULL,
              is_income INTEGER NOT NULL,
              is_managed INTEGER NOT NULL,
              is_transfer INTEGER NOT NULL,
              transfer_to TEXT,
              category TEXT
            )
          ''');
          await database.execute('''
            CREATE TABLE wallets (
              name TEXT PRIMARY KEY,
              balance REAL NOT NULL,
              position INTEGER NOT NULL
            )
          ''');
          await database.execute('''
            CREATE TABLE settings (
              key TEXT PRIMARY KEY,
              value TEXT NOT NULL
            )
          ''');
        },
      ),
    );
  }
}
