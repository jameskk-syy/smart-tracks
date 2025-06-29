import 'dart:async';
import 'package:path/path.dart';
import 'package:nusuf/data/beneficiaries/beneficiary.dart';
import 'package:nusuf/data/projects/project.dart';
import 'package:sqflite/sqflite.dart';

class DbHelper {
  static final DbHelper _instance = DbHelper._internal();
  static Database? _database;

  factory DbHelper() => _instance;

  DbHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'project_beneficiary.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE beneficiaries (
        id INTEGER PRIMARY KEY,
        firstName TEXT,
        lastName TEXT,
        idNumber TEXT,
        phoneNumber TEXT,
        age INTEGER,
        gender TEXT,
        bodyStatus TEXT,
        district TEXT,
        county TEXT,
        image TEXT,
        subCounty TEXT,
        parish TEXT,
        village TEXT,
        region TEXT,
        noOfHouseHoldMembers INTEGER,
        ageGroup INTEGER,
        community TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE projects (
        id INTEGER PRIMARY KEY,
        projectName TEXT,
        projectDescription TEXT,
        startDate TEXT,
        endDate TEXT,
        projectId TEXT,
        villageName TEXT,
        dailyRate REAL,
        budget REAL,
        beneficiaryCount INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE project_beneficiaries (
        projectId INTEGER,
        beneficiaryId INTEGER,
        PRIMARY KEY (projectId, beneficiaryId),
        FOREIGN KEY (projectId) REFERENCES projects(id),
        FOREIGN KEY (beneficiaryId) REFERENCES beneficiaries(id)
      )
    ''');
  }

  // Insert Beneficiaries
  Future<void> insertBeneficiaries(List<Beneficiary> beneficiaries) async {
    final db = await database;
    final batch = db.batch();

    for (var b in beneficiaries) {
      batch.insert(
        'beneficiaries',
        {
          'id': b.id,
          'firstName': b.firstName,
          'lastName': b.lastName,
          'idNumber': b.idNumber,
          'phoneNumber': b.phoneNumber,
          'age': b.age,
          'gender': b.gender,
          'bodyStatus': b.bodyStatus,
          'district': b.district,
          'county': b.county,
          'image': b.image,
          'subCounty': b.subCounty,
          'parish': b.parish,
          'village': b.village,
          'region': b.region,
          'noOfHouseHoldMembers': b.noOfHouseHoldMembers,
          'ageGroup': b.ageGroup,
          'community': b.community,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  // Insert Project with its Beneficiaries
  Future<void> insertProjects(List<Project> projects) async {
    final db = await database;

    for (var p in projects) {
      await db.insert(
        'projects',
        {
          'id': p.id,
          'projectName': p.projectName,
          'projectDescription': p.projectDescription,
          'startDate': p.startDate,
          'endDate': p.endDate,
          'projectId': p.projectId,
          'villageName': p.villageName,
          'dailyRate': p.dailyRate,
          'budget': p.budget,
          'beneficiaryCount': p.beneficiaryCount,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      for (var b in p.beneficiaries) {
        await db.insert(
          'project_beneficiaries',
          {
            'projectId': p.id,
            'beneficiaryId': b.id,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      await insertBeneficiaries(p.beneficiaries);
    }
  }

  // Get Beneficiary by ID Number
  Future<Beneficiary?> getBeneficiaryByIdNumber(String idNumber) async {
    final db = await database;
    final result = await db.query(
      'beneficiaries',
      where: 'idNumber = ?',
      whereArgs: [idNumber],
    );

    if (result.isNotEmpty) {
      return Beneficiary.fromJson(result.first);
    }
    return null;
  }
  Future<List<Beneficiary>> getAllBeneficiaries() async {
  final db = await database;
  final result = await db.query('beneficiaries');

  return result.map((e) => Beneficiary.fromJson(e)).toList();
}


  Future<List<Project>> getAllProjects() async {
  final db = await database;

  final projectResult = await db.query('projects');
  List<Project> projects = [];

  for (var project in projectResult) {
    final joinResult = await db.rawQuery('''
      SELECT b.* FROM beneficiaries b
      INNER JOIN project_beneficiaries pb ON b.id = pb.beneficiaryId
      WHERE pb.projectId = ?
    ''', [project['id']]);

    final beneficiaries = joinResult.map((e) => Beneficiary.fromJson(e)).toList();

    projects.add(Project(
      id: project['id'] as int,
      projectName: project['projectName'] as String,
      projectDescription: project['projectDescription'] as String?,
      startDate: project['startDate'] as String,
      endDate: project['endDate'] as String,
      projectId: project['projectId'] as String?,
      villageName: project['villageName'] as String,
      dailyRate: project['dailyRate'] as double,
      budget: project['budget'] as double,
      beneficiaryIds: beneficiaries.map((e) => e.id).toList(),
      beneficiaryCount: project['beneficiaryCount'] as int,
      beneficiaries: beneficiaries,
    ));
  }

  return projects;
}


  // Get Project by projectId including its beneficiaries
  Future<Project?> getProjectByProjectId(String projectId) async {
    final db = await database;

    final projectResult = await db.query(
      'projects',
      where: 'projectId = ?',
      whereArgs: [projectId],
    );

    if (projectResult.isEmpty) return null;

    final project = projectResult.first;

    final joinResult = await db.rawQuery('''
      SELECT b.* FROM beneficiaries b
      INNER JOIN project_beneficiaries pb ON b.id = pb.beneficiaryId
      WHERE pb.projectId = ?
    ''', [project['id']]);

    final beneficiaries = joinResult.map((e) => Beneficiary.fromJson(e)).toList();

    return Project(
      id: project['id'] as int,
      projectName: project['projectName'] as String,
      projectDescription: project['projectDescription'] as String?,
      startDate: project['startDate'] as String,
      endDate: project['endDate'] as String,
      projectId: project['projectId'] as String?,
      villageName: project['villageName'] as String,
      dailyRate: project['dailyRate'] as double,
      budget: project['budget'] as double,
      beneficiaryIds: beneficiaries.map((e) => e.id).toList(),
      beneficiaryCount: project['beneficiaryCount'] as int,
      beneficiaries: beneficiaries,
    );
  }
}
