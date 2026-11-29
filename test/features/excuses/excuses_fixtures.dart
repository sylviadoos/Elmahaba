import 'package:al_mahhaba_school/features/excuses/domain/entities/excuse_document_entity.dart';
import 'package:al_mahhaba_school/features/excuses/domain/entities/excuse_type_entity.dart';

const reportPdf = ExcuseDocumentEntity(
  id: 310,
  fileName: 'medical-report.pdf',
  mimeType: 'application/pdf',
  size: 84211,
  isAvailable: true,
);

const reportPhoto = ExcuseDocumentEntity(
  id: 311,
  fileName: 'prescription.jpg',
  mimeType: 'image/jpeg',
  size: 120400,
  isAvailable: true,
);

const illness = ExcuseTypeEntity(id: 1, nameEn: 'Illness', nameAr: 'مرض');

const medicalAppointment = ExcuseTypeEntity(
  id: 2,
  nameEn: 'Medical appointment',
  nameAr: 'موعد طبي',
);
