import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:nusuf/data/beneficiaries/beneficiary.dart';
import 'package:nusuf/data/projects/project.dart';
import 'package:nusuf/domain/repositories/Beneficiary/beneficiaries.dart';
import 'package:nusuf/domain/repositories/projects/projects.dart';
import 'package:nusuf/domain/responses/beneficiaryResponse/beneficiary_all.dart';
import 'package:nusuf/domain/responses/projects/project_response.dart';

part 'datasync_event.dart';
part 'datasync_state.dart';

class DatasyncBloc extends Bloc<DatasyncEvent, DatasyncState> {
  DatasyncBloc() : super(DatasyncInitial()) {
    on<DatasyncEvent>(_onStartSync);
    on<DatasyncDownloadBeneficiaryEvent>(datasyncDownloadBeneficiaryEvent);
    on<DatasyncIntialEvent>(datasyncIntialEvent);
    on<DataByCommunity>(_dataByCommunity);

  }

  Future<void> _onStartSync(DatasyncEvent event, Emitter<DatasyncState> emit) async {
  }

  FutureOr<void> datasyncIntialEvent(DatasyncIntialEvent event, Emitter<DatasyncState> emit) async{
    emit(DataSyncLoadingState());
    try {
      final  responses  =  await ProjectsRepository.getProjectsByVillage(event.villageName);
      final  response =  await  BeneficiaryRepository.getBeneficiaryByVillageWithVilage(event.villageName);

      // print("response  1 ${response.entity.first.image}");
      // print("response 2  ${responses.length}");
      // print("response 2 me  ${responses.length}");

      emit(DataLoadedState(response: response, responses: responses));
       
    } catch (e) {
      emit(DataSyncErrorState(error: 'failed to  download data'));
    }

  }

    FutureOr<void> _dataByCommunity(DataByCommunity event, Emitter<DatasyncState> emit) async{
    emit(DataSyncLoadingState());
    try {
      // final  responses  =  await ProjectsRepository.getProjectsByVillage(event.villageName);
      final  response =  await  BeneficiaryRepository.getBeneficiaryByVillageWithVilage(event.villageName);

      // print("response  1 ${response.entity.first.image}");
      // print("response 2  ${responses.length}");
      // print("response 2 me  ${responses.length}");

      emit(DataLoadedState(response: response, responses: []));
       
    } catch (e) {
      emit(DataSyncErrorState(error: 'failed to  download data'));
    }

  }


  FutureOr<void> datasyncDownloadBeneficiaryEvent(DatasyncDownloadBeneficiaryEvent event, Emitter<DatasyncState> emit) {
  }
}

