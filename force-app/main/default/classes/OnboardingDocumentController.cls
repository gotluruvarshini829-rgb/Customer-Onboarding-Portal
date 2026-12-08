public with sharing class OnboardingDocumentController {

    @AuraEnabled(cacheable=true)
    public static List<Uploaded_Document__c> getPendingDocuments() {
        return [
            SELECT Id, Name, File_Name__c, Verification_Status__c
            FROM Uploaded_Document__c
            WHERE Verification_Status__c = 'Pending'
            ORDER BY CreatedDate DESC
            LIMIT 100
        ];
    }
}