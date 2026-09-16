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

  const ChatbotRequest({
    required this.message,
    this.prescriptionContext,
    this.revokePrescriptionAccess = false,
    this.imageBytes,
    this.imageMimeType,
  });
}

class ChatbotResponse {
  final String reply;
  final String? matchedDrug;
  final String intent;
  final bool prescriptionMode;

  const ChatbotResponse({
    required this.reply,
    required this.matchedDrug,
    required this.intent,
    required this.prescriptionMode,
  });

  factory ChatbotResponse.fromJson(Map<String, dynamic> json) {
    return ChatbotResponse(
      reply: json['reply'] as String? ?? '',
      matchedDrug: json['matched_drug'] as String?,
      intent: json['intent'] as String? ?? 'unknown',
      prescriptionMode: json['prescription_mode'] as bool? ?? false,
    );
  }
}
