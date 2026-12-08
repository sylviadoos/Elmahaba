// The excuse pages' use cases, mocked once for the view model tests.
// Regenerate with `dart run build_runner build`. (mockito reads the
// annotation on an import, not on `library`.)
@GenerateNiceMocks([
  MockSpec<GetExcuseDetailsUseCase>(),
  MockSpec<AddExcuseDocumentsUseCase>(),
  MockSpec<DownloadExcuseDocumentUseCase>(),
  MockSpec<PreviewExcuseDocumentUseCase>(),
  MockSpec<GetExcuseTypesUseCase>(),
  MockSpec<SubmitExcuseUseCase>(),
  MockSpec<GetExcusableAbsencesUseCase>(),
])
import 'package:mockito/annotations.dart';

import 'package:al_mahhaba_school/features/excuses/domain/use_cases/add_excuse_documents_use_case.dart';
import 'package:al_mahhaba_school/features/excuses/domain/use_cases/download_excuse_document_use_case.dart';
import 'package:al_mahhaba_school/features/excuses/domain/use_cases/get_excusable_absences_use_case.dart';
import 'package:al_mahhaba_school/features/excuses/domain/use_cases/get_excuse_details_use_case.dart';
import 'package:al_mahhaba_school/features/excuses/domain/use_cases/get_excuse_types_use_case.dart';
import 'package:al_mahhaba_school/features/excuses/domain/use_cases/preview_excuse_document_use_case.dart';
import 'package:al_mahhaba_school/features/excuses/domain/use_cases/submit_excuse_use_case.dart';
