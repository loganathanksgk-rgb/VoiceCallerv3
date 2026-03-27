// lib/db/database_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/models.dart';

class DatabaseHelper {
  static DatabaseHelper? _instance;
  static Database? _db;

  static DatabaseHelper get instance => _instance ??= DatabaseHelper._();
  DatabaseHelper._();

  Future<Database> get database async => _db ??= await _initDb();

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      join(dbPath, 'voicecaller.db'),
      version: 1,
      onCreate: (db, v) async {
        await db.execute('''CREATE TABLE contact_groups(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          colorIndex INTEGER DEFAULT 0,
          createdAt INTEGER NOT NULL)''');

        await db.execute('''CREATE TABLE group_contacts(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          groupId INTEGER NOT NULL,
          contactName TEXT NOT NULL,
          phoneNumber TEXT NOT NULL,
          FOREIGN KEY(groupId) REFERENCES contact_groups(id) ON DELETE CASCADE)''');

        await db.execute('''CREATE TABLE voice_notes(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          filePath TEXT NOT NULL,
          durationMs INTEGER DEFAULT 0,
          createdAt INTEGER NOT NULL)''');

        await db.execute('''CREATE TABLE campaigns(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          groupId INTEGER NOT NULL,
          groupName TEXT NOT NULL,
          voiceNoteId INTEGER NOT NULL,
          voiceNoteName TEXT NOT NULL,
          scheduledAt INTEGER NOT NULL,
          callIntervalSec INTEGER DEFAULT 8,
          maxRetries INTEGER DEFAULT 3,
          retryDelayMin INTEGER DEFAULT 30,
          totalContacts INTEGER DEFAULT 0,
          calledCount INTEGER DEFAULT 0,
          attendedCount INTEGER DEFAULT 0,
          status TEXT DEFAULT 'PENDING',
          createdAt INTEGER NOT NULL)''');

        await db.execute('''CREATE TABLE call_logs(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          campaignId INTEGER NOT NULL,
          campaignName TEXT NOT NULL,
          contactName TEXT NOT NULL,
          phoneNumber TEXT NOT NULL,
          groupName TEXT NOT NULL,
          callStatus TEXT NOT NULL,
          durationSec INTEGER DEFAULT 0,
          messageDurationSec INTEGER DEFAULT 0,
          messagePlayedPct INTEGER DEFAULT 0,
          attemptNumber INTEGER DEFAULT 1,
          isAttended INTEGER DEFAULT 0,
          isFullListen INTEGER DEFAULT 0,
          calledAt INTEGER NOT NULL)''');
      },
    );
  }

  // ── Groups ────────────────────────────────────────────────
  Future<int> insertGroup(ContactGroup g) async {
    final db = await database;
    return db.insert('contact_groups', g.toMap()..remove('id'));
  }

  Future<void> updateGroup(ContactGroup g) async {
    final db = await database;
    await db.update('contact_groups', g.toMap(), where: 'id=?', whereArgs: [g.id]);
  }

  Future<void> deleteGroup(int id) async {
    final db = await database;
    await db.delete('group_contacts', where: 'groupId=?', whereArgs: [id]);
    await db.delete('contact_groups', where: 'id=?', whereArgs: [id]);
  }

  Future<List<ContactGroup>> getGroups() async {
    final db = await database;
    final rows = await db.query('contact_groups', orderBy: 'createdAt DESC');
    return rows.map(ContactGroup.fromMap).toList();
  }

  Future<ContactGroup?> getGroupById(int id) async {
    final db = await database;
    final rows = await db.query('contact_groups', where: 'id=?', whereArgs: [id]);
    return rows.isEmpty ? null : ContactGroup.fromMap(rows.first);
  }

  // ── Contacts ──────────────────────────────────────────────
  Future<void> replaceGroupContacts(int groupId, List<GroupContact> contacts) async {
    final db = await database;
    await db.delete('group_contacts', where: 'groupId=?', whereArgs: [groupId]);
    final batch = db.batch();
    for (final c in contacts) {
      batch.insert('group_contacts', c.copyWith(groupId: groupId).toMap()..remove('id'));
    }
    await batch.commit();
  }

  Future<List<GroupContact>> getGroupContacts(int groupId) async {
    final db = await database;
    final rows = await db.query('group_contacts',
        where: 'groupId=?', whereArgs: [groupId], orderBy: 'contactName ASC');
    return rows.map(GroupContact.fromMap).toList();
  }

  Future<int> getContactCount(int groupId) async {
    final db = await database;
    final r = await db.rawQuery('SELECT COUNT(*) as c FROM group_contacts WHERE groupId=?', [groupId]);
    return (r.first['c'] as int?) ?? 0;
  }

  // ── Voice Notes ───────────────────────────────────────────
  Future<int> insertNote(VoiceNote n) async {
    final db = await database;
    // Enforce max 5
    final count = await getNoteCount();
    if (count >= 5) {
      final oldest = await db.query('voice_notes', orderBy: 'createdAt ASC', limit: 1);
      if (oldest.isNotEmpty) {
        await db.delete('voice_notes', where: 'id=?', whereArgs: [oldest.first['id']]);
      }
    }
    return db.insert('voice_notes', n.toMap()..remove('id'));
  }

  Future<void> updateNote(VoiceNote n) async {
    final db = await database;
    await db.update('voice_notes', n.toMap(), where: 'id=?', whereArgs: [n.id]);
  }

  Future<void> deleteNote(int id) async {
    final db = await database;
    await db.delete('voice_notes', where: 'id=?', whereArgs: [id]);
  }

  Future<List<VoiceNote>> getNotes() async {
    final db = await database;
    final rows = await db.query('voice_notes', orderBy: 'createdAt DESC', limit: 5);
    return rows.map(VoiceNote.fromMap).toList();
  }

  Future<VoiceNote?> getNoteById(int id) async {
    final db = await database;
    final rows = await db.query('voice_notes', where: 'id=?', whereArgs: [id]);
    return rows.isEmpty ? null : VoiceNote.fromMap(rows.first);
  }

  Future<int> getNoteCount() async {
    final db = await database;
    final r = await db.rawQuery('SELECT COUNT(*) as c FROM voice_notes');
    return (r.first['c'] as int?) ?? 0;
  }

  // ── Campaigns ─────────────────────────────────────────────
  Future<int> insertCampaign(Campaign c) async {
    final db = await database;
    return db.insert('campaigns', c.toMap()..remove('id'));
  }

  Future<void> updateCampaign(Campaign c) async {
    final db = await database;
    await db.update('campaigns', c.toMap(), where: 'id=?', whereArgs: [c.id]);
  }

  Future<void> updateCampaignStatus(int id, String status) async {
    final db = await database;
    await db.update('campaigns', {'status': status}, where: 'id=?', whereArgs: [id]);
  }

  Future<void> updateCampaignProgress(int id, int called, int attended) async {
    final db = await database;
    await db.update('campaigns',
        {'calledCount': called, 'attendedCount': attended},
        where: 'id=?', whereArgs: [id]);
  }

  Future<void> deleteCampaign(int id) async {
    final db = await database;
    await db.delete('call_logs', where: 'campaignId=?', whereArgs: [id]);
    await db.delete('campaigns', where: 'id=?', whereArgs: [id]);
  }

  Future<List<Campaign>> getCampaigns() async {
    final db = await database;
    final rows = await db.query('campaigns', orderBy: 'createdAt DESC');
    return rows.map(Campaign.fromMap).toList();
  }

  Future<Campaign?> getCampaignById(int id) async {
    final db = await database;
    final rows = await db.query('campaigns', where: 'id=?', whereArgs: [id]);
    return rows.isEmpty ? null : Campaign.fromMap(rows.first);
  }

  // ── Call Logs ─────────────────────────────────────────────
  Future<int> insertLog(CallLog l) async {
    final db = await database;
    return db.insert('call_logs', l.toMap()..remove('id'));
  }

  Future<List<CallLog>> getLogsByCampaign(int campaignId) async {
    final db = await database;
    final rows = await db.query('call_logs',
        where: 'campaignId=?', whereArgs: [campaignId], orderBy: 'calledAt ASC');
    return rows.map(CallLog.fromMap).toList();
  }

  Future<List<CallLog>> getUnattendedLogs(int campaignId) async {
    final db = await database;
    final rows = await db.query('call_logs',
        where: 'campaignId=? AND isAttended=0',
        whereArgs: [campaignId],
        orderBy: 'calledAt ASC');
    return rows.map(CallLog.fromMap).toList();
  }
}
