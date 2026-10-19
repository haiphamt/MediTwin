import 'dart:typed_data';

class ChatPrescriptionItem {
  final String drugName;
  final String? dosage;
  final String? frequency;
  final String? duration;
  final String? diagnosis;
  final String? refillDate;
  final String? notes;

  const ChatPrescriptionItem({
    required this.drugName,
    this.dosage,
    this.frequency,
    this.duration,
    this.diagnosis,
    this.refillDate,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
    'drug_name': drugName,
    if (dosage != null) 'dosage': dosage,
    if (frequency != null) 'frequency': frequency,
    if (duration != null) 'duration': duration,
    if (diagnosis != null) 'diagnosis': diagnosis,
    if (refillDate != null) 'refill_date': refillDate,
    if (notes != null) 'notes': notes,
  };
}

class ChatbotRequest {
  final String message;
  final List<ChatPrescriptionItem>? prescriptionContext;
  final bool revokePrescriptionAccess;
  final Uint8List? imageBytes;
  final String? imageMimeType;
  final String language;

  const ChatbotRequest({
    required this.message,
    this.prescriptionContext,
    this.revokePrescriptionAccess = false,
    this.imageBytes,
    this.imageMimeType,
    this.language = 'vi',
  });
}

class ChatSource {
  final int id;
  final String kind;
  final String title;
  final String? url;
  final String excerpt;
  final int? page;

  const ChatSource({
    required this.id,
    required this.kind,
    required this.title,
    this.url,
    this.excerpt = '',
    this.page,
  });

  factory ChatSource.fromJson(Map<String, dynamic> json) => ChatSource(
    id: json['id'] as int,
    kind: json['kind'] as String,
    title: json['title'] as String,
    url: json['url'] as String?,
    excerpt: json['excerpt'] as String? ?? '',
    page: json['page'] as int?,
  );
}

class DrugChoice {
  final String name;
  final String? strength;
  final String? dosageForm;
  final String? registrationNumber;

  const DrugChoice({
    required this.name,
    this.strength,
    this.dosageForm,
    this.registrationNumber,
  });

  factory DrugChoice.fromJson(Map<String, dynamic> json) => DrugChoice(
    name: json['name'] as String,
    strength: json['strength'] as String?,
    dosageForm: json['dosage_form'] as String?,
    registrationNumber: json['registration_number'] as String?,
  );
}

class ChatbotResponse {
  final String reply;
  final String? matchedDrug;
  final String intent;
  final bool prescriptionMode;
  final List<ChatSource> sources;
  final String retrievalStatus;
  final String databaseStatus;
  final List<DrugChoice> drugChoices;
  final String? searchSuggestionsHtml;
  final String? imageReading;

  const ChatbotResponse({
    required this.reply,
    required this.matchedDrug,
    required this.intent,
    required this.prescriptionMode,
    this.sources = const [],
    this.retrievalStatus = 'insufficient_evidence',
    this.databaseStatus = 'unavailable',
    this.drugChoices = const [],
    this.searchSuggestionsHtml,
    this.imageReading,
  });

  factory ChatbotResponse.fromJson(Map<String, dynamic> json) {
    return ChatbotResponse(
      reply: json['reply'] as String? ?? '',
      matchedDrug: json['matched_drug'] as String?,
      intent: json['intent'] as String? ?? 'unknown',
      prescriptionMode: json['prescription_mode'] as bool? ?? false,
      sources: (json['sources'] as List? ?? [])
          .map((item) => ChatSource.fromJson(item as Map<String, dynamic>))
          .toList(),
      retrievalStatus:
          json['retrieval_status'] as String? ?? 'insufficient_evidence',
      databaseStatus: json['database_status'] as String? ?? 'unavailable',
      drugChoices: (json['drug_choices'] as List? ?? [])
          .map((item) => DrugChoice.fromJson(item as Map<String, dynamic>))
          .toList(),
      searchSuggestionsHtml: json['search_suggestions_html'] as String?,
      imageReading: json['image_reading'] as String?,
    );
  }
}
