class NewProjectResponse {
  final String message;
  final int statusCode;
  final List<Project> entity;

  NewProjectResponse({
    required this.message,
    required this.statusCode,
    required this.entity,
  });

  factory NewProjectResponse.fromJson(Map<String, dynamic> json) {
    return NewProjectResponse(
      message: json['message'] ?? '',
      statusCode: json['statusCode'] ?? 0,
      entity: (json['entity'] as List<dynamic>?)
          ?.map((e) => Project.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'statusCode': statusCode,
      'entity': entity.map((e) => e.toJson()).toList(),
    };
  }
}

class Project {
  final int id;
  final String projectName;
  final String projectId;
  final String projectDescription;
  final String startDate;
  final String endDate;
  final String villageName;
  final String? groupCode;
  final String? projectImage;
  final double dailyRate;
  final double budget;
  final String? budgetBreakdown;
  final List<int> beneficiaryIds;
  final int beneficiaryCount;
  final String? parishName;
  final String? districtName;
  final List<Beneficiary> beneficiaries;
  final List<int> projectLeaderIds;
  final int projectLeaderCount;
  final List<ProjectLeaderResponse> projectLeaders;
  final String? communityApprovalStatus;
  final String? projectCommunityApprovalStatus;
  final String? projectApprovalNextStage;
  final String? rejectionReasonsByCommunityApprover;

