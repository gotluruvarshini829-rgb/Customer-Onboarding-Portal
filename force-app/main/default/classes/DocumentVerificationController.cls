public with sharing class DocumentVerificationController {

    @AuraEnabled
    public static void updateVerification(
        Id documentId,
        String decision,
        String comments
    ) {
        if (documentId == null) {
            throw new AuraHandledException('Document ID is required.');
        }

        if (decision != 'Verified' && decision != 'Rejected') {
            throw new AuraHandledException('Invalid verification decision.');
        }

        Uploaded_Document__c documentRecord = [
            SELECT Id, Verification_Status__c,
                   Verification_Comments__c,
                   Verified_By__c, Verification_Date__c
            FROM Uploaded_Document__c
            WHERE Id = :documentId
            LIMIT 1
        ];

        documentRecord.Verification_Status__c = decision;
        documentRecord.Verification_Comments__c = comments;
        documentRecord.Verified_By__c = UserInfo.getUserId();
        documentRecord.Verification_Date__c = Date.today();

        update documentRecord;
    }
}