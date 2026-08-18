**USER**(UserID, FullName, Email, PhoneNumber, Password, AvatarURL, Role, Status, CreatedAt)

**HEALTH\_PROFILE**(ProfileID, ManagerUserID, LinkedUserID, FullName, DateOfBirth, Gender, Height, Weight, BloodType, HealthNotes, UpdatedAt)

**ALLERGY**(AllergyID, ProfileID, AllergenName, Severity, Notes) 

**CHRONIC\_CONDITION**(ConditionID, ProfileID, ConditionName, DiagnosedDate, Notes)

**PRESCRIPTION**(PrescriptionID, ProfileID, PrescribedDate, PrescriberName, FacilityName, Diagnosis, ImageURL, InputSource, OCRJobID, Notes)

**PRESCRIPTION\_ITEM**(PrescriptionItemID, PrescriptionID, DrugID, DrugNameOnPaper, Strength, Quantity, Unit, TimesPerDay, IntakeTiming, DurationDays, Instructions)

**MEDICATION\_SCHEDULE**(ScheduleID, ProfileID, PrescriptionItemID, DrugName, StartDate, EndDate, Status, CreatedByUserID, Notes)

**SCHEDULE\_TIME**(ScheduleTimeID, ScheduleID, IntakeTime, DoseAmount, Notes)

**INTAKE\_LOG**(IntakeLogID, ScheduleTimeID, ScheduledAt, Status, ConfirmedAt, ConfirmedByUserID, Notes)

**VACCINATION**(VaccinationID, ProfileID, VaccineName, DoseNumber, ScheduledDate, ActualDate, FacilityName, LotNumber, Status, Notes)

**LAB\_RESULT**(LabResultID, ProfileID, TestDate, FacilityName, TestType, ResultFileURL, InputSource, OCRJobID, Notes)

**LAB\_INDICATOR**(IndicatorID, LabResultID, IndicatorName, Value, Unit, ReferenceRange, Evaluation)

**OCR\_JOB**(OCRJobID, UserID, DocumentType, SourceImageURL, Status, RawResult, CreatedAt, CompletedAt)

**AI\_CONVERSATION**(ConversationID, UserID, Title, CreatedAt)

**AI\_MESSAGE**(MessageID, ConversationID, SenderType, RequestType, Content, SentAt)

**AI\_CONSENT**(ConsentID, UserID, ProfileID, MessageID, AllowPrescriptions, AllowLabResults, AllowConditions, AllowAllergies, GrantedAt, ExpiresAt, Status)

**FAMILY**(FamilyID, FamilyName, CreatedByUserID, CreatedAt)

**FAMILY\_MEMBER**(FamilyID, UserID, RoleInFamily, JoinedAt)

**FAMILY\_INVITATION**(InvitationID, FamilyID, InviterUserID, InviteeUserID, Status, SentAt, RespondedAt)

**PROFILE\_SHARE**(ShareID, ProfileID, GrantorUserID, GranteeUserID, GranteeFamilyID, ViewPrescriptions, ViewLabResults, ViewHealthBackground, ViewSchedules, CanManage, GrantedAt, RevokedAt)

**MEDICINE\_CABINET**(CabinetID, CabinetType, OwnerUserID, OwnerFamilyID, CabinetName, CreatedAt)

**CABINET\_ITEM**(CabinetItemID, CabinetID, DrugID, DrugName, Quantity, Unit, ExpiryDate, AddedByUserID, Notes, UpdatedAt)

**DEVICE**(DeviceID, UserID, DeviceName, Platform, PushToken, LastSyncAt)

**CHANGE\_LOG**(ChangeID, DeviceID, UserID, TableName, RecordID, FieldName, OldValue, NewValue, ChangedAt, SyncStatus)

**TOPIC**(TopicID, TopicName, Description)

**POST**(PostID, AuthorUserID, TopicID, PostType, Title, Content, Status, CreatedAt, UpdatedAt)

**COMMENT**(CommentID, PostID, AuthorUserID, ParentCommentID, Content, IsAcceptedAnswer, Status, CreatedAt)

**DRUG**(DrugID, BrandName, RegistrationNumber, Manufacturer, DosageForm, Unit, Description, ImageURL)

**ACTIVE\_INGREDIENT**(IngredientID, IngredientName, INNName, Description)

**DRUG\_INGREDIENT**(DrugID, IngredientID, Strength)

**INDICATION**(IndicationID, DrugID, Content)

**CONTRAINDICATION**(ContraindicationID, DrugID, Content)

**SIDE\_EFFECT**(SideEffectID, DrugID, Content, Frequency)

**DRUG\_INTERACTION**(InteractionID, IngredientID1, IngredientID2, SeverityLevel, MechanismDescription, Recommendation)

**NOTIFICATION**(NotificationID, RecipientUserID, NotificationType, Title, Content, RefTable, RefID, Channel, IsRead, SentAt)

**DOCTOR\_VERIFICATION**(VerificationID, UserID, LicenseNumber, Specialty, Workplace, EvidenceFileURL, Status, ReviewedByAdminID, SubmittedAt, ReviewedAt)

**VIOLATION\_REPORT**(ReportID, ReporterUserID, PostID, CommentID, Reason, Description, Status, HandledByAdminID, ActionTaken, ReportedAt, HandledAt)

