import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:nusuf/data/beneficiaries/beneficiary.dart';
import 'package:nusuf/data/projects/project.dart';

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

  // Insert beneficiaries
  Future<void> insertBeneficiaries(List<Beneficiary> beneficiaries) async {
    final db = await database;
    final batch = db.batch();

    for (var b in beneficiaries) {
      print(
        "Inserting beneficiary ${b.idNumber} image length: ${b.image?.length ?? 0}",
      );

      batch.insert('beneficiaries', {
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
        'image': b.image ?? '',
        'subCounty': b.subCounty,
        'parish': b.parish,
        'village': b.village,
        'region': b.region,
        'noOfHouseHoldMembers': b.noOfHouseHoldMembers,
        'ageGroup': b.ageGroup,
        'community': b.community,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    await batch.commit(noResult: true);
  }

  // Insert projects and link beneficiaries
  Future<void> insertProjects(List<Project> projects) async {
    final db = await database;

    for (var p in projects) {
      await db.insert('projects', {
        'id': p.id,
        'projectName': p.projectName,
        'projectDescription': p.projectDescription,
        'startDate': p.startDate,
        'endDate': p.endDate,
        'projectId': p.projectId,
        'villageName': p.villageName,
        'dailyRate': p.dailyRate.toDouble(),
        'budget': p.budget.toDouble(),
        'beneficiaryCount': p.beneficiaryCount,
      }, conflictAlgorithm: ConflictAlgorithm.replace);

      for (var b in p.beneficiaries) {
        await db.insert('project_beneficiaries', {
          'projectId': p.id,
          'beneficiaryId': b.id,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }

      await insertBeneficiaries(p.beneficiaries);
    }
  }

  // Get beneficiary by ID number (with image)
  Future<Beneficiary?> getBeneficiaryByIdNumber(String idNumber) async {
    final db = await database;
    final result = await db.query(
      'beneficiaries',
      where: 'idNumber = ?',
      whereArgs: [idNumber],
    );

    if (result.isNotEmpty) {
      print(
        "Fetched beneficiary: ${result.first['idNumber']}, image length: ${(result.first['image'] as String?)?.length ?? 0}",
      );
      return Beneficiary.fromJson(result.first);
    }

    print("No beneficiary found for ID: $idNumber");
    return null;
  }

  // Get all beneficiaries (without image)
  Future<List<Beneficiary>> getAllBeneficiaries() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT 
        id, firstName, lastName, idNumber, phoneNumber,
        age, gender, bodyStatus, district, county,
        subCounty, parish, village, region,
        noOfHouseHoldMembers, ageGroup, community
      FROM beneficiaries
    ''');

    return result
        .map((e) => Beneficiary.fromJson({...e, 'image': null}))
        .toList();
  }

  // Get all projects with linked beneficiaries (excluding their image)
  Future<List<Project>> getAllProjects() async {
    final db = await database;
    final projectResult = await db.query('projects');
    List<Project> projects = [];

    for (var project in projectResult) {
      final joinResult = await db.rawQuery(
        '''
        SELECT 
          id, firstName, lastName, idNumber, phoneNumber,
          age, gender, bodyStatus, district, county,
          subCounty, parish, village, region,
          noOfHouseHoldMembers, ageGroup, community
        FROM beneficiaries b
        INNER JOIN project_beneficiaries pb ON b.id = pb.beneficiaryId
        WHERE pb.projectId = ?
      ''',
        [project['id']],
      );

      final beneficiaries = joinResult
          .map((e) => Beneficiary.fromJson({...e, 'image': null}))
          .toList();

      projects.add(
        Project(
          id: project['id'] as int,
          projectName: project['projectName'] as String,
          projectDescription: project['projectDescription'] as String?,
          startDate: project['startDate'] as String,
          endDate: project['endDate'] as String,
          projectId: project['projectId'] as String?,
          villageName: project['villageName'] as String,
          dailyRate: (project['dailyRate'] as num).toDouble(),
          budget: (project['budget'] as num).toDouble(),
          beneficiaryIds: beneficiaries.map((e) => e.id).toList(),
          beneficiaryCount: project['beneficiaryCount'] as int,
          beneficiaries: beneficiaries,
        ),
      );
    }

    return projects;
  }

  // Get project by projectId
  Future<Project?> getProjectByProjectId(String projectId) async {
    final db = await database;

    final projectResult = await db.query(
      'projects',
      where: 'projectId = ?',
      whereArgs: [projectId],
    );

    if (projectResult.isEmpty) return null;

    final project = projectResult.first;

    final joinResult = await db.rawQuery(
      '''
      SELECT 
        id, firstName, lastName, idNumber, phoneNumber,
        age, gender, bodyStatus, district, county,
        subCounty, parish, village, region,
        noOfHouseHoldMembers, ageGroup, community
      FROM beneficiaries b
      INNER JOIN project_beneficiaries pb ON b.id = pb.beneficiaryId
      WHERE pb.projectId = ?
    ''',
      [project['id']],
    );

    final beneficiaries = joinResult
        .map((e) => Beneficiary.fromJson({...e, 'image': null}))
        .toList();

    return Project(
      id: project['id'] as int,
      projectName: project['projectName'] as String,
      projectDescription: project['projectDescription'] as String?,
      startDate: project['startDate'] as String,
      endDate: project['endDate'] as String,
      projectId: project['projectId'] as String?,
      villageName: project['villageName'] as String,
      dailyRate: (project['dailyRate'] as num).toDouble(),
      budget: (project['budget'] as num).toDouble(),
      beneficiaryIds: beneficiaries.map((e) => e.id).toList(),
      beneficiaryCount: project['beneficiaryCount'] as int,
      beneficiaries: beneficiaries,
    );
  }
}
