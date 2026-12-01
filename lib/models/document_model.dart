enum DocumentVerificationStatus {
  notUploaded,
  uploaded,
  verified,
  rejected,
}

class RequiredDocumentSpec {
  final String id;
  final String serviceId;
  final String docType;
  final String label;
  final bool isRequired;
  final int sortOrder;

  const RequiredDocumentSpec({
    required this.id,
    required this.serviceId,
    required this.docType,
    required this.label,
    this.isRequired = true,
    this.sortOrder = 0,
  });

  factory RequiredDocumentSpec.fromMap(Map<String, dynamic> map) {
    return RequiredDocumentSpec(
      id: map['id'].toString(),
      serviceId: map['service_id'].toString(),
      docType: map['doc_type'].toString(),
      label: (map['label'] ?? map['doc_type']).toString(),
      isRequired: (map['is_required'] as bool?) ?? true,
      sortOrder: (map['sort_order'] as int?) ?? 0,
    );
  }
}

class ProviderDocumentRecord {
  final String id;
  final String providerId;
  final String serviceId;
  final String docType;
  final String storageBucket;
  final String storagePath;
  final String? mimeType;
  final int? fileSizeBytes;
  final DocumentVerificationStatus verificationStatus;
  final String? rejectionReason;
  final DateTime? uploadedAt;

  const ProviderDocumentRecord({
    required this.id,
    required this.providerId,
    required this.serviceId,
    required this.docType,
    required this.storageBucket,
    required this.storagePath,
    this.mimeType,
    this.fileSizeBytes,
    this.verificationStatus = DocumentVerificationStatus.uploaded,
    this.rejectionReason,
    this.uploadedAt,
  });

  factory ProviderDocumentRecord.fromMap(Map<String, dynamic> map) {
    return ProviderDocumentRecord(
      id: map['id'].toString(),
      providerId: map['provider_id'].toString(),
      serviceId: map['service_id'].toString(),
      docType: map['doc_type'].toString(),
      storageBucket: (map['storage_bucket'] ?? 'provider-documents').toString(),
      storagePath: map['storage_path'].toString(),
      mimeType: map['mime_type'] as String?,
      fileSizeBytes: (map['file_size_bytes'] as num?)?.toInt(),
      verificationStatus: parseStatus(
        (map['verification_status'] as String?) ?? 'uploaded',
      ),
      rejectionReason: map['rejection_reason'] as String?,
      uploadedAt: map['uploaded_at'] != null
          ? DateTime.tryParse(map['uploaded_at'].toString())
          : null,
    );
  }

  static DocumentVerificationStatus parseStatus(String raw) {
    switch (raw) {
      case 'verified':
        return DocumentVerificationStatus.verified;
      case 'rejected':
        return DocumentVerificationStatus.rejected;
      case 'not_uploaded':
        return DocumentVerificationStatus.notUploaded;
      case 'uploaded':
      default:
        return DocumentVerificationStatus.uploaded;
    }
  }

  static String statusToDb(DocumentVerificationStatus status) {
    switch (status) {
      case DocumentVerificationStatus.notUploaded:
        return 'not_uploaded';
      case DocumentVerificationStatus.uploaded:
        return 'uploaded';
      case DocumentVerificationStatus.verified:
        return 'verified';
      case DocumentVerificationStatus.rejected:
        return 'rejected';
    }
  }
}