  Project({
    required this.id,
    required this.projectName,
    required this.projectId,
    required this.projectDescription,
    required this.startDate,
    required this.endDate,
    required this.villageName,
    this.groupCode,
    this.projectImage,
    required this.dailyRate,
    required this.budget,
    this.budgetBreakdown,
    required this.beneficiaryIds,
    required this.beneficiaryCount,
    this.parishName,
    this.districtName,
    required this.beneficiaries,
    required this.projectLeaderIds,
    required this.projectLeaderCount,
    required this.projectLeaders,
    this.communityApprovalStatus,
    this.projectCommunityApprovalStatus,
    this.projectApprovalNextStage,
    this.rejectionReasonsByCommunityApprover,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'] ?? 0,
      projectName: json['projectName'] ?? '',
      projectId: json['projectId'] ?? '',
      projectDescription: json['projectDescription'] ?? '',
      startDate: json['startDate'] ?? '',
      endDate: json['endDate'] ?? '',
      villageName: json['villageName'] ?? '',
      groupCode: json['groupCode'],
      projectImage: json['projectImage'],
      dailyRate: (json['dailyRate'] ?? 0).toDouble(),
      budget: (json['budget'] ?? 0).toDouble(),
      budgetBreakdown: json['budgetBreakdown'],
      beneficiaryIds: (json['beneficiaryIds'] as List<dynamic>?)
          ?.map((e) => e as int)
          .toList() ?? [],
      beneficiaryCount: json['beneficiaryCount'] ?? 0,
      parishName: json['parishName'],
      districtName: json['districtName'],
      beneficiaries: (json['beneficiaries'] as List<dynamic>?)
          ?.map((e) => Beneficiary.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
      projectLeaderIds: (json['projectLeaderIds'] as List<dynamic>?)
          ?.map((e) => e as int)
          .toList() ?? [],
      projectLeaderCount: json['projectLeaderCount'] ?? 0,
      projectLeaders: (json['projectLeaders'] as List<dynamic>?)
          ?.map((e) => ProjectLeaderResponse.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
      communityApprovalStatus: json['communityApprovalStatus'],
      projectCommunityApprovalStatus: json['projectCommunityApprovalStatus'],
      projectApprovalNextStage: json['projectApprovalNextStage'],
      rejectionReasonsByCommunityApprover: json['rejectionReasonsByCommunityApprover'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'projectName': projectName,
      'projectId': projectId,
      'projectDescription': projectDescription,
      'startDate': startDate,
      'endDate': endDate,
      'villageName': villageName,
      'groupCode': groupCode,
      'projectImage': projectImage,
      'dailyRate': dailyRate,
      'budget': budget,
      'budgetBreakdown': budgetBreakdown,
      'beneficiaryIds': beneficiaryIds,
      'beneficiaryCount': beneficiaryCount,
      'parishName': parishName,
      'districtName': districtName,
      'beneficiaries': beneficiaries.map((e) => e.toJson()).toList(),
      'projectLeaderIds': projectLeaderIds,
      'projectLeaderCount': projectLeaderCount,
      'projectLeaders': projectLeaders.map((e) => e.toJson()).toList(),
      'communityApprovalStatus': communityApprovalStatus,
      'projectCommunityApprovalStatus': projectCommunityApprovalStatus,
      'projectApprovalNextStage': projectApprovalNextStage,
      'rejectionReasonsByCommunityApprover': rejectionReasonsByCommunityApprover,
    };
  }
}

class Beneficiary {
  final int id;
  final String firstName;
  final String lastName;
  final String? idNumber;
  final int? dateOfBirth;
  final String gender;
  final String? phoneNumber;
  final int? noOfHouseHoldMembers;
  final String? ageGroup;
  final String? community;
  final String? image;
  final String? district;
  final int age;
  final String bodyStatus;
  final String? attendanceList;
  final String? county;
  final String? subCounty;
  final String? parish;
  final String? village;
  final String? region;
  final String niraVerificationStatus;
  final String? ninNumber;
  final double amountDue;
  final int attendanceDays;

  Beneficiary({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.idNumber,
    this.dateOfBirth,
    required this.gender,
    this.phoneNumber,
    this.noOfHouseHoldMembers,
    this.ageGroup,
    this.community,
    this.image,
    this.district,
    required this.age,
    required this.bodyStatus,
    this.attendanceList,
    this.county,
    this.subCounty,
    this.parish,
    this.village,
    this.region,
    required this.niraVerificationStatus,
    this.ninNumber,
    required this.amountDue,
    required this.attendanceDays,
  });

  factory Beneficiary.fromJson(Map<String, dynamic> json) {
    return Beneficiary(
      id: json['id'] ?? 0,
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      idNumber: json['idNumber'],
      dateOfBirth: json['dateOfBirth'],
      gender: json['gender'] ?? '',
      phoneNumber: json['phoneNumber'],
      noOfHouseHoldMembers: json['noOfHouseHoldMembers'],
      ageGroup: json['ageGroup'],
      community: json['community'],
      image: json['image'],
      district: json['district'],
      age: json['age'] ?? 0,
      bodyStatus: json['bodyStatus'] ?? '',
      attendanceList: json['attendanceList'],
      county: json['county'],
      subCounty: json['subCounty'],
      parish: json['parish'],
      village: json['village'],
      region: json['region'],
      niraVerificationStatus: json['niraVerificationStatus'] ?? '',
      ninNumber: json['ninNumber'],
      amountDue: (json['amountDue'] ?? 0).toDouble(),
      attendanceDays: json['attendanceDays'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'idNumber': idNumber,
      'dateOfBirth': dateOfBirth,
      'gender': gender,
      'phoneNumber': phoneNumber,
      'noOfHouseHoldMembers': noOfHouseHoldMembers,
      'ageGroup': ageGroup,
      'community': community,
      'image': image,
      'district': district,
      'age': age,
      'bodyStatus': bodyStatus,
      'attendanceList': attendanceList,
      'county': county,
      'subCounty': subCounty,
      'parish': parish,
      'village': village,
      'region': region,
      'niraVerificationStatus': niraVerificationStatus,
      'ninNumber': ninNumber,
      'amountDue': amountDue,
      'attendanceDays': attendanceDays,
    };
  }

  // Utility getter for full name
  String get fullName => '$firstName $lastName';

  // Utility getter for formatted phone number
  String get formattedPhoneNumber => phoneNumber ?? 'N/A';

  // Utility getter for verification status display
  String get verificationStatusDisplay {
    switch (niraVerificationStatus) {
      case 'VERIFIED':
        return 'Verified';
      case 'FAILED':
        return 'Failed';
      case 'NOT_VERIFIED':
        return 'Not Verified';
      default:
        return 'Unknown';
    }
  }
}

class ProjectLeaderResponse {
  final int status;
  final String message;
  final List<ProjectLeader> users;

  ProjectLeaderResponse({
    required this.status,
    required this.message,
    required this.users,
  });

  factory ProjectLeaderResponse.fromJson(Map<String, dynamic> json) {
    return ProjectLeaderResponse(
      status: json['status'] ?? 0,
      message: json['message'] ?? '',
      users: (json['users'] as List<dynamic>?)
          ?.map((e) => ProjectLeader.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'users': users.map((e) => e.toJson()).toList(),
    };
  }
}

class ProjectLeader {
  final int id;
  final String email;
  final String firstName;
  final String lastName;
  final String? password;
  final String status;
  final int? firstLogin;
  final int creationDate;
  final int updateDate;
  final int? deletedDate;
  final int isLoggedIn;
  final bool hasAcceptedTerms;
  final String? resetPasswordToken;
  final String? district;
  final String? community;
  final String? villageName;
  final int? resetPasswordTokenExpire;
  final List<Role> roles;
  final String username;

  ProjectLeader({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.password,
    required this.status,
    this.firstLogin,
    required this.creationDate,
    required this.updateDate,
    this.deletedDate,
    required this.isLoggedIn,
    required this.hasAcceptedTerms,
    this.resetPasswordToken,
    this.district,
    this.community,
    this.villageName,
    this.resetPasswordTokenExpire,
    required this.roles,
    required this.username,
  });

  factory ProjectLeader.fromJson(Map<String, dynamic> json) {
    return ProjectLeader(
      id: json['id'] ?? 0,
      email: json['email'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      password: json['password'],
      status: json['status'] ?? '',
      firstLogin: json['firstLogin'],
      creationDate: json['creationDate'] ?? 0,
      updateDate: json['updateDate'] ?? 0,
      deletedDate: json['deletedDate'],
      isLoggedIn: json['isLoggedIn'] ?? 0,
      hasAcceptedTerms: json['hasAcceptedTerms'] ?? false,
      resetPasswordToken: json['resetPasswordToken'],
      district: json['district'],
      community: json['community'],
      villageName: json['villageName'],
      resetPasswordTokenExpire: json['resetPasswordTokenExpire'],
      roles: (json['roles'] as List<dynamic>?)
          ?.map((e) => Role.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
      username: json['username'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'password': password,
      'status': status,
      'firstLogin': firstLogin,
      'creationDate': creationDate,
      'updateDate': updateDate,
      'deletedDate': deletedDate,
      'isLoggedIn': isLoggedIn,
      'hasAcceptedTerms': hasAcceptedTerms,
      'resetPasswordToken': resetPasswordToken,
      'district': district,
      'community': community,
      'villageName': villageName,
      'resetPasswordTokenExpire': resetPasswordTokenExpire,
      'roles': roles.map((e) => e.toJson()).toList(),
      'username': username,
    };
  }

  // Utility getter for full name
  String get fullName => '$firstName $lastName';

  // Utility getter for login status
  bool get isCurrentlyLoggedIn => isLoggedIn == 1;
}

class Role {
  final String name;
  final List<AccessRight> accessRights;

  Role({
    required this.name,
    required this.accessRights,
  });

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      name: json['name'] ?? '',
      accessRights: (json['accessRights'] as List<dynamic>?)
          ?.map((e) => AccessRight.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'accessRights': accessRights.map((e) => e.toJson()).toList(),
    };
  }
}

class AccessRight {
  final String code;
  final String name;
  final String flag;
  final String feature;

  AccessRight({
    required this.code,
    required this.name,
    required this.flag,
    required this.feature,
  });

  factory AccessRight.fromJson(Map<String, dynamic> json) {
    return AccessRight(
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      flag: json['flag'] ?? '',
      feature: json['feature'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'flag': flag,
      'feature': feature,
    };
  }
}

// Extension methods for easier data manipulation
extension ProjectExtensions on Project {
  
  // Get total amount due across all beneficiaries
  double get totalAmountDue {
    return beneficiaries.fold(0.0, (sum, beneficiary) => sum + beneficiary.amountDue);
  }

  // Get verified beneficiaries count
  int get verifiedBeneficiariesCount {
    return beneficiaries.where((b) => b.niraVerificationStatus == 'VERIFIED').length;
  }

  // Get project duration in days
  int get projectDurationDays {
    try {
      final start = DateTime.parse(startDate);
      final end = DateTime.parse(endDate);
      return end.difference(start).inDays + 1;
    } catch (e) {
      return 0;
    }
  }

  // Check if project is currently active
  bool get isActive {
    try {
      final now = DateTime.now();
      final start = DateTime.parse(startDate);
      final end = DateTime.parse(endDate);
      return now.isAfter(start) && now.isBefore(end.add(const Duration(days: 1)));
    } catch (e) {
      return false;
    }
  }

  // Get approval status display text
  String get approvalStatusDisplay {
    if (projectCommunityApprovalStatus == null) {
      return 'Pending';
    }
    switch (projectCommunityApprovalStatus) {
      case 'APPROVED':
        return 'Approved';
      case 'NOT APPROVED':
        return 'Not Approved';
      default:
        return 'Unknown';
    }
  }
}

