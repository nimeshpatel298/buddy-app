import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/document_model.dart';
import '../services/document_upload_service.dart';

class DocumentUploadPage extends StatefulWidget {
  final String providerKey;
  final String serviceId;
  final String serviceName;

  /// Optional callback to pick bytes from your file/camera picker package
  /// (e.g., `file_picker` or `image_picker`).
  final Future<({Uint8List bytes, String extension, String? mimeType})?>
      Function(RequiredDocumentSpec spec)? onPickFile;

  const DocumentUploadPage({
    super.key,
    required this.providerKey,
    required this.serviceId,
    required this.serviceName,
    this.onPickFile,
  });

  @override
  State<DocumentUploadPage> createState() => _DocumentUploadPageState();
}

class _DocumentUploadPageState extends State<DocumentUploadPage> {
  final DocumentUploadService _docService = DocumentUploadService();

  bool _isLoading = true;
  String? _errorMessage;
  String? _uploadingDocType;
  List<RequiredDocumentSpec> _requiredSpecs = [];
  Map<String, ProviderDocumentRecord> _uploadedByType = {};

  @override
  void initState() {
    super.initState();
    _loadDocuments();
  }

  Future<void> _loadDocuments() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        _docService.fetchRequiredDocuments(widget.serviceId),
        _docService.fetchUploadedDocuments(
          providerKey: widget.providerKey,
          serviceId: widget.serviceId,
        ),
      ]);

      final specs = results[0] as List<RequiredDocumentSpec>;
      final uploaded = results[1] as List<ProviderDocumentRecord>;

      if (!mounted) return;
      setState(() {
        _requiredSpecs = specs;
        _uploadedByType = {
          for (final doc in uploaded) doc.docType: doc,
        };
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to load document requirements: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _handleUpload(RequiredDocumentSpec spec) async {
    if (widget.onPickFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Connect onPickFile to upload ${spec.label} (${spec.docType}).',
          ),
        ),
      );
      return;
    }

    final picked = await widget.onPickFile!(spec);
    if (picked == null || !mounted) return;

    setState(() => _uploadingDocType = spec.docType);
    try {
      final record = await _docService.uploadDocumentBytes(
        providerKey: widget.providerKey,
        serviceId: widget.serviceId,
        docType: spec.docType,
        bytes: picked.bytes,
        fileExtension: picked.extension,
        mimeType: picked.mimeType,
      );
      if (!mounted) return;
      setState(() {
        _uploadedByType[spec.docType] = record;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${spec.label} uploaded.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed for ${spec.label}: $e')),
      );
    } finally {
      if (mounted) setState(() => _uploadingDocType = null);
    }
  }

  bool get _allRequiredUploaded {
    final mandatory = _requiredSpecs.where((s) => s.isRequired);
    for (final spec in mandatory) {
      final doc = _uploadedByType[spec.docType];
      final ok = doc != null &&
          (doc.verificationStatus == DocumentVerificationStatus.uploaded ||
              doc.verificationStatus == DocumentVerificationStatus.verified);
      if (!ok) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.serviceName} — Documents'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_errorMessage!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _loadDocuments,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadDocuments,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _requiredSpecs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final spec = _requiredSpecs[index];
                      final uploaded = _uploadedByType[spec.docType];
                      final isBusy = _uploadingDocType == spec.docType;

                      return Card(
                        child: ListTile(
                          title: Text(spec.label),
                          subtitle: Text(
                            uploaded != null
                                ? 'Status: ${uploaded.verificationStatus.name}'
                                : (spec.isRequired
                                    ? 'Required • Not uploaded yet'
                                    : 'Optional • Not uploaded yet'),
                          ),
                          trailing: isBusy
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : ElevatedButton(
                                  onPressed: () => _handleUpload(spec),
                                  child: Text(uploaded == null ? 'Upload' : 'Replace'),
                                ),
                        ),
                      );
                    },
                  ),
                ),
      bottomNavigationBar: _isLoading || _errorMessage != null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton(
                  onPressed: _allRequiredUploaded
                      ? () => Navigator.of(context).pop(true)
                      : null,
                  child: const Text('Continue'),
                ),
              ),
            ),
    );
  }
}