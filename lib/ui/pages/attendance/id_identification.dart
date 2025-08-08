import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_icon_snackbar/flutter_icon_snackbar.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:nusuf/domain/apis/api.dart';
import 'package:nusuf/domain/auth_interceptor/auth_interceptor.dart';

// Models
class AttendanceResponse {
  final String message;
  final int statusCode;
  final dynamic entity;

  AttendanceResponse({
    required this.message,
    required this.statusCode,
    this.entity,
  });

  factory AttendanceResponse.fromJson(Map<String, dynamic> json) {
    return AttendanceResponse(
      message: json['message'] ?? '',
      statusCode: json['statusCode'] ?? 0,
      entity: json['entity'],
    );
  }
}

// Events
abstract class AttendanceEvent {}

class MarkAttendanceEvent extends AttendanceEvent {
  final String beneficiaryId;
  final String projectId;

  MarkAttendanceEvent({required this.beneficiaryId, required this.projectId});
}

// States
abstract class AttendanceState {}

class AttendanceInitial extends AttendanceState {}

class AttendanceLoading extends AttendanceState {}

class AttendanceSuccess extends AttendanceState {
  final AttendanceResponse response;

  AttendanceSuccess(this.response);
}

class AttendanceError extends AttendanceState {
  final String message;

  AttendanceError(this.message);
}

// Repository
class AttendanceRepository {
  Future<AttendanceResponse> markAttendance(
    String beneficiaryId,
    String projectId,
  ) async {
    print("Marking attendance for beneficiary: $beneficiaryId, project: $projectId");
    try {
      final url = Uri.parse("${ApiConstants.baseUrl}/attendance/mark-attendance/$beneficiaryId");
   final headers =  await AuthInterceptor.getAuthHeaders();
      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode({'projectId': projectId}),
      );
      print("Response status code: ${response.body}");
      if (response.statusCode == 200 || response.statusCode == 409) {
        final jsonResponse = jsonDecode(response.body);
        return AttendanceResponse.fromJson(jsonResponse);
      } else {
        final error = jsonDecode(response.body);
        throw error['message'] ?? 'Failed to get beneiciaryf';
      }
    } catch (e) {
      throw e;
    }
  }
}

// BLoC
class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  final AttendanceRepository repository;

  AttendanceBloc({required this.repository}) : super(AttendanceInitial()) {
    on<MarkAttendanceEvent>(_onMarkAttendance);
  }

  Future<void> _onMarkAttendance(
    MarkAttendanceEvent event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(AttendanceLoading());

    try {
      final response = await repository.markAttendance(
        event.beneficiaryId,
        event.projectId,
      );
      emit(AttendanceSuccess(response));
    } catch (e) {
      final cleanMessage = e
          .toString()
          .replaceAll(RegExp(r'Exception:\s*'), '')
          .replaceAll('Error marking attendance: ', '');
      emit(AttendanceError(cleanMessage));
    }
  }
}

// Main Widget
class BeneficiaryIdentification extends StatefulWidget {
  final String projectId;

  const BeneficiaryIdentification({Key? key, required this.projectId})
    : super(key: key);

  @override
  State<BeneficiaryIdentification> createState() =>
      _BeneficiaryIdentificationState();
}

class _BeneficiaryIdentificationState extends State<BeneficiaryIdentification> {
  final TextEditingController _idController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const redColor = Color(0xFFB40001);
    const yellowColor = Color(0xFFFFC107);

    return BlocProvider(
      create: (context) => AttendanceBloc(repository: AttendanceRepository()),
      child: Scaffold(
        backgroundColor: redColor,
        body: Column(
          children: [
            // Fixed Header
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 24,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: const Icon(
                            Icons.arrow_back_ios_new_outlined,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          "Beneficiaries",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const Icon(
                      Icons.account_circle_outlined,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),

            // Scrollable Area
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: BlocConsumer<AttendanceBloc, AttendanceState>(
                    listener: (context, state) {
                      if (state is AttendanceSuccess) {
                        IconSnackBar.show(
                          context,
                          snackBarType: SnackBarType.success,
                          label: state.response.message,
                        );
                      } else if (state is AttendanceError) {
                        IconSnackBar.show(
                          context,
                          snackBarType: SnackBarType.fail,
                          label: state.message,
                        );

                      }
                    },
                    builder: (context, state) {
                      return Center(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(height: 60),
                            Image.asset('assets/images/face.png', height: 120),
                            const SizedBox(height: 32),
                            const Text(
                              "Beneficiary Identification",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: redColor,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),

                            Form(
                              key: _formKey,
                              child: TextFormField(
                                controller: _idController,
                                decoration: InputDecoration(
                                  labelText: "Enter Beneficiary ID Number",
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  enabled: state is! AttendanceLoading,
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter Beneficiary ID';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(height: 48),

                            ElevatedButton(
                              onPressed: state is AttendanceLoading
                                  ? null
                                  : () {
                                      if (_formKey.currentState!.validate()) {
                                        context.read<AttendanceBloc>().add(
                                          MarkAttendanceEvent(
                                            beneficiaryId: _idController.text
                                                .trim(),
                                            projectId: widget.projectId,
                                          ),
                                        );
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: redColor,
                                minimumSize: const Size.fromHeight(48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              child: state is AttendanceLoading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        color: yellowColor,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "Clock In/Out",
                                          style: TextStyle(color: yellowColor),
                                        ),
                                        Icon(
                                          Icons.arrow_forward_ios_outlined,
                                          color: yellowColor,
                                        ),
                                      ],
                                    ),
                            ),
                            const SizedBox(height: 12),

                            if (state is AttendanceSuccess)
                              Container(
                                padding: const EdgeInsets.all(16),
                                margin: const EdgeInsets.only(top: 16),
                                decoration: BoxDecoration(
                                  color: state.response.statusCode == 200
                                      ? Colors.green.shade50
                                      : Colors.orange.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: state.response.statusCode == 200
                                        ? Colors.green
                                        : Colors.orange,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Status: Success',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: state.response.statusCode == 200
                                            ? Colors.green.shade700
                                            : Colors.orange.shade700,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      state.response.message,
                                      style: TextStyle(
                                        color: state.response.statusCode == 200
                                            ? Colors.green.shade700
                                            : Colors.orange.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